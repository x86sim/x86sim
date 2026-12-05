#!/usr/bin/env python3
"""Runs PlistBuddy's golden cases (core src/dev/plistbuddy/golden/cases.json) with one PlistBuddy and prints the
results as golden.json: python3 record.py GOLDEN_DIR PLISTBUDDY... (on the Mac: /usr/libexec/PlistBuddy; here:
x86sim tool PlistBuddy, to diff against the golden). Each case runs in a fresh dir holding the fixtures, its file
there as t.plist (binary: plutil's), TZ=America/Denver; that dir's path (and its real path) reads
"D" in the results."""
import json, os, shutil, subprocess, sys, tempfile

golden, cmd = sys.argv[1], sys.argv[2:]
out = []
for case in json.load(open(os.path.join(golden, "cases.json"))):
    d = tempfile.mkdtemp()
    for f in os.listdir(golden):
        if f not in ("cases.json", "golden.json"):
            shutil.copy(os.path.join(golden, f), d)
    t = os.path.join(d, "t.plist")
    kind = case["file"]
    if kind in ("a", "bin"):
        shutil.copy(os.path.join(d, "a.plist"), t)
    if kind == "bin":
        # Apple's plutil, or with x86Sim's PlistBuddy (x86sim tool PlistBuddy) x86Sim's
        plutil = ["plutil"] if shutil.which("plutil") else cmd[:-1] + ["plutil"]
        subprocess.run(plutil + ["-convert", "binary1", t], check=True)
    if kind == "empty":
        open(t, "w").close()
    args = [t if a == "F" else a.replace("D/", d + "/") for a in case["args"]]
    p = subprocess.run(cmd + args, input=case.get("stdin", "").encode(), capture_output=True, cwd=d,
                       env=dict(os.environ, TZ="America/Denver"))
    norm = lambda b: b.decode().replace(os.path.realpath(d), "D").replace(d, "D")
    file = None
    if os.path.exists(t):
        b = open(t, "rb").read()
        file = "<binary>" if b.startswith(b"bplist") else norm(b)
    out.append({"name": case["name"], "rc": p.returncode, "out": norm(p.stdout), "err": norm(p.stderr), "file": file})
    shutil.rmtree(d)
json.dump(out, sys.stdout, indent=1, ensure_ascii=False)
print()
