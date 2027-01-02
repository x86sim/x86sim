//! Share: the phone's sound for the browser, and a browser's microphone for the phone. x86sim ctl simaudio (the
//! phone's coreaudiod, one a boot) offers every output stream of the phone on its tap, `<state dir>/simaudio-tap.sock`
//! (protocol there). An `Audio` a phone, started by the first listener, mixes those streams to 48 kHz stereo on a
//! 10 ms clock and encodes each 10 ms once for every listener: Opus (libopus, built from source into the binary) or
//! 16-bit PCM for a browser without WebCodecs. A stream is held back until it has a cycle and 10 ms queued (the phone
//! writes in IO cycles of ~10 ms) and trimmed when it piles up, so the server adds ~10-20 ms. Nothing is sent while
//! the phone is silent (no stream open). A listener's microphone (16-bit mono 48 kHz from the page) goes back on the
//! tap; simaudio gives it to the phone's input streams while it arrives.
use super::video::{self, Out};
use crate::instance::Instance;
use std::collections::{HashMap, VecDeque};
use std::io::{Read, Write};
use std::os::unix::net::UnixStream;
use std::path::PathBuf;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::mpsc::{SyncSender, TrySendError};
use std::sync::{Arc, Mutex, OnceLock};
use std::time::{Duration, Instant};

pub const RATE: u32 = 48000;
/// frames a packet (10 ms)
pub const FRAMES: usize = 480;
pub const KIND_OPUS: u8 = 3;
pub const KIND_PCM: u8 = 4;
/// a browser's microphone frame on the socket (first byte of a binary message, then s16 LE mono 48 kHz)
pub const KIND_MIC: u8 = 5;

const OP_OPEN: u8 = 1;
const OP_DATA: u8 = 2;
const OP_CLOSE: u8 = 3;
const OP_MIC: u8 = 4;
const OP_MIC_OFF: u8 = 5;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Codec {
    Opus,
    Pcm,
}

struct Sub {
    id: u64,
    tx: SyncSender<Out>,
    codec: Codec,
    /// lost a packet or just joined: the next packet is marked as a new start (the page re-anchors its schedule)
    restart: bool,
}

pub struct Audio {
    phone: String,
    tap: PathBuf,
    subs: Mutex<Vec<Sub>>,
    /// the tap's write side (the microphone)
    tap_w: Mutex<Option<UnixStream>>,
    mic_owner: Mutex<Option<u64>>,
}

fn hub() -> &'static Mutex<HashMap<String, Arc<Audio>>> {
    static H: OnceLock<Mutex<HashMap<String, Arc<Audio>>>> = OnceLock::new();
    H.get_or_init(Default::default)
}

/// Subscribes `tx` to the phone's sound, starting its mixer if needed. Returns an id for `leave`.
pub fn join(inst: &Instance, tx: SyncSender<Out>, codec: Codec) -> (Arc<Audio>, u64) {
    static NEXT: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(1);
    let id = NEXT.fetch_add(1, Ordering::Relaxed);
    let mut h = hub().lock().unwrap();
    let a = h
        .entry(inst.id.clone())
        .or_insert_with(|| {
            let a = Arc::new(Audio { phone: inst.id.clone(), tap: crate::rundir::sockets(&inst.state_dir).join("simaudio-tap.sock"), subs: Mutex::new(vec![]), tap_w: Mutex::new(None), mic_owner: Mutex::new(None) });
            let a2 = a.clone();
            std::thread::Builder::new().name(format!("audio-{}", inst.id)).spawn(move || a2.run()).ok();
            a
        })
        .clone();
    a.subs.lock().unwrap().push(Sub { id, tx, codec, restart: true });
    (a, id)
}

/// The phone's mixer for the microphone of a viewer who is not listening (joins with no sound)
pub fn get(inst: &Instance) -> Arc<Audio> {
    let (a, id) = join(inst, std::sync::mpsc::sync_channel(1).0, Codec::Pcm);
    a.leave(id);
    a
}

/// One output stream of the phone, as 48 kHz stereo
struct Stream {
    rate: u32,
    ch: usize,
    buf: VecDeque<f32>,
    /// resampler (44.1 kHz): the position in the input after the last frame, the last input frame
    frac: f64,
    prev: [f32; 2],
    /// frames in the phone's last write (its IO cycle)
    chunk: usize,
    starved: bool,
    closed: bool,
    /// the least queued after a tick over the last second: what never got used is latency, dropped
    low: usize,
    ticks: u32,
}

impl Stream {
    fn new(rate: u32, ch: usize) -> Stream {
        Stream { rate, ch, buf: VecDeque::new(), frac: 0.0, prev: [0.0; 2], chunk: FRAMES, starved: true, closed: false, low: usize::MAX, ticks: 0 }
    }

    fn push(&mut self, pcm: &[u8]) {
        let n = pcm.len() / 4 / self.ch;
        let frame = |i: usize| -> [f32; 2] {
            let s = |k: usize| f32::from_le_bytes(pcm[(i * self.ch + k) * 4..(i * self.ch + k) * 4 + 4].try_into().unwrap());
            if self.ch == 1 {
                let v = s(0);
                [v, v]
            } else {
                [s(0), s(1)]
            }
        };
        if n == 0 {
            return;
        }
        let before = self.buf.len() / 2;
        if self.rate == RATE {
            for i in 0..n {
                self.buf.extend(frame(i));
            }
        } else {
            // linear: position 0 is the previous frame, 1 the first new one
            let step = self.rate as f64 / RATE as f64;
            let mut t = self.frac;
            while t < n as f64 {
                let i = t.floor() as usize;
                let a = if i == 0 { self.prev } else { frame(i - 1) };
                let b = frame(i);
                let f = (t - i as f64) as f32;
                self.buf.extend([a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f]);
                t += step;
            }
            self.frac = t - n as f64;
            self.prev = frame(n - 1);
        }
        self.chunk = self.buf.len() / 2 - before;
    }

    /// adds this tick's frames to `mix`; false while the stream is held back
    fn mix_into(&mut self, mix: &mut [f32]) -> bool {
        let have = self.buf.len() / 2;
        let chunk = self.chunk.max(FRAMES);
        if self.starved {
            if have < FRAMES + chunk && !(self.closed && have > 0) {
                return false;
            }
            self.starved = false;
        }
        // piled up (the phone's clock ran ahead, or we were descheduled): back to the start level
        if have > chunk + FRAMES * 10 {
            let drop = have - (chunk + FRAMES * 2);
            self.buf.drain(..drop * 2);
        }
        let take = FRAMES.min(self.buf.len() / 2);
        for (k, v) in self.buf.drain(..take * 2).enumerate() {
            mix[k] += v;
        }
        if take < FRAMES {
            self.starved = true;
            self.low = usize::MAX;
            self.ticks = 0;
        } else {
            // a hiccup (the phone's IO thread or ours late, then catching up) leaves frames queued for good: a second
            // in which the queue never went below 10 ms gives back all but 5 ms of it
            self.low = self.low.min(self.buf.len() / 2);
            self.ticks += 1;
            if self.ticks >= 100 {
                if self.low > FRAMES {
                    self.buf.drain(..(self.low - FRAMES / 2) * 2);
                }
                self.low = usize::MAX;
                self.ticks = 0;
            }
        }
        true
    }
}

