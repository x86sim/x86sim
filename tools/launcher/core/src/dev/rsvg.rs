//! `rsvg-convert` (`x86sim tool rsvg-convert`): librsvg's rsvg-convert where the host has one, else an SVG as a PNG
//! sized as librsvg's sizes it, drawn by resvg (pure Rust: nothing for the AppImage to carry). AssetKit's actool
//! (tools/dev/actool) rasterises a catalog's SVG images with `rsvg-convert --format=png --width=W --height=H` found
//! on PATH, the SVG on stdin and the PNG read from stdout; on a host without librsvg's tools (librsvg2-tools,
//! librsvg2-bin) no catalog with an SVG compiled.
//! - Which one runs ([`which`]): X86SIM_RSVG_CONVERT's choice (builtin, system, or a program's path), else the first
//!   rsvg-convert on PATH that is not x86Sim's (one of our wrappers, or this program), handed the call as it came
//!   (exec: the same arguments, stdin, stdout and stderr, its exit status); else resvg. A hand-over sets
//!   X86SIM_RSVG_CONVERT_HANDOVER, and a run that finds it set hands over to nothing, so a wrapper that slips past
//!   the check cannot loop.
//! - Every program that runs actool calls [`on_path`]: when its PATH has no rsvg-convert, this one's wrapper dir
//!   (shims/actool) goes at its end; with X86SIM_RSVG_CONVERT set, first, so the setting decides for actool too.
//! - resvg takes rsvg-convert's size options (-w, -h, -z, -x, -y, -a; lengths in px, in, cm, mm, pt or pc at 96 dpi),
//!   -f png, -o FILE, one SVG or SVGZ file or stdin, and writes an RGBA PNG. Any other option is an error naming it.
use anyhow::{bail, Context, Result};
use std::ffi::OsString;
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::process::Command;

/// The setting: builtin (resvg), system (librsvg's: an error when there is none), or the path of an rsvg-convert
const SETTING: &str = "X86SIM_RSVG_CONVERT";
/// Set for the rsvg-convert a run hands over to (internal): it, or a wrapper of ours it runs, hands over no further
const HANDOVER: &str = "X86SIM_RSVG_CONVERT_HANDOVER";

/// The rsvg-convert that runs
#[derive(Debug, PartialEq)]
pub enum Which {
    /// x86Sim's (resvg)
    Builtin,
    /// another program (librsvg's), handed the call
    System(PathBuf),
}

/// Which rsvg-convert runs on PATH with SETTING (X86SIM_RSVG_CONVERT's value); HANDED: within a hand-over (only
/// x86Sim's may run then, else it is a loop). An error for a setting it cannot follow
pub fn which(path: &std::ffi::OsStr, setting: Option<&str>, handed: bool) -> Result<Which> {
    let looped = || anyhow::anyhow!("{SETTING}: the rsvg-convert it ran runs x86Sim's again");
    match setting.unwrap_or("") {
        "" if handed => Ok(Which::Builtin),
        "" => Ok(system(path).map_or(Which::Builtin, Which::System)),
        "builtin" => Ok(Which::Builtin),
        "system" if handed => Err(looped()),
        "system" => system(path).map(Which::System).with_context(|| {
            format!("{SETTING}=system: no rsvg-convert on PATH but x86Sim's (librsvg's tools have one: librsvg2-tools, librsvg2-bin)")
        }),
        p if p.contains('/') => {
            let p = Path::new(p);
            if ours(p) {
                Ok(Which::Builtin)
            } else if handed {
                Err(looped())
            } else if super::xcrun::command_v(&p.to_string_lossy()).is_none() {
                bail!("{SETTING}={}: not an executable file", p.display())
            } else {
                Ok(Which::System(p.to_path_buf()))
            }
        }
        v => bail!("{SETTING}={v}: builtin, system or the path of an rsvg-convert"),
    }
}

/// The first rsvg-convert on PATH that is not x86Sim's
fn system(path: &std::ffi::OsStr) -> Option<PathBuf> {
    std::env::split_paths(path)
        .filter(|d| !d.as_os_str().is_empty())
        .map(|d| d.join("rsvg-convert"))
        .find(|p| super::xcrun::command_v(&p.to_string_lossy()).is_some() && !ours(p))
}

