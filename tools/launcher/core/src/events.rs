//! What happened on a phone (`x86sim events`, MCP events): what came and went on screen (screens, alerts, the keyboard,
//! notification banners, messages that go by themselves), apps started and ended, recorded network requests, in order.
//! A look at the screen shows what is there now; this says what an agent missed between two looks.
//!
//! The screen's events are lines simax appends to a file beside its sockets (host/simax/simax_events.m), apps' starts
//! and ends are launchd's log, requests the network log (crate::net; only of apps it records).
use crate::instance::Instance;
use crate::json::Schema;
use anyhow::{bail, Result};
use schemars::JsonSchema;
use serde::{Deserialize, Serialize};
use std::time::{Duration, Instant};

/// Every kind of event
pub const KINDS: &[&str] = &["screen", "alert", "toast", "keyboard", "banner", "launch", "exit", "request"];

#[derive(Debug, Clone, Default, Serialize, Deserialize, JsonSchema, PartialEq)]
#[serde(default)]
pub struct Event {
    /// Unix seconds
    pub ts: f64,
    /// screen (a page of an app came up), alert, toast (a message that went again by itself), keyboard, banner (a
    /// notification), launch, exit, request (apps whose network traffic is recorded: x86sim net capture)
    pub kind: String,
    /// bundle id
    pub app: String,
    pub pid: u32,
    /// a page's, an alert's or a banner's title
    #[serde(skip_serializing_if = "Option::is_none")]
    pub title: Option<String>,
    /// an alert's, a toast's or a banner's text, how an app ended, a request's line
    #[serde(skip_serializing_if = "Option::is_none")]
    pub text: Option<String>,
    /// an alert's buttons
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub buttons: Vec<String>,
    /// an alert or the keyboard went away
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    pub gone: bool,
    /// a page shown over another one
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    pub sheet: bool,
    /// a page's view controller
    #[serde(skip_serializing_if = "Option::is_none")]
    pub class: Option<String>,
    /// how long a toast showed
    #[serde(skip_serializing_if = "Option::is_none")]
    pub ms: Option<f64>,
    /// the app a banner is from
    #[serde(skip_serializing_if = "Option::is_none")]
    pub from: Option<String>,
}

/// `x86sim events --json`, MCP events: what happened on a phone, oldest first
#[derive(Debug, Clone, Default, Serialize, JsonSchema)]
pub struct Events {
    pub schema: Schema<1>,
    pub phone: String,
    /// give it as `since` the next time: only what came after these
    pub next: String,
    pub events: Vec<Event>,
    /// older ones left out (the newest 200 are given)
    pub left_out: usize,
}

/// The most events an answer gives
const MOST: usize = 200;

pub struct Query {
    after: f64,
    kinds: Vec<String>,
}

impl Query {
    /// `since`: an earlier answer's `next`, or how far back (30, 30s, 5m, 1h; default one minute); `kinds`: of [`KINDS`],
    /// empty for all
    pub fn of(since: &str, kinds: &[String]) -> Result<Query> {
        if let Some(k) = kinds.iter().find(|k| !KINDS.contains(&k.as_str())) {
            bail!("kinds: {}, not {k:?}", KINDS.join(", "));
        }
        let s = since.trim();
        let (num, mul) = match s.chars().last() {
            None => ("1", 60.0),
            Some('s') => (&s[..s.len() - 1], 1.0),
            Some('m') => (&s[..s.len() - 1], 60.0),
            Some('h') => (&s[..s.len() - 1], 3600.0),
            _ => (s, 1.0),
        };
        let Some(n) = num.parse::<f64>().ok().filter(|n| *n >= 0.0) else { bail!("since: an earlier answer's \"next\", or a time back (30s, 5m), not {since:?}") };
        // a time since 1970 is a `next`
        let after = if n > 1e9 { n } else { crate::now() - n * mul };
        Ok(Query { after, kinds: kinds.to_vec() })
    }

    fn takes(&self, e: &Event) -> bool {
        e.ts > self.after && (self.kinds.is_empty() || self.kinds.contains(&e.kind))
    }
}