fn read_msg(s: &mut UnixStream) -> std::io::Result<(u8, u32, Vec<u8>)> {
    let mut h = [0u8; 9];
    s.read_exact(&mut h)?;
    let n = u32::from_le_bytes(h[5..9].try_into().unwrap()) as usize;
    if n > 1 << 22 {
        return Err(std::io::Error::other("tap message too large"));
    }
    let mut p = vec![0u8; n];
    s.read_exact(&mut p)?;
    Ok((h[0], u32::from_le_bytes(h[1..5].try_into().unwrap()), p))
}

fn tap_msg(op: u8, payload: &[u8]) -> Vec<u8> {
    let mut v = Vec::with_capacity(9 + payload.len());
    v.push(op);
    v.extend_from_slice(&0u32.to_le_bytes());
    v.extend_from_slice(&(payload.len() as u32).to_le_bytes());
    v.extend_from_slice(payload);
    v
}

fn now_us() -> u64 {
    std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_micros() as u64).unwrap_or(0)
}

impl Audio {
    pub fn leave(&self, id: u64) {
        self.subs.lock().unwrap().retain(|s| s.id != id);
        self.mic_off(id);
    }

    /// 16-bit mono 48 kHz frames from viewer `id`'s microphone (the last viewer to send one owns the microphone)
    pub fn mic(&self, id: u64, s16: &[u8]) {
        *self.mic_owner.lock().unwrap() = Some(id);
        let f: Vec<u8> = s16.as_chunks::<2>().0.iter().flat_map(|c| (i16::from_le_bytes(*c) as f32 / 32768.0).to_le_bytes()).collect();
        self.tap_write(&tap_msg(OP_MIC, &f));
    }

    pub fn mic_off(&self, id: u64) {
        let mut o = self.mic_owner.lock().unwrap();
        if *o == Some(id) {
            *o = None;
            drop(o);
            self.tap_write(&tap_msg(OP_MIC_OFF, &[]));
        }
    }

    fn tap_write(&self, m: &[u8]) {
        let mut w = self.tap_w.lock().unwrap();
        if let Some(s) = w.as_mut() {
            if s.write_all(m).is_err() {
                *w = None;
            }
        }
    }

    fn run(self: Arc<Self>) {
        let mut empty_since: Option<Instant> = None;
        loop {
            // no listener and no microphone for a while: the mixer ends (a new listener starts a new one)
            {
                let mut h = hub().lock().unwrap();
                if self.idle() {
                    if empty_since.get_or_insert_with(Instant::now).elapsed() > Duration::from_secs(5) {
                        h.remove(&self.phone);
                        return;
                    }
                } else {
                    empty_since = None;
                }
            }
            match UnixStream::connect(&self.tap) {
                Ok(s) => {
                    self.session(s);
                    // ended for want of listeners: gone unless one joined meanwhile
                    let mut h = hub().lock().unwrap();
                    if self.idle() {
                        h.remove(&self.phone);
                        return;
                    }
                }
                Err(_) => std::thread::sleep(Duration::from_millis(1000)),
            }
        }
    }

    /// One connection to the tap: a reader thread fills the streams, this thread mixes and sends every 10 ms
    fn session(&self, s: UnixStream) {
        let _ = s.set_write_timeout(Some(Duration::from_millis(200)));
        *self.tap_w.lock().unwrap() = s.try_clone().ok();
        let streams: Arc<Mutex<HashMap<u32, Stream>>> = Default::default();
        let alive = Arc::new(AtomicBool::new(true));
        let reader = {
            let (streams, alive) = (streams.clone(), alive.clone());
            let Ok(mut r) = s.try_clone() else { return };
            std::thread::spawn(move || {
                while let Ok((op, sid, p)) = read_msg(&mut r) {
                    let mut st = streams.lock().unwrap();
                    match op {
                        OP_OPEN if p.len() >= 8 => {
                            let rate = u32::from_le_bytes(p[0..4].try_into().unwrap());
                            let ch = u32::from_le_bytes(p[4..8].try_into().unwrap()).clamp(1, 2) as usize;
                            st.insert(sid, Stream::new(rate, ch));
                        }
                        OP_DATA => {
                            if let Some(x) = st.get_mut(&sid) {
                                x.push(&p);
                            }
                        }
                        OP_CLOSE => {
                            if let Some(x) = st.get_mut(&sid) {
                                x.closed = true;
                            }
                        }
                        _ => {}
                    }
                }
                alive.store(false, Ordering::Relaxed);
            })
        };
        let mut opus: Option<opus::Encoder> = None;
        let mut mix = vec![0f32; FRAMES * 2];
        let mut out = vec![0u8; 4000];
        let tick = Duration::from_micros(1_000_000 * FRAMES as u64 / RATE as u64);
        let mut next = Instant::now();
        let mut quiet = 0u32;
        while alive.load(Ordering::Relaxed) {
            next += tick;
            let now = Instant::now();
            if next > now {
                std::thread::sleep(next - now);
            } else if now - next > Duration::from_millis(200) {
                next = now;
            }
            if self.subs.lock().unwrap().is_empty() {
                // the microphone alone keeps the connection; nobody for 5 s ends it
                quiet = if self.idle() { quiet + 1 } else { 0 };
                if quiet > 500 {
                    break;
                }
                continue;
            }
            quiet = 0;
            mix.iter_mut().for_each(|v| *v = 0.0);
            let mut any = false;
            let mut open = false;
            {
                let mut st = streams.lock().unwrap();
                for x in st.values_mut() {
                    any |= x.mix_into(&mut mix);
                    open |= !x.closed;
                }
                st.retain(|_, x| !(x.closed && x.buf.is_empty()));
            }
            if !any && !open {
                // silent: nothing to send; the next sound starts fresh
                if let Some(e) = opus.as_mut() {
                    let _ = e.reset_state();
                }
                for s in self.subs.lock().unwrap().iter_mut() {
                    s.restart = true;
                }
                continue;
            }
            let t = now_us();
            let mut subs = self.subs.lock().unwrap();
            let mut opus_pkt: Option<(Vec<u8>, Vec<u8>)> = None;
            let mut pcm_pkt: Option<(Vec<u8>, Vec<u8>)> = None;
            subs.retain_mut(|sub| {
                let slot = if sub.codec == Codec::Opus { &mut opus_pkt } else { &mut pcm_pkt };
                if slot.is_none() {
                    let payload = match sub.codec {
                        Codec::Opus => {
                            let e = opus.get_or_insert_with(|| {
                                let mut e = opus::Encoder::new(RATE, opus::Channels::Stereo, opus::Application::LowDelay).expect("opus");
                                let _ = e.set_bitrate(opus::Bitrate::Bits(128_000));
                                e
                            });
                            let n = e.encode_float(&mix, &mut out).unwrap_or(0);
                            out[..n].to_vec()
                        }
                        Codec::Pcm => mix.iter().flat_map(|v| ((v.clamp(-1.0, 1.0) * 32767.0) as i16).to_le_bytes()).collect(),
                    };
                    let kind = if sub.codec == Codec::Opus { KIND_OPUS } else { KIND_PCM };
                    *slot = Some((video::packet(kind, false, RATE, 2, t, &payload), video::packet(kind, true, RATE, 2, t, &payload)));
                }
                let (cont, start) = slot.as_ref().unwrap();
                match sub.tx.try_send(Out::Bin(if sub.restart { start.clone() } else { cont.clone() })) {
                    Ok(()) => {
                        sub.restart = false;
                        true
                    }
                    Err(TrySendError::Full(_)) => {
                        sub.restart = true;
                        true
                    }
                    Err(TrySendError::Disconnected(_)) => false,
                }
            });
        }
        let _ = s.shutdown(std::net::Shutdown::Both);
        let _ = reader.join();
        *self.tap_w.lock().unwrap() = None;
    }

