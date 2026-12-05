# Writes the Contents.json files of the probe catalogs in argv[1] as one line each ("path<TAB>json") to argv[2]
import json, os, sys
root = sys.argv[1]
lines = []
for d, dirs, files in os.walk(root):
    if "Contents.json" in files:
        rel = os.path.relpath(d, root)
        lines.append(rel + "\t" + json.dumps(json.load(open(os.path.join(d, "Contents.json"))), separators=(",", ":"), ensure_ascii=False))
open(sys.argv[2], "w").write("\n".join(sorted(lines)) + "\n")
