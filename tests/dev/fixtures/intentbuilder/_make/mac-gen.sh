#!/bin/bash
# mac-gen.sh DEF OUTDIR [extra args...]: Apple's intentbuilderc generate on the Mac; OUTDIR gets the files,
# dryrun.txt (stdout of -dryRun, paths with the Mac's dir replaced by @OUT@), stdout.txt, stderr.txt, rc
set -e
def=$1; out=$2; shift 2
mac=${X86SIM_MAC:?set X86SIM_MAC (x86sim.env)}
r=/tmp/ibcprobe/$(basename "$out")-$$
ssh -o BatchMode=yes $mac "rm -rf $r && mkdir -p $r/out"
scp -q -o BatchMode=yes "$def" $mac:$r/in.intentdefinition
q=$(printf '%q ' "$@")
ssh -o BatchMode=yes $mac "bash -c 'cd $r; I=\$(xcrun -f intentbuilderc); \$I generate -input $r/in.intentdefinition -output $r/out $q -dryRun >dry.txt 2>dryerr.txt; echo \$? >dryrc; \$I generate -input $r/in.intentdefinition -output $r/out $q >stdout.txt 2>stderr.txt; echo \$? >rc'"
rm -rf "$out"; mkdir -p "$out"
ssh -o BatchMode=yes $mac "cd $r && COPYFILE_DISABLE=1 tar cf - out dry.txt dryerr.txt dryrc stdout.txt stderr.txt rc" | tar xf - -C "$out" 2>/dev/null
sed -i "s#$r/out#@OUT@#g; s#/private$r/out#@OUT@#g" "$out"/*.txt
ssh -o BatchMode=yes $mac "rm -rf $r"
