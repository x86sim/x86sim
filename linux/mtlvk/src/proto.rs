//! The VKMTL wire protocol as mtlvk uses it, from host/metalhostd/vkmtl_proto.h. Keep the two in step.

pub const REPLY: u32 = 0x8000_0000;

pub const HELLO: u32 = 1;
pub const BUF_NEW: u32 = 2;
pub const OBJ_DEL: u32 = 3;
pub const TEX_NEW: u32 = 4;
pub const TEX_REPLACE: u32 = 5;
pub const TEX_GETBYTES: u32 = 6;
pub const QUEUE_NEW: u32 = 7;
pub const CB_COMMIT: u32 = 8;
pub const EVENT_NEW: u32 = 9;
pub const EVENT_SET: u32 = 10;
pub const EVENT_GET: u32 = 11;
pub const BUF_WRITE: u32 = 12;
pub const BUF_READ: u32 = 13;
pub const SYNC: u32 = 14;
pub const LIB_NEW: u32 = 15;
pub const FUNC_NEW: u32 = 16;
pub const CPS_NEW: u32 = 17;
pub const SAMPLER_NEW: u32 = 18;
pub const RPS_NEW: u32 = 19;
pub const DSS_NEW: u32 = 20;
pub const TEX_NEW_BUF: u32 = 21;
pub const TEX_VIEW: u32 = 22;

pub const EV_CB_DONE: u32 = 100;

/// Bridge-only (Unix bridge <-> remote TCP server; never forwarded to metalhostd; disjoint from
/// vkmtl_proto.h's 1..99 requests and 100..199 async events):
/// - LIST_GPUS: {} -> {text list_json, text active_gpu_json}
/// - EV_BUF_SYNC: {u64 id, u64 offset, u64 len, bytes[len]}, sent before EV_CB_DONE
/// - EV_BUF_SYNC_LZ4: {u64 id, u64 offset, u64 raw_len, lz4_block}, LZ4-compressed EV_BUF_SYNC
/// - BUF_WRITE_LZ4: {u64 id, u64 offset, u64 raw_len, lz4_block}, LZ4-compressed BUF_WRITE
pub const LIST_GPUS: u32 = 200;
pub const EV_BUF_SYNC: u32 = 201;
pub const EV_BUF_SYNC_LZ4: u32 = 202;
pub const BUF_WRITE_LZ4: u32 = 203;

/// Page granularity and per-frame payload cap for dirty-page sync over TCP.
pub const SYNC_PAGE: usize = 4096;
pub const MAX_SYNC_CHUNK: usize = 16 << 20;
/// Minimum dirty-run size before attempting LZ4 compression (tiny uniform updates stay raw).
pub const LZ4_MIN_BYTES: usize = 1024;

pub const C_COPY_BB: u32 = 1;
pub const C_COPY_BT: u32 = 2;
pub const C_COPY_TB: u32 = 3;
pub const C_COPY_TT: u32 = 4;
pub const C_FILL: u32 = 5;
pub const C_MIPMAPS: u32 = 6;
pub const C_RENDER_PASS: u32 = 7;
pub const C_SIGNAL: u32 = 8;
pub const C_WAIT: u32 = 9;
pub const C_CS_BEGIN: u32 = 10;
pub const C_CS_PIPELINE: u32 = 11;
pub const C_CS_BUFFER: u32 = 12;
pub const C_CS_BYTES: u32 = 13;
pub const C_CS_TEXTURE: u32 = 14;
pub const C_CS_SAMPLER: u32 = 15;
pub const C_CS_TGMEM: u32 = 16;
pub const C_CS_DISPATCH: u32 = 17;
pub const C_CS_BARRIER: u32 = 18;
pub const C_CS_USE: u32 = 19;
pub const C_CS_END: u32 = 20;
pub const C_CS_BUFFER_OFFSET: u32 = 21;
pub const C_CS_DISPATCH_INDIRECT: u32 = 22;
pub const C_CS_STAGE_IN_REGION: u32 = 23;
/// The last compute encoder command: a new one takes the next number and moves this.
pub const C_CS_LAST: u32 = C_CS_STAGE_IN_REGION;
pub const C_RE_PIPELINE: u32 = 30;
pub const C_RE_BUFFER: u32 = 31;
pub const C_RE_BYTES: u32 = 32;
pub const C_RE_TEXTURE: u32 = 33;
pub const C_RE_SAMPLER: u32 = 34;
pub const C_RE_BUFFER_OFFSET: u32 = 35;
pub const C_RE_VIEWPORT: u32 = 36;
pub const C_RE_SCISSOR: u32 = 37;
pub const C_RE_CULL: u32 = 38;
pub const C_RE_WINDING: u32 = 39;
pub const C_RE_FILL: u32 = 40;
pub const C_RE_DEPTH_BIAS: u32 = 41;
pub const C_RE_STENCIL_REF: u32 = 42;
pub const C_RE_BLEND_COLOR: u32 = 43;
pub const C_RE_DSS: u32 = 44;
pub const C_RE_DEPTH_CLIP: u32 = 45;
pub const C_RE_DRAW: u32 = 46;
pub const C_RE_DRAW_INDEXED: u32 = 47;
pub const C_RE_END: u32 = 48;
pub const C_RE_USE: u32 = 49;
pub const C_RE_DRAW_INDIRECT: u32 = 50;
pub const C_RE_DRAW_INDEXED_INDIRECT: u32 = 51;
pub const C_RE_VIEWPORTS: u32 = 52;
pub const C_RE_SCISSORS: u32 = 53;
/// The last render encoder command: a new one takes the next number and moves this.
pub const C_RE_LAST: u32 = C_RE_SCISSORS;

