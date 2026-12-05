# Makes probe asset catalogs in argv[1]
import json, os, sys, base64
root = sys.argv[1]
PNG = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==")
INFO = {"info": {"author": "xcode", "version": 1}}
SEEN = set()
def unique(path):
    # the Mac's disk ignores case: one name per spelling
    k = path.lower()
    if k in SEEN: return False
    SEEN.add(k); return True
def w(path, obj):
    os.makedirs(path, exist_ok=True)
    open(os.path.join(path, "Contents.json"), "w").write(json.dumps(obj, indent=2))
def color(cat, name):
    if not unique(f"{cat}/{name}.colorset"): return
    w(f"{cat}/{name}.colorset", {**INFO, "colors": [{"idiom": "universal", "color": {"color-space": "srgb", "components": {"red": "1.000", "green": "0.000", "blue": "0.000", "alpha": "1.000"}}}]})
def image(cat, name):
    d = f"{cat}/{name}.imageset"
    if not unique(d): return
    w(d, {**INFO, "images": [{"idiom": "universal", "filename": "p.png", "scale": "1x"}]})
    open(f"{d}/p.png", "wb").write(PNG)
def data(cat, name):
    d = f"{cat}/{name}.dataset"
    w(d, {**INFO, "data": [{"idiom": "universal", "filename": "d.json"}]})
    open(f"{d}/d.json", "w").write("{}")
def symbol(cat, name):
    d = f"{cat}/{name}.symbolset"
    w(d, {**INFO, "symbols": [{"idiom": "universal", "filename": "s.svg"}]})
    open(f"{d}/s.svg", "w").write(open(os.path.join(os.path.dirname(__file__), "symbol.svg")).read())
def folder(cat, name, ns):
    w(f"{cat}/{name}", {**INFO, "properties": {"provides-namespace": ns}} if ns else INFO)
    return f"{cat}/{name}"

# A: the names
a = f"{root}/Names.xcassets"; w(a, INFO)
for n in ["AccentColor", "brand red", "brand-blue", "1stColor", "Ünïcödé", "snake_case_color", "URLColor", "class", "self", "Type", "Color", "my.color", "brand", "HTMLAndCSS", "red", "ALLCAPS", "x", "iPhoneTint", "Default", "init", "white space ", "__under", "emoji😀", "Æsir"]:
    color(a, n)
for n in ["photo", "photo 2", "Photo2", "HTTPSImage", "iPhoneImage", "image-with-dash", "123", "_private", "default", "Image", "brand", "red", "system", "a.b.c", "URL", "IDs", "ABCDefGHI", "PDF2PNG", "camelCase", "Ünïcödé2"]:
    image(a, n)
data(a, "config"); data(a, "Some Data")
ns = folder(a, "Icons", True); image(ns, "arrow"); color(ns, "tint"); ns2 = folder(ns, "Sub", True); image(ns2, "deep")
pl = folder(a, "Plain", False); image(pl, "inner"); color(pl, "plainColor")
w(f"{a}/AppIcon.appiconset", {**INFO, "images": [{"idiom": "universal", "platform": "ios", "size": "1024x1024"}]})
w(f"{a}/Sprites.spriteatlas", INFO); image(f"{a}/Sprites.spriteatlas", "hero")
# B: only colors
b = f"{root}/Colors.xcassets"; w(b, INFO); color(b, "onlyColor"); color(b, "second")
# C: only images
c = f"{root}/Images.xcassets"; w(c, INFO); image(c, "onlyImage")
# D: empty
d = f"{root}/Empty.xcassets"; w(d, INFO)
# E: symbols
e = f"{root}/Symbols.xcassets"; w(e, INFO); symbol(e, "custom.star.fill"); symbol(e, "myGlyph"); image(e, "pic"); color(e, "hue")
# F: many names, each a color and an image
f = f"{root}/Words.xcassets"; w(f, INFO)
for n in open(os.path.join(os.path.dirname(__file__), "names.txt")).read().split("\n"):
    if n:
        color(f, n); image(f, n)
# G: idioms (thinning), other asset types, namespace names
def image_idioms(cat, name, idioms, extra=None):
    d = f"{cat}/{name}.imageset"
    imgs = []
    for i, idiom in enumerate(idioms):
        e = {"idiom": idiom, "filename": f"p{i}.png", "scale": "1x"}
        if extra: e.update(extra)
        imgs.append(e)
        open_png = open(f"{d}/p{i}.png", "wb") if os.makedirs(d, exist_ok=True) is None else None
        open_png.write(PNG); open_png.close()
    w(d, {**INFO, "images": imgs})
def color_idioms(cat, name, idioms):
    w(f"{cat}/{name}.colorset", {**INFO, "colors": [{"idiom": i, "color": {"color-space": "srgb", "components": {"red": "1.000", "green": "0.000", "blue": "0.000", "alpha": "1.000"}}} for i in idioms]})
g = f"{root}/Thin.xcassets"; w(g, INFO)
for idioms in [["iphone"], ["ipad"], ["universal", "ipad"], ["iphone", "ipad"], ["mac"], ["watch"], ["tv"], ["vision"], ["car"], ["universal", "mac"], ["universal", "watch"]]:
    image_idioms(g, "img_" + "_".join(idioms), idioms)
    color_idioms(g, "col_" + "_".join(idioms), idioms)