    fn idle(&self) -> bool {
        self.subs.lock().unwrap().is_empty() && self.mic_owner.lock().unwrap().is_none()
    }
}

/// What the phone played: every output stream of the tap mixed to 48 kHz stereo (interleaved), `x86sim audio record`
pub struct Recording {
    pub mix: Vec<f32>,
    /// output streams seen (open, or already open when the recording started)
    pub streams: usize,
}

/// Records the phone's output for `secs` seconds from its tap. Each write is placed by when it arrived (the phone writes
/// in IO cycles of ~10 ms, as it plays) and a stream is kept continuous across its bursts; streams at other rates or
/// mono are converted as for a listener (Stream). `stop` (a signal the recorder caught: `x86sim audio record stop`,
/// Ctrl-C) ends it early with what it has; an MCP call that is cancelled ends it early too, as an error.
pub fn record(inst: &Instance, secs: f64, stop: &dyn Fn() -> bool) -> std::io::Result<Recording> {
    record_from(UnixStream::connect(tap(inst))?, secs, stop)
}

/// The phone's tap socket (simaudio's): there while the phone runs
pub fn tap(inst: &Instance) -> PathBuf {
    crate::rundir::sockets(&inst.state_dir).join("simaudio-tap.sock")
}

/// The longest recording (`x86sim audio record --secs`, MCP sim_record_audio secs): the mix is held in memory, an hour
/// is ~1.4 GB
pub const MAX_SECS: f64 = 3600.0;

/// `secs` when it is a recording's length: more than 0, at most MAX_SECS
pub fn valid_secs(secs: f64) -> Option<f64> {
    Some(secs).filter(|s| *s > 0.0 && *s <= MAX_SECS)
}

/// A recording of what the phone played, written as a WAV (`x86sim audio record --json`, MCP sim_record_audio)
#[derive(Debug, Clone, serde::Serialize, serde::Deserialize, Default, schemars::JsonSchema)]
pub struct Recorded {
    pub schema: crate::json::Schema<1>,
    pub phone: String,
    /// the .wav: 16-bit PCM, 48 kHz stereo
    pub path: PathBuf,
    /// its size
    pub bytes: u64,
    /// how long it recorded (less than asked when it was stopped early)
    pub duration_ms: u64,
    /// output streams the phone had open while it recorded (0: it played nothing)
    pub streams: usize,
    /// the loudest sample, dBFS (-120: silence)
    pub peak_dbfs: f64,
    /// the whole recording's RMS level, dBFS (-120: silence)
    pub rms_dbfs: f64,
    /// where there was sound (100 ms windows above -50 dBFS, gaps under 250 ms joined), in seconds from the start;
    /// empty: silent
    pub sound: Vec<Span>,
}

/// A stretch with sound, in seconds from the recording's start
#[derive(Debug, Clone, Copy, PartialEq, serde::Serialize, serde::Deserialize, Default, schemars::JsonSchema)]
pub struct Span {
    pub start: f64,
    pub end: f64,
}

/// Records `secs` seconds of what the phone plays (`record`; `stop` ends it early) into a WAV at `out`, and its levels:
/// what `x86sim audio record` (and so record.rs's audio recordings) and MCP sim_record_audio do
pub fn record_wav(inst: &Instance, secs: f64, out: &std::path::Path, stop: &dyn Fn() -> bool) -> anyhow::Result<Recorded> {
    use anyhow::Context;
    let secs = valid_secs(secs).with_context(|| format!("secs {secs}: more than 0 and at most {MAX_SECS}"))?;
    let rec = record(inst, secs, stop).with_context(|| format!("{}'s sound (is the phone running?)", inst.name))?;
    write_wav(out, &rec.mix).with_context(|| format!("{}", out.display()))?;
    let (peak_dbfs, rms_dbfs, sound) = levels(&rec.mix);
    Ok(Recorded {
        phone: inst.name.clone(),
        path: out.to_path_buf(),
        bytes: std::fs::metadata(out)?.len(),
        duration_ms: (rec.mix.len() / 2) as u64 * 1000 / RATE as u64,
        streams: rec.streams,
        peak_dbfs,
        rms_dbfs,
        sound,
        ..Default::default()
    })
}

fn dbfs(x: f64) -> f64 {
    let d = if x > 0.0 { 20.0 * x.log10() } else { -120.0 };
    // one decimal: the summary's precision
    (d.max(-120.0) * 10.0).round() / 10.0
}

/// A 48 kHz stereo mix's peak and RMS (dBFS) and the stretches with sound
fn levels(mix: &[f32]) -> (f64, f64, Vec<Span>) {
    let peak = mix.iter().fold(0f32, |m, x| m.max(x.abs()));
    let rms = (mix.iter().map(|x| (*x as f64) * (*x as f64)).sum::<f64>() / mix.len().max(1) as f64).sqrt();
    let win = (0.1 * RATE as f64) as usize * 2;
    let mut spans: Vec<Span> = vec![];
    for (i, w) in mix.chunks(win).enumerate() {
        let r = (w.iter().map(|x| (*x as f64).powi(2)).sum::<f64>() / w.len() as f64).sqrt();
        if r > 0.0 && 20.0 * r.log10() > -50.0 {
            let t = i as f64 / 10.0;
            match spans.last_mut() {
                Some(s) if t - s.end < 0.25 => s.end = (i + 1) as f64 / 10.0,
                _ => spans.push(Span { start: t, end: (i + 1) as f64 / 10.0 }),
            }
        }
    }
    (dbfs(peak as f64), dbfs(rms), spans)
}

