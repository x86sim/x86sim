#!/usr/bin/env python3
"""x86Sim's actool (tools/dev/actool, run through `x86sim tool actool`) against Xcode 27.2's actool on probe catalogs.

Offline: builds the probes in a temporary directory, compiles each case and compares the partial Info.plist and the
loose files with Apple's (fixtures/actool/golden/<case>), and reads the Assets.car's FACETKEYS / RENDITIONS to check
that every name resolves. `--mac` regenerates the goldens with Apple's actool on $X86SIM_MAC (comparison only)."""
import os
import plistlib
import shlex
import struct
import subprocess
import sys
import tempfile
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from devrig import ROOT, X86SIM  # noqa: E402

GOLDEN = os.path.join(ROOT, "tests/dev/fixtures/actool/golden")
INFO = '"info":{"author":"xcode","version":1}'


def png(w, h, rgba=(200, 30, 30, 255)):
    row = b"\0" + bytes(rgba) * w
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(row * h, 9)) + chunk(b"IEND", b""))


def write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb" if isinstance(data, bytes) else "w") as f:
        f.write(data)


def color(red, appearances=""):
    return '{"idiom":"universal",%s"color":{"color-space":"srgb","components":{"red":"%s","green":"0","blue":"0","alpha":"1"}}}' % (appearances, red)


def icon_set(path, slots):
    """slots: (idiom, size, scale) -> one PNG each"""
    images = []
    for idiom, size, scale in slots:
        pt = float(size.split("x")[0])
        name = f"{idiom}-{size}@{scale}.png"
        write(f"{path}/{name}", png(round(pt * int(scale[0])), round(pt * int(scale[0]))))
        images.append('{"filename":"%s","idiom":"%s","size":"%s","scale":"%s"}' % (name, idiom, size, scale))
    write(f"{path}/Contents.json", '{"images":[%s],%s}' % (",".join(images), INFO))