/// What happened, as `q` asks; `wait`: up to that long until there is something
pub fn events(inst: &Instance, q: &Query, wait: Duration) -> Events {
    let t0 = Instant::now();
    let mut read = None;
    loop {
        // (the request log can be big: read again only when it has grown)
        let now = Some(crate::net::state(inst));
        let requests = if now == read { vec![] } else { requests(inst) };
        read = now;
        let mut v: Vec<Event> = screen(inst).into_iter().chain(apps(&crate::appstate::launchd_log(inst))).chain(requests).filter(|e| q.takes(e)).collect();
        if v.is_empty() && t0.elapsed() < wait {
            std::thread::sleep(Duration::from_millis(250));
            continue;
        }
        v.sort_by(|a, b| a.ts.total_cmp(&b.ts));
        let left_out = v.len().saturating_sub(MOST);
        v.drain(..left_out);
        return Events { phone: inst.name.clone(), next: format!("{:.6}", v.last().map_or(q.after, |e| e.ts)), events: v, left_out, ..Default::default() };
    }
}

/// simax's lines (the file before the last turn first)
fn screen(inst: &Instance) -> Vec<Event> {
    let f = crate::ax::beside_sockets(inst, "events.jsonl");
    let old = f.with_extension("jsonl.1");
    [old, f].iter().flat_map(|p| crate::fsx::read(p).lines().filter_map(|l| serde_json::from_str(l).ok()).collect::<Vec<Event>>()).collect()
}

/// Apps' starts and ends in launchd's log:
/// `2026-12-31 18:24:35.737019 (user/0/UIKitApplication:com.apple.Spotlight[604e][rb-legacy] [1728]) <Notice>: Successfully spawned ...`
fn apps(log: &str) -> Vec<Event> {
    let one = |l: &str| -> Option<Event> {
        let (head, what) = l.split_once(") <Notice>: ")?;
        let (when, job) = head.split_once(" (")?;
        let app = job.split_once("UIKitApplication:")?.1.split('[').next()?;
        let pid = job.rsplit_once('[')?.1.trim_end_matches(']').parse().unwrap_or(0);
        let (kind, text) = if what.starts_with("Successfully spawned") {
            ("launch", None)
        } else {
            ("exit", Some(what.split_once("exited due to ")?.1.split(", ran for").next()?.trim().to_string()))
        };
        Some(Event { ts: unix(when)?, kind: kind.into(), app: app.into(), pid, text, ..Default::default() })
    };
    log.lines().filter(|l| l.contains("UIKitApplication:")).filter_map(one).collect()
}

/// A log's local time with its parts of a second
fn unix(when: &str) -> Option<f64> {
    let part = when.rsplit_once('.').and_then(|(_, f)| format!("0.{f}").parse::<f64>().ok()).unwrap_or(0.0);
    crate::xctest::writer::parse_local(when).map(|t| t + part)
}

fn requests(inst: &Instance) -> Vec<Event> {
    crate::net::entries(inst).iter().filter(|e| !e.pending).map(|e| Event { ts: e.end_ts(), kind: "request".into(), app: e.app.clone(), pid: e.pid, text: Some(e.line()), ..Default::default() }).collect()
}

impl Event {
    /// One line: `22:41:03 alert "Delete?" "This cannot be undone." [Cancel] [Delete] com.example.app`
    pub fn line(&self) -> String {
        let mut s = format!("{} {}", crate::capture::local_time(self.ts).split(' ').nth(1).unwrap_or(""), self.kind);
        let quote = |t: &String| format!(" {}", crate::ax::quote(t));
        match self.kind.as_str() {
            "exit" => s += &self.text.as_ref().map_or(String::new(), |t| format!(" ({t})")),
            "request" => s += &self.text.as_ref().map_or(String::new(), |t| format!(" {t}")),
            _ => s += &[&self.title, &self.text].into_iter().flatten().map(quote).collect::<String>(),
        }
        s += &self.buttons.iter().map(|b| format!(" [{b}]")).collect::<String>();
        if let (None, Some(c)) = (&self.title, &self.class) {
            s += &format!(" {c}");
        }
        if self.sheet {
            s += " (sheet)";
        }
        if let Some(ms) = self.ms {
            s += &format!(" (for {:.1} s)", ms / 1000.0);
        }
        if self.gone {
            s += " gone";
        }
        format!("{s} {}", self.from.as_ref().unwrap_or(&self.app))
    }
}