/// Whether P is x86Sim's rsvg-convert: a wrapper that runs `x86sim tool rsvg-convert` (any x86sim's), or this
/// program or the AppImage it runs from under another name
fn ours(p: &Path) -> bool {
    let mut head = vec![];
    if std::fs::File::open(p).and_then(|f| f.take(8192).read_to_end(&mut head)).is_ok() && super::tools::wrapper_tool(&head) == Some("rsvg-convert") {
        return true;
    }
    let me = [std::env::current_exe().ok(), Some(crate::aot::bin()), Some(super::tools::exe()), std::env::var_os("APPIMAGE").map(PathBuf::from)];
    let real = std::fs::canonicalize(p).ok();
    real.is_some() && me.into_iter().flatten().any(|m| std::fs::canonicalize(m).ok() == real)
}

/// What `x86sim dev status` says of it: (state, detail, fix)
pub fn status() -> (&'static str, String, String) {
    let setting = std::env::var(SETTING).ok().filter(|s| !s.is_empty());
    let by = setting.as_ref().map(|s| format!(" ({SETTING}={s})")).unwrap_or_default();
    match which(&std::env::var_os("PATH").unwrap_or_default(), setting.as_deref(), false) {
        Ok(Which::System(p)) => ("ok", format!("{}{by}: SVG images in asset catalogs", p.display()), String::new()),
        Ok(Which::Builtin) if setting.is_some() => ("ok", format!("x86Sim's (resvg){by}: SVG images in asset catalogs"), String::new()),
        Ok(Which::Builtin) => ("ok", "x86Sim's (resvg), no other on PATH: SVG images in asset catalogs".into(), String::new()),
        Err(e) => ("warn", format!("{e:#}"), format!("install librsvg's tools, or unset {SETTING}")),
    }
}

#[derive(clap::Parser, Debug)]
#[command(
    name = "rsvg-convert",
    about = "SVG to PNG: librsvg's rsvg-convert's size options, drawn with resvg (x86Sim's)",
    version = "(x86Sim's, resvg)",
    disable_help_flag = true,
    disable_version_flag = true
)]
struct Args {
    /// the output format: png only (librsvg's tools write PDF, PostScript and SVG)
    #[arg(short = 'f', long, value_name = "FORMAT", default_value = "png")]
    format: String,
    /// the width in pixels, or a length with a unit [default: the SVG's]
    #[arg(short = 'w', long, value_name = "LENGTH", value_parser = length)]
    width: Option<f64>,
    /// the height in pixels, or a length with a unit [default: the SVG's]
    #[arg(short = 'h', long, value_name = "LENGTH", value_parser = length)]
    height: Option<f64>,
    /// the zoom factor
    #[arg(short = 'z', long, value_name = "FACTOR", value_parser = factor, default_value = "1")]
    zoom: f64,
    /// the horizontal zoom factor [default: --zoom's]
    #[arg(short = 'x', long, value_name = "FACTOR", value_parser = factor)]
    x_zoom: Option<f64>,
    /// the vertical zoom factor [default: --zoom's]
    #[arg(short = 'y', long, value_name = "FACTOR", value_parser = factor)]
    y_zoom: Option<f64>,
    /// fit into --width and --height with the SVG's aspect ratio (else the image fills both)
    #[arg(short = 'a', long)]
    keep_aspect_ratio: bool,
    /// the PNG file [default: stdout]
    #[arg(short = 'o', long, value_name = "FILE")]
    output: Option<PathBuf>,
    #[arg(short = '?', long, action = clap::ArgAction::Help, help = "print this help")]
    help: Option<bool>,
    #[arg(short = 'v', long, action = clap::ArgAction::Version, help = "print the version")]
    version: Option<bool>,
    /// the SVG (none, or "-": stdin)
    #[arg(value_name = "FILE")]
    files: Vec<PathBuf>,
}

