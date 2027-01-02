//! x86sim ctl audio:
//! - `x86sim audio record [--secs N] [--json] OUT.wav`: what the phone plays (share/audio.rs's record_wav: every
//!   output stream on simaudio's tap mixed to 48 kHz stereo, as a 16-bit WAV, the same as MCP sim_record_audio). Then
//!   a summary: streams, peak and RMS (dBFS), and the stretches with sound. For checking an app's sounds without
//!   listening. Ctrl-C or SIGTERM ends it early: the WAV has what it recorded until then.
//! - `x86sim audio record start OUT.wav [--max S] | stop | status`: the same in the background (core record.rs, which
//!   runs this command as its recorder and stops it with SIGTERM), JSON answers as MCP sim_record_audio.
//! - `x86sim audio inject FILE [--lead-ms N] [--tail-ms N]`: stream an audio file (WAV natively including
//!   WAVE_FORMAT_EXTENSIBLE, or MP3/M4A/etc. via ffmpeg) into the running device's microphone over simaudio's tap
//!   (20 ms 48 kHz mono float32 frames, paced monotonically, draining output tap bytes concurrently, sending MIC_OFF
//!   on exit or Ctrl-C / SIGTERM).
use super::{catch, stopped};
use anyhow::{bail, Result};
use x86sim_core::exit;
use x86sim_core::record::{self, Kind};
use x86sim_core::share::audio;

const USAGE: &str = "x86sim audio record [--secs N] [--json] OUT.wav | record start OUT.wav [--max S] | record stop | record status | inject FILE [--lead-ms N] [--tail-ms N]";

pub fn main(a: Vec<String>) -> Result<i32> {
    match a.first().map(String::as_str) {
        Some("record") => record_cmd(&a[1..]),
        Some("inject") => inject_cmd(&a[1..]),
        _ => bail!(exit::fail(2, USAGE)),
    }
}

fn inject_cmd(a: &[String]) -> Result<i32> {
    let mut lead_ms = audio::DEFAULT_LEAD_MS;
    let mut tail_ms = audio::DEFAULT_TAIL_MS;
    let mut file = None;
    let mut it = a.iter();
    while let Some(x) = it.next() {
        match x.as_str() {
            "--lead-ms" => match it.next().and_then(|s| s.parse::<u64>().ok()).and_then(audio::valid_pad_ms) {
                Some(ms) => lead_ms = ms,
                None => bail!(exit::fail(2, format!("x86sim audio inject: --lead-ms takes milliseconds, 0..={}", audio::MAX_PAD_MS))),
            },
            "--tail-ms" => match it.next().and_then(|s| s.parse::<u64>().ok()).and_then(audio::valid_pad_ms) {
                Some(ms) => tail_ms = ms,
                None => bail!(exit::fail(2, format!("x86sim audio inject: --tail-ms takes milliseconds, 0..={}", audio::MAX_PAD_MS))),
            },
            o if !o.starts_with('-') && file.is_none() => file = Some(o.to_string()),
            o => bail!(exit::fail(2, format!("x86sim audio inject: {o}? ({USAGE})"))),
        }
    }
    let Some(file) = file else { bail!(exit::fail(2, USAGE)) };
    let inst = x86sim_core::instance::load(&x86sim_core::devlife::configured_device());
    catch(&[libc::SIGINT, libc::SIGTERM]);
    eprintln!("injecting {file} into {}'s microphone ...", inst.name);
    let r = audio::inject_file(&inst, std::path::Path::new(&file), lead_ms, tail_ms, &stopped)?;
    println!(
        "{file}: {:.2} s ({} frames, lead {} ms, tail {} ms{})",
        r.duration_ms as f64 / 1000.0,
        r.frames,
        r.lead_ms,
        r.tail_ms,
        if r.stopped_early { ", stopped early" } else { "" },
    );
    Ok(0)
}

fn record_cmd(a: &[String]) -> Result<i32> {
    let inst = || x86sim_core::instance::load(&x86sim_core::devlife::configured_device());
    match a.first().map(String::as_str) {
        Some("start") => {
            let mut max = 300.0;
            let mut out = None;
            let mut it = a[1..].iter();
            while let Some(x) = it.next() {
                match x.as_str() {
                    "--max" => match it.next().and_then(|s| s.parse::<f64>().ok()).and_then(audio::valid_secs) {
                        Some(s) => max = s,
                        None => bail!(exit::fail(2, format!("x86sim audio record start: --max takes seconds, more than 0 and at most {}", audio::MAX_SECS))),
                    },
                    o if !o.starts_with('-') && out.is_none() => out = Some(o.to_string()),
                    o => bail!(exit::fail(2, format!("x86sim audio record start: {o}? ({USAGE})"))),
                }
            }
            let Some(out) = out else { bail!(exit::fail(2, USAGE)) };
            x86sim_core::json::print(&record::start_audio(&inst(), std::path::Path::new(&out), max)?)?;
            return Ok(0);
        }
        Some("stop") if a.len() == 1 => {
            x86sim_core::json::print(&record::stop_audio(&inst())?)?;
            return Ok(0);
        }
        Some("status") if a.len() == 1 => {
            x86sim_core::json::print(&record::status(&inst(), Kind::Audio)?)?;
            return Ok(0);
        }
        _ => {}
    }
    let mut secs = 10.0f64;
    let mut json = false;
    let mut out = None;
    let mut it = a.iter();
    while let Some(x) = it.next() {
        match x.as_str() {
            "--secs" => match it.next().and_then(|s| s.parse::<f64>().ok()).and_then(audio::valid_secs) {
                Some(s) => secs = s,
                None => bail!(exit::fail(2, format!("x86sim audio record: --secs takes seconds, more than 0 and at most {}", audio::MAX_SECS))),
            },
            "--json" => json = true,
            o if !o.starts_with('-') && out.is_none() => out = Some(o.to_string()),
            o => bail!(exit::fail(2, format!("x86sim audio record: {o}? ({USAGE})"))),
        }
    }
    let Some(out) = out else { bail!(exit::fail(2, USAGE)) };
    let inst = inst();
    // a stop (record.rs's SIGTERM) or Ctrl-C ends it with what it has
    catch(&[libc::SIGINT, libc::SIGTERM]);
    eprintln!("recording {secs:.0} s of {} ...", inst.name);
    let r = audio::record_wav(&inst, secs, std::path::Path::new(&out), &stopped)?;
    if json {
        x86sim_core::json::print(&r)?;
        return Ok(0);
    }
    println!("{out}: {:.1} s, {} stream(s), peak {:.1} dBFS, RMS {:.1} dBFS", r.duration_ms as f64 / 1000.0, r.streams, r.peak_dbfs, r.rms_dbfs);
    let spans: Vec<String> = r.sound.iter().map(|s| format!("{:.1}-{:.1}s", s.start, s.end)).collect();
    println!("sound at: {}", if spans.is_empty() { "nothing (silent)".into() } else { spans.join(", ") });
    Ok(0)
}
