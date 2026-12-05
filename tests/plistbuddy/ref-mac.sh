#!/bin/sh
# PlistBuddy's goldens from Apple's (comparison only): runs the cases on $X86SIM_MAC with /usr/libexec/PlistBuddy and
# writes tools/launcher/core/src/dev/plistbuddy/golden/golden.json. `cargo test plistbuddy` compares x86Sim's with it;
# `python3 tests/plistbuddy/record.py GOLDEN x86sim tool PlistBuddy` gives x86Sim's side to diff.
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
MAC=${X86SIM_MAC:?set X86SIM_MAC (ssh host of a Mac) in x86sim.env}
golden=$root/tools/launcher/core/src/dev/plistbuddy/golden
remote=$(ssh "$MAC" mktemp -d)
scp -q "$golden"/* "$root/tests/plistbuddy/record.py" "$MAC:$remote/"
ssh "$MAC" "cd $remote && rm -f golden.json && mkdir g && mv *.plist *.bin *.txt cases.json g/ && python3 record.py g /usr/libexec/PlistBuddy" > "$golden/golden.json"
ssh "$MAC" rm -rf "$remote"
echo "wrote $golden/golden.json"