/// A length option's pixels: a number, or a number with a CSS unit (as librsvg reads them, at 96 dpi)
fn length(s: &str) -> Result<f64, String> {
    let t = s.trim();
    let (num, per) = ["px", "in", "cm", "mm", "pt", "pc"]
        .iter()
        .zip([1.0, 96.0, 96.0 / 2.54, 96.0 / 25.4, 96.0 / 72.0, 16.0])
        .find_map(|(u, k)| t.strip_suffix(u).map(|n| (n, k)))
        .unwrap_or((t, 1.0));
    match num.trim().parse::<f64>() {
        Ok(v) if v.is_finite() && v > 0.0 => Ok(v * per),
        _ => Err(format!("'{s}' is not a positive length (pixels, or px, in, cm, mm, pt, pc)")),
    }
}

fn factor(s: &str) -> Result<f64, String> {
    match s.trim().parse::<f64>() {
        Ok(v) if v.is_finite() && v > 0.0 => Ok(v),
        _ => Err(format!("'{s}' is not a positive number")),
    }
}

/// librsvg's limit (cairo's image surfaces), in each dimension
const MAX_SIDE: f64 = 32767.0;

/// The image size rsvg-convert gives a document of size NATURAL (its ResizeStrategy), whole pixels rounded up: both
/// --width and --height fill that size (or fit in it, -a); one of them scales the other side alike; with a zoom they
/// cap the zoomed size
fn output_size(natural: (f64, f64), a: &Args) -> Result<(u32, u32)> {
    let (w, h) = natural;
    anyhow::ensure!(w > 0.0 && h > 0.0, "the SVG has no size ({w} x {h})");
    let (zx, zy) = (a.x_zoom.unwrap_or(a.zoom), a.y_zoom.unwrap_or(a.zoom));
    let zoomed = zx != 1.0 || zy != 1.0;
    // the largest size with the aspect ratio of (sw, sh) that fits in (fw, fh)
    let fit = |(sw, sh): (f64, f64), fw: f64, fh: f64| {
        let k = (fw / sw).min(fh / sh);
        (sw * k, sh * k)
    };
    let (ow, oh) = match (a.width, a.height) {
        (None, None) => (w * zx, h * zy),
        (Some(fw), Some(fh)) if !zoomed => {
            if a.keep_aspect_ratio {
                fit((w, h), fw, fh)
            } else {
                (fw, fh)
            }
        }
        (Some(fw), None) if !zoomed => (fw, h * fw / w),
        (None, Some(fh)) if !zoomed => (w * fh / h, fh),
        (mw, mh) => {
            let (sw, sh) = (w * zx, h * zy);
            match (mw, mh) {
                (Some(mw), Some(mh)) if sw > mw || sh > mh => {
                    if a.keep_aspect_ratio {
                        fit((sw, sh), mw, mh)
                    } else {
                        (mw, mh)
                    }
                }
                (Some(mw), None) if sw > mw => (mw, sh * mw / sw),
                (None, Some(mh)) if sh > mh => (sw * mh / sh, mh),
                _ => (sw, sh),
            }
        }
    };
    let (ow, oh) = (ow.ceil(), oh.ceil());
    if !(ow <= MAX_SIDE && oh <= MAX_SIDE) {
        bail!("the image would be larger than 32767 pixels on a side ({ow} x {oh}); give a size with --width or --height");
    }
    Ok((ow.max(1.0) as u32, oh.max(1.0) as u32))
}

/// SVG (or SVGZ) bytes as a PNG of the size the options give: resources_dir, the dir that relative image references
/// are read from (the file's; none for stdin)
fn render(svg: &[u8], resources_dir: Option<PathBuf>, a: &Args) -> Result<Vec<u8>> {
    use resvg::{tiny_skia, usvg};
    let fonts = usvg::FontdbResolver::system();
    let mut resolvers = usvg::Resolvers { font: &fonts, ..usvg::Resolvers::default() };
    if resources_dir.is_none() {
        // librsvg reads no other file for a document without a base file
        resolvers.image_href.resolve_string = Box::new(|_, _, _| None);
    }
    let opt = usvg::Options { resources_dir, ..usvg::Options::default() };
    let tree = usvg::Tree::from_data(svg, &opt, &resolvers).map_err(|e| anyhow::anyhow!("cannot read the SVG: {e}"))?;
    let natural = (tree.size().width() as f64, tree.size().height() as f64);
    let (w, h) = output_size(natural, a)?;
    let mut pixmap = tiny_skia::Pixmap::new(w, h).with_context(|| format!("cannot make a {w} x {h} image"))?;
    let scale = tiny_skia::Transform::from_scale((w as f64 / natural.0) as f32, (h as f64 / natural.1) as f32);
    resvg::render(&tree, scale, &mut pixmap.as_mut());
    pixmap.encode_png().context("encoding the PNG")
}