def probes(root):
    """The probe catalogs (deterministic bytes)"""
    a = f"{root}/A.xcassets"
    write(f"{a}/Contents.json", "{%s}" % INFO)
    # single-size icon, a namespaced accent color
    write(f"{a}/AppIcon.appiconset/icon.png", png(1024, 1024))
    write(f"{a}/AppIcon.appiconset/Contents.json",
          '{"images":[{"filename":"icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],%s}' % INFO)
    write(f"{a}/colors/Contents.json", '{%s,"properties":{"provides-namespace":true}}' % INFO)
    write(f"{a}/colors/accent-color.colorset/Contents.json", '{"colors":[%s],%s}' % (color("0.5"), INFO))
    # Signal's filter.increment: a folder with an extension; a loose file beside assets
    write(f"{a}/filter.increment/Contents.json", "{%s}" % INFO)
    write(f"{a}/filter.increment/inc.imageset/r.png", png(8, 8))
    write(f"{a}/filter.increment/inc.imageset/Contents.json",
          '{"images":[{"filename":"r.png","idiom":"universal","scale":"1x","language-direction":"left-to-right"}],%s,"properties":{"template-rendering-intent":"template"}}' % INFO)
    write(f"{a}/stray.pdf", b"%PDF-1.4\n")
    # more names than a BOM page holds (510)
    for i in range(530):
        write(f"{a}/many/c{i:03}.colorset/Contents.json", '{"colors":[%s],%s}' % (color("0.25"), INFO))
    # contrast appearances
    lum = lambda v: '{"appearance":"luminosity","value":"%s"}' % v
    high = '{"appearance":"contrast","value":"high"}'
    write(f"{a}/contrast.colorset/Contents.json", '{"colors":[%s],%s}' % (",".join([
        color("0.1"), color("0.3", '"appearances":[%s],' % lum("dark")), color("0.4", '"appearances":[%s],' % high),
        color("0.6", '"appearances":[%s,%s],' % (lum("dark"), high))]), INFO))
    # a classic icon set (every size)
    c = f"{root}/C.xcassets"
    write(f"{c}/Contents.json", "{%s}" % INFO)
    icon_set(f"{c}/AppIcon.appiconset", [("iphone", "20x20", "2x"), ("iphone", "20x20", "3x"), ("iphone", "60x60", "2x"),
                                         ("iphone", "60x60", "3x"), ("ipad", "20x20", "1x"), ("ipad", "20x20", "2x"),
                                         ("ipad", "76x76", "1x"), ("ipad", "76x76", "2x"), ("ipad", "83.5x83.5", "2x"),
                                         ("ios-marketing", "1024x1024", "1x")])
    # watchOS single-size icon
    w = f"{root}/W.xcassets"
    write(f"{w}/Contents.json", "{%s}" % INFO)
    write(f"{w}/AppIcon.appiconset/icon.png", png(1024, 1024))
    write(f"{w}/AppIcon.appiconset/Contents.json",
          '{"images":[{"filename":"icon.png","idiom":"universal","platform":"watchos","size":"1024x1024"}],%s}' % INFO)
    # tvOS launch image
    t = f"{root}/T.xcassets"
    write(f"{t}/Contents.json", "{%s}" % INFO)
    write(f"{t}/Launch Image.launchimage/launch.png", png(3840, 2160))
    write(f"{t}/Launch Image.launchimage/Contents.json",
          '{"images":[{"orientation":"landscape","idiom":"tv","filename":"launch.png","extent":"full-screen","minimum-system-version":"11.0","scale":"2x"},'
          '{"orientation":"landscape","idiom":"tv","extent":"full-screen","minimum-system-version":"9.0","scale":"1x"}],%s}' % INFO)
    # tvOS brand assets (Moonlight TV's shape): a JPEG back layer, a PNG middle layer, an empty front layer, the App
    # Store stack, Top Shelf images; a standalone .imagestack beside it (Swiftfin's alternate icons)
    b = f"{t}/App Icon & Top Shelf Image.brandassets"
    asset = lambda size, name, role: '{"size":"%s","idiom":"tv","filename":"%s","role":"%s"}' % (size, name, role)
    write(f"{b}/Contents.json", '{"assets":[%s],%s}' % (",".join([
        asset("1280x768", "App Icon - App Store.imagestack", "primary-app-icon"),
        asset("400x240", "App Icon.imagestack", "primary-app-icon"),
        asset("1920x720", "Top Shelf Image.imageset", "top-shelf-image")]), INFO))
    jpg = lambda name: open(os.path.join(ROOT, "tests/dev/fixtures/actool/tv", name), "rb").read()

    def stack(path, layers):
        """layers front to back: (name, [(file, data, scale)])"""
        write(f"{path}/Contents.json", '{"layers":[%s],%s}' % (",".join('{"filename":"%s.imagestacklayer"}' % n for n, _ in layers), INFO))
        for name, files in layers:
            images = []
            for file, data, scale in files:
                write(f"{path}/{name}.imagestacklayer/Content.imageset/{file}", data)
                images.append('{"idiom":"tv","filename":"%s"%s}' % (file, ',"scale":"%s"' % scale if scale else ""))
            write(f"{path}/{name}.imagestacklayer/Content.imageset/Contents.json",
                  '{"images":[%s],%s}' % (",".join(images or ['{"idiom":"tv"}']), INFO))
            write(f"{path}/{name}.imagestacklayer/Contents.json", "{%s}" % INFO)
    stack(f"{b}/App Icon.imagestack", [("Front", []),
                                       ("Middle", [("m.png", png(400, 240, (0, 0, 0, 0)), "1x"), ("m@2x.png", png(800, 480, (0, 0, 0, 0)), "2x")]),
                                       ("Back", [("back.jpg", jpg("back.jpg"), "1x"), ("back@2x.jpg", jpg("back@2x.jpg"), "2x")])])
    stack(f"{b}/App Icon - App Store.imagestack", [("Front", [("f.png", png(1280, 768, (0, 0, 0, 0)), None)]),
                                                   ("Back", [("back.jpg", jpg("back-store.jpg"), None)])])
    write(f"{b}/Top Shelf Image.imageset/top.png", png(1920, 720))
    write(f"{b}/Top Shelf Image.imageset/Contents.json",
          '{"images":[{"idiom":"tv","filename":"top.png","scale":"1x"},{"idiom":"tv","scale":"2x"}],%s}' % INFO)
    write(f"{t}/Icons/Contents.json", "{%s}" % INFO)
    stack(f"{t}/Icons/AppIcon-Alt.imagestack", [("Front", [("f.png", png(216, 216, (250, 250, 250, 255)), "1x")]),
                                                ("Back", [("b.png", png(400, 240, (20, 40, 90, 255)), "1x")])])
    # on-demand resource tags
    g = f"{root}/G.xcassets"
    write(f"{g}/Contents.json", "{%s}" % INFO)
    for name, tags in [("a", '"t1","t2"'), ("b", '"t2"')]:
        write(f"{g}/{name}.imageset/r.png", png(4, 4))
        write(f"{g}/{name}.imageset/Contents.json",
              '{"images":[{"filename":"r.png","idiom":"universal","scale":"1x"}],%s,"properties":{"on-demand-resource-tags":[%s]}}' % (INFO, tags))


