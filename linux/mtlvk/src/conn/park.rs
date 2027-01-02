//! Surfaces nobody uses. A program marks an IOSurface volatile when it can draw it again (WebKit's tiles and Maps' in the
//! background: 80 MB of guest pages with a few apps open, and the GPU's copies of them). Its pages can only go once
//! nothing here holds them: an import pins them, and would go on showing the old ones after the program had new ones.
//!
//! `State::park` lets go of everything over a surface's memory (buffers, textures, views, the VRAM texture they share) and
//! keeps their indices and the messages that made them. The next command that names one of them finds it missing: nothing
//! of its command buffer has gone to the GPU by then, so the surface is made again and the command buffer encoded anew.
//!
//! Whether the pages are free is not derived from that list: every import and every mirror, also one a command buffer in
//! flight still has, holds the surface's [`Mapping`]. Only with none left is the answer [`Park::Free`].

use super::*;
use std::collections::HashSet;
use std::sync::Weak;

/// A shared memory: device, inode.
type File = (u64, u64);

/// The message that made a texture over a surface, or a view of one.
struct Made {
    /// the surface's buffer
    buf: u64,
    /// what the texture was made of: the buffer, or the texture a view is of
    parent: u64,
    op: u32,
    message: Vec<u8>,
    resource: u64,
}

/// A surface let go of.
struct Away {
    fd: OwnedFd,
    /// id, length, offset in the memory
    bufs: Vec<(u64, u64, u64)>,
    texs: std::collections::BTreeSet<u64>,
}

/// What still has a memory's pages or textures.
#[derive(Default)]
struct Holds {
    maps: Vec<Weak<Mapping>>,
    /// one more holder for each command buffer in flight that uses it
    flight: Arc<()>,
}

#[derive(Default)]
pub(super) struct Parked {
    made: HashMap<u64, Made>,
    holds: HashMap<File, Holds>,
    away: HashMap<File, Away>,
    /// the memory of each object that is away
    of: HashMap<u64, File>,
    /// the indices of the textures that are away
    pub(super) kept: HashMap<u64, (IndexClass, u32)>,
    /// the memories of the objects that a command named while they were away
    pub(super) missed: RefCell<HashSet<File>>,
    /// the buffers behind the VRAM textures the command buffer being committed looked up
    pub(super) used: RefCell<HashSet<u64>>,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(super) enum Park {
    /// a command buffer in flight holds the surface's pages: ask again later
    Busy = 0,
    /// nothing here does
    Free = 1,
    /// something else than textures over a surface uses this memory: it stays
    Used = 2,
}

fn stat_of(fd: RawFd) -> Option<libc::stat> {
    // SAFETY: fstat into our own struct.
    let mut st: libc::stat = unsafe { std::mem::zeroed() };
    (unsafe { libc::fstat(fd, &mut st) } == 0 && st.st_mode & libc::S_IFMT == libc::S_IFREG).then_some(st)
}

impl State {
    pub(super) fn note_mapping(&mut self, file: File, map: &Arc<Mapping>) {
        let holds = self.parked.holds.entry(file).or_default();
        holds.maps.retain(|m| m.strong_count() > 0);
        holds.maps.push(Arc::downgrade(map));
    }

    /// Keeps the message that made texture `id` over a surface, or a view of such a texture.
    pub(super) fn note_made(&mut self, id: u64, op: u32, message: &[u8], resource: u64) {
        let word = |at: usize| message.get(at..at + 8).map_or(0, |b| u64::from_le_bytes(b.try_into().unwrap()));
        let parent = word(8);
        let buf = if op == TEX_NEW_BUF {
            // (the flag after the descriptor, the offset and the row: the texture is a surface's)
            if word(104) as u32 == 0 {
                return;
            }
            parent
        } else {
            let Some(of) = self.parked.made.get(&parent) else { return };
            of.buf
        };
        self.parked.made.insert(id, Made { buf, parent, op, message: message.to_vec(), resource });
    }

    /// For the command buffer being committed: holders of every memory it uses, to be dropped when it is complete.
    pub(super) fn in_use(&self, touched: &HashSet<u64>) -> Vec<Arc<()>> {
        let used = std::mem::take(&mut *self.parked.used.borrow_mut());
        let files: HashSet<File> = touched.union(&used).filter_map(|b| self.buf_keys.get(b)).map(|k| (k.0, k.1)).collect();
        files.iter().filter_map(|f| self.parked.holds.get(f)).map(|h| h.flight.clone()).collect()
    }