/// `x86sim tool rsvg-convert ARGS`
pub fn run(argv: Vec<OsString>) -> Result<i32> {
    let setting = std::env::var(SETTING).ok();
    if let Which::System(p) = which(&std::env::var_os("PATH").unwrap_or_default(), setting.as_deref(), std::env::var_os(HANDOVER).is_some())? {
        use std::os::unix::process::CommandExt;
        let e = Command::new(&p).args(&argv).env(HANDOVER, "1").exec();
        bail!("{}: {e}", p.display());
    }
    builtin(argv)
}

/// x86Sim's rsvg-convert (resvg) on ARGV
fn builtin(argv: Vec<OsString>) -> Result<i32> {
    let a: Args = match crate::exit::parse("rsvg-convert", &super::tools::strings(argv)) {
        Ok(a) => a,
        // --help, --version: their text here (`x86sim tool` would print only the tool's name for an Exit with status 0)
        Err(e) if crate::exit::code(&e) == 0 => {
            println!("{e}");
            return Ok(0);
        }
        Err(e) => return Err(e),
    };
    if !a.format.eq_ignore_ascii_case("png") {
        return Err(crate::exit::fail(2, format!("--format {}: x86Sim's rsvg-convert writes PNG only (librsvg's tools write the others)", a.format)));
    }
    let (svg, dir) = match a.files.as_slice() {
        [] => (stdin()?, None),
        [f] if f.as_os_str() == "-" => (stdin()?, None),
        [f] => (std::fs::read(f).with_context(|| format!("reading {}", f.display()))?, f.canonicalize().ok().and_then(|p| Some(p.parent()?.to_path_buf()))),
        _ => bail!("one SVG at a time: librsvg's rsvg-convert takes several only for PDF and PostScript output"),
    };
    let png = render(&svg, dir, &a)?;
    match &a.output {
        Some(o) => std::fs::write(o, &png).with_context(|| format!("writing {}", o.display()))?,
        None => std::io::stdout().lock().write_all(&png).context("writing the PNG to stdout")?,
    }
    Ok(0)
}

fn stdin() -> Result<Vec<u8>> {
    let mut b = vec![];
    std::io::stdin().read_to_end(&mut b).context("reading the SVG from stdin")?;
    Ok(b)
}

/// Gives C (a program that runs AssetKit's actool) x86Sim's rsvg-convert at the end of its PATH when there is none on
/// it (actool rasterises SVG images with the rsvg-convert on PATH, librsvg's where the host has it), or first when
/// X86SIM_RSVG_CONVERT chooses one
pub fn on_path(c: &mut Command) -> &mut Command {
    let first = std::env::var_os(SETTING).is_some_and(|s| !s.is_empty());
    path_end(c, first, || {
        use super::tools::{dirs, write_wrapper, Place};
        let d = dirs(Place::Shims("actool")).into_iter().next()?;
        // (a build's actool runs at once may all write it: one that fails finds another's)
        let _ = write_wrapper(&d, "rsvg-convert");
        d.join("rsvg-convert").is_file().then_some(d)
    })
}

/// C's PATH with DIR (the wrapper's, written when missing) at its end, unless an rsvg-convert is on it; FIRST: at its
/// start, always
fn path_end(c: &mut Command, first: bool, dir: impl FnOnce() -> Option<PathBuf>) -> &mut Command {
    let path = match c.get_envs().find(|(k, _)| *k == "PATH") {
        Some((_, v)) => v.map(OsString::from),
        None => std::env::var_os("PATH"),
    }
    // (execvp's search path when there is no PATH)
    .unwrap_or_else(|| "/usr/bin:/bin".into());
    let has = std::env::split_paths(&path).filter(|d| !d.as_os_str().is_empty()).any(|d| super::xcrun::command_v(&d.join("rsvg-convert").to_string_lossy()).is_some());
    if has && !first {
        return c;
    }
    let Some(d) = dir() else { return c };
    let p = if first { std::env::join_paths(std::iter::once(d).chain(std::env::split_paths(&path))) } else { std::env::join_paths(std::env::split_paths(&path).chain([d])) };
    if let Ok(p) = p {
        c.env("PATH", p);
    }
    c
}