pub const MAX_COLOR: usize = 8;

/// Little-endian reader over a message payload. Reads past the end yield zeros (and set `short`).
pub struct Rd<'a> {
    pub b: &'a [u8],
    pub at: usize,
    pub short: bool,
}

impl<'a> Rd<'a> {
    pub fn new(b: &'a [u8]) -> Self {
        Rd { b, at: 0, short: false }
    }
    pub fn bytes(&mut self, n: usize) -> &'a [u8] {
        // (n comes from the wire: compared so that a huge n cannot overflow)
        if n > self.b.len() - self.at {
            self.short = true;
            self.at = self.b.len();
            return &[];
        }
        let s = &self.b[self.at..self.at + n];
        self.at += n;
        s
    }
    pub fn u32(&mut self) -> u32 {
        let s = self.bytes(4);
        if s.len() < 4 {
            0
        } else {
            u32::from_le_bytes(s.try_into().unwrap())
        }
    }
    pub fn u64(&mut self) -> u64 {
        let s = self.bytes(8);
        if s.len() < 8 {
            0
        } else {
            u64::from_le_bytes(s.try_into().unwrap())
        }
    }
    pub fn f64(&mut self) -> f64 {
        f64::from_bits(self.u64())
    }
    pub fn i32(&mut self) -> i32 {
        self.u32() as i32
    }
    pub fn f32(&mut self) -> f32 {
        f32::from_bits(self.u32())
    }
    pub fn rest(&mut self) -> &'a [u8] {
        let s = &self.b[self.at..];
        self.at = self.b.len();
        s
    }
}

/// Little-endian writer.
#[derive(Default)]
pub struct Wr(pub Vec<u8>);

impl Wr {
    pub fn u32(&mut self, v: u32) -> &mut Self {
        self.0.extend_from_slice(&v.to_le_bytes());
        self
    }
    pub fn i32(&mut self, v: i32) -> &mut Self {
        self.0.extend_from_slice(&v.to_le_bytes());
        self
    }
    pub fn u64(&mut self, v: u64) -> &mut Self {
        self.0.extend_from_slice(&v.to_le_bytes());
        self
    }
    pub fn f64(&mut self, v: f64) -> &mut Self {
        self.u64(v.to_bits())
    }
    pub fn bytes(&mut self, v: &[u8]) -> &mut Self {
        self.0.extend_from_slice(v);
        self
    }
    /// {u32 len, text}
    pub fn text(&mut self, v: &str) -> &mut Self {
        self.u32(v.len() as u32).bytes(v.as_bytes())
    }
}

/// Scans `cur` against `shadow` in `SYNC_PAGE` (4 KiB) chunks, coalescing consecutive dirty chunks
/// into runs of at most `MAX_SYNC_CHUNK` bytes, updating `shadow` in place and invoking
/// `emit(offset, dirty_slice)` for each run.
pub fn diff_dirty_pages(cur: &[u8], shadow: &mut [u8], emit: impl FnMut(usize, &[u8])) {
    diff_dirty_pages_with_max(cur, shadow, MAX_SYNC_CHUNK, emit);
}