IOS = ["--target-device", "iphone", "--target-device", "ipad", "--minimum-deployment-target", "17.0", "--platform", "iphonesimulator"]
# case -> (catalogs, arguments)
CASES = {
    "ios-single": (["A"], ["--app-icon", "AppIcon", "--accent-color", "colors/accent-color"] + IOS),
    "ios-classic-default": (["C"], ["--app-icon", "AppIcon"] + IOS),
    "ios-classic-all": (["C"], ["--app-icon", "AppIcon", "--standalone-icon-behavior", "all"] + IOS),
    "ios-classic-none": (["C"], ["--app-icon", "AppIcon", "--standalone-icon-behavior", "none"] + IOS),
    "watch-single": (["W"], ["--app-icon", "AppIcon", "--target-device", "watch", "--minimum-deployment-target", "10.0",
                             "--platform", "watchsimulator"]),
    "tv-launch": (["T"], ["--launch-image", "Launch Image", "--target-device", "tv", "--minimum-deployment-target", "17.0",
                          "--platform", "appletvsimulator"]),
    "tv-brandassets": (["T"], ["--app-icon", "App Icon & Top Shelf Image", "--target-device", "tv",
                               "--minimum-deployment-target", "17.0", "--platform", "appletvsimulator"]),
}


def args(tool, root, out, case):
    cats, extra = CASES[case]
    return tool + [f"{root}/{c}.xcassets" for c in cats] + [
        "--compile", out, "--output-format", "human-readable-text", "--notices", "--warnings",
        "--export-dependency-info", f"{out}/deps", "--output-partial-info-plist", f"{out}/partial.plist",
        "--compress-pngs", "--enable-on-demand-resources", "NO", "--development-region", "en"] + extra


def bom(path):
    """FACETKEYS names -> identifier, and the identifiers the renditions use"""
    d = open(path, "rb").read()
    io, vo = struct.unpack(">I", d[16:20])[0], struct.unpack(">I", d[24:28])[0]
    blocks = [struct.unpack(">II", d[io + 4 + 8 * i:io + 12 + 8 * i]) for i in range(struct.unpack(">I", d[io:io + 4])[0])]
    blk = lambda i: d[blocks[i][0]:blocks[i][0] + blocks[i][1]]
    var, o = {}, vo + 4
    for _ in range(struct.unpack(">I", d[vo:vo + 4])[0]):
        b, n = struct.unpack(">IB", d[o:o + 5]); var[d[o + 5:o + 5 + n].decode()] = b; o += 5 + n

    def entries(name):
        node = blk(struct.unpack(">I", blk(var[name])[8:12])[0])
        while struct.unpack(">H", node[:2])[0] == 0:  # branch: leftmost child
            node = blk(struct.unpack(">I", node[12:16])[0])
        while True:
            count, forward = struct.unpack(">HI", node[2:8])
            for i in range(count):
                v, k = struct.unpack(">II", node[12 + 8 * i:20 + 8 * i]); yield blk(k), blk(v)
            if not forward:
                return
            node = blk(forward)
    kf = blk(var["KEYFORMAT"]); attrs = [struct.unpack("<I", kf[12 + 4 * i:16 + 4 * i])[0] for i in range(struct.unpack("<I", kf[8:12])[0])]
    facets = {}
    for k, v in entries("FACETKEYS"):
        pairs = {struct.unpack("<H", v[6 + 4 * i:8 + 4 * i])[0]: struct.unpack("<H", v[8 + 4 * i:10 + 4 * i])[0] for i in range(struct.unpack("<H", v[4:6])[0])}
        facets[k.decode()] = pairs.get(17)
    at = attrs.index(17)
    used = {struct.unpack("<H", k[2 * at:2 * at + 2])[0] for k, _ in entries("RENDITIONS")}
    return facets, used