#[cfg(test)]
mod tests {
    use super::*;

    fn args(a: &[&str]) -> Result<Args> {
        crate::exit::parse("rsvg-convert", &a.iter().map(|s| s.to_string()).collect::<Vec<_>>())
    }

    /// (width, height, RGBA rows) of a PNG
    fn decode(png: &[u8]) -> (u32, u32, Vec<u8>) {
        let mut r = png::Decoder::new(std::io::Cursor::new(png)).read_info().unwrap();
        let mut buf = vec![0; r.output_buffer_size().unwrap()];
        let info = r.next_frame(&mut buf).unwrap();
        assert_eq!((info.color_type, info.bit_depth), (png::ColorType::Rgba, png::BitDepth::Eight));
        buf.truncate(info.buffer_size());
        (info.width, info.height, buf)
    }

    fn pixel(img: &(u32, u32, Vec<u8>), x: u32, y: u32) -> [u8; 4] {
        let i = ((y * img.0 + x) * 4) as usize;
        img.2[i..i + 4].try_into().unwrap()
    }

    /// 10 x 10: the left half opaque red, a half-transparent blue square at the top right, the rest transparent
    const SVG: &str = r##"<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10" viewBox="0 0 10 10"><rect width="5" height="10" fill="#f00"/><rect x="5" width="5" height="5" fill="#00f" fill-opacity="0.5"/></svg>"##;

    #[test]
    fn takes_actools_options() {
        // AssetKit's RsvgConvertRasterizer
        let a = args(&["--format=png", "--width=48", "--height=32"]).unwrap();
        assert_eq!((a.format.as_str(), a.width, a.height, a.files.len()), ("png", Some(48.0), Some(32.0), 0));
        let a = args(&["-f", "png", "-w", "1in", "-h12pt", "-a", "-o", "out.png", "in.svg"]).unwrap();
        assert_eq!((a.width, a.height, a.keep_aspect_ratio), (Some(96.0), Some(16.0), true));
        assert_eq!((a.output.unwrap(), a.files), (PathBuf::from("out.png"), vec![PathBuf::from("in.svg")]));
        let a = args(&["--zoom", "2", "-y", "3", "-"]).unwrap();
        assert_eq!((a.zoom, a.x_zoom, a.y_zoom), (2.0, None, Some(3.0)));
    }

    #[test]
    fn refuses_what_it_does_not_take() {
        for (a, says) in [
            (&["--background-color=white"][..], "--background-color"),
            (&["--dpi-x", "300"][..], "--dpi-x"),
            (&["-b", "red"][..], "-b"),
            (&["--width=0"][..], "positive"),
            (&["--width=50%"][..], "50%"),
            (&["-z", "-1"][..], "-1"),
        ] {
            let e = args(a).unwrap_err();
            assert_eq!(crate::exit::code(&e), 2, "{a:?}");
            assert!(format!("{e:#}").contains(says), "{a:?}: {e:#}");
        }
        let e = builtin(["--format=pdf", "x.svg"].map(OsString::from).to_vec()).unwrap_err();
        assert!(format!("{e:#}").contains("PNG only"), "{e:#}");
        let e = builtin(["a.svg", "b.svg"].map(OsString::from).to_vec()).unwrap_err();
        assert!(format!("{e:#}").contains("one SVG at a time"), "{e:#}");
        // help and version: to stdout, status 0
        assert_eq!(crate::exit::code(&args(&["-?"]).unwrap_err()), 0);
        assert_eq!(crate::exit::code(&args(&["--version"]).unwrap_err()), 0);
    }