    /// Whether `id` is away; its surface is then noted for `bring_back`.
    pub(super) fn missed(&self, id: u64) -> bool {
        let file = self.parked.of.get(&id);
        if let Some(&file) = file {
            self.parked.missed.borrow_mut().insert(file);
        }
        file.is_some()
    }

    pub(super) fn any_missed(&self) -> bool {
        !self.parked.missed.borrow().is_empty()
    }

    /// Makes the surfaces again that were missed.
    pub(super) fn bring_back(&mut self) {
        for file in std::mem::take(self.parked.missed.get_mut()) {
            self.unpark(file);
        }
    }

    /// Notes every surface away that the command buffer `p` names: its encoding stopped at the first one.
    pub(super) fn miss_all(&self, p: &[u8]) {
        for w in p.windows(8).step_by(4) {
            self.missed(u64::from_le_bytes(w.try_into().unwrap()));
        }
    }

    /// A new buffer comes over a memory that is away: what was over it is made again first, so they share one VRAM texture.
    pub(super) fn bring_back_file(&mut self, fd: RawFd) {
        if let Some(st) = stat_of(fd).filter(|_| !self.parked.away.is_empty()) {
            self.unpark((st.st_dev as u64, st.st_ino as u64));
        }
    }

    /// Makes the surfaces again that a request other than a command buffer names: in its first two words.
    pub(super) fn bring_back_named(&mut self, p: &[u8]) {
        if self.parked.of.is_empty() {
            return;
        }
        for id in p.chunks_exact(8).take(2) {
            self.missed(u64::from_le_bytes(id.try_into().unwrap()));
        }
        self.bring_back();
    }

    /// An object is deleted: whether it was away, and is now forgotten.
    pub(super) fn forget_parked(&mut self, id: u64) -> bool {
        let made = self.parked.made.remove(&id);
        let Some(file) = self.parked.of.remove(&id) else { return false };
        let kept = self.parked.kept.remove(&id);
        if let Some(away) = self.parked.away.get_mut(&file) {
            away.texs.remove(&id);
            // textures over one surface share its VRAM texture, and so its index: the next one of them keeps it
            let heir = away.texs.iter().find(|t| made.as_ref().is_some_and(|m| self.parked.made[t].resource == m.resource));
            match (kept, heir) {
                (Some(index), Some(&heir)) => {
                    self.parked.kept.insert(heir, index);
                }
                (Some((class, i)), None) => release_index(class, i),
                (None, _) => {}
            }
            away.bufs.retain(|b| b.0 != id);
            if away.texs.is_empty() && away.bufs.is_empty() {
                self.parked.away.remove(&file);
            }
        }
        true
    }

    /// Whether anything here still has the memory's pages.
    fn held(&mut self, file: File) -> bool {
        let Some(holds) = self.parked.holds.get_mut(&file) else { return false };
        holds.maps.retain(|m| m.strong_count() > 0);
        let held = !holds.maps.is_empty() || Arc::strong_count(&holds.flight) > 1;
        if !held {
            self.parked.holds.remove(&file);
        }
        held
    }