d = f"{g}/odr.imageset"; os.makedirs(d, exist_ok=True); open(f"{d}/p.png", "wb").write(PNG)
w(d, {**INFO, "images": [{"idiom": "universal", "filename": "p.png", "scale": "1x"}], "properties": {"on-demand-resource-tags": ["tag1"]}})
d = f"{g}/mem.imageset"; os.makedirs(d, exist_ok=True); open(f"{d}/p.png", "wb").write(PNG)
w(d, {**INFO, "images": [{"idiom": "universal", "filename": "p.png", "scale": "1x", "memory": "2GB"}]})
d = f"{g}/emptyset.imageset"; w(d, {**INFO, "images": [{"idiom": "universal", "scale": "1x"}]})
w(f"{g}/emptycolor.colorset", {**INFO, "colors": [{"idiom": "universal"}]})
h = f"{root}/Types.xcassets"; w(h, INFO)
w(f"{h}/stack.imagestack", {**INFO, "layers": [{"filename": "Front.imagestacklayer"}]})
w(f"{h}/stack.imagestack/Front.imagestacklayer", INFO)
image(f"{h}/stack.imagestack/Front.imagestacklayer", "Content")
w(f"{h}/tex.textureset", {**INFO, "properties": {"origin": "bottom-left", "interpretation": "non-premultiplied-colors"}, "textures": [{"idiom": "universal", "filename": "Universal.mipmapset"}]})
w(f"{h}/tex.textureset/Universal.mipmapset", {**INFO, "levels": [{"filename": "p.png", "mipmap-level": "base"}]})
open(f"{h}/tex.textureset/Universal.mipmapset/p.png", "wb").write(PNG)
w(f"{h}/AR.arresourcegroup", INFO)
w(f"{h}/Brand.brandassets", {**INFO, "assets": []})
w(f"{h}/LaunchImage.launchimage", {**INFO, "images": []})
w(f"{h}/Mac.iconset", INFO) if False else None
image(h, "pic"); symbol(h, "pic")  # image and symbol with one name
image(h, "Pic"); color(h, "Pic")
ns = folder(h, "Type", True); image(ns, "a")
ns = folder(h, "my space-ns", True); image(ns, "b"); color(ns, "c")
ns = folder(h, "123ns", True); image(ns, "d")
ns = folder(h, "_", True); image(ns, "e")
ns = folder(h, "class", True); image(ns, "f")
ns = folder(h, "Self", True); image(ns, "g")
ns = folder(h, "pic", True); image(ns, "h")
ns = folder(h, "Colors", True); color(ns, "redColor"); color(ns, "red")
ns = folder(h, "lower", True); image(ns, "i")
ns = folder(h, "ALLCAPS", True); image(ns, "j")
ns = folder(h, "ImageImage", True); image(ns, "k")
ns = folder(h, "Empty", True)
w(f"{h}/Sprites.spriteatlas", INFO); ns = folder(f"{h}/Sprites.spriteatlas", "Inner", True); image(ns, "l")
# H: a second catalog for merging, with a name also in Colors.xcassets
m = f"{root}/More.xcassets"; w(m, INFO); color(m, "second"); color(m, "alpha"); image(m, "zeta"); ns = folder(m, "Icons", True); image(ns, "arrow")
# I: framework member clashes
k = f"{root}/Clash.xcassets"; w(k, INFO)
for n in open(os.path.join(os.path.dirname(__file__), "clash.txt")).read().split("\n"):
    if n:
        color(k, n); image(k, n)
# J: car images at 2x/3x, vision/tv idioms with a second idiom
j = f"{root}/Car.xcassets"; w(j, INFO)
image_idioms(j, "car2", ["car"], {"scale": "2x"})
image_idioms(j, "car3", ["car"], {"scale": "3x"})
image_idioms(j, "iphone2", ["iphone"], {"scale": "2x"})
image_idioms(j, "visionOnly", ["vision"], {"scale": "2x"})
image_idioms(j, "tvOnly", ["tv"])
image_idioms(j, "watchOnly", ["watch"], {"scale": "2x"})
image_idioms(j, "macOnly", ["mac"], {"scale": "2x"})
image_idioms(j, "dark", ["universal"], {"appearances": [{"appearance": "luminosity", "value": "dark"}]})
image_idioms(j, "gamut", ["universal"], {"display-gamut": "display-P3"})
image_idioms(j, "subtype", ["ipad"], {"subtype": "1366h"})
color_idioms(j, "colVision", ["vision"]); color_idioms(j, "colTv", ["tv"]); color_idioms(j, "colMac", ["mac"])
# K: the catalog / folder property generate-swift-asset-symbol-extensions
def catalog(name, props=None):
    d = f"{root}/{name}.xcassets"
    w(d, {**INFO, "properties": props} if props else INFO)
    return d
k = catalog("ExtOn", {"generate-swift-asset-symbol-extensions": "enabled"}); color(k, "onColor"); image(k, "onImage")
color(folder(k, "OnSpace", True), "onSpaced")
k = catalog("ExtOff", {"generate-swift-asset-symbol-extensions": "disabled"}); color(k, "offColor"); image(k, "offImage")
k = catalog("ExtSub"); sub = f"{k}/Sub"; w(sub, {**INFO, "properties": {"generate-swift-asset-symbol-extensions": "enabled"}})
color(sub, "subColor"); image(sub, "subImage"); color(k, "plainColor")
k = catalog("ExtImg", {"generate-swift-asset-symbol-extensions": "enabled"}); image(k, "imgOnly")