    #[test]
    fn sizes_as_rsvg_convert() {
        let size = |n: (f64, f64), a: &[&str]| output_size(n, &args(a).unwrap()).unwrap();
        // both: exactly that size (what actool asks for), even with another aspect ratio
        assert_eq!(size((24.0, 24.0), &["--width=48", "--height=48"]), (48, 48));
        assert_eq!(size((24.0, 24.0), &["-w", "40", "-h", "20"]), (40, 20));
        assert_eq!(size((24.0, 24.0), &["-w", "40", "-h", "20", "-a"]), (20, 20));
        // one: the other side scaled alike, rounded up
        assert_eq!(size((30.0, 20.0), &["-w", "45"]), (45, 30));
        assert_eq!(size((30.0, 20.0), &["-h", "7"]), (11, 7));
        // none: the SVG's size, zoomed
        assert_eq!(size((10.5, 4.0), &[]), (11, 4));
        assert_eq!(size((10.0, 4.0), &["-z", "3", "-x", "2"]), (20, 12));
        // zoom and a size: the size caps the zoomed one
        assert_eq!(size((10.0, 10.0), &["-z", "3", "-w", "20"]), (20, 20));
        assert_eq!(size((10.0, 10.0), &["-z", "3", "-w", "40"]), (30, 30));
        assert_eq!(size((10.0, 20.0), &["-z", "3", "-w", "20", "-h", "20", "-a"]), (10, 20));
        assert!(output_size((0.0, 10.0), &args(&[]).unwrap()).is_err());
        assert!(output_size((10.0, 10.0), &args(&["-z", "4000"]).unwrap()).is_err());
    }

    #[test]
    fn renders_the_asked_size_with_alpha() {
        let img = decode(&render(SVG.as_bytes(), None, &args(&["--format=png", "--width=20", "--height=20"]).unwrap()).unwrap());
        assert_eq!((img.0, img.1), (20, 20));
        assert_eq!(pixel(&img, 2, 10), [255, 0, 0, 255]);
        assert_eq!(pixel(&img, 17, 15), [0, 0, 0, 0]);
        let [r, g, b, a] = pixel(&img, 17, 2);
        assert_eq!((r, g, b), (0, 0, 255));
        assert!((127..=128).contains(&a), "alpha {a}");
        // a size of another aspect ratio stretches the image, as librsvg does without -a
        let img = decode(&render(SVG.as_bytes(), None, &args(&["-w", "40", "-h", "10"]).unwrap()).unwrap());
        assert_eq!((img.0, img.1), (40, 10));
        assert_eq!((pixel(&img, 18, 5)[0], pixel(&img, 22, 5)[3]), (255, 0));
        // its own size; SVGZ
        let mut z = flate2::write::GzEncoder::new(vec![], flate2::Compression::default());
        z.write_all(SVG.as_bytes()).unwrap();
        let img = decode(&render(&z.finish().unwrap(), None, &args(&[]).unwrap()).unwrap());
        assert_eq!((img.0, img.1), (10, 10));
    }

    #[test]
    fn file_in_file_out() {
        let d = std::env::temp_dir().join(format!("x86sim-rsvg-{}", std::process::id()));
        std::fs::create_dir_all(&d).unwrap();
        let (svg, png) = (d.join("in.svg"), d.join("out.png"));
        std::fs::write(&svg, SVG).unwrap();
        let argv = ["-w".into(), "16".into(), "-o".into(), png.clone().into_os_string(), svg.clone().into_os_string()];
        assert_eq!(builtin(argv.to_vec()).unwrap(), 0);
        assert_eq!(decode(&std::fs::read(&png).unwrap()).0, 16);
        // not an SVG: an error, no output
        std::fs::write(&svg, "not an svg").unwrap();
        std::fs::remove_file(&png).unwrap();
        let e = builtin(vec![svg.into_os_string(), "-o".into(), png.clone().into_os_string()]).unwrap_err();
        assert!(format!("{e:#}").contains("cannot read the SVG"), "{e:#}");
        assert!(!png.exists());
        std::fs::remove_dir_all(&d).unwrap();
    }