fn diff_dirty_pages_with_max(cur: &[u8], shadow: &mut [u8], max_chunk: usize, mut emit: impl FnMut(usize, &[u8])) {
    let len = cur.len().min(shadow.len());
    let max_chunk = max_chunk.max(SYNC_PAGE);
    let mut pos = 0usize;
    while pos < len {
        let end = (pos + SYNC_PAGE).min(len);
        if cur[pos..end] == shadow[pos..end] {
            pos = end;
            continue;
        }
        let run_start = pos;
        pos = end;
        while pos < len && (pos - run_start) < max_chunk {
            let next_end = (pos + SYNC_PAGE).min(len);
            if cur[pos..next_end] == shadow[pos..next_end] {
                break;
            }
            pos = next_end;
        }
        let run_end = pos;
        shadow[run_start..run_end].copy_from_slice(&cur[run_start..run_end]);
        emit(run_start, &shadow[run_start..run_end]);
    }
}

/// Builds a complete wire frame (`[u32 op][u32 size][u64 seq=0][u64 id][u64 off][u64 raw_len][data]`)
/// into `out` (reusing its capacity), using LZ4 block compression (`op_lz4`) when `chunk.len() >= LZ4_MIN_BYTES`
/// and compression saves at least 12.5%, otherwise storing raw bytes (`op_raw`).
/// Returns `(compressed: bool, wire_payload_bytes: usize)`.
pub fn encode_sync_frame(out: &mut Vec<u8>, op_raw: u32, op_lz4: u32, id: u64, off: u64, chunk: &[u8]) -> (bool, usize) {
    const HDR: usize = 16 + 24;
    let raw_len = chunk.len();
    if raw_len >= LZ4_MIN_BYTES {
        let max_comp = lz4_flex::block::get_maximum_output_size(raw_len);
        out.resize(HDR + max_comp, 0);
        if let Ok(comp_len) = lz4_flex::block::compress_into(chunk, &mut out[HDR..]) {
            if comp_len < raw_len - (raw_len >> 3) {
                out.truncate(HDR + comp_len);
                let payload_size = (24 + comp_len) as u32;
                out[0..4].copy_from_slice(&op_lz4.to_le_bytes());
                out[4..8].copy_from_slice(&payload_size.to_le_bytes());
                out[8..16].copy_from_slice(&0u64.to_le_bytes());
                out[16..24].copy_from_slice(&id.to_le_bytes());
                out[24..32].copy_from_slice(&off.to_le_bytes());
                out[32..40].copy_from_slice(&(raw_len as u64).to_le_bytes());
                return (true, comp_len);
            }
        }
    }
    out.clear();
    out.reserve(HDR + raw_len);
    let payload_size = (24 + raw_len) as u32;
    out.extend_from_slice(&op_raw.to_le_bytes());
    out.extend_from_slice(&payload_size.to_le_bytes());
    out.extend_from_slice(&0u64.to_le_bytes());
    out.extend_from_slice(&id.to_le_bytes());
    out.extend_from_slice(&off.to_le_bytes());
    out.extend_from_slice(&(raw_len as u64).to_le_bytes());
    out.extend_from_slice(chunk);
    (false, raw_len)
}