def keys(path):
    """The car's renditions as "name|part|idiom|scale" lines (part 181 image or layer, 208 flattened, 209 radiosity,
    and the stack); tvOS draws the home-screen icon from the flattened image"""
    d = open(path, "rb").read()
    io, vo = struct.unpack(">I", d[16:20])[0], struct.unpack(">I", d[24:28])[0]
    facets, _ = bom(path)
    names = {v: k for k, v in facets.items()}
    blocks = [struct.unpack(">II", d[io + 4 + 8 * i:io + 12 + 8 * i]) for i in range(struct.unpack(">I", d[io:io + 4])[0])]
    blk = lambda i: d[blocks[i][0]:blocks[i][0] + blocks[i][1]]
    var, o = {}, vo + 4
    for _ in range(struct.unpack(">I", d[vo:vo + 4])[0]):
        b, n = struct.unpack(">IB", d[o:o + 5]); var[d[o + 5:o + 5 + n].decode()] = b; o += 5 + n
    kf = blk(var["KEYFORMAT"]); attrs = [struct.unpack("<I", kf[12 + 4 * i:16 + 4 * i])[0] for i in range(struct.unpack("<I", kf[8:12])[0])]
    node = blk(struct.unpack(">I", blk(var["RENDITIONS"])[8:12])[0])
    while struct.unpack(">H", node[:2])[0] == 0:
        node = blk(struct.unpack(">I", node[12:16])[0])
    out = set()
    while True:
        count, forward = struct.unpack(">HI", node[2:8])
        for i in range(count):
            k = blk(struct.unpack(">I", node[16 + 8 * i:20 + 8 * i])[0])
            a = {attr: struct.unpack("<H", k[2 * j:2 * j + 2])[0] for j, attr in enumerate(attrs)}
            out.add(f"{names.get(a.get(17))}|{a.get(2, 0)}|{a.get(15, 0)}|{a.get(12, 0)}")
        if not forward:
            return sorted(out)
        node = blk(forward)


