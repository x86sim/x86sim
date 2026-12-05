//! `what [-qs] [file ...]`: the SCCS identification strings ("@(#)...") in files, as macOS's /usr/bin/what prints
//! them. Swift Build reads a tool's version with `/usr/bin/what -q TOOL` (coremlc: CommandLineToolSpec's
//! parseWhatStyleVersionInfo), and Linux has no `what`: the xcodebuild stand-in gives swbuild this one at
//! /usr/bin/what (the namespace it runs Swift Build in, xcodebuild/helpers.rs). An x86Sim tool wrapper (`exec x86sim tool
//! NAME`) answers with the string of the Apple tool it stands in for.
use anyhow::Result;
use std::ffi::OsString;
use std::io::Read;

/// The identification strings of the Apple tools x86Sim stands in for, by tool name
const TOOLS: &[(&str, &str)] = &[("coremlc", "PROGRAM:coremlcompiler  PROJECT:CoreML-3600.25.1")];

/// The "@(#)" strings in `b`, each up to a NUL, newline, '"', '>' or '\\'
fn strings(b: &[u8]) -> Vec<String> {
    let mut out = vec![];
    let mut i = 0;
    while let Some(k) = b[i..].windows(4).position(|w| w == b"@(#)") {
        let start = i + k + 4;
        let end = b[start..].iter().position(|c| matches!(c, 0 | b'\n' | b'"' | b'>' | b'\\')).map_or(b.len(), |e| start + e);
        out.push(String::from_utf8_lossy(&b[start..end]).into_owned());
        i = end;
        if i + 4 > b.len() {
            break;
        }
    }
    out
}

/// A tool wrapper's stand-in string ("#!/bin/sh\nexec \".../x86sim\" tool NAME \"$@\"")
fn wrapper_string(b: &[u8]) -> Option<String> {
    let s = std::str::from_utf8(b).ok()?;
    let line = s.strip_prefix("#!/bin/sh\n")?.lines().next()?;
    let name = line.split("\" tool ").nth(1)?.split(' ').next()?;
    TOOLS.iter().find(|(n, _)| *n == name).map(|(_, v)| v.to_string())
}

pub fn run(argv: Vec<OsString>) -> Result<i32> {
    let args = super::tools::strings(argv);
    let (mut quiet, mut single, mut files) = (false, false, vec![]);
    for a in &args {
        match a.as_str() {
            "-q" => quiet = true,
            "-s" => single = true,
            "-qs" | "-sq" => (quiet, single) = (true, true),
            _ => files.push(a.clone()),
        }
    }
    let mut found = false;
    let mut show = |name: Option<&str>, b: &[u8]| {
        let mut ss = wrapper_string(b).map(|s| vec![s]).unwrap_or_else(|| strings(b));
        if single {
            ss.truncate(1);
        }
        if !quiet {
            if let Some(n) = name {
                println!("{n}:");
            }
        }
        for s in ss {
            found = true;
            println!("{}{s}", if quiet { "" } else { "\t" });
        }
    };
    if files.is_empty() {
        let mut b = vec![];
        std::io::stdin().read_to_end(&mut b)?;
        show(None, &b);
    }
    for f in &files {
        match std::fs::read(f) {
            Ok(b) => show(Some(f), &b),
            Err(e) => eprintln!("what: {f}: {e}"),
        }
    }
    Ok(if found { 0 } else { 1 })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_identification_strings() {
        assert_eq!(strings(b"x@(#)PROGRAM:true  PROJECT:shell_cmds-334\0y@(#)two\"z"), vec!["PROGRAM:true  PROJECT:shell_cmds-334", "two"]);
        assert!(strings(b"nothing here").is_empty());
    }

    #[test]
    fn wrapper_answers_for_its_tool() {
        let w = super::super::tools::wrapper("coremlc");
        assert_eq!(wrapper_string(w.as_bytes()).as_deref(), Some("PROGRAM:coremlcompiler  PROJECT:CoreML-3600.25.1"));
        assert_eq!(wrapper_string(super::super::tools::wrapper("momc").as_bytes()), None);
    }
}