/// A 16-bit PCM WAV of a 48 kHz stereo mix
fn write_wav(path: &std::path::Path, mix: &[f32]) -> std::io::Result<()> {
    let mut f = std::io::BufWriter::new(std::fs::File::create(path)?);
    let data = (mix.len() * 2) as u32;
    f.write_all(b"RIFF")?;
    f.write_all(&(36 + data).to_le_bytes())?;
    f.write_all(b"WAVEfmt ")?;
    f.write_all(&16u32.to_le_bytes())?;
    f.write_all(&1u16.to_le_bytes())?;
    f.write_all(&2u16.to_le_bytes())?;
    f.write_all(&RATE.to_le_bytes())?;
    f.write_all(&(RATE * 4).to_le_bytes())?;
    f.write_all(&4u16.to_le_bytes())?;
    f.write_all(&16u16.to_le_bytes())?;
    f.write_all(b"data")?;
    f.write_all(&data.to_le_bytes())?;
    for x in mix {
        f.write_all(&((x.clamp(-1.0, 1.0) * 32767.0) as i16).to_le_bytes())?;
    }
    f.flush()
}

/// samples per microphone tap chunk (20 ms at 48 kHz mono float32le = 3840 bytes)
pub const MIC_FRAME_SAMPLES: usize = 960;
/// maximum leading or trailing silence padding for `x86sim audio inject` (60 s)
pub const MAX_PAD_MS: u64 = 60_000;
/// default leading silence before injected microphone audio (300 ms)
pub const DEFAULT_LEAD_MS: u64 = 300;
/// default trailing silence after injected microphone audio (600 ms)
pub const DEFAULT_TAIL_MS: u64 = 600;

/// `ms` when it is a valid lead/tail padding duration for `x86sim audio inject`
pub fn valid_pad_ms(ms: u64) -> Option<u64> {
    (ms <= MAX_PAD_MS).then_some(ms)
}