    /// A dir of its own under the temp dir, emptied
    fn scratch(name: &str) -> PathBuf {
        let d = std::env::temp_dir().join(format!("x86sim-rsvg-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&d);
        std::fs::create_dir_all(&d).unwrap();
        d
    }

    /// An executable DIR/rsvg-convert with TEXT
    fn program(dir: &Path, text: &str) -> PathBuf {
        use std::os::unix::fs::PermissionsExt;
        std::fs::create_dir_all(dir).unwrap();
        let p = dir.join("rsvg-convert");
        std::fs::write(&p, text).unwrap();
        std::fs::set_permissions(&p, std::fs::Permissions::from_mode(0o755)).unwrap();
        p
    }

    fn joined(dirs: &[&Path]) -> OsString {
        std::env::join_paths(dirs).unwrap()
    }

    #[test]
    fn on_path_only_without_one() {
        let d = scratch("path");
        let (host, ours) = (d.join("host"), d.join("ours"));
        std::fs::create_dir_all(&host).unwrap();
        let path = |c: &Command| c.get_envs().find(|(k, _)| *k == "PATH").and_then(|(_, v)| v).map(|v| v.to_string_lossy().into_owned());
        let after = |first: bool, dir: &dyn Fn() -> Option<PathBuf>| {
            let mut c = Command::new("actool");
            c.env("PATH", format!("{}::/nonexistent", host.display()));
            path(path_end(&mut c, first, dir)).unwrap()
        };
        // none on PATH: ours at its end
        assert_eq!(after(false, &|| Some(ours.clone())), format!("{}::/nonexistent:{}", host.display(), ours.display()));
        // the host's: PATH as it was, no wrapper written
        program(&host, "#!/bin/sh\n");
        assert_eq!(after(false, &|| unreachable!("the wrapper is not needed")), format!("{}::/nonexistent", host.display()));
        // X86SIM_RSVG_CONVERT set: ours first, so the setting decides
        assert_eq!(after(true, &|| Some(ours.clone())), format!("{}:{}::/nonexistent", ours.display(), host.display()));
        std::fs::remove_dir_all(&d).unwrap();
        // the wrapper on_path writes: shims/actool/rsvg-convert, `x86sim tool rsvg-convert`
        let t = super::super::tools::find("rsvg-convert").unwrap();
        assert!(matches!(t.places, [super::super::tools::Place::Shims("actool")]));
    }

    #[test]
    fn prefers_the_hosts_and_skips_ours() {
        let d = scratch("which");
        let (none, wrap, link, real) = (d.join("none"), d.join("wrap"), d.join("link"), d.join("real"));
        std::fs::create_dir_all(&none).unwrap();
        // our wrappers (this x86sim's, another's) and this program under the name are not the host's
        program(&wrap, &super::super::tools::wrapper("rsvg-convert"));
        std::fs::create_dir_all(&link).unwrap();
        std::os::unix::fs::symlink(std::env::current_exe().unwrap(), link.join("rsvg-convert")).unwrap();
        let theirs = program(&real, "#!/bin/sh\nexit 0\n");
        let w = |dirs: &[&Path], setting: Option<&str>, handed: bool| which(&joined(dirs), setting, handed);
        assert_eq!(w(&[&none], None, false).unwrap(), Which::Builtin);
        assert_eq!(w(&[&wrap, &link], None, false).unwrap(), Which::Builtin);
        assert_eq!(w(&[&none, &wrap, &link, &real], None, false).unwrap(), Which::System(theirs.clone()));
        program(&d.join("other"), "#!/bin/sh\nexec \"/opt/x86sim/x86sim\" tool rsvg-convert \"$@\"\n");
        assert_eq!(w(&[&d.join("other")], None, false).unwrap(), Which::Builtin);
        // within a hand-over: never another one
        assert_eq!(w(&[&real], None, true).unwrap(), Which::Builtin);
        assert!(format!("{:#}", w(&[&real], Some("system"), true).unwrap_err()).contains("again"));
        // X86SIM_RSVG_CONVERT
        assert_eq!(w(&[&real], Some("builtin"), false).unwrap(), Which::Builtin);
        assert_eq!(w(&[&wrap, &real], Some("system"), false).unwrap(), Which::System(theirs.clone()));
        assert!(format!("{:#}", w(&[&wrap], Some("system"), false).unwrap_err()).contains("X86SIM_RSVG_CONVERT=system: no rsvg-convert"));
        assert_eq!(w(&[&none], Some(theirs.to_str().unwrap()), false).unwrap(), Which::System(theirs.clone()));
        assert_eq!(w(&[&real], Some(wrap.join("rsvg-convert").to_str().unwrap()), false).unwrap(), Which::Builtin);
        assert!(format!("{:#}", w(&[&none], Some("/nonexistent/rsvg-convert"), false).unwrap_err()).contains("not an executable"));
        assert!(format!("{:#}", w(&[&none], Some("librsvg"), false).unwrap_err()).contains("builtin, system or the path"));
        assert_eq!(w(&[&real], Some(""), false).unwrap(), Which::System(theirs));
        std::fs::remove_dir_all(&d).unwrap();
    }

    /// The program the hand-over tests run: this test binary running only `child`, which calls run() with
    /// RSVG_TEST_ARGS (one a line) in its environment
    fn spawn(path: &OsString, args: &[&str], stdin: &[u8]) -> std::process::Output {
        use std::process::Stdio;
        let mut c = Command::new(std::env::current_exe().unwrap());
        c.args(["--exact", "dev::rsvg::tests::child", "--nocapture", "--test-threads=1"]);
        c.env("PATH", path).env("RSVG_TEST_ARGS", args.join("\n")).env_remove(SETTING).env_remove(HANDOVER);
        let mut p = c.stdin(Stdio::piped()).stdout(Stdio::piped()).stderr(Stdio::piped()).spawn().unwrap();
        p.stdin.take().unwrap().write_all(stdin).unwrap();
        p.wait_with_output().unwrap()
    }

    #[test]
    fn child() {
        // only as the hand-over tests' child process
        let Some(a) = std::env::var_os("RSVG_TEST_ARGS") else { return };
        let r = run(a.to_string_lossy().split('\n').map(OsString::from).collect());
        assert_eq!(r.unwrap(), 0);
    }

    #[test]
    fn hands_the_call_over() {
        let d = scratch("handover");
        let rec = d.join("rec");
        // a stand-in for librsvg's: its arguments, stdin and the guard recorded; a PNG of its own; status 3
        program(&d.join("real"), &format!("#!/bin/sh\necho \"$@\" > {r}.args\ncat > {r}.stdin\necho \"$X86SIM_RSVG_CONVERT_HANDOVER\" > {r}.guard\nprintf 'not-a-png'\necho 'from librsvg' >&2\nexit 3\n", r = rec.display()));
        // (the system's dirs after it, for the script's cat)
        let path = joined(&[&d.join("real"), Path::new("/usr/bin"), Path::new("/bin")]);
        // the options as they came, also those x86Sim's would refuse
        let o = spawn(&path, &["--format=png", "--width=7", "--height=9", "--background-color=red"], SVG.as_bytes());
        assert_eq!(o.status.code(), Some(3), "{}", String::from_utf8_lossy(&o.stderr));
        assert!(String::from_utf8_lossy(&o.stdout).ends_with("not-a-png"));
        assert!(String::from_utf8_lossy(&o.stderr).contains("from librsvg"));
        let read = |ext: &str| std::fs::read_to_string(rec.with_extension(ext)).unwrap();
        assert_eq!(read("args"), "--format=png --width=7 --height=9 --background-color=red\n");
        assert_eq!(read("stdin"), SVG);
        assert_eq!(read("guard"), "1\n");
        std::fs::remove_dir_all(&d).unwrap();
    }

    #[test]
    fn no_loop_through_a_wrapper_it_does_not_know() {
        let d = scratch("loop");
        // an rsvg-convert that runs x86Sim's again, in a form `ours` does not know: the guard ends it
        let me = std::env::current_exe().unwrap();
        program(&d.join("slipped"), &format!("#!/bin/sh\necho ran >> {}\nexec \"{}\" --exact dev::rsvg::tests::child --nocapture --test-threads=1\n", d.join("ran").display(), me.display()));
        let png = d.join("out.png");
        let o = spawn(&joined(&[&d.join("slipped"), Path::new("/usr/bin"), Path::new("/bin")]), &["--format=png", "--width=7", "--height=9", "-o", png.to_str().unwrap()], SVG.as_bytes());
        assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
        let img = decode(&std::fs::read(&png).unwrap());
        assert_eq!((img.0, img.1), (7, 9));
        // handed over once, then drawn by resvg
        assert_eq!(std::fs::read_to_string(d.join("ran")).unwrap(), "ran\n");
        std::fs::remove_dir_all(&d).unwrap();
    }
}
