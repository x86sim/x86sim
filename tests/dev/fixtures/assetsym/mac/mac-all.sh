#!/bin/bash
# On the Mac: every case in cases.txt into /tmp/assetsym/out/NAME (catalogs from /tmp/assetsym/probe)
cd /tmp/assetsym && rm -rf "${OUT:-out}"
while IFS='|' read -r n p d m e f b cats; do
  [ -z "$n" ] && continue
  c=(); for x in $cats; do c+=("/tmp/assetsym/probe/$x.xcassets"); done
  tools/mac-run.sh "${OUT:-out}/$n" "$p" "$d" "$m" "$e" "$f" "$b" "${c[@]}"
  rmdir "${OUT:-out}/$n/compile" 2>/dev/null
done < "${CASES:-tools/cases.txt}"
