#!/bin/bash
# The Swift compiler (swift-frontend) of x86Sim's dev toolchain: swift.org's, from the sources of the Swift release
# `x86sim dev setup` installs (tools/dev/swift-version), plus tools/dev/patches/swift-*.patch
# (Apple's compiler behaviour the open-source one lacks: a property wrapper, not its macro, for a var of a type declared
# in a local context, e.g. `@State` in a struct inside #Preview). Only swift-frontend and what it links are built (LLVM
# and clang libraries, cmark, swift-syntax); it runs with the stock toolchain's libraries beside it (dev/setup/swiftfe.rs).
#   build/swift-frontend.sh [dest]   dest default tools/dev/target/swift-frontend (the checkout's copy; release AppImages
#                                    carry it at the same path)
#   SWIFT_FE_SRC   sources and build trees (default: dest/../swift-frontend-build; about 12 GB)
#   JOBS           parallel compile jobs (default 4); link jobs: 1 (an LLVM link takes GBs)
# Needs: git, cmake, ninja, clang / clang++, lld, python3, and swift on PATH at that same release (the Swift parts of the
# compiler are built with it: `x86sim dev setup swift`, or swift.org's toolchain's usr/bin on PATH).
# Takes about 2 hours on 4 cores. Result: dest/swift-frontend, dest/VERSION (`swift-<v>-RELEASE <patches' sha256>`),
# dest/LICENSE.
set -euo pipefail
X=$(cd "$(dirname "$0")/.." && pwd)
V=$(cat "$X/tools/dev/swift-version")
TAG=swift-$V-RELEASE
DEST=${1:-$X/tools/dev/target/swift-frontend}
mkdir -p "$DEST" && DEST=$(cd "$DEST" && pwd)
SRC=${SWIFT_FE_SRC:-$(dirname "$DEST")/swift-frontend-build}
JOBS=${JOBS:-4}
PATCHES=$(ls "$X"/tools/dev/patches/swift-*.patch)
WANT="$TAG $(cat $PATCHES | sha256sum | cut -c1-16)"
if [ -f "$DEST/VERSION" ] && [ "$(cat "$DEST/VERSION")" = "$WANT" ] && [ -x "$DEST/swift-frontend" ]; then
	echo "  swift-frontend $WANT (already there: $DEST)"
	exit 0
fi
for t in git cmake ninja clang clang++ ld.lld python3 swiftc; do
	command -v "$t" >/dev/null || { echo "swift-frontend: $t is needed (see the top of build/swift-frontend.sh)" >&2; exit 1; }
done
# the toolchain's own bin dir first (a distribution's /usr/bin/swiftc is a symlink into it): build-script finds the
# runtime the compiler links (swiftrt.o, libswiftCore) from swiftc's dir, and uses the toolchain's clang, which is
# the tag's LLVM
TC=$(dirname "$(readlink -f "$(command -v swiftc)")")
export PATH=$TC:$PATH
host=$(swiftc --version 2>&1 | head -1)
case $host in *"($TAG)"*) ;; *) echo "swift-frontend: the swiftc on PATH must be $TAG (the Swift parts of the compiler and the libraries it runs with): $host" >&2; exit 1 ;; esac
mkdir -p "$SRC"
t0=$(date +%s)
step() { echo "== swift-frontend: $1 ($(( $(date +%s) - t0 )) s)"; }

# swift's update-checkout scheme for the tag names these repositories at the same tag
step "sources ($TAG)"
for r in swift llvm-project swift-syntax swift-experimental-string-processing swift-corelibs-libdispatch cmark:swift-cmark; do
	d=${r%%:*} n=${r#*:}
	if [ "$(git -C "$SRC/$d" describe --tags --exact-match 2>/dev/null)" != "$TAG" ]; then
		rm -rf "$SRC/$d"
		git clone -q -c advice.detachedHead=false --depth 1 --branch "$TAG" "https://github.com/swiftlang/$n.git" "$SRC/$d"
	fi
done
for p in $PATCHES; do
	git -C "$SRC/swift" apply --reverse --check "$p" 2>/dev/null || git -C "$SRC/swift" apply "$p"
done

# build-script configures LLVM (clang, the targets an iOS / macOS / Linux compiler needs, no tests) and Swift (its
# Swift parts with the host swiftc; no runtime, no tests) as swift.org's Linux release does, and builds the tablegens
B=$SRC/build/fe
step "configure"
(cd "$SRC" && nice swift/utils/build-script --skip-build --release --no-assertions --build-subdir=fe \
	--llvm-targets-to-build "X86;ARM;AArch64" --bootstrapping=hosttools --skip-early-swift-driver \
	--skip-build-benchmarks --swift-include-tests=0 --llvm-include-tests=0 \
	--use-linker=lld --jobs "$JOBS" \
	--llvm-cmake-options=-DLLVM_PARALLEL_LINK_JOBS=1 --swift-cmake-options=-DSWIFT_PARALLEL_LINK_JOBS=1) \
	> "$SRC/configure.log" 2>&1 || { tail -40 "$SRC/configure.log"; exit 1; }
SB=$B/swift-linux-x86_64
# what swift-frontend links from the LLVM and cmark trees (nothing else of LLVM is built)
step "LLVM and cmark libraries"
for d in llvm cmark; do
	deps=$(ninja -C "$SB" -t inputs swift-frontend | grep "^$B/$d-linux-x86_64/" | sed "s|^$B/$d-linux-x86_64/||" || true)
	[ -z "$deps" ] || nice ninja -C "$B/$d-linux-x86_64" -j"$JOBS" $deps > "$SRC/$d.log" 2>&1 \
		|| { grep -E 'FAILED|error:' "$SRC/$d.log" | head -30; tail -20 "$SRC/$d.log"; exit 1; }
done
step "swift-frontend"
nice ninja -C "$SB" -j"$JOBS" swift-frontend > "$SRC/swift.log" 2>&1 \
	|| { grep -E 'FAILED|error:' "$SRC/swift.log" | head -30; tail -20 "$SRC/swift.log"; exit 1; }
cp "$SB/bin/swift-frontend" "$DEST/swift-frontend.tmp"
strip --strip-debug "$DEST/swift-frontend.tmp"
mv "$DEST/swift-frontend.tmp" "$DEST/swift-frontend"
cp "$SRC/swift/LICENSE.txt" "$DEST/LICENSE"
echo "$WANT" > "$DEST/VERSION"
step "done: $DEST/swift-frontend ($WANT)"