impl Events {
    pub fn text(&self) -> String {
        let mut s = String::new();
        if self.left_out > 0 {
            s += &format!("({} older ones left out)\n", self.left_out);
        }
        for e in &self.events {
            s += &(e.line() + "\n");
        }
        if self.events.is_empty() {
            s += "nothing happened\n";
        }
        s + &format!("next: since={}\n", self.next)
    }
}

/// `x86sim events [--since 30s|NEXT] [--kinds screen,alert,...] [--wait S] [--json]`
pub fn cli(inst: &Instance, mut args: Vec<String>) -> Result<()> {
    let json = args.iter().position(|a| a == "--json").map(|i| args.remove(i)).is_some();
    let mut opt = |o: &str| args.iter().position(|a| a == o).map(|i| args.drain(i..(i + 2).min(args.len())).nth(1).unwrap_or_default());
    let (since, kinds, wait) = (opt("--since"), opt("--kinds"), opt("--wait"));
    if !args.is_empty() {
        return Err(crate::exit::fail(2, "usage: x86sim events [--since 30s|NEXT] [--kinds KIND,...] [--wait SECONDS] [--json]"));
    }
    let kinds: Vec<String> = kinds.iter().flat_map(|k| k.split(',')).map(|k| k.trim().to_string()).collect();
    let wait = wait.map(|w| w.parse::<f64>()).transpose()?.unwrap_or(0.0).clamp(0.0, 600.0);
    let e = events(inst, &Query::of(since.as_deref().unwrap_or(""), &kinds)?, Duration::from_secs_f64(wait));
    if json {
        crate::json::print(&e)?;
    } else {
        print!("{}", e.text());
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn apps_from_launchds_log() {
        let log = "2026-12-31 18:24:35.736717 (user/0/UIKitApplication:com.apple.Spotlight[604e][rb-legacy] [1728]) <Notice>: job state = running\n\
                   2026-12-31 18:24:35.737019 (user/0/UIKitApplication:com.apple.Spotlight[604e][rb-legacy] [1728]) <Notice>: Successfully spawned Spotlight[1728] because launch job demand\n\
                   2026-12-31 18:24:40.5 (user/0/com.apple.searchd [99]) <Notice>: exited due to SIGKILL\n\
                   2026-12-31 18:24:41.25 (user/0/UIKitApplication:com.apple.Spotlight[604e][rb-legacy] [1728]) <Notice>: exited due to SIGSEGV | sent by exc handler[1728], ran for 5513ms\n";
        let v = apps(log);
        assert_eq!(v.iter().map(|e| (e.kind.as_str(), e.app.as_str(), e.pid, e.text.as_deref())).collect::<Vec<_>>(), [("launch", "com.apple.Spotlight", 1728, None), ("exit", "com.apple.Spotlight", 1728, Some("SIGSEGV | sent by exc handler[1728]"))]);
        assert!((v[1].ts - v[0].ts - 5.512981).abs() < 1e-3);
    }

    #[test]
    fn lines_for_people() {
        let e: Event = serde_json::from_str(r#"{"ts": 0, "kind": "alert", "app": "a.b", "pid": 1, "title": "Delete?", "text": "No undo.", "buttons": ["Cancel", "Delete"]}"#).unwrap();
        assert!(e.line().ends_with("alert \"Delete?\" \"No undo.\" [Cancel] [Delete] a.b"), "{}", e.line());
        let e = Event { kind: "toast".into(), text: Some("Saved".into()), ms: Some(1900.0), app: "a.b".into(), ..Default::default() };
        assert!(e.line().ends_with("toast \"Saved\" (for 1.9 s) a.b"), "{}", e.line());
    }

    #[test]
    fn since_is_a_time_back_or_a_next() {
        let at = |s: &str| Query::of(s, &[]).unwrap().after;
        assert!((crate::now() - at("") - 60.0).abs() < 1.0 && (crate::now() - at("5m") - 300.0).abs() < 1.0 && (crate::now() - at("30") - 30.0).abs() < 1.0);
        assert_eq!(at("1798784102.250000"), 1798784102.25);
        assert!(Query::of("soon", &[]).is_err() && Query::of("", &["toasts".into()]).is_err());
    }
}
