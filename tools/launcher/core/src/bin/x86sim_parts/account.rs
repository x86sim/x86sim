//! x86sim account: the Apple Account sign-in for Xcode downloads and signing. No MCP tool:
//! agents never get the user's credentials. The logic is x86sim_core::account, shared with the launcher's Settings.
use super::args::{flag as take_flag, opt as take_opt};
use std::io::{BufRead, IsTerminal, Write};
use std::path::PathBuf;
use std::process::ExitCode;
use x86sim_core::account::{self, Ask, CodeAnswer, CodePrompt};

const USAGE: &str = "usage: x86sim account <command> [args]

  status [--json] [--offline]
                       the Apple ID signed in, what it can do (developer downloads, signing with xtool) and when it
                       has to sign in again; asks Apple whether the session still works (--offline: don't)
  login [APPLE_ID] [--signing-only] [--password-file FILE]
                       sign in: Apple ID, password (asked without echo; never stored) and a two-factor code (from
                       your trusted devices, or type `sms` for a text message). The session goes into the Secret
                       Service keyring (else a 0600 file in ~/.config/x86sim). xtool is signed in with the same password
                       too (device builds, installs: x86sim dev device / ship), once; an xtool already signed in
                       with this Apple ID is kept. --signing-only: only xtool's sign-in.
                       Two-factor codes are read from the terminal, or from stdin when it is not one.
  agree [--yes]        Apple's SDK terms (Xcode and its SDKs only on Apple-branded computers): shown, and agreed to once
                       (--yes, or X86SIM_ACCEPT_APPLE_TERMS=1, without asking). login and download-xcode need it, and
                       ask for it at a terminal
  logout [--keep-signing]
                       forget the session; xtool's sign-in too unless --keep-signing
  download-xcode [VERSION] [--list] [--dir DIR] [--no-setup] [--no-devicetypes] [--update-devicetypes] [--delete-xip]
                 [--password-file FILE]
                       download Xcode.xip (default: the dev toolchain's Xcode, its newest release; VERSION: 27.2,
                       27, \"27.3 beta 2\") into DIR (default: your download folder; resumes a .part), check Apple's
                       signature and checksums, then build the dev SDK from it (x86sim dev setup sdk --xip), take
                       its 3D device models (the iPhone Duo's, for the 3D phone; kept in ~/.local/share/x86sim) and
                       compare its device types with x86Sim's (--update-devicetypes writes cli/lib). The .xip is kept
                       unless --delete-xip. --list: the Xcode releases this account can download. Not signed in, or
                       Apple ended the sign-in (after about a day): it signs in first (as login; at a terminal, or
                       with --password-file).
  verify-xip FILE      check a .xip's signature (Apple's certificate chain) and checksums";

/// Reads a line from the terminal (or stdin when there is none), without echo when `secret`
fn read_line(prompt: &str, secret: bool) -> anyhow::Result<String> {
    eprint!("{prompt}");
    let _ = std::io::stderr().flush();
    let tty = std::fs::OpenOptions::new().read(true).write(true).open("/dev/tty").ok().filter(|_| std::io::stdin().is_terminal());
    let mut line = String::new();
    if let Some(t) = tty {
        use std::os::fd::AsRawFd;
        let fd = t.as_raw_fd();
        let mut old: libc::termios = unsafe { std::mem::zeroed() };
        let have = unsafe { libc::tcgetattr(fd, &mut old) } == 0;
        if secret && have {
            let mut n = old;
            n.c_lflag &= !libc::ECHO;
            unsafe { libc::tcsetattr(fd, libc::TCSANOW, &n) };
        }
        let r = std::io::BufReader::new(&t).read_line(&mut line);
        if secret && have {
            unsafe { libc::tcsetattr(fd, libc::TCSANOW, &old) };
            eprintln!();
        }
        r?;
    } else {
        let n = std::io::stdin().lock().read_line(&mut line)?;
        anyhow::ensure!(n > 0, "no input (stdin closed)");
    }
    Ok(line.trim_end_matches(['\n', '\r']).to_string())
}

struct Term;

impl Ask for Term {
    fn say(&mut self, line: &str) {
        println!("{line}");
    }
    fn code(&mut self, p: &CodePrompt) -> anyhow::Result<CodeAnswer> {
        if p.retry {
            println!("Apple didn't take that code: try again");
        }
        let what = match p.sent.as_str() {
            "sms" => format!("the {}-digit code texted to {}", p.length, p.sms_to),
            "xtool" => "xtool's sign-in: the code Apple shows on your trusted devices".to_string(),
            _ => format!("the {}-digit code shown on your trusted Apple devices", p.length),
        };
        if p.sent == "device" && !p.phones.is_empty() {
            println!("(no device? type sms for a text message{})", if p.phones.len() > 1 { ", or sms N for number N" } else { "" });
            if p.phones.len() > 1 {
                for (i, ph) in p.phones.iter().enumerate() {
                    println!("  {}. {}", i + 1, ph.number);
                }
            }
        }
        let (tx, rx) = std::sync::mpsc::channel();
        let prompt = format!("Enter {what}: ");
        std::thread::spawn(move || {
            let _ = tx.send(read_line(&prompt, false));
        });
        let l = rx.recv_timeout(account::CODE_TIMEOUT).map_err(|_| anyhow::anyhow!("no two-factor code within {} minutes: sign in again", account::CODE_TIMEOUT.as_secs() / 60))??;
        let l = l.trim();
        if let Some(rest) = l.strip_prefix("sms") {
            let i: usize = rest.trim().parse().unwrap_or(1);
            let ph = p.phones.get(i.saturating_sub(1)).or(p.phones.first()).ok_or_else(|| anyhow::anyhow!("no trusted phone number on this account"))?;
            return Ok(CodeAnswer::Sms(ph.id));
        }
        Ok(CodeAnswer::Code(l.to_string()))
    }
    fn choose(&mut self, title: &str, options: &[String]) -> anyhow::Result<usize> {
        println!("{title}:");
        for (i, o) in options.iter().enumerate() {
            println!("  {}. {o}", i + 1);
        }
        let l = read_line("Choice: ", false)?;
        Ok(l.trim().parse::<usize>().unwrap_or(1).saturating_sub(1).min(options.len().saturating_sub(1)))
    }
}

/// Apple's SDK terms, shown; agreed to with `yes`, else asked (a terminal: y). Returns whether they are agreed to.
fn agree(yes: bool) -> anyhow::Result<bool> {
    if let Some(t) = account::terms_accepted() {
        println!("Apple's SDK terms: agreed to on {}", account::date(t));
        return Ok(true);
    }
    println!("{}\n{}", account::TERMS, account::TERMS_URL);
    let ok = yes || std::env::var(account::TERMS_ENV).is_ok_and(|v| v.trim() == "1") || {
        std::io::stdin().is_terminal() && matches!(read_line("Do you agree? [y/N] ", false)?.trim().to_lowercase().as_str(), "y" | "yes")
    };
    if ok {
        account::accept_terms()?;
        println!("agreed");
    } else {
        eprintln!("not agreed: nothing is signed in or downloaded (x86sim account agree --yes, or {}=1)", account::TERMS_ENV);
    }
    Ok(ok)
}

/// Before a sign-in or a download: the terms agreed to already, or (a terminal or the variable) asked for now
fn terms_first() -> anyhow::Result<bool> {
    if account::terms_accepted().is_some() {
        return Ok(true);
    }
    if !std::io::stdin().is_terminal() && !std::env::var(account::TERMS_ENV).is_ok_and(|v| v.trim() == "1") {
        eprintln!("{}", account::TermsNotAccepted);
        return Ok(false);
    }
    agree(false)
}

/// The Apple ID (given, else asked; `default` offered) and the password (a file's first line, else asked)
fn credentials(id: Option<String>, pwfile: Option<String>) -> anyhow::Result<(String, String)> {
    let id = match id.filter(|a| !a.trim().is_empty()) {
        Some(a) => a,
        None => read_line("Apple ID: ", false)?,
    };
    let pw = match pwfile {
        // a file the caller made (a secret store's one-use file): its first line
        Some(f) => std::fs::read_to_string(&f)?.lines().next().unwrap_or("").to_string(),
        None => read_line(&format!("Password for {}: ", id.trim()), true)?,
    };
    Ok((id, pw))
}

/// The Apple Account sign-in (and xtool's, with the same password), at the terminal
fn sign_in(id: Option<String>, pwfile: Option<String>) -> anyhow::Result<account::Status> {
    let (id, mut pw) = credentials(id, pwfile)?;
    println!("Signing: xtool gets the same password once, for its own sign-in with Apple (it talks to Apple's developer services as a Mac would, using a third-party anisette service for the device identity; the password goes only to Apple)");
    account::login(&id, &mut pw, true, &mut Term)
}

fn print_status(s: &account::Status) {
    if !s.signed_in {
        println!("Apple Account: not signed in (x86sim account login)");
    } else {
        println!("Apple Account: {}", s.apple_id);
        println!("  signed in:    {} (session kept in the {})", s.signed_in_on, if s.store == "keyring" { "Secret Service keyring" } else { "0600 file in ~/.config/x86sim" });
        if let Some(ok) = s.session_ok {
            println!("  session:      {}", if ok { "works" } else { "expired" });
        }
        if !s.trusted_until.is_empty() {
            println!("  two-factor:   not asked again until {}", s.trusted_until);
        }
    }
    println!("  Apple's terms: {}", if s.terms_accepted.is_empty() { "not agreed to (x86sim account agree)".to_string() } else { format!("agreed to on {}", s.terms_accepted) });
    println!("  downloads:    {}", s.downloads);
    println!("  signing:      {}", s.signing);
    println!("  sign in again: {}", s.renew);
}

pub fn main(mut args: Vec<String>) -> ExitCode {
    if args.is_empty() || matches!(args[0].as_str(), "help" | "-h" | "--help") {
        println!("{USAGE}");
        return if args.is_empty() { ExitCode::from(2) } else { ExitCode::SUCCESS };
    }
    let cmd = args.remove(0);
    match run(&cmd, args) {
        Ok(c) => c,
        Err(e) => {
            eprintln!("x86sim account {cmd}: {e:#}");
            ExitCode::from(1)
        }
    }
}

fn run(cmd: &str, mut args: Vec<String>) -> anyhow::Result<ExitCode> {
    match cmd {
        "status" => {
            let json = take_flag(&mut args, "--json");
            let offline = take_flag(&mut args, "--offline");
            let s = account::status(!offline)?;
            if json {
                x86sim_core::json::print(&s)?;
            } else {
                print_status(&s);
            }
            Ok(ExitCode::from(if s.signed_in && s.session_ok != Some(false) { 0 } else { 1 }))
        }
        "agree" => {
            let yes = take_flag(&mut args, "--yes");
            Ok(if agree(yes)? { ExitCode::SUCCESS } else { ExitCode::from(1) })
        }
        "login" => {
            // signing (xtool) always comes with the sign-in; --signing is still taken (older scripts pass it)
            let _ = take_flag(&mut args, "--signing");
            let signing_only = take_flag(&mut args, "--signing-only");
            if take_flag(&mut args, "--renew") || take_flag(&mut args, "--no-renew") {
                eprintln!("note: --renew is gone: the password is never kept, a download signs in again when it needs to");
            }
            let pwfile = take_opt(&mut args, "--password-file");
            let id = args.first().filter(|a| !a.starts_with('-')).cloned();
            if !terms_first()? {
                return Ok(ExitCode::from(1));
            }
            if signing_only {
                let (id, mut pw) = credentials(id, pwfile)?;
                account::login_signing(&id, &mut pw, &mut Term)?;
                return Ok(ExitCode::SUCCESS);
            }
            print_status(&sign_in(id, pwfile)?);
            Ok(ExitCode::SUCCESS)
        }
        "logout" => {
            let keep = take_flag(&mut args, "--keep-signing");
            let had = account::logout()?;
            println!("{}", if had { "signed out" } else { "was not signed in" });
            if !keep && account::xtool_status().is_some() {
                let mut c = x86sim_core::dev::command(x86sim_core::dev::which("xtool").unwrap_or_else(|| PathBuf::from("xtool")));
                c.args(["auth", "logout"]);
                let ok = c.status().map(|s| s.success()).unwrap_or(false);
                println!("{}", if ok { "xtool signed out" } else { "xtool's sign-out failed (xtool auth logout)" });
            }
            Ok(ExitCode::SUCCESS)
        }
        "download-xcode" | "xcode" => {
            if take_flag(&mut args, "--list") {
                for r in account::list_xcodes()? {
                    println!("{:<34} {:>8.2} GB  {}", r.name, r.size as f64 / 1e9, r.path);
                }
                return Ok(ExitCode::SUCCESS);
            }
            let pwfile = take_opt(&mut args, "--password-file");
            let o = account::GetXcode {
                dir: take_opt(&mut args, "--dir").map(PathBuf::from),
                setup_sdk: !take_flag(&mut args, "--no-setup"),
                devicetypes: !take_flag(&mut args, "--no-devicetypes"),
                update_devicetypes: take_flag(&mut args, "--update-devicetypes"),
                delete_xip: take_flag(&mut args, "--delete-xip"),
                version: args.first().filter(|a| !a.starts_with('-')).cloned(),
            };
            if !terms_first()? {
                return Ok(ExitCode::from(1));
            }
            let mut say = |l: &str| println!("{l}");
            let x = match account::get_xcode(&o, &mut say) {
                // not signed in, or Apple ended the sign-in: sign in here (a terminal or a password file), then again
                Err(e) if account::needs_sign_in(&e) && (pwfile.is_some() || std::io::stdin().is_terminal()) => {
                    println!("{e:#}: signing in first");
                    sign_in(account::load_meta().map(|m| m.apple_id), pwfile)?;
                    account::get_xcode(&o, &mut say)?
                }
                r => r?,
            };
            println!("{}", x.display());
            Ok(ExitCode::SUCCESS)
        }
        "verify-xip" => {
            let f = args.first().ok_or_else(|| anyhow::anyhow!("verify-xip FILE"))?;
            account::verify_xip(std::path::Path::new(f), &mut |l: &str| println!("{l}"))?;
            println!("ok: signed by Apple, checksums match");
            Ok(ExitCode::SUCCESS)
        }
        _ => {
            eprintln!("{USAGE}");
            Ok(ExitCode::from(2))
        }
    }
}