/// Summary of an audio file injected into the simulator's virtual microphone (`x86sim audio inject`)
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Injected {
    pub phone: String,
    pub path: PathBuf,
    /// total 20 ms frames sent (lead silence + audio + tail silence)
    pub frames: u64,
    /// total injected duration in milliseconds (`frames * 20`)
    pub duration_ms: u64,
    pub lead_ms: u64,
    pub tail_ms: u64,
    /// output tap bytes drained concurrently so simaudio's tap writer never stalls
    pub drained_bytes: u64,
    /// true when interrupted early by Ctrl-C / SIGTERM
    pub stopped_early: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
struct InjectStats {
    frames: u64,
    drained_bytes: u64,
    stopped_early: bool,
}

const GUID_SUBTYPE_PCM: [u8; 16] = [0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x10, 0x00, 0x80, 0x00, 0x00, 0xAA, 0x00, 0x38, 0x9B, 0x71];
const GUID_SUBTYPE_IEEE_FLOAT: [u8; 16] = [0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x10, 0x00, 0x80, 0x00, 0x00, 0xAA, 0x00, 0x38, 0x9B, 0x71];

#[derive(Clone, Copy, PartialEq, Eq)]
enum WavEncoding {
    Pcm,
    IeeeFloat,
}

fn resample_mono(src: &[f32], src_rate: u32, dst_rate: u32) -> Vec<f32> {
    if src_rate == dst_rate || src.is_empty() {
        return src.to_vec();
    }
    let out_len = ((src.len() as f64 * dst_rate as f64) / src_rate as f64).round().max(1.0) as usize;
    let step = src_rate as f64 / dst_rate as f64;
    let mut out = Vec::with_capacity(out_len);
    for i in 0..out_len {
        let pos = i as f64 * step;
        let idx = pos.floor() as usize;
        let frac = (pos - idx as f64) as f32;
        let a = src[idx.min(src.len() - 1)];
        let b = src[(idx + 1).min(src.len() - 1)];
        out.push(a + (b - a) * frac);
    }
    out
}

/// Decodes a RIFF/WAVE buffer (PCM 8/16/24/32-bit, IEEE float 32/64-bit, or WAVE_FORMAT_EXTENSIBLE 0xFFFE wrapping
/// either) into 48 kHz mono f32 samples. Returns `Ok(None)` when the input is not a RIFF/WAVE file or uses a codec
/// that requires ffmpeg fallback.
pub fn parse_wav_mono_48k(raw: &[u8]) -> anyhow::Result<Option<Vec<f32>>> {
    if raw.len() < 12 || &raw[0..4] != b"RIFF" || &raw[8..12] != b"WAVE" {
        return Ok(None);
    }
    let mut fmt: Option<(WavEncoding, usize, u32, u16)> = None;
    let mut data: Option<&[u8]> = None;
    let mut pos = 12usize;
    while pos + 8 <= raw.len() {
        let cid = &raw[pos..pos + 4];
        let csize = u32::from_le_bytes(raw[pos + 4..pos + 8].try_into().unwrap()) as usize;
        pos += 8;
        let end = pos.saturating_add(csize).min(raw.len());
        let body = &raw[pos..end];
        if cid == b"fmt " {
            if body.len() < 16 {
                anyhow::bail!("truncated WAV fmt chunk");
            }
            let tag = u16::from_le_bytes([body[0], body[1]]);
            let channels = u16::from_le_bytes([body[2], body[3]]) as usize;
            let sample_rate = u32::from_le_bytes(body[4..8].try_into().unwrap());
            let bits = u16::from_le_bytes([body[14], body[15]]);
            let enc = match tag {
                1 => WavEncoding::Pcm,
                3 => WavEncoding::IeeeFloat,
                0xFFFE => {
                    if body.len() < 40 {
                        anyhow::bail!("truncated WAVE_FORMAT_EXTENSIBLE fmt chunk");
                    }
                    let guid = &body[24..40];
                    if guid == GUID_SUBTYPE_PCM {
                        WavEncoding::Pcm
                    } else if guid == GUID_SUBTYPE_IEEE_FLOAT {
                        WavEncoding::IeeeFloat
                    } else {
                        return Ok(None);
                    }
                }
                _ => return Ok(None),
            };
            if channels == 0 || sample_rate == 0 {
                anyhow::bail!("invalid WAV format ({channels} ch, {sample_rate} Hz)");
            }
            fmt = Some((enc, channels, sample_rate, bits));
        } else if cid == b"data" {
            data = Some(body);
        }
        if fmt.is_some() && data.is_some() {
            break;
        }
        pos = pos.saturating_add(csize).saturating_add(csize & 1);
    }
    let (Some((enc, channels, sample_rate, bits)), Some(pcm)) = (fmt, data) else {
        anyhow::bail!("WAV file is missing fmt or data chunk");
    };
    let sample_bytes = match (enc, bits) {
        (WavEncoding::Pcm, 8) => 1usize,
        (WavEncoding::Pcm, 16) => 2,
        (WavEncoding::Pcm, 24) => 3,
        (WavEncoding::Pcm, 32) | (WavEncoding::IeeeFloat, 32) => 4,
        (WavEncoding::IeeeFloat, 64) => 8,
        _ => return Ok(None),
    };
    let frame_bytes = sample_bytes * channels;
    let frame_count = pcm.len() / frame_bytes;
    let mut mono = Vec::with_capacity(frame_count);
    for frame in pcm.chunks_exact(frame_bytes) {
        let mut acc = 0.0f32;
        for ch in 0..channels {
            let s = &frame[ch * sample_bytes..(ch + 1) * sample_bytes];
            let v = match (enc, bits) {
                (WavEncoding::Pcm, 8) => (s[0] as f32 - 128.0) / 128.0,
                (WavEncoding::Pcm, 16) => i16::from_le_bytes([s[0], s[1]]) as f32 / 32768.0,
                (WavEncoding::Pcm, 24) => {
                    let raw24 = (s[0] as i32) | ((s[1] as i32) << 8) | ((s[2] as i32) << 16);
                    ((raw24 << 8) >> 8) as f32 / 8_388_608.0
                }
                (WavEncoding::Pcm, 32) => (i32::from_le_bytes([s[0], s[1], s[2], s[3]]) as f64 / 2_147_483_648.0) as f32,
                (WavEncoding::IeeeFloat, 32) => {
                    let f = f32::from_le_bytes([s[0], s[1], s[2], s[3]]);
                    if f.is_finite() { f } else { 0.0 }
                }
                (WavEncoding::IeeeFloat, 64) => {
                    let f = f64::from_le_bytes([s[0], s[1], s[2], s[3], s[4], s[5], s[6], s[7]]) as f32;
                    if f.is_finite() { f } else { 0.0 }
                }
                _ => 0.0,
            };
            acc += v;
        }
        mono.push((acc / channels as f32).clamp(-1.0, 1.0));
    }
    Ok(Some(resample_mono(&mono, sample_rate, RATE)))
}

fn decode_via_ffmpeg(path: &std::path::Path) -> anyhow::Result<Vec<f32>> {
    use anyhow::Context;
    let out = std::process::Command::new("ffmpeg")
        .args(["-v", "error", "-nostdin", "-i"])
        .arg(path)
        .args(["-f", "f32le", "-acodec", "pcm_f32le", "-ac", "1", "-ar", "48000", "pipe:1"])
        .output()
        .with_context(|| crate::hosttools::missing("ffmpeg").unwrap_or_else(|| "ffmpeg".into()))?;
    if !out.status.success() {
        anyhow::bail!(crate::exit::fail(
            1,
            format!("{}: ffmpeg could not decode audio: {}", path.display(), String::from_utf8_lossy(&out.stderr).trim()),
        ));
    }
    Ok(out
        .stdout
        .chunks_exact(4)
        .map(|c| {
            let v = f32::from_le_bytes([c[0], c[1], c[2], c[3]]);
            if v.is_finite() { v.clamp(-1.0, 1.0) } else { 0.0 }
        })
        .collect())
}

/// Loads `path` as 48 kHz mono f32 PCM (natively for WAV including WAVE_FORMAT_EXTENSIBLE, else via ffmpeg for
/// MP3/M4A/OGG/FLAC/etc.).
pub fn load_mic_pcm(path: &std::path::Path) -> anyhow::Result<Vec<f32>> {
    use anyhow::Context;
    if !path.is_file() {
        anyhow::bail!(crate::exit::fail(1, format!("{}: no such file", path.display())));
    }
    let raw = std::fs::read(path).with_context(|| format!("{}", path.display()))?;
    if let Some(samples) = parse_wav_mono_48k(&raw).with_context(|| format!("{}", path.display()))? {
        return Ok(samples);
    }
    decode_via_ffmpeg(path)
}

/// Streams 48 kHz mono f32 `samples` into a connected `simaudio-tap.sock` as 20 ms `OP_MIC` frames, with `lead_ms`
/// and `tail_ms` of silence, draining output tap bytes concurrently so `simaudio` never stalls, pacing frames with a
/// monotonic clock, and always sending `OP_MIC_OFF` on completion or early stop.
fn inject_to(mut s: UnixStream, samples: &[f32], lead_ms: u64, tail_ms: u64, stop: &dyn Fn() -> bool) -> std::io::Result<InjectStats> {
    let drained = Arc::new(AtomicU64::new(0));
    let drain_reader = {
        let mut r = s.try_clone()?;
        let drained = drained.clone();
        std::thread::spawn(move || {
            let mut buf = [0u8; 65536];
            while let Ok(n) = r.read(&mut buf) {
                if n == 0 {
                    break;
                }
                drained.fetch_add(n as u64, Ordering::Relaxed);
            }
        })
    };

    let frame_dur = Duration::from_millis(20);
    let silence = vec![0u8; MIC_FRAME_SAMPLES * 4];
    let lead_frames = (lead_ms + 10) / 20;
    let tail_frames = (tail_ms + 10) / 20;
    let t0 = Instant::now();
    let mut sent = 0u64;
    let mut stopped_early = false;
    let mut cancelled = false;
    let mut io_err: Option<std::io::Error> = None;

    let mut send_frame = |payload: &[u8]| -> bool {
        if crate::cancel::requested() {
            cancelled = true;
            return false;
        }
        if stop() {
            stopped_early = true;
            return false;
        }
        if let Err(e) = s.write_all(&tap_msg(OP_MIC, payload)) {
            io_err = Some(e);
            return false;
        }
        sent += 1;
        let target = t0 + frame_dur * (sent as u32);
        if let Some(wait) = target.checked_duration_since(Instant::now()) {
            std::thread::sleep(wait);
        }
        true
    };

    'send: {
        for _ in 0..lead_frames {
            if !send_frame(&silence) {
                break 'send;
            }
        }
        let mut chunk_bytes = Vec::with_capacity(MIC_FRAME_SAMPLES * 4);
        for chunk in samples.chunks(MIC_FRAME_SAMPLES) {
            chunk_bytes.clear();
            for &v in chunk {
                chunk_bytes.extend_from_slice(&v.to_le_bytes());
            }
            chunk_bytes.resize(MIC_FRAME_SAMPLES * 4, 0);
            if !send_frame(&chunk_bytes) {
                break 'send;
            }
        }
        for _ in 0..tail_frames {
            if !send_frame(&silence) {
                break 'send;
            }
        }
    }

    // Always notify simaudio that the virtual microphone stopped, even on Ctrl-C / cancel.
    let _ = s.write_all(&tap_msg(OP_MIC_OFF, &[]));
    let _ = s.flush();
    // Brief settle so simaudio reads OP_MIC_OFF before EOF tears down the tap connection.
    if io_err.is_none() && !cancelled {
        std::thread::sleep(Duration::from_millis(50));
    }
    let _ = s.shutdown(std::net::Shutdown::Both);
    let _ = drain_reader.join();

    if cancelled {
        return Err(std::io::Error::other("cancelled"));
    }
    if let Some(e) = io_err {
        return Err(e);
    }
    Ok(InjectStats { frames: sent, drained_bytes: drained.load(Ordering::Relaxed), stopped_early })
}