    /// Lets go of everything over a surface's memory, unless something else than a surface's textures is over it.
    pub(super) fn park(&mut self, fd: OwnedFd) -> Park {
        let Some(st) = stat_of(fd.as_raw_fd()) else { return Park::Used };
        if self.no_import && !self.vram_targets {
            return Park::Used; // the buffers' memories are not noted (`buf_new`)
        }
        let file = (st.st_dev as u64, st.st_ino as u64);
        if self.parked.holds.get(&file).is_some_and(|h| Arc::strong_count(&h.flight) > 1) {
            return Park::Busy; // it may be read at the indices kept: nothing of it goes before that is over
        }
        let mut bufs = Vec::new();
        for (&id, k) in self.buf_keys.iter().filter(|(_, k)| (k.0, k.1) == file) {
            match self.objs.get(&id) {
                Some(Obj::Buf(b)) => bufs.push((id, b.length(), k.2)),
                _ => return Park::Used,
            }
        }
        if !bufs.is_empty() {
            let over = |buf: u64| bufs.iter().any(|b| b.0 == buf);
            let texs: std::collections::BTreeSet<u64> = self.parked.made.iter().filter(|(id, m)| over(m.buf) && !self.parked.of.contains_key(id)).map(|(&id, _)| id).collect();
            let known = |id: &u64| texs.contains(id);
            let only_surfaces = bufs.iter().all(|b| texs.iter().any(|t| self.parked.made[t].parent == b.0))
                && texs.iter().all(|t| over(self.parked.made[t].parent) || known(&self.parked.made[t].parent))
                && self.over.iter().filter(|(_, o)| over(o.buf)).all(|(id, _)| known(id))
                && self.proxies.iter().filter(|(_, p)| over(p.buf_id)).all(|(id, _)| known(id))
                && self.proxy_views.iter().filter(|(_, root)| known(root)).all(|(id, _)| known(id));
            if !only_surfaces {
                return Park::Used;
            }
            self.let_go(&bufs, &texs);
            self.parked.of.extend(texs.iter().copied().chain(bufs.iter().map(|b| b.0)).map(|id| (id, file)));
            // (some of it can be away already: another program opened the surface since)
            let away = self.parked.away.entry(file).or_insert_with(|| Away { fd, bufs: Vec::new(), texs: Default::default() });
            away.bufs.extend(bufs);
            away.texs.extend(texs);
        }
        if self.held(file) {
            Park::Busy
        } else {
            Park::Free
        }
    }

    /// Lets go of a surface and empties its memory. Here and not in the program that asks: the next command that names the
    /// surface is only read after this, so nothing can import the old pages in between.
    pub(super) fn purge(&mut self, fd: OwnedFd, off: u64, len: u64) -> Park {
        let Ok(memory) = fd.try_clone() else { return Park::Used };
        let parked = self.park(fd);
        // SAFETY: plain syscall on a descriptor of our own.
        if parked == Park::Free && unsafe { libc::fallocate(memory.as_raw_fd(), libc::FALLOC_FL_PUNCH_HOLE | libc::FALLOC_FL_KEEP_SIZE, off as i64, len as i64) } != 0 {
            eprintln!("mtlvk: a surface's memory cannot be emptied: {}", std::io::Error::last_os_error());
            return Park::Used;
        }
        parked
    }

    /// Drops what there is of these buffers and textures; an index a texture has is kept for it.
    fn let_go(&mut self, bufs: &[(u64, u64, u64)], texs: &std::collections::BTreeSet<u64>) {
        for &id in texs {
            let shared = self.proxies.get(&id).and_then(|p| p.key).and_then(|k| self.shared_vram.get_mut(&k)).and_then(|v| v.index.take());
            if let Some(index) = shared.or_else(|| self.idx.remove(&id)) {
                self.parked.kept.insert(id, index);
            }
        }
        for &id in texs.iter().rev() {
            self.drop_object(id);
        }
        for &(id, ..) in bufs {
            self.drop_object(id);
        }
    }

    /// Makes everything over a surface's memory again. If that fails it stays away, all of it: the next use tries again.
    fn unpark(&mut self, file: File) {
        let Some(away) = self.parked.away.remove(&file) else { return };
        let t = std::time::Instant::now();
        let ids: Vec<u64> = away.texs.iter().copied().chain(away.bufs.iter().map(|b| b.0)).collect();
        for id in &ids {
            self.parked.of.remove(id);
        }
        match self.make_again(&away) {
            Ok(()) if *TIMING || self.log => {
                let kb = away.bufs.iter().map(|b| b.1).sum::<u64>() >> 10;
                eprintln!("mtlvk: a surface made again: {} buffer(s), {kb} KB, {} texture(s), {:.1} ms", away.bufs.len(), away.texs.len(), t.elapsed().as_secs_f64() * 1000.0);
            }
            Ok(()) => {}
            Err(e) => {
                eprintln!("mtlvk: a surface is away and could not be made again: {e}");
                self.let_go(&away.bufs, &away.texs);
                self.parked.of.extend(ids.iter().map(|&id| (id, file)));
                self.parked.away.insert(file, away);
            }
        }
    }