/// Extracts the buffer and texture IDs referenced by a `CB_COMMIT` payload so the Unix <-> TCP
/// bridge only scans dirty pages for resources touched by this command buffer instead of every
/// live buffer on the connection. Returns `None` if an unknown command kind is encountered so the
/// caller can fall back to scanning all mirrored buffers.
#[cfg(any(unix, test))]
pub fn collect_cb_refs(cb_payload: &[u8]) -> Option<(Vec<u64>, Vec<u64>)> {
    let mut r = Rd::new(cb_payload);
    let _queue = r.u64();
    let _cb = r.u64();
    let count = r.u32();
    let _pad = r.u32();
    if r.short {
        return None;
    }
    let mut bufs = Vec::new();
    let mut texes = Vec::new();
    let push = |v: &mut Vec<u64>, id: u64| {
        if id != 0 && !v.contains(&id) {
            v.push(id);
        }
    };
    for _ in 0..count {
        let (kind, size) = (r.u32(), r.u32());
        let body = r.bytes(size as usize);
        if r.short {
            return None;
        }
        let mut c = Rd::new(body);
        match kind {
            C_COPY_BB => {
                let (src, _so, dst) = (c.u64(), c.u64(), c.u64());
                push(&mut bufs, src);
                push(&mut bufs, dst);
            }
            C_COPY_BT => {
                let src = c.u64();
                let _ = c.bytes(6 * 8); // so, bpr, bpi, w, h, d
                let dst = c.u64();
                push(&mut bufs, src);
                push(&mut texes, dst);
            }
            C_COPY_TB => {
                let src = c.u64();
                let _ = c.bytes(8 + 6 * 8); // slice, level, origin[3], size[3]
                let dst = c.u64();
                push(&mut texes, src);
                push(&mut bufs, dst);
            }
            C_COPY_TT => {
                let src = c.u64();
                let _ = c.bytes(8 + 6 * 8); // ss, sl, so[3], sz[3]
                let dst = c.u64();
                push(&mut texes, src);
                push(&mut texes, dst);
            }
            C_FILL => push(&mut bufs, c.u64()),
            C_MIPMAPS => push(&mut texes, c.u64()),
            C_RENDER_PASS => {
                // MAX_COLOR + depth + stencil attachments, 80 bytes each: tex at +0, resolve at +64.
                const REC: usize = 8 + 6 * 4 + 4 * 8 + 8 + 4 + 4;
                for i in 0..(MAX_COLOR + 2) {
                    let base = i * REC;
                    if base + REC > body.len() {
                        break;
                    }
                    let t = u64::from_le_bytes(body[base..base + 8].try_into().unwrap());
                    let rt = u64::from_le_bytes(body[base + 64..base + 72].try_into().unwrap());
                    push(&mut texes, t);
                    push(&mut texes, rt);
                }
            }
            C_SIGNAL | C_WAIT => {}
            C_CS_BUFFER | C_RE_BUFFER => push(&mut bufs, c.u64()),
            C_CS_TEXTURE | C_RE_TEXTURE => push(&mut texes, c.u64()),
            C_CS_USE | C_RE_USE => {
                let (res, _usage, is_tex) = (c.u64(), c.u32(), c.u32());
                if is_tex != 0 {
                    push(&mut texes, res);
                } else {
                    push(&mut bufs, res);
                }
            }
            C_CS_DISPATCH_INDIRECT => push(&mut bufs, c.u64()),
            C_RE_DRAW_INDEXED => {
                let _ = c.bytes(16); // prim, count, itype, inst
                push(&mut bufs, c.u64());
            }
            C_RE_DRAW_INDIRECT => {
                let _ = c.bytes(8); // prim, pad
                push(&mut bufs, c.u64());
            }
            C_RE_DRAW_INDEXED_INDIRECT => {
                let _ = c.bytes(8); // prim, itype
                let xb = c.u64();
                let _xoff = c.u64();
                let ib = c.u64();
                push(&mut bufs, xb);
                push(&mut bufs, ib);
            }
            C_CS_BEGIN | C_CS_PIPELINE | C_CS_BYTES | C_CS_SAMPLER | C_CS_TGMEM | C_CS_DISPATCH | C_CS_BARRIER | C_CS_END | C_CS_BUFFER_OFFSET | C_CS_STAGE_IN_REGION | C_RE_PIPELINE
            | C_RE_BYTES | C_RE_SAMPLER | C_RE_BUFFER_OFFSET | C_RE_VIEWPORT | C_RE_SCISSOR | C_RE_CULL | C_RE_WINDING | C_RE_FILL | C_RE_DEPTH_BIAS | C_RE_STENCIL_REF | C_RE_BLEND_COLOR
            | C_RE_DSS | C_RE_DEPTH_CLIP | C_RE_DRAW | C_RE_END | C_RE_VIEWPORTS | C_RE_SCISSORS => {}
            _ => return None,
        }
    }
    Some((bufs, texes))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn diff_dirty_pages_coalesces_splits_and_updates_shadow() {
        // Empty and clean buffers produce no sync frames.
        let mut emitted = Vec::new();
        diff_dirty_pages(&[], &mut [], |o, d| emitted.push((o, d.len())));
        assert!(emitted.is_empty());

        let mut cur = vec![0u8; SYNC_PAGE * 5 + 123];
        let mut shadow = cur.clone();
        diff_dirty_pages(&cur, &mut shadow, |o, d| emitted.push((o, d.len())));
        assert!(emitted.is_empty());

        // Dirty pages 0, 1, 2 (contiguous -> 3 pages) and tail page 5 (123 bytes).
        cur[17] = 0xAA;
        cur[SYNC_PAGE + 5] = 0xBB;
        cur[SYNC_PAGE * 2 + 4095] = 0xCC;
        cur[SYNC_PAGE * 5 + 100] = 0xDD;

        // With max_chunk = 2 pages, the 3-page run splits into [2 pages, 1 page], plus tail.
        let mut chunks: Vec<(usize, Vec<u8>)> = Vec::new();
        diff_dirty_pages_with_max(&cur, &mut shadow, SYNC_PAGE * 2, |o, d| chunks.push((o, d.to_vec())));
        assert_eq!(chunks.len(), 3);
        assert_eq!((chunks[0].0, chunks[0].1.len()), (0, SYNC_PAGE * 2));
        assert_eq!((chunks[1].0, chunks[1].1.len()), (SYNC_PAGE * 2, SYNC_PAGE));
        assert_eq!((chunks[2].0, chunks[2].1.len()), (SYNC_PAGE * 5, 123));
        assert_eq!(shadow, cur);

        // Second pass over unchanged buffer emits nothing.
        let mut again = 0usize;
        diff_dirty_pages(&cur, &mut shadow, |_, _| again += 1);
        assert_eq!(again, 0);
    }

    #[test]
    fn collect_cb_refs_finds_buffers_and_textures() {
        let mut cmds = Wr::default();
        // C_COPY_BB: buf 10 -> buf 20
        let mut bb = Wr::default();
        bb.u64(10).u64(0).u64(20).u64(0).u64(64);
        cmds.u32(C_COPY_BB).u32(bb.0.len() as u32).bytes(&bb.0);
        // C_RE_TEXTURE: tex 30
        let mut rt = Wr::default();
        rt.u64(30).u32(1).u32(0);
        cmds.u32(C_RE_TEXTURE).u32(rt.0.len() as u32).bytes(&rt.0);
        // C_CS_USE: buf 40 (write)
        let mut cu = Wr::default();
        cu.u64(40).u32(2).u32(0);
        cmds.u32(C_CS_USE).u32(cu.0.len() as u32).bytes(&cu.0);
        // C_RE_DRAW_INDEXED: index buffer 50
        let mut di = Wr::default();
        di.u32(3).u32(6).u32(0).u32(1).u64(50).u64(0).i32(0).u32(0);
        cmds.u32(C_RE_DRAW_INDEXED).u32(di.0.len() as u32).bytes(&di.0);

        let mut cb = Wr::default();
        cb.u64(1).u64(2).u32(4).u32(0).bytes(&cmds.0);
        let (bufs, texes) = collect_cb_refs(&cb.0).unwrap();
        assert_eq!(bufs, vec![10, 20, 40, 50]);
        assert_eq!(texes, vec![30]);

        // Unknown command kind returns None so callers fall back safely.
        let mut bad = Wr::default();
        bad.u64(1).u64(2).u32(1).u32(0).u32(9999).u32(0);
        assert!(collect_cb_refs(&bad.0).is_none());
    }

    #[test]
    fn encode_sync_frame_compresses_compressible_and_keeps_random_raw() {
        let mut frame = Vec::new();
        // Highly compressible UI-like buffer
        let ui = vec![0x20u8; 16384];
        let (comp, wire_len) = encode_sync_frame(&mut frame, EV_BUF_SYNC, EV_BUF_SYNC_LZ4, 7, 4096, &ui);
        assert!(comp && wire_len < 512);
        assert_eq!(u32::from_le_bytes(frame[0..4].try_into().unwrap()), EV_BUF_SYNC_LZ4);
        assert_eq!(u64::from_le_bytes(frame[32..40].try_into().unwrap()), 16384);
        let mut decoded = vec![0u8; 16384];
        let n = lz4_flex::block::decompress_into(&frame[40..], &mut decoded).unwrap();
        assert_eq!(n, 16384);
        assert_eq!(decoded, ui);

        // Small buffer stays raw
        let small = vec![0xAAu8; 256];
        let (comp2, wire_len2) = encode_sync_frame(&mut frame, BUF_WRITE, BUF_WRITE_LZ4, 9, 0, &small);
        assert!(!comp2 && wire_len2 == 256);
        assert_eq!(u32::from_le_bytes(frame[0..4].try_into().unwrap()), BUF_WRITE);
        assert_eq!(&frame[40..], &small[..]);
    }
}