/// Injects an audio file into a running device's microphone via `simaudio-tap.sock` (`x86sim audio inject`).
pub fn inject_file(inst: &Instance, path: &std::path::Path, lead_ms: u64, tail_ms: u64, stop: &dyn Fn() -> bool) -> anyhow::Result<Injected> {
    use anyhow::Context;
    anyhow::ensure!(valid_pad_ms(lead_ms).is_some(), "lead_ms {lead_ms}: at most {MAX_PAD_MS}");
    anyhow::ensure!(valid_pad_ms(tail_ms).is_some(), "tail_ms {tail_ms}: at most {MAX_PAD_MS}");
    let samples = load_mic_pcm(path)?;
    let sock = UnixStream::connect(tap(inst)).with_context(|| format!("{}'s sound (is the phone running?)", inst.name))?;
    let stats = inject_to(sock, &samples, lead_ms, tail_ms, stop).with_context(|| format!("{}'s microphone", inst.name))?;
    Ok(Injected {
        phone: inst.name.clone(),
        path: path.to_path_buf(),
        frames: stats.frames,
        duration_ms: stats.frames * 20,
        lead_ms,
        tail_ms,
        drained_bytes: stats.drained_bytes,
        stopped_early: stats.stopped_early,
    })
}

fn record_from(s: UnixStream, secs: f64, stop: &dyn Fn() -> bool) -> std::io::Result<Recording> {
    let total = (secs.max(0.0) * RATE as f64) as usize;
    let mut mix = vec![0f32; total * 2];
    // a reader thread (whole messages, blocking), the arrival time taken as each message is read
    let (tx, rx) = std::sync::mpsc::channel::<(Instant, u8, u32, Vec<u8>)>();
    let mut r = s.try_clone()?;
    let t0 = Instant::now();
    let reader = std::thread::spawn(move || {
        while let Ok((op, sid, p)) = read_msg(&mut r) {
            if tx.send((Instant::now(), op, sid, p)).is_err() {
                break;
            }
        }
    });
    let end = t0 + Duration::from_secs_f64(secs.max(0.0));
    // stream id -> (its converter, the output frame after its last write)
    let mut streams: HashMap<u32, (Stream, Option<f64>)> = HashMap::new();
    let mut seen = 0usize;
    loop {
        let now = Instant::now();
        if now >= end {
            break;
        }
        if crate::cancel::requested() {
            let _ = s.shutdown(std::net::Shutdown::Both);
            let _ = reader.join();
            return Err(std::io::Error::other("cancelled"));
        }
        if stop() {
            // what it has: the mix up to now
            mix.truncate(((now - t0).as_secs_f64() * RATE as f64) as usize * 2);
            break;
        }
        // wakes every 100 ms to see whether the call was cancelled
        let (at, op, sid, p) = match rx.recv_timeout((end - now).min(Duration::from_millis(100))) {
            Ok(m) => m,
            Err(std::sync::mpsc::RecvTimeoutError::Timeout) => continue,
            Err(_) => break,
        };
        match op {
            OP_OPEN if p.len() >= 8 => {
                let rate = u32::from_le_bytes(p[0..4].try_into().unwrap()).max(1);
                let ch = u32::from_le_bytes(p[4..8].try_into().unwrap()).clamp(1, 2) as usize;
                streams.insert(sid, (Stream::new(rate, ch), None));
                seen += 1;
            }
            OP_DATA => {
                if let Some((st, next)) = streams.get_mut(&sid) {
                    st.push(&p);
                    let frames = st.buf.len() / 2;
                    let arrived = (at - t0).as_secs_f64() * RATE as f64 - frames as f64;
                    // by arrival, unless it continues the stream's last write (within 250 ms)
                    let start = next.filter(|n| (*n - arrived).abs() < 0.25 * RATE as f64).unwrap_or(arrived.max(0.0));
                    let o = start as usize * 2;
                    for (k, v) in st.buf.drain(..).enumerate() {
                        if let Some(m) = mix.get_mut(o + k) {
                            *m += v;
                        }
                    }
                    *next = Some(start + frames as f64);
                }
            }
            OP_CLOSE => drop(streams.remove(&sid)),
            _ => {}
        }
    }
    let _ = s.shutdown(std::net::Shutdown::Both);
    let _ = reader.join();
    Ok(Recording { mix, streams: seen })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pcm(v: &[f32]) -> Vec<u8> {
        v.iter().flat_map(|x| x.to_le_bytes()).collect()
    }

    #[test]
    fn resamples_and_holds_back() {
        let mut s = Stream::new(44100, 1);
        s.push(&pcm(&vec![0.5; 441]));
        // 10 ms at 44.1 kHz is 10 ms at 48 kHz, stereo
        assert!((s.buf.len() / 2).abs_diff(480) <= 1);
        assert!(s.buf.iter().skip(4).all(|v| (*v - 0.5).abs() < 1e-6));
        let mut mix = vec![0f32; FRAMES * 2];
        assert!(!s.mix_into(&mut mix), "held back until a cycle and 10 ms are queued");
        for _ in 0..3 {
            s.push(&pcm(&vec![0.5; 441]));
        }
        assert!(s.mix_into(&mut mix));
        assert!((mix[100] - 0.5).abs() < 1e-6);
    }

    #[test]
    fn trims_a_pile_up() {
        let mut s = Stream::new(48000, 2);
        s.push(&pcm(&vec![0.1; 512 * 2]));
        for _ in 0..30 {
            s.push(&pcm(&vec![0.1; 512 * 2]));
        }
        let mut mix = vec![0f32; FRAMES * 2];
        assert!(s.mix_into(&mut mix));
        assert!(s.buf.len() / 2 <= 512 + FRAMES * 2);
    }

    #[test]
    fn gives_back_unused_queue() {
        let mut s = Stream::new(48000, 2);
        let mut mix = vec![0f32; FRAMES * 2];
        // 60 ms more than the ticks use, steadily
        s.push(&pcm(&vec![0.1; (FRAMES * 6 + FRAMES * 2) * 2]));
        s.chunk = FRAMES;
        for _ in 0..100 {
            s.push(&pcm(&vec![0.1; FRAMES * 2]));
            s.chunk = FRAMES;
            assert!(s.mix_into(&mut mix));
        }
        assert!(s.buf.len() / 2 <= FRAMES, "{}", s.buf.len() / 2);
    }

    #[test]
    fn opus_encodes_10ms() {
        let mut e = opus::Encoder::new(RATE, opus::Channels::Stereo, opus::Application::LowDelay).unwrap();
        let mut out = [0u8; 4000];
        let n = e.encode_float(&[0.0; FRAMES * 2], &mut out).unwrap();
        assert!(n > 0);
    }
    #[test]
    fn records_by_arrival_converted() {
        let (mut a, b) = UnixStream::pair().unwrap();
        // a mono 24 kHz stream: 0.1 s of 0.5, as stereo 48 kHz (linear: the first frame ramps from the previous, 0)
        a.write_all(&tap_msg_sid(OP_OPEN, 7, &[24000u32.to_le_bytes(), 1u32.to_le_bytes()].concat())).unwrap();
        a.write_all(&tap_msg_sid(OP_DATA, 7, &pcm(&vec![0.5; 2400]))).unwrap();
        a.write_all(&tap_msg_sid(OP_CLOSE, 7, &[])).unwrap();
        let r = record_from(b, 0.3, &|| false).unwrap();
        assert_eq!(r.streams, 1);
        assert_eq!(r.mix.len(), (0.3 * RATE as f64) as usize * 2);
        let loud: Vec<_> = r.mix.chunks(2).filter(|f| (f[0] - 0.5).abs() < 1e-6 && (f[1] - 0.5).abs() < 1e-6).collect();
        assert!(loud.len().abs_diff(4800) <= 2, "{} frames of 0.5", loud.len());
        assert!(r.mix.iter().all(|v| (0.0..=0.5 + 1e-6).contains(v)));
    }

    #[test]
    fn levels_and_spans() {
        // 1 s of 48 kHz stereo: 0.5 from 0.2 to 0.5 s, 0.25 from 0.6 to 0.7 s (a gap under 250 ms: one span)
        let mut mix = vec![0f32; 48000 * 2];
        let mut fill = |a: f64, b: f64, v: f32| mix[(a * 48000.0) as usize * 2..(b * 48000.0) as usize * 2].fill(v);
        fill(0.2, 0.5, 0.5);
        fill(0.6, 0.7, 0.25);
        let (peak, rms, spans) = levels(&mix);
        assert_eq!(peak, -6.0);
        assert!((rms - dbfs(((0.3 * 0.25 + 0.1 * 0.0625) / 1.0f64).sqrt())).abs() < 0.05, "{rms}");
        assert_eq!(spans, [Span { start: 0.2, end: 0.7 }]);
        // apart by 300 ms: two
        mix.fill(0.0);
        mix[..(0.1 * 48000.0) as usize * 2].fill(0.1);
        mix[(0.4 * 48000.0) as usize * 2..(0.5 * 48000.0) as usize * 2].fill(0.1);
        assert_eq!(levels(&mix).2, [Span { start: 0.0, end: 0.1 }, Span { start: 0.4, end: 0.5 }]);
        assert_eq!(levels(&[0.0; 960]), (-120.0, -120.0, vec![]));
    }

    #[test]
    fn wav_header_and_bounds() {
        let dir = crate::aot::scratch().join(format!("audio-wav-test-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let p = dir.join("a.wav");
        write_wav(&p, &[0.5, -0.5, 2.0, -2.0]).unwrap();
        let b = std::fs::read(&p).unwrap();
        std::fs::remove_dir_all(&dir).unwrap();
        assert_eq!(b.len(), 44 + 8);
        assert_eq!(&b[0..4], b"RIFF");
        assert_eq!(u32::from_le_bytes(b[4..8].try_into().unwrap()), 36 + 8);
        assert_eq!(u16::from_le_bytes(b[22..24].try_into().unwrap()), 2, "stereo");
        assert_eq!(u32::from_le_bytes(b[24..28].try_into().unwrap()), 48000);
        assert_eq!(u32::from_le_bytes(b[40..44].try_into().unwrap()), 8);
        let s: Vec<i16> = b[44..].chunks(2).map(|c| i16::from_le_bytes([c[0], c[1]])).collect();
        assert_eq!(s, [16383, -16383, 32767, -32767], "clamped to full scale");
        assert_eq!(valid_secs(0.5), Some(0.5));
        assert_eq!(valid_secs(3600.0), Some(3600.0));
        for bad in [0.0, -1.0, 3600.5, f64::NAN, f64::INFINITY] {
            assert_eq!(valid_secs(bad), None, "{bad}");
        }
    }

    #[test]
    fn a_cancelled_call_ends_the_recording() {
        let (_a, b) = UnixStream::pair().unwrap();
        let flag = std::sync::Arc::new(AtomicBool::new(false));
        crate::cancel::set(Some(flag.clone()));
        let f2 = flag.clone();
        std::thread::spawn(move || {
            std::thread::sleep(Duration::from_millis(200));
            f2.store(true, Ordering::Relaxed);
        });
        let t0 = Instant::now();
        let r = record_from(b, 30.0, &|| false);
        crate::cancel::set(None);
        assert!(r.is_err() && t0.elapsed() < Duration::from_secs(2), "{:?}", t0.elapsed());
    }

    #[test]
    fn a_stop_keeps_what_it_has() {
        let (_a, b) = UnixStream::pair().unwrap();
        let t0 = Instant::now();
        let r = record_from(b, 30.0, &|| t0.elapsed() > Duration::from_millis(300)).unwrap();
        let secs = r.mix.len() as f64 / 2.0 / RATE as f64;
        assert!((0.3..1.0).contains(&secs) && t0.elapsed() < Duration::from_secs(2), "{secs} s");
    }

    fn tap_msg_sid(op: u8, sid: u32, p: &[u8]) -> Vec<u8> {
        let mut v = tap_msg(op, p);
        v[1..5].copy_from_slice(&sid.to_le_bytes());
        v
    }

    fn make_wav(fmt_tag: u16, channels: u16, rate: u32, bits: u16, sub_guid: Option<[u8; 16]>, data: &[u8], extra_junk: bool) -> Vec<u8> {
        let mut fmt_body = Vec::new();
        let byte_rate = rate * channels as u32 * (bits as u32 / 8);
        let block_align = channels * (bits / 8);
        fmt_body.extend_from_slice(&fmt_tag.to_le_bytes());
        fmt_body.extend_from_slice(&channels.to_le_bytes());
        fmt_body.extend_from_slice(&rate.to_le_bytes());
        fmt_body.extend_from_slice(&byte_rate.to_le_bytes());
        fmt_body.extend_from_slice(&block_align.to_le_bytes());
        fmt_body.extend_from_slice(&bits.to_le_bytes());
        if let Some(guid) = sub_guid {
            fmt_body.extend_from_slice(&22u16.to_le_bytes()); // cbSize
            fmt_body.extend_from_slice(&bits.to_le_bytes()); // wValidBitsPerSample
            fmt_body.extend_from_slice(&0u32.to_le_bytes()); // dwChannelMask
            fmt_body.extend_from_slice(&guid);
        }
        let mut chunks = Vec::new();
        if extra_junk {
            // odd-sized JUNK chunk tests RIFF 2-byte word alignment
            chunks.extend_from_slice(b"JUNK");
            chunks.extend_from_slice(&3u32.to_le_bytes());
            chunks.extend_from_slice(&[1, 2, 3, 0]);
        }
        chunks.extend_from_slice(b"fmt ");
        chunks.extend_from_slice(&(fmt_body.len() as u32).to_le_bytes());
        chunks.extend_from_slice(&fmt_body);
        chunks.extend_from_slice(b"data");
        chunks.extend_from_slice(&(data.len() as u32).to_le_bytes());
        chunks.extend_from_slice(data);
        let mut out = Vec::new();
        out.extend_from_slice(b"RIFF");
        out.extend_from_slice(&((4 + chunks.len()) as u32).to_le_bytes());
        out.extend_from_slice(b"WAVE");
        out.extend_from_slice(&chunks);
        out
    }

    #[test]
    fn parse_wav_pcm_float_and_extensible() {
        // 16-bit PCM mono 48 kHz
        let pcm16: Vec<u8> = [0i16, 16384, -16384, 32767].iter().flat_map(|x| x.to_le_bytes()).collect();
        let s = parse_wav_mono_48k(&make_wav(1, 1, 48000, 16, None, &pcm16, false)).unwrap().unwrap();
        assert_eq!(s.len(), 4);
        assert!((s[0]).abs() < 1e-6 && (s[1] - 0.5).abs() < 1e-4 && (s[2] + 0.5).abs() < 1e-4 && (s[3] - 1.0).abs() < 1e-3);

        // IEEE float32 (fmt=3) and WAVE_FORMAT_EXTENSIBLE float32 (fmt=65534) with odd-sized JUNK chunk
        let f32_bytes = pcm(&[0.25, -0.75, 0.5]);
        let s_f32 = parse_wav_mono_48k(&make_wav(3, 1, 48000, 32, None, &f32_bytes, false)).unwrap().unwrap();
        let s_ext = parse_wav_mono_48k(&make_wav(0xFFFE, 1, 48000, 32, Some(GUID_SUBTYPE_IEEE_FLOAT), &f32_bytes, true)).unwrap().unwrap();
        assert_eq!(s_f32, vec![0.25, -0.75, 0.5]);
        assert_eq!(s_ext, vec![0.25, -0.75, 0.5]);

        // WAVE_FORMAT_EXTENSIBLE PCM16 stereo 24 kHz -> mono downmix + 2x resample to 48 kHz
        let stereo: Vec<u8> = [16384i16, 0, 16384, 0, 16384, 0, 16384, 0].iter().flat_map(|x| x.to_le_bytes()).collect();
        let res = parse_wav_mono_48k(&make_wav(0xFFFE, 2, 24000, 16, Some(GUID_SUBTYPE_PCM), &stereo, false)).unwrap().unwrap();
        assert_eq!(res.len(), 8);
        assert!(res.iter().all(|v| (*v - 0.25).abs() < 1e-4), "{res:?}");

        // Non-WAV returns Ok(None) so callers fall back to ffmpeg
        assert_eq!(parse_wav_mono_48k(b"ID3\x03\x00\x00\x00\x00\x00\x00\x00\x00").unwrap(), None);
    }

    #[test]
    fn inject_streams_frames_drains_output_and_sends_mic_off() {
        let (mut srv, cli) = UnixStream::pair().unwrap();
        // Server simultaneously writes output-tap packets (proving concurrent drain) and reads injected mic packets
        let mut srv_w = srv.try_clone().unwrap();
        let writer = std::thread::spawn(move || {
            let pkt = tap_msg_sid(OP_DATA, 1, &vec![0u8; 4096]);
            for _ in 0..8 {
                if srv_w.write_all(&pkt).is_err() {
                    break;
                }
            }
        });
        let reader = std::thread::spawn(move || {
            let mut msgs = Vec::new();
            while let Ok(m) = read_msg(&mut srv) {
                msgs.push(m);
            }
            msgs
        });

        // 1000 samples = 2 audio frames (960 + 40 zero-padded), plus 1 lead (20 ms) and 1 tail (20 ms) = 4 OP_MIC + 1 OP_MIC_OFF
        let samples = vec![0.5f32; 1000];
        let stats = inject_to(cli, &samples, 20, 20, &|| false).unwrap();
        let _ = writer.join();
        let msgs = reader.join().unwrap();

        assert_eq!(stats.frames, 4);
        assert!(!stats.stopped_early);
        assert!(stats.drained_bytes > 0, "expected concurrent drain of output tap");
        assert_eq!(msgs.len(), 5);
        for (i, (op, sid, p)) in msgs[..4].iter().enumerate() {
            assert_eq!((*op, *sid, p.len()), (OP_MIC, 0, MIC_FRAME_SAMPLES * 4), "frame {i}");
        }
        // frame 0: lead silence; frame 1: 0.5; frame 2: 40 samples of 0.5 then zero-padded; frame 3: tail silence
        assert!(msgs[0].2.iter().all(|&b| b == 0));
        assert_eq!(f32::from_le_bytes(msgs[1].2[0..4].try_into().unwrap()), 0.5);
        assert_eq!(f32::from_le_bytes(msgs[2].2[39 * 4..40 * 4].try_into().unwrap()), 0.5);
        assert_eq!(f32::from_le_bytes(msgs[2].2[40 * 4..41 * 4].try_into().unwrap()), 0.0);
        assert!(msgs[3].2.iter().all(|&b| b == 0));
        assert_eq!(msgs[4], (OP_MIC_OFF, 0, vec![]));
    }

    #[test]
    fn inject_stop_early_still_sends_mic_off() {
        let (mut srv, cli) = UnixStream::pair().unwrap();
        let reader = std::thread::spawn(move || {
            let mut ops = Vec::new();
            while let Ok((op, _, _)) = read_msg(&mut srv) {
                ops.push(op);
            }
            ops
        });
        let t0 = Instant::now();
        let samples = vec![0.25f32; 48000 * 5]; // 5 seconds
        let stats = inject_to(cli, &samples, 0, 0, &|| t0.elapsed() > Duration::from_millis(60)).unwrap();
        let ops = reader.join().unwrap();
        assert!(stats.stopped_early);
        assert!(t0.elapsed() < Duration::from_secs(2));
        assert_eq!(ops.last(), Some(&OP_MIC_OFF));
    }
}