    /// The buffers, then the textures from the messages that made them.
    fn make_again(&mut self, away: &Away) -> Res<()> {
        for &(id, length, off) in &away.bufs {
            let fd = away.fd.try_clone().map_err(err("the surface's memory"))?;
            self.buf_new(id, length, 0, off, Some(fd), true).map_err(|e| format!("buffer {id:#x}: {e}"))?;
            self.gpu_written.borrow_mut().insert(id);
        }
        for &id in &away.texs {
            let Some(m) = self.parked.made.remove(&id) else { continue };
            let mut r = Rd::new(&m.message);
            r.bytes(16);
            let made = if m.op == TEX_VIEW { self.tex_view(id, m.parent, &mut r) } else { self.tex_new_buf(id, m.parent, &mut r) };
            let before = m.resource;
            self.parked.made.insert(id, m);
            let resource = made.map_err(|e| format!("texture {id:#x}: {e}"))?;
            if resource != before {
                eprintln!("mtlvk: texture {id:#x} of a surface, again: resource id {resource:#x}, not {before:#x}");
            }
        }
        Ok(())
    }
}

/// A surface at an iPhone's screen size, drawn, let go of, emptied and used again in every order, with the pages checked
/// from the program's side.
pub(super) fn selftest(device: &Device) -> Res<()> {
    const W: u64 = 1206;
    const H: u64 = 2622;
    const ROW: u64 = 4864;
    const LEN: usize = ((ROW * H) as usize).next_multiple_of(PAGE as usize);
    const TARGET_BUF: u64 = 0x601;
    const SAMPLED_BUF: u64 = 0x602;
    const TARGET: u64 = 0x603;
    const SAMPLED: u64 = 0x604;
    const VIEW: u64 = 0x605;
    const OUT: u64 = 0x606;
    const QUEUE: u64 = 0x607;
    const OTHER: u64 = 0x608;
    type Bgra = [u8; 4];
    let (red, green, blue, none): (Bgra, Bgra, Bgra, Bgra) = ([0, 0, 255, 255], [0, 255, 0, 255], [255, 0, 0, 255], [0; 4]);

    let (tx, rx) = std::sync::mpsc::channel::<Vec<u8>>();
    let tx = Mutex::new(tx);
    let mut s = State::new(
        device.clone(),
        Arc::new(move |_, _, p| {
            let _ = tx.lock().unwrap().send(p);
        }),
    )?;
    s.handle(HELLO, &2u32.to_le_bytes(), None);
    // SAFETY: plain syscalls; the mapping lives as long as the process.
    let (memfd, guest) = unsafe {
        let fd = libc::memfd_create(c"park".as_ptr(), libc::MFD_ALLOW_SEALING);
        libc::ftruncate(fd, LEN as i64);
        libc::fcntl(fd, libc::F_ADD_SEALS, libc::F_SEAL_SHRINK);
        (OwnedFd::from_raw_fd(fd), libc::mmap(std::ptr::null_mut(), LEN, libc::PROT_READ | libc::PROT_WRITE, libc::MAP_SHARED, fd, 0) as *mut Bgra)
    };
    if guest.cast() == libc::MAP_FAILED {
        return Err("parked surfaces: no memory".into());
    }
    let fill = |c: Bgra| (0..LEN / 4).for_each(|i| unsafe { guest.add(i).write_volatile(c) });
    let is = |p: *const Bgra, c: Bgra| (0..H as usize).all(|y| (0..W as usize).all(|x| unsafe { p.add(y * ROW as usize / 4 + x).read_volatile() } == c));
    let pages = || stat_of(memfd.as_raw_fd()).map_or(0, |st| st.st_blocks * 512);
    let empty = || unsafe { libc::fallocate(memfd.as_raw_fd(), libc::FALLOC_FL_PUNCH_HOLE | libc::FALLOC_FL_KEEP_SIZE, 0, LEN as i64) };

    let before = index_use().texture_used;
    let buffer = |s: &mut State, id: u64| {
        let mut w = Wr::default();
        w.u64(id).u64(LEN as u64).u64(0).u64(0).u32(1).u32(1);
        s.handle(BUF_NEW, &w.0, memfd.try_clone().ok());
    };
    let made = |r: Option<Vec<u8>>| -> Res<u64> {
        let r = r.ok_or("parked surfaces: no answer")?;
        let mut r = Rd::new(&r);
        match (r.i32(), r.u32(), r.u64()) {
            (0, _, resource) => Ok(resource),
            (e, ..) => Err(format!("parked surfaces: a texture failed ({e})")),
        }
    };
    buffer(&mut s, TARGET_BUF);
    buffer(&mut s, SAMPLED_BUF);
    let mut ids = Vec::new();
    for (id, buf, usage) in [(TARGET, TARGET_BUF, 5u64), (SAMPLED, SAMPLED_BUF, 1)] {
        let mut w = Wr::default();
        w.u64(id).u64(buf).u32(2).u32(80).u64(W).u64(H).u64(1).u32(1).u32(1).u64(1).u64(0).u64(usage).u32(0x05040302).u32(1);
        w.u64(0).u64(ROW).u32(1).u32(0);
        ids.push((id, made(s.handle(TEX_NEW_BUF, &w.0, None))?));
    }
    let mut w = Wr::default();
    w.u64(VIEW).u64(TARGET).u32(80).u32(2).u64(0).u64(1).u64(0).u64(1).u32(0).u32(0);
    ids.push((VIEW, made(s.handle(TEX_VIEW, &w.0, None))?));
    let mut w = Wr::default();
    w.u64(OUT).u64(LEN as u64).u64(0).u64(0).u32(0).u32(0);
    s.handle(BUF_NEW, &w.0, None);
    s.handle(QUEUE_NEW, &QUEUE.to_le_bytes(), None);

    let commit = |s: &mut State, count: u32, cmds: Wr| {
        let mut w = Wr::default();
        w.u64(QUEUE).u64(0x609).u32(count).u32(0).bytes(&cmds.0);
        s.handle(CB_COMMIT, &w.0, None);
    };
    let clear = |s: &mut State, c: Bgra| {
        let mut p = Wr::default();
        let c = c.map(|v| f64::from(v) / 255.0);
        for i in 0..MAX_COLOR + 2 {
            let (t, load, store) = if i == 0 { (TARGET, 2, 1) } else { (0, 0, 0) };
            p.u64(t).u32(0).u32(0).u32(0).u32(load).u32(store).u32(0).f64(c[2]).f64(c[1]).f64(c[0]).f64(c[3]).u64(0).u32(0).u32(0);
        }
        p.u64(W).u64(H).u64(0).u64(1);
        let mut cmds = Wr::default();
        cmds.u32(C_RENDER_PASS).u32(p.0.len() as u32).bytes(&p.0).u32(C_RE_END).u32(0);
        commit(s, 2, cmds);
    };
    let done = || -> Res<()> {
        let p = rx.recv_timeout(std::time::Duration::from_secs(30)).map_err(err("parked surfaces: completion"))?;
        let mut r = Rd::new(&p);
        if (r.u64(), r.u32()).1 == 4 { Ok(()) } else { Err("parked surfaces: a command buffer failed".into()) }
    };
    let ms = |t: std::time::Instant| t.elapsed().as_secs_f64() * 1000.0;
    // draws the surface and waits: the time that took
    let draw = |s: &mut State, c: Bgra| -> Res<f64> {
        let t = std::time::Instant::now();
        clear(s, c);
        done().map(|_| ms(t))
    };
    // whether the GPU sees `c` everywhere in the texture
    let seen = |s: &mut State, from: u64, c: Bgra| -> Res<bool> {
        let mut copy = Wr::default();
        copy.u64(from).u32(0).u32(0).u64(0).u64(0).u64(0).u64(W).u64(H).u64(1).u64(OUT).u64(0).u64(ROW).u64(ROW * H);
        let mut cmds = Wr::default();
        cmds.u32(C_COPY_TB).u32(copy.0.len() as u32).bytes(&copy.0);
        commit(s, 1, cmds);
        done()?;
        Ok(is(s.buf(OUT)?.contents().ok_or("no contents")?.as_ptr() as *const Bgra, c))
    };
    // lets go of the surface until its pages are free: the time that took
    let free = |s: &mut State| -> Res<f64> {
        let t = std::time::Instant::now();
        loop {
            match s.park(memfd.try_clone().map_err(err("dup"))?) {
                Park::Free => return Ok(ms(t)),
                Park::Busy if ms(t) < 5000.0 => std::thread::sleep(std::time::Duration::from_millis(1)),
                other => return Err(format!("parked surfaces: {other:?} after {:.0} ms", ms(t))),
            }
        }
    };
    let check = |what: &str, ok: bool| if ok { Ok(()) } else { Err(format!("parked surfaces: {what}")) };
    let all_seen = |s: &mut State, c: Bgra| -> Res<bool> { Ok(seen(s, SAMPLED, c)? && seen(s, VIEW, c)? && seen(s, TARGET, c)?) };

    draw(&mut s, red)?;
    let used = index_use().texture_used;
    let gone = free(&mut s)?;
    check("something of it is still there", ids.iter().all(|(id, _)| !s.objs.contains_key(id)) && s.proxies.is_empty() && s.shared_vram.is_empty() && s.idx.is_empty())?;
    check("an index was given back or taken", index_use().texture_used == used)?;
    check("the picture is lost though nothing emptied it", is(guest, red) && all_seen(&mut s, red)?)?;
    check("other resource ids", ids.iter().all(|&(id, r)| s.tex(id).is_ok_and(|t| t.gpu_resource_id().to_bits() == r)))?;
    check("an index was given back or taken by making it again", index_use().texture_used == used)?;

    free(&mut s)?;
    check("the pages do not go", empty() == 0 && pages() == 0)?;
    fill(green);
    check("old pages on the GPU after the program drew again", all_seen(&mut s, green)?)?;

    free(&mut s)?;
    let mut w = Wr::default();
    w.u64(0).u64(LEN as u64);
    let answer = s.handle(SURF_PARK, &w.0, memfd.try_clone().ok());
    check("the request to empty it", answer.is_some_and(|a| a == 1u32.to_le_bytes()) && pages() == 0)?;
    check("an emptied surface shows something", all_seen(&mut s, none)?)?;

    let warm = draw(&mut s, red)?;
    free(&mut s)?;
    empty();
    let again = draw(&mut s, blue)?;
    check("the program does not see what the GPU drew", is(guest, blue) && all_seen(&mut s, blue)?)?;
    let next = draw(&mut s, red)?;

    for i in 0..20u8 {
        let c = [i * 10, 255 - i * 10, i, 255];
        clear(&mut s, c);
        free(&mut s)?;
        check("free before the work was done", rx.try_recv().is_ok_and(|p| p[8..12] == 4u32.to_le_bytes()))?;
        check("free before the work was in the surface", is(guest, c))?;
    }

    buffer(&mut s, OTHER);
    check("a program's own buffer over the memory was not respected", s.park(memfd.try_clone().map_err(err("dup"))?) == Park::Used && s.objs.contains_key(&OTHER))?;
    s.handle(OBJ_DEL, &OTHER.to_le_bytes(), None);

    all_seen(&mut s, [190, 65, 19, 255])?;
    free(&mut s)?;
    for id in [VIEW, SAMPLED, TARGET, SAMPLED_BUF, TARGET_BUF] {
        s.handle(OBJ_DEL, &id.to_le_bytes(), None);
    }
    let p = &s.parked;
    check("deleted objects left something", p.made.is_empty() && p.holds.is_empty() && p.away.is_empty() && p.of.is_empty() && p.kept.is_empty() && index_use().texture_used == before)?;
    // SAFETY: our own mapping, not used after this.
    unsafe { libc::munmap(guest.cast(), LEN) };
    println!("parked surfaces: free after {gone:.1} ms; a frame {warm:.1} ms, the one that makes the surface again {again:.1} ms, the next {next:.1} ms");
    Ok(())
}

/// More than one surface away, and what can happen to a surface's textures while it is: each of these went wrong once.
pub(super) fn selftest_several(device: &Device) -> Res<()> {
    const N: u64 = 1024;
    const ROW: u64 = N * 4;
    const LEN: u64 = ROW * N;
    const RED: u32 = 0xffff0000;
    const GREEN: u32 = 0xff00ff00;
    let (tx, rx) = std::sync::mpsc::channel::<Vec<u8>>();
    let tx = Mutex::new(tx);
    let mut s = State::new(
        device.clone(),
        Arc::new(move |_, _, p| {
            let _ = tx.lock().unwrap().send(p);
        }),
    )?;
    s.handle(HELLO, &2u32.to_le_bytes(), None);
    s.handle(QUEUE_NEW, &1u64.to_le_bytes(), None);
    let memory = || -> Res<OwnedFd> {
        // SAFETY: plain syscalls on a descriptor of our own.
        unsafe {
            let fd = libc::memfd_create(c"park".as_ptr(), libc::MFD_ALLOW_SEALING);
            if fd < 0 || libc::ftruncate(fd, LEN as i64) != 0 {
                return Err("several parked surfaces: no memory".into());
            }
            libc::fcntl(fd, libc::F_ADD_SEALS, libc::F_SEAL_SHRINK);
            Ok(OwnedFd::from_raw_fd(fd))
        }
    };
    let buffer = |s: &mut State, id: u64, fd: Option<&OwnedFd>| {
        let mut w = Wr::default();
        w.u64(id).u64(LEN).u64(0).u64(0).u32(fd.is_some() as u32).u32(fd.is_some() as u32);
        s.handle(BUF_NEW, &w.0, fd.and_then(|f| f.try_clone().ok()));
    };
    // a texture over the surface, with a buffer of its own: its resource id
    let texture = |s: &mut State, id: u64, fd: &OwnedFd| -> u64 {
        buffer(s, id + 0x1000, Some(fd));
        let mut w = Wr::default();
        w.u64(id).u64(id + 0x1000).u32(2).u32(80).u64(N).u64(N).u64(1).u32(1).u32(1).u64(1).u64(0).u64(5).u32(0x05040302).u32(1);
        w.u64(0).u64(ROW).u32(1).u32(0);
        s.handle(TEX_NEW_BUF, &w.0, None).map_or(0, |a| Rd::new(&a[8..]).u64())
    };
    // the command buffer's status: 4 completed
    let commit = |s: &mut State, cmds: &[(u32, Vec<u8>)]| -> u32 {
        let mut w = Wr::default();
        w.u64(1).u64(9).u32(cmds.len() as u32).u32(0);
        for (k, d) in cmds {
            w.u32(*k).u32(d.len() as u32).bytes(d);
        }
        s.handle(CB_COMMIT, &w.0, None);
        rx.recv_timeout(std::time::Duration::from_secs(30)).map_or(0, |p| Rd::new(&p[8..]).u32())
    };
    let clear = |t: u64, color: u32| -> Vec<(u32, Vec<u8>)> {
        let c = [16, 8, 0, 24].map(|shift| f64::from((color >> shift) & 255) / 255.0);
        let mut p = Wr::default();
        for i in 0..MAX_COLOR + 2 {
            let (t, load, store) = if i == 0 { (t, 2, 1) } else { (0, 0, 0) };
            p.u64(t).u32(0).u32(0).u32(0).u32(load).u32(store).u32(0).f64(c[0]).f64(c[1]).f64(c[2]).f64(c[3]).u64(0).u32(0).u32(0);
        }
        p.u64(N).u64(N).u64(0).u64(1);
        vec![(C_RENDER_PASS, p.0), (C_RE_END, vec![])]
    };
    let copy = |t: u64, to: u64| -> (u32, Vec<u8>) {
        let mut c = Wr::default();
        c.u64(t).u32(0).u32(0).u64(0).u64(0).u64(0).u64(N).u64(N).u64(1).u64(to).u64(0).u64(ROW).u64(LEN);
        (C_COPY_TB, c.0)
    };
    let texel = |s: &State, b: u64| match s.objs.get(&b) {
        // SAFETY: the buffer's first texel, after the command buffer that wrote it.
        Some(Obj::Buf(b)) => b.contents().map_or(1, |c| unsafe { std::ptr::read_unaligned(c.as_ptr() as *const u32) }),
        _ => 1,
    };
    let purge = |s: &mut State, fd: &OwnedFd| -> Res<()> {
        let mut w = Wr::default();
        w.u64(0).u64(LEN);
        for _ in 0..5000 {
            match s.handle(SURF_PARK, &w.0, fd.try_clone().ok()).map_or(9, |a| Rd::new(&a).u32()) {
                0 => std::thread::sleep(std::time::Duration::from_millis(1)),
                1 => return Ok(()),
                a => return Err(format!("several parked surfaces: answer {a}")),
            }
        }
        Err("several parked surfaces: busy for 5 s".into())
    };
    let del = |s: &mut State, ids: &[u64]| ids.iter().for_each(|id| drop(s.handle(OBJ_DEL, &id.to_le_bytes(), None)));
    let rid = |s: &State, id: u64| match s.objs.get(&id) {
        Some(Obj::Tex(t)) => t.gpu_resource_id().to_bits(),
        _ => 0,
    };
    let check = |what: &str, ok: bool| if ok { Ok(()) } else { Err(format!("several parked surfaces: {what}")) };
    const OUT: [u64; 3] = [0x50, 0x51, 0x52];
    OUT.iter().for_each(|&id| buffer(&mut s, id, None));
    let before = index_use().texture_used;

    // one command buffer names several that are away
    let fds = [memory()?, memory()?, memory()?];
    for (i, fd) in fds.iter().enumerate() {
        texture(&mut s, 0x100 + i as u64, fd);
    }
    for n in 1..=3 {
        for id in 0x100..0x103 {
            commit(&mut s, &clear(id, RED));
        }
        for fd in &fds[..n] {
            purge(&mut s, fd)?;
        }
        let status = commit(&mut s, &[copy(0x100, OUT[0]), copy(0x101, OUT[1]), copy(0x102, OUT[2])]);
        let seen = OUT.map(|b| texel(&s, b));
        check(&format!("{n} away, one command buffer: status {status}, {seen:08x?}"), status == 4 && (0..3).all(|i| seen[i] == if i < n { 0 } else { RED }))?;
    }
    del(&mut s, &[0x100, 0x101, 0x102, 0x1100, 0x1101, 0x1102]);

    // the texture whose index two share is deleted while both are away
    let fd = memory()?;
    texture(&mut s, 0x200, &fd);
    let second = texture(&mut s, 0x201, &fd);
    commit(&mut s, &clear(0x200, RED));
    purge(&mut s, &fd)?;
    del(&mut s, &[0x200, 0x1200]);
    let status = commit(&mut s, &clear(0x201, RED));
    check("another resource id after the other texture was deleted", status == 4 && rid(&s, 0x201) == second)?;
    del(&mut s, &[0x201, 0x1201]);

    // a new texture over a surface that is away
    texture(&mut s, 0x300, &fd);
    commit(&mut s, &clear(0x300, RED));
    let first = rid(&s, 0x300);
    purge(&mut s, &fd)?;
    texture(&mut s, 0x301, &fd);
    commit(&mut s, &clear(0x301, GREEN));
    let status = commit(&mut s, &[copy(0x300, OUT[0])]);
    check("another resource id or other pixels after a new texture", status == 4 && rid(&s, 0x300) == first && texel(&s, OUT[0]) == GREEN)?;
    del(&mut s, &[0x300, 0x301, 0x1300, 0x1301]);

    // it cannot be made again: no descriptor for the buffer, then a texture the device refuses
    let first = texture(&mut s, 0x400, &fd);
    commit(&mut s, &clear(0x400, RED));
    purge(&mut s, &fd)?;
    // SAFETY: plain syscalls; the limit is back before anything else of the test runs.
    let status = unsafe {
        let mut old: libc::rlimit = std::mem::zeroed();
        libc::getrlimit(libc::RLIMIT_NOFILE, &mut old);
        libc::setrlimit(libc::RLIMIT_NOFILE, &libc::rlimit { rlim_cur: 3, rlim_max: old.rlim_max });
        let status = commit(&mut s, &clear(0x400, RED));
        libc::setrlimit(libc::RLIMIT_NOFILE, &old);
        status
    };
    let later = commit(&mut s, &clear(0x400, RED));
    check(&format!("a buffer that failed once: status {status}, then {later}"), status == 5 && later == 4 && rid(&s, 0x400) == first)?;
    purge(&mut s, &fd)?;
    let format = |s: &mut State, pf: u8| s.parked.made.get_mut(&0x400).map(|m| std::mem::replace(&mut m.message[20], pf));
    let right = format(&mut s, 3).ok_or("several parked surfaces: no message")?;
    let status = commit(&mut s, &clear(0x400, RED));
    format(&mut s, right);
    let later = commit(&mut s, &clear(0x400, RED));
    check(&format!("a texture that failed once: status {status}, then {later}"), status == 5 && later == 4 && rid(&s, 0x400) == first)?;
    del(&mut s, &[0x400, 0x1400]);
    check("an index left over", index_use().texture_used == before && s.parked.kept.is_empty() && s.parked.of.is_empty())
}