def run():
    failed = []
    tool = [X86SIM, "tool", "actool"]
    with tempfile.TemporaryDirectory(prefix="actool-e2e-") as root:
        probes(root)
        v = subprocess.run(tool + ["--version", "--output-format", "xml1"], capture_output=True)
        if plistlib.loads(v.stdout)["com.apple.actool.version"] != {"bundle-version": "25408", "short-bundle-version": "27.2"}:
            failed.append("--version is not actool 27.2's")
        t = subprocess.run(tool + ["--print-asset-tag-combinations", "--output-format", "xml1", f"{root}/G.xcassets"], capture_output=True)
        if plistlib.loads(t.stdout)["com.apple.actool.asset-tag-combinations"] != [["t2"], ["t1", "t2"]]:
            failed.append("--print-asset-tag-combinations differs from actool 27.2's")
        u = subprocess.run(tool + ["--no-such-option", f"{root}/A.xcassets"], capture_output=True, text=True)
        if u.returncode != 1 or "unknown option --no-such-option" not in u.stdout:
            failed.append("an unknown option is not refused")
        for case in CASES:
            out = f"{root}/out/{case}"
            os.makedirs(out)
            p = subprocess.run(args(tool, root, out, case), capture_output=True, text=True, timeout=300)
            if p.returncode:
                failed.append(f"{case}: rc {p.returncode}: {p.stdout[-400:]}{p.stderr[-400:]}")
                continue
            gold = f"{GOLDEN}/{case}"
            want = plistlib.load(open(f"{gold}/partial.plist", "rb"))
            got = plistlib.load(open(f"{out}/partial.plist", "rb"))
            if got != want:
                failed.append(f"{case}: partial plist {got} != Apple's {want}")
            loose = lambda d: sorted(f for f in os.listdir(d) if f.endswith(".png"))
            if loose(out) != open(f"{gold}/loose.txt").read().split():
                failed.append(f"{case}: loose files {loose(out)} != Apple's {open(f'{gold}/loose.txt').read().split()}")
            if os.path.exists(f"{out}/Assets.car"):
                facets, used = bom(f"{out}/Assets.car")
                if len(set(facets.values())) != len(facets) or not used <= set(facets.values()):
                    failed.append(f"{case}: identifiers not unique, or renditions name no facet")
                names = set(open(f"{gold}/names.txt").read().split("\n")) - {""}
                if not names <= set(facets):
                    failed.append(f"{case}: names Apple's car has are missing: {sorted(names - set(facets))[:5]}")
                if os.path.exists(f"{gold}/keys.txt") and keys(f"{out}/Assets.car") != open(f"{gold}/keys.txt").read().split("\n")[:-1]:
                    got, want = set(keys(f"{out}/Assets.car")), set(open(f"{gold}/keys.txt").read().split("\n")[:-1])
                    failed.append(f"{case}: renditions differ from Apple's: missing {sorted(want - got)}, extra {sorted(got - want)}")
    print("\n".join(failed) or f"ok: {len(CASES)} cases match Xcode 27.2's actool")
    return 1 if failed else 0


def mac():
    """Apple's results into fixtures/actool/golden (Mac: comparison only)"""
    host = os.environ.get("X86SIM_MAC") or sys.exit("set X86SIM_MAC (x86sim.env)")
    with tempfile.TemporaryDirectory(prefix="actool-mac-") as root:
        probes(root)
        remote = "/tmp/x86sim-actool-e2e"
        subprocess.run(["ssh", host, f"rm -rf {remote}; mkdir -p {remote}"], check=True)
        subprocess.run(["rsync", "-a", f"{root}/", f"{host}:{remote}/"], check=True)
        for case in CASES:
            out = f"{remote}/out/{case}"
            cmd = " ".join(shlex.quote(a) for a in args(["xcrun", "actool"], remote, out, case))
            names = "xcrun assetutil --info %s/Assets.car 2>/dev/null | python3 -c 'import json,sys; print(\"\\n\".join(sorted({x[\"Name\"] for x in json.load(sys.stdin)[1:] if not x[\"Name\"].startswith(\"ZZZZ\")})))' > %s/names.txt" % (out, out)
            subprocess.run(["ssh", host, f"mkdir -p {out} && {cmd} > {out}/stdout; ls {out} | grep '\\.png$' > {out}/loose.txt; touch {out}/names.txt; {names}"], check=True)
            os.makedirs(f"{GOLDEN}/{case}", exist_ok=True)
            for f in ("partial.plist", "loose.txt", "names.txt"):
                subprocess.run(["scp", "-q", f"{host}:{out}/{f}", f"{GOLDEN}/{case}/{f}"], check=True)
            if case.startswith("tv-"):
                subprocess.run(["scp", "-q", f"{host}:{out}/Assets.car", f"{root}/{case}.car"], check=True)
                with open(f"{GOLDEN}/{case}/keys.txt", "w") as f:
                    f.write("".join(k + "\n" for k in keys(f"{root}/{case}.car")))
        print(f"goldens written to {GOLDEN}")


if __name__ == "__main__":
    sys.exit(mac() if "--mac" in sys.argv else run())
