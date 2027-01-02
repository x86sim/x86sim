#!/bin/bash
# arm64 iOS-simulator builds of the shims loaded into simulator processes (they call
# the guest's frameworks, so they must be guest code): simshim, SimFramebuffer (simfb), the host side of SimulatorHID (indigohid),
# x86Sim's own SimulatorHID (simhid),
# metalhostd (+vkmtl), iosurfaced, mtlprobe, openurl, simbridge, netconfig, fpsim2host, nisimhost, bluetoothsim, fseventsd, mmhost, pairsimhost. Output under host/<name>/arm64/ (mksimdevice picks
# them up).
# Usage: build/mac-build-arm64-shims.sh [simshim simax simnet simmotion simcam simbg simaudio simfb indigohid simhid metalhostd iosurfaced mtlprobe openurl netconfig fpsim2host nisimhost bluetoothsim fseventsd mmhost pairsimhost simswt xcrt ideagent coremlc simbridge idroid-installd]
# Platforms 1: X86SIM_PLATFORM=tvos|watchos builds the same for the tvOS / watchOS simulator (dyld_sim takes only
# Mach-Os of its own platform) into host/<name>/arm64-tvos|arm64-watchos (default ios: host/<name>/arm64).
# X86SIM_PLATFORM=iphoneos: for real iOS, a retail device's guest parts (openurl, simax, simnet, simshim's loader part:
# core retail/guest.rs) and iDroid's app installer from external/idroid (idroid-installd: build/retail.sh), against sdks/iPhoneOS.sdk (x86sim dev setup sdks --firmware), into host/<name>/arm64-iphoneos.
# X86SIM_PLATFORM=appletvos|watchdevice|visiondevice: the same for a retail Apple TV's tvOS, a Watch's watchOS and a Vision Pro's visionOS (openurl, simax, simnet, simshim, oslog, idroid-installd, idroid-dns).
# X86SIM_PLATFORM=macos: a retail Mac's openurl and macax (sdks/ needs a macOS SDK).
set -e
. "$(dirname "$0")/mac-env.sh"
case ${X86SIM_PLATFORM:-ios} in
ios) SIMSDK=iphonesimulator; T="-target arm64-apple-ios17.0-simulator"; SUF= ;;
tvos) SIMSDK=appletvsimulator; T="-target arm64-apple-tvos17.0-simulator"; SUF=-tvos ;;
watchos) SIMSDK=watchsimulator; T="-target arm64-apple-watchos10.0-simulator"; SUF=-watchos ;;
# Platforms 2: visionOS
xros) SIMSDK=xrsimulator; T="-target arm64-apple-xros1.0-simulator"; SUF=-xros ;;
iphoneos) SIMSDK=iphoneos; T="-target arm64-apple-ios17.0"; SUF=-iphoneos ;;
appletvos) SIMSDK=appletvos; T="-target arm64-apple-tvos17.0"; SUF=-appletvos ;;
watchdevice) SIMSDK=watchos; T="-target arm64-apple-watchos10.0"; SUF=-watchdevice ;;
visiondevice) SIMSDK=xros; T="-target arm64-apple-xros1.0"; SUF=-visiondevice ;;
macos) SIMSDK=macosx; T="-target arm64-apple-macos14.0"; SUF=-macos ;;
*) echo "X86SIM_PLATFORM: ios, tvos, watchos, xros, iphoneos, appletvos, watchdevice, visiondevice or macos" >&2; exit 1 ;;
esac
# a retail device's (real iOS, tvOS, watchOS, visionOS or macOS)
case $SUF in -iphoneos|-appletvos|-watchdevice|-visiondevice|-macos) RETAIL=1 ;; *) RETAIL= ;; esac
W=$(mktemp -d "$X86SIM_SCRATCH/macbuild.XXXXXX"); trap 'rm -rf "$W"' EXIT
# one run at a time: the build dirs below are fixed (#495)
exec 9>"$X86SIM_SCRATCH/macbuild.lock"; flock 9
CC="xcrun -sdk $SIMSDK clang $T"
# build <dir> <dest> <commands>: stdin (a tar of the sources) is unpacked into /tmp/<dir> by mac() (build/linux-env.sh:
# here, in a fresh sh), <commands> make the file named like <dest> there, and it comes
# back as <dest>. A fixed <dir> per target, the same on every machine: -g records it, so an unchanged source rebuilds
# the same binary (a dir under $X86SIM_SCRATCH would differ per user). It is removed once the file is back.
# build_exe: the same for an executable.
build() {
	local name; name=$(basename "$2")
	# explicit checks: build_exe calls this inside an && list, where set -e is off, so a failed compile used to move an
	# empty file over the committed binary (devices booting then came up without that shim)
	# (TMPDIR the build dir too: clang's temporary objects are named in the debug map, so a binary built from a
	# home-dir TMPDIR carried that path)
	mac "rm -rf /tmp/$1 && mkdir -p /tmp/$1 && cd /tmp/$1 && TMPDIR=/tmp/$1 && export TMPDIR && tar xf - && { $3; } >&2 && cat $name; r=\$?; rm -rf /tmp/$1; exit \$r" > "$W/$name" &&
		[ -s "$W/$name" ] || { echo "build of $name failed; $2 left as it was" >&2; exit 1; }
	mkdir -p "$(dirname "$2")" && mv "$W/$name" "$2"
}
build_exe() { build "$@" && chmod +x "$2"; }
# devsign exe|lib FILE [ENTITLEMENTS] (iphoneos): a real iOS reads the entitlements from the code signature, not from
# __TEXT,__entitlements. A library also gets an arm64e slice: dyld loads only arm64e libraries into an arm64e process
# (Apple's own programs), and ld64.lld links arm64. It is the same code under an arm64e header (CPU_SUBTYPE_ARM64E with
# the pointer authentication ABI's bit, version 0): it signs no pointers, and ikernel runs arm64e code with the keys off.
devsign() {
	[ -n "$RETAIL" ] || return 0
	if [ "$1" = lib ]; then
		cp "$2" "$W/e" && printf '\002\000\000\200' | dd of="$W/e" bs=1 seek=8 conv=notrunc status=none &&
			lipo -create "$2" "$W/e" -output "$W/fat" && mv "$W/fat" "$2" || { echo "devsign: no arm64e slice for $2" >&2; exit 1; }
	fi
	codesign -s - -f ${3:+--entitlements "$3"} "$2"
}
what=${*:-simshim simfb indigohid}
for w in $what; do case $w in
simshim)
	if [ -n "$RETAIL" ]; then
		# a retail device's: the part that loads x86Sim's libraries where they are wanted, the os_log formatter of
		# `launch --oslog` / `logs --relaunch`, network capture's part, webinspectord's listener and XCTest's (x86sim test; the rest is
		# Darling's). In every process, launchd too: nothing more than libobjc, which libdispatch loads into each already
		tar cf - -C "$X/host/simshim/compat" simshim_load.c simshim_log.c simshim_net.c simshim_rwi.c simshim_xct.c simshim_later.c simshim_enter.h simshim_real.h simshim_log.h -C "$X/host/simshim/diag" oslogdiag.m diagpath.h | build a64sh "$X/host/simshim/arm64$SUF/libsimshim.dylib" "$CC \
			-O1 -Wall -Wno-unused-variable -Wno-deprecated-declarations -dynamiclib -install_name /usr/lib/x86sim/libsimshim.dylib -DSIMSHIM_OSLOG -DSIMSHIM_RETAIL -lobjc -o libsimshim.dylib simshim_load.c simshim_net.c simshim_rwi.c simshim_xct.c simshim_later.c oslogdiag.m"
		devsign lib "$X/host/simshim/arm64$SUF/libsimshim.dylib"
		continue
	fi
	tar cf - -C "$X/host/simshim/compat" simshim.c simshim_load.c simshim_log.c simshim_net.c simshim_abort.c simshim_xct.c simshim_haptics.c simshim_arkit.c simshim_ringtone.c simshim_nfc.c simshim_decmpfs.c simshim_diagd.c simshim_iosurface.c simshim_aps.c simshim_later.c simshim_wallpaper.c simshim_fonts.c simshim_enter.h simshim_real.h simshim_log.h -C "$X/host/simshim/diag" oslogdiag.m diagpath.h -C "$X/host/simaudio" playing.h -C "$X/host/common" iosurfkeys.h |
	build a64sh "$X/host/simshim/arm64$SUF/compat/libsimshim.dylib" "
		cc() { $CC -O1 -Wall -Wno-unused-variable -Wno-deprecated-declarations \"\$@\"; } &&
		cc -c -o simshim.o simshim.c && cc -c -o simshim_net.o simshim_net.c && cc -c -o abort.o simshim_abort.c && cc -c -o xct.o simshim_xct.c && cc -c -o haptics.o simshim_haptics.c && cc -c -o arkit.o simshim_arkit.c && cc -c -o ringtone.o simshim_ringtone.c && cc -c -o nfc.o simshim_nfc.c && cc -c -o diagd.o simshim_diagd.c && cc -c -o iosurface.o simshim_iosurface.c && cc -c -o aps.o simshim_aps.c && cc -c -o later.o simshim_later.c && cc -c -o wallpaper.o simshim_wallpaper.c && cc -c -o fonts.o simshim_fonts.c && cc -c -o decmpfs.o simshim_decmpfs.c && cc -c -DSIMSHIM_OSLOG -o oslog.o oslogdiag.m &&
		cc -dynamiclib -framework IOKit -framework CoreFoundation -lobjc -lsqlite3 -lcompression -Wl,-U,_BSPathExistsOnSystemPartition -Wl,-U,_IOSurfaceLookup -Wl,-U,_IOSurfaceGetID -Wl,-U,_IOSurfaceRemoveValue -o libsimshim.dylib simshim.o simshim_net.o oslog.o abort.o xct.o haptics.o arkit.o ringtone.o nfc.o decmpfs.o diagd.o iosurface.o aps.o later.o wallpaper.o fonts.o" ;;
simfeatures)
	# a retail device's haptics, NFC, ARKit, Face ID and Bluetooth parts in third-party apps (loaded by simshim_load.c)
	[ "$SUF" = -iphoneos ] || { echo "simfeatures: real iOS only (a simulator's libsimshim has them)" >&2; exit 1; }
	tar cf - -C "$X/host/simshim/compat" simshim_haptics.c simshim_nfc.c simshim_arkit.c simshim_biometric.m simshim_bluetooth.m simshim_log.c simshim_real.h simshim_log.h | build a64feat "$X/host/simshim/arm64$SUF/libsimfeatures.dylib" "$CC \
		-O1 -Wall -Wno-unused-variable -Wno-deprecated-declarations -dynamiclib -install_name /usr/lib/x86sim/libsimfeatures.dylib -framework Foundation -framework UIKit -framework CoreGraphics -lobjc \
		-o libsimfeatures.dylib simshim_haptics.c simshim_nfc.c simshim_arkit.c simshim_log.c -fobjc-arc simshim_biometric.m simshim_bluetooth.m"
	devsign lib "$X/host/simshim/arm64$SUF/libsimfeatures.dylib" ;;
oslog)
	# a retail device's /usr/bin/log (x86sim log stream | show): a simulator's runtime has Apple's
	[ -n "$RETAIL" ] || { echo "oslog: a real system only (X86SIM_PLATFORM=iphoneos|appletvos|watchdevice|visiondevice)" >&2; exit 1; }
	tar cf - -C "$X/host/oslog" log.m | build_exe a64log "$X/host/oslog/arm64$SUF/log" "$CC \
		-O1 -Wall -Wno-deprecated-declarations -fobjc-arc -framework Foundation -o log log.m"
	devsign exe "$X/host/oslog/arm64$SUF/log" "$X/host/oslog/log.entitlements" ;;
simnet)
	# network capture for agents (net_capture / net_log / net_mock): libsimshim dlopens it only into third-party apps
	# whose capture is on (docs/protocols/NET.md)
	tar cf - -C "$X/host/simnet" simnet.m | build a64net "$X/host/simnet/arm64$SUF/libsimnet.dylib" "$CC \
		-O1 -Wall -Wno-unused-function -Wno-deprecated-declarations -Wno-unguarded-availability-new -fobjc-arc -dynamiclib \
		-framework Foundation -o libsimnet.dylib simnet.m"
	devsign lib "$X/host/simnet/arm64$SUF/libsimnet.dylib" ;;
simmotion)
	# CoreMotion's sensors for apps (x86sim motion; docs/protocols/MOTION.md): libsimshim dlopens it into a third-party
	# app that has CoreMotion. iOS only: tvOS has no CMMotionManager, and watchOS's is not wired up
	case $SUF in ""|-iphoneos) ;; *) echo "simmotion: iOS only" >&2; exit 1 ;; esac
	tar cf - -C "$X/host/simmotion" simmotion.m | build a64motion "$X/host/simmotion/arm64$SUF/libsimmotion.dylib" "$CC \
		-O1 -Wall -fobjc-arc -dynamiclib -framework Foundation -framework CoreMotion -o libsimmotion.dylib simmotion.m"
	devsign lib "$X/host/simmotion/arm64$SUF/libsimmotion.dylib" ;;
simcam)
	# the virtual camera (x86sim camera; docs/protocols/CAMERA.md): libsimshim dlopens it into a third-party app that
	# loads CMCapture, with the device feature "camera"; frames from the host's x86sim ctl simcam. iOS only, as simmotion
	[ -z "$SUF" ] || { echo "simcam: iOS only" >&2; exit 1; }
	tar cf - -C "$X/host/simcam" simcam.m | build a64cam "$X/host/simcam/arm64/libsimcam.dylib" "$CC \
		-O1 -Wall -fobjc-arc -dynamiclib \
		-framework Foundation -framework CoreMedia -framework CoreVideo -framework CoreGraphics -framework IOSurface \
		-framework QuartzCore -framework ImageIO -framework VideoToolbox -o libsimcam.dylib simcam.m" ;;
simbg)
	# background work for apps (x86sim bgtask; x86sim push's content-available; docs/protocols/BGTASK.md): libsimshim
	# dlopens it into third-party apps with UIKit. BackgroundTasks and UIKit are looked up at run time. iOS only
	case $SUF in ""|-iphoneos) ;; *) echo "simbg: iOS only" >&2; exit 1 ;; esac
	tar cf - -C "$X/host/simbg" simbg.m | build a64bg "$X/host/simbg/arm64$SUF/libsimbg.dylib" "$CC \
		-O1 -Wall -fobjc-arc -dynamiclib -framework Foundation -o libsimbg.dylib simbg.m"
	devsign lib "$X/host/simbg/arm64$SUF/libsimbg.dylib" ;;
simax)
	# the accessibility reader for agents (snapshot / type; libsimshim dlopens it in processes with UIKit)
	# WebKit where the platform has it (not tvOS / watchOS); the visionOS / watchOS SDKs with headers are the -xcode ones
	axsdk=; axweb="-framework WebKit"
	case ${X86SIM_PLATFORM:-ios} in tvos|appletvos|watchdevice) axweb= ;; watchos) axweb=; axsdk="SDK_WATCHOS=$X/sdks/WatchSimulator-xcode.sdk" ;;
		xros) axsdk="SDK_XROS=$X/sdks/XRSimulator-xcode.sdk" ;; esac
	tar cf - -C "$X/host/simax" simax.h simax.m simax_engines.m simax_unity.m simax_pixels.m simax_actions.m simax_controls.m simax_lists.m simax_events.m simax_tree.m | build a64ax "$X/host/simax/arm64$SUF/libsimax.dylib" "$axsdk $CC \
		-O1 -Wall -Wno-unused-function -Wno-deprecated-declarations -Wno-unguarded-availability-new -fobjc-arc -dynamiclib \
		-framework Foundation -framework CoreGraphics -framework QuartzCore -framework UIKit $axweb -o libsimax.dylib simax.m simax_engines.m simax_unity.m simax_pixels.m simax_actions.m simax_controls.m simax_lists.m simax_events.m simax_tree.m"
	devsign lib "$X/host/simax/arm64$SUF/libsimax.dylib" ;;
simaudio)
	# Speed 27: the audio devices (CoreAudio HAL stand-in, host/simaudio) for arm64 processes:
	# no CoreAudio references: the translator redirects CoreAudio's entries to it (entries.h, linux/arm64jit/audio.cpp)
	tar cf - -C "$X/host/simaudio" simaudio.c playing.h entries.h | build a64sa "$X/host/simaudio/arm64$SUF/libsimaudio.dylib" "$CC \
		-O2 -Wall -Wno-unused-function -dynamiclib -framework CoreFoundation \
		-o libsimaudio.dylib simaudio.c" ;;
simfb)
	tar cf - -C "$X/host/simfb" simfb.c | build a64fb "$X/host/simfb/arm64$SUF/SimFramebuffer.framework/SimFramebuffer" "$CC \
		-DWIDTH0=1206 -DHEIGHT0=2622 -O1 -Wall -Wno-unused-parameter -fvisibility=hidden -dynamiclib \
		-install_name /System/Library/PrivateFrameworks/SimFramebuffer.framework/SimFramebuffer -framework CoreFoundation \
		-framework CoreGraphics -framework IOSurface -lobjc -o SimFramebuffer simfb.c" ;;
metalhostd)
	# arm64 sim target. Runs under the A64 JIT; talks to native mtlvk.
	tar cf - -C "$X/host/metalhostd" vkmtl.m vkmtl_proto.h vkmtl_reach.h metalhostd.m | build_exe a64mtl "$X/host/metalhostd/arm64$SUF/metalhostd" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new \
		-fno-objc-arc -framework Foundation -framework Metal -framework IOSurface -lobjc -o metalhostd metalhostd.m vkmtl.m" ;;
iosurfaced)
	# Foundation + IOKit (IOCFSerialize), not IOSurface.framework.
	tar cf - -C "$X/host/iosurfaced" iosurfaced.m -C "$X/host/common" machcompat.h iosurfkeys.h | build_exe a64ios "$X/host/iosurfaced/arm64$SUF/iosurfaced" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new \
		-fno-objc-arc -framework Foundation -framework IOKit -lobjc -o iosurfaced iosurfaced.m" ;;
mtlprobe)
	tar cf - -C "$X/tests/metal" mtlprobe.m shaders/probe_metallib.h shaders/probe_source.h |
	build_exe a64probe "$X/tests/metal/arm64$SUF/mtlprobe" "$CC -O1 -g -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new \
		-fobjc-arc -framework Foundation -framework Metal -framework IOSurface -o mtlprobe mtlprobe.m" ;;
idroid-installd)
	# iDroid's app installer for a retail iPhone or iPad (guest/installer of x86Sim's fork, external/idroid), built here
	# instead of taken from iDroid's APK for the fork's changes (it registers an app alone: core retail/install.rs);
	# build/retail.sh puts it in the guest's /usr/libexec
	[ -n "$RETAIL" ] || { echo "idroid-installd: a real system only (X86SIM_PLATFORM=iphoneos|appletvos|watchdevice|visiondevice)" >&2; exit 1; }
	tar cf - -C "$X/external/idroid/guest/installer" . | build_exe a64installd "$X/host/idroid/arm64$SUF/idroid-installd" "$CC \
		-O1 -Wall -fobjc-arc -framework Foundation -o idroid-installd idroid-installd.m"
	devsign exe "$X/host/idroid/arm64$SUF/idroid-installd" "$X/external/idroid/guest/installer/entitlements.plist" ;;
idroid-dns)
	# iDroid's name lookups through the host's resolver, and the network service configd needs (guest/dns of x86Sim's
	# fork), for a retail Apple TV, Watch and Vision Pro: an iPhone's and a Mac's come with iDroid's APK (build/retail.sh)
	[ -n "$RETAIL" ] || { echo "idroid-dns: a real system only (X86SIM_PLATFORM=appletvos|watchdevice|visiondevice)" >&2; exit 1; }
	tar cf - -C "$X/external/idroid/guest/dns" idroid-dns.c | build_exe a64dns "$X/host/idroid/arm64$SUF/idroid-dns" "$CC \
		-O1 -Wall -fblocks -framework CoreFoundation -framework SystemConfiguration -o idroid-dns idroid-dns.c"
	devsign exe "$X/host/idroid/arm64$SUF/idroid-dns" "$X/external/idroid/guest/dns/idroid-dns.entitlements" ;;
idroid-camera)
	# iDroid's capture provider for a retail iPhone's or iPad's cameracaptured (guest/camera of x86Sim's fork; its own
	# scripts/build-camera.sh): x86sim camera feeds it (core retail/camera.rs). vImage's headers are the Mac SDK's: the
	# phone SDKs made from a firmware have none
	[ "$SUF" = -iphoneos ] || { echo "idroid-camera: real iOS only (X86SIM_PLATFORM=iphoneos)" >&2; exit 1; }
	tar cf - -C "$X/external/idroid" guest/camera guest/carplay | build a64ispcam "$X/host/idroid/arm64$SUF/ISP.mediacapture" "
		$CC -O2 -w -fno-autolink -fno-objc-arc -iframework $X/sdks/MacOSX.sdk/System/Library/Frameworks/Accelerate.framework/Frameworks \
		-c guest/camera/provider.m guest/camera/preview-layer.m guest/camera/encoder.m &&
		$CC -dynamiclib -framework Foundation -framework CoreMedia -framework CoreVideo -framework Accelerate -framework CoreFoundation \
		-framework VideoToolbox -Wl,-undefined,dynamic_lookup -install_name /System/Library/MediaCapture/ISP.mediacapture \
		-o ISP.mediacapture provider.o preview-layer.o encoder.o"
	devsign lib "$X/host/idroid/arm64$SUF/ISP.mediacapture" ;;
openurl)
	# arm64 sim target. Linux inotify via svc #0xfffe.
	tar cf - -C "$X/host/openurl" openurl.m devctl.m bridge.m own.m mac.m openurl.entitlements -C "$X/host/common" machcompat.h hswire.h applink.h | build_exe a64openurl "$X/host/openurl/arm64$SUF/openurl" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations \
		-fobjc-arc -framework Foundation $([ "$SUF" != -macos ] || echo -framework AppKit -framework CoreServices) -Wl,-sectcreate,__TEXT,__entitlements,openurl.entitlements -o openurl openurl.m"
	devsign exe "$X/host/openurl/arm64$SUF/openurl" "$X/host/openurl/openurl.entitlements" ;;
later)
	# a retail device's services on demand (core retail/later.rs): has launchd start what a boot left out
	[ -n "$RETAIL" ] || { echo "later: a retail device's (X86SIM_PLATFORM=iphoneos)" >&2; exit 1; }
	tar cf - -C "$X/host/later" later.c later.entitlements | build_exe a64later "$X/host/later/arm64$SUF/later" "$CC \
		-O1 -Wall -Wno-availability -Wl,-sectcreate,__TEXT,__entitlements,later.entitlements -o later later.c"
	devsign exe "$X/host/later/arm64$SUF/later" "$X/host/later/later.entitlements" ;;
simpair)
	# a paired retail iPhone's and Watch's daemons (core retail/pair.rs): what they say to the other device, and the pairing
	[ -n "$RETAIL" ] || { echo "simpair: a retail iPhone's or Watch's (X86SIM_PLATFORM=iphoneos|watchdevice)" >&2; exit 1; }
	tar cf - -C "$X/host/simpair" simpair.m | build a64pair "$X/host/simpair/arm64$SUF/libsimpair.dylib" "$CC \
		-O1 -Wall -fobjc-arc -dynamiclib -framework Foundation -install_name @rpath/libsimpair.dylib -o libsimpair.dylib simpair.m"
	devsign lib "$X/host/simpair/arm64$SUF/libsimpair.dylib" ;;
macax)
	[ "$SUF" = -macos ] || { echo "macax: a Mac's (X86SIM_PLATFORM=macos)" >&2; exit 1; }
	tar cf - -C "$X/host/macax" macax.m macax.entitlements | build_exe a64macax "$X/host/macax/arm64$SUF/macax" "$CC \
		-O1 -g -Wall -fobjc-arc -framework Foundation -framework AppKit -framework ApplicationServices -Wl,-sectcreate,__TEXT,__entitlements,macax.entitlements -o macax macax.m"
	devsign exe "$X/host/macax/arm64$SUF/macax" "$X/host/macax/macax.entitlements" ;;
simbridge)
	# x86Sim's stand-in for Apple's CoreSimulatorBridge (X86SIM_BRIDGE=standin: the com.apple.CoreSimulator.bridge job,
	# answering host_support; docs/protocols/BRIDGE.md). Frameworks by name at run time: one source for every platform.
	tar cf - -C "$X/host/simbridge" simbridge.m apps.m settings.m simbridge.entitlements -C "$X/host/common" machcompat.h hswire.h applink.h | build_exe a64simbridge "$X/host/simbridge/arm64$SUF/simbridge" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations \
		-fobjc-arc -fobjc-arc-exceptions -framework Foundation -Wl,-sectcreate,__TEXT,__entitlements,simbridge.entitlements -o simbridge simbridge.m" ;;
netconfig)
	# Speed 26: the host network configuration into com.x86sim.host-configd (mksimdevice skips the job when this build
	# is missing: the arm64 phone then had no network state and every request failed "offline", -1009)
	tar cf - -C "$X/host/netconfig" netconfig.m | build_exe a64netcfg "$X/host/netconfig/arm64$SUF/netconfig" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -fobjc-arc -framework Foundation -framework SystemConfiguration \
		-o netconfig netconfig.m" ;;
fpsim2host)
	# Speed 16: the FileProvider sim2host stand-in (job com.x86sim.fpsim2host, started when Files opens)
	tar cf - -C "$X/host/fpsim2host" fpsim2host.m | build_exe a64fpsh "$X/host/fpsim2host/arm64$SUF/fpsim2host" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -fobjc-arc -framework Foundation -o fpsim2host fpsim2host.m" ;;
ideagent)
	# Xcode's side of testmanagerd's IDE session (x86sim test X86SIM_XCTEST_IDE=1): Apple's DTX and XCTest classes,
	# dlopened in the phone (host/ideagent/DESIGN.md)
	tar cf - -C "$X/host/ideagent" ideagent.m | build_exe a64ideag "$X/host/ideagent/arm64$SUF/ideagent" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -fobjc-arc -framework Foundation -o ideagent ideagent.m"
	devsign exe "$X/host/ideagent/arm64$SUF/ideagent" "$X/host/ideagent/iphoneos.entitlements" ;;
nisimhost)
	# the Nearby Interaction host-service stand-in (job com.x86sim.nisimhost, started at an NISession's first lookup)
	tar cf - -C "$X/host/nisimhost" nisimhost.c | build_exe a64nish "$X/host/nisimhost/arm64$SUF/nisimhost" "$CC \
		-O1 -g -Wall -o nisimhost nisimhost.c" ;;
bluetoothsim)
	# Bluetooth LE with virtual peripherals: bluetoothd's com.apple.server.bluetooth.le.att.xpc (job
	# com.x86sim.bluetoothsim, started at a CBManager's first lookup; x86sim bluetooth)
	tar cf - -C "$X/host/bluetoothsim" bluetoothsim.m | build_exe a64btsim "$X/host/bluetoothsim/arm64$SUF/bluetoothsim" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -fobjc-arc -framework Foundation -o bluetoothsim bluetoothsim.m"
	[ "$SUF" != -iphoneos ] || devsign exe "$X/host/bluetoothsim/arm64$SUF/bluetoothsim" ;;
fseventsd)
	# the Mac fseventsd stand-in (job com.x86sim.fseventsd, com.apple.FSEvents, started at the first lookup)
	tar cf - -C "$X/host/fseventsd" fseventsd.c -C "$X/host/common" machcompat.h | build_exe a64fsed "$X/host/fseventsd/arm64$SUF/fseventsd" "$CC \
		-O1 -g -Wall -o fseventsd fseventsd.c" ;;
mmhost)
	# the FoundationModels host-service stand-in (job com.x86sim.mmhost, com.apple.modelmanager.simulator, only with
	# X86SIM_FM_RELAY; relays to a Mac through x86sim ctl fmrelay)
	tar cf - -C "$X/host/mmhost" mmhost.c xpcwire.h | build_exe a64mmh "$X/host/mmhost/arm64$SUF/mmhost" "$CC \
		-O1 -g -Wall -o mmhost mmhost.c" ;;
simhid)
	# x86Sim's own SimulatorHID (backboardd's SIMULATOR_HID_SYSTEM_MANAGER when Apple's from Xcode.xip is not set up):
	# a drop-in for Apple's, fed Indigo messages by host/indigohid as Apple's is (docs/protocols/SIMHID.md). Xcode's
	# WatchSimulator.sdk has no IOKit (private on watchOS): SIMHID_IOKIT_TBD names an IOKit.tbd to link against there
	# (the iOS simulator SDK's one with its targets changed is enough: the symbols are the same, backboardd loads IOKit)
	fw=
	if [ "${X86SIM_PLATFORM:-ios}" = watchos ] && [ ! -d "$(xcrun -sdk $SIMSDK --show-sdk-path)/System/Library/Frameworks/IOKit.framework" ]; then
		mkdir -p "$W/fw/IOKit.framework"
		sed 's/arm64-ios-simulator/arm64-watchos-simulator/g; s/x86_64-ios-simulator/x86_64-watchos-simulator/g' \
			"${SIMHID_IOKIT_TBD:-$SDK_IOS/System/Library/Frameworks/IOKit.framework/IOKit.tbd}" > "$W/fw/IOKit.framework/IOKit.tbd"
		fw="-F $W/fw"
	fi
	tar cf - -C "$X/host/simhid" simhid.m -C "$X/host/indigohid" hinge.h -C "$X/host/common" machcompat.h | build a64hid "$X/host/simhid/arm64$SUF/SimulatorHID.framework/SimulatorHID" "$CC \
		-O1 -Wall -Wno-unused-parameter -fno-objc-arc -dynamiclib -install_name /System/Library/PrivateFrameworks/SimulatorHID.framework/SimulatorHID \
		$fw -framework Foundation -framework IOKit -lobjc -o SimulatorHID simhid.m"
	case ${X86SIM_PLATFORM:-ios} in tvos) bp=AppleTVSimulator ;; watchos) bp=WatchSimulator ;; xros) bp=XRSimulator ;; *) bp=iPhoneSimulator ;; esac
	p=$X/host/simhid/arm64$SUF/SimulatorHID.framework/Info.plist
	printf '{"CFBundleExecutable": "SimulatorHID", "CFBundleIdentifier": "com.x86sim.SimulatorHID", "CFBundleInfoDictionaryVersion": "6.0",
		"CFBundleName": "SimulatorHID", "CFBundlePackageType": "FMWK", "CFBundleSupportedPlatforms": ["%s"], "CFBundleVersion": "1",
		"NSPrincipalClass": "SimHIDSystem"}' "$bp" > "$p" && plutil -convert xml1 "$p" ;;
indigohid)
	# the host side of backboardd's SimulatorHID, Apple's or x86Sim's own (job com.x86sim.indigohid, MachServices
	# IndigoHIDRegistrationPort): x86Sim's input (simhid.sock) as the Indigo messages Xcode's SimulatorKit sends
	# (docs/protocols/SIMHID.md)
	tar cf - -C "$X/host/indigohid" indigohid.c indigo.h wheel.h indigohid.entitlements -C "$X/host/common" machcompat.h | build_exe a64ind "$X/host/indigohid/arm64$SUF/indigohid" "$CC \
		-O1 -g -Wall -framework CoreFoundation -Wl,-sectcreate,__TEXT,__entitlements,indigohid.entitlements -o indigohid indigohid.c"
	# the iPhone Duo's hinge (iOS only): a bundle that runs Apple's SimulatorHID and adds the hinge services
	if [ "${X86SIM_PLATFORM:-ios}" = ios ]; then
		tar cf - -C "$X/host/indigohid" hinge.m hinge.h | build a64hinge "$X/host/indigohid/arm64/X86SimHinge.framework/X86SimHinge" "$CC \
			-O1 -Wall -fno-objc-arc -dynamiclib -framework Foundation -framework IOKit -lobjc -o X86SimHinge hinge.m"
		p=$X/host/indigohid/arm64/X86SimHinge.framework/Info.plist
		echo '{"CFBundleExecutable": "X86SimHinge", "CFBundleIdentifier": "com.x86sim.X86SimHinge", "CFBundlePackageType": "FMWK",
			"NSPrincipalClass": "X86SimHingeHIDSystem", "CFBundleSupportedPlatforms": ["iPhoneSimulator"]}' > "$p" && plutil -convert xml1 "$p"
	fi ;;
pairsimhost)
	# a paired iPhone + Apple Watch (job com.x86sim.pairsimhost, RunAtLoad on a paired device): the IDS relay between
	# the two devices' ids_simd and CoreSimulatorBridge's pairing calls (iOS and watchOS builds)
	tar cf - -C "$X/host/pairsimhost" pairsimhost.m pairsimhost.entitlements -C "$X/host/common" machcompat.h | build_exe a64pair "$X/host/pairsimhost/arm64$SUF/pairsimhost" "$CC \
		-O1 -g -Wall -Wno-deprecated-declarations -Wno-arc-performSelector-leaks -fobjc-arc -framework Foundation \
		-Wl,-sectcreate,__TEXT,__entitlements,pairsimhost.entitlements -o pairsimhost pairsimhost.m" ;;
simswt)
	# x86sim test's helper in the test process (Swift Testing's events, XCTest issue stacks): built against Xcode's
	# <Platform>.platform Testing.framework (x86sim dev setup sdk --xip; X86SIM_XCTEST_PLATFORMS = its Platforms dir).
	# Beside it: the Testing symbols it imports (x86sim test uses it only with a Testing that exports them all) and the
	# hash of the sources it was built from (a checkout with other sources builds its own: core xctest/targets.rs simswt())
	declare -A pn=([ios]=iPhoneSimulator [tvos]=AppleTVSimulator [watchos]=WatchSimulator [xros]=XRSimulator)
	pl=${X86SIM_XCTEST_PLATFORMS:-$HOME/.config/swiftpm/swift-sdks/darwin.artifactbundle/Developer/Platforms}/${pn[${X86SIM_PLATFORM:-ios}]}.platform
	D=$X/host/simswt/arm64$SUF
	mkdir -p "$D" && "$X/host/simswt/build.sh" "$pl" "${X86SIM_PLATFORM:-ios}" "$W/libsimswt.dylib"
	nm=$(command -v llvm-nm || echo "$X/sdks/swift-6.4.2/usr/bin/llvm-nm")
	"$nm" -u "$W/libsimswt.dylib" | awk '{print $NF}' | grep '^_\$s7Testing' | LC_ALL=C sort -u > "$D/libsimswt.imports"
	(cd "$X/host/simswt" && cat $(LC_ALL=C ls -p | grep -v /) | sha256sum | cut -c1-16) > "$D/libsimswt.src"
	mv "$W/libsimswt.dylib" "$D/libsimswt.dylib" ;;
xcrt)
	# x86sim's xcresulttool in a simulator (core xctest/xcrt.rs): the shim its patched copy loads and the batch runner,
	# prebuilt (a release has no toolchain, issue #184); xcrt.src is the hash of the sources they were built from
	D=$X/host/xcrt/arm64$SUF; F=
	case ${X86SIM_PLATFORM:-ios} in tvos|watchos) F="-DXCRT_NO_IMPORTANT_USAGE -framework CoreFoundation" ;; esac
	T27=$(echo "$T" | sed 's/[0-9][0-9.]*-simulator$/27.0-simulator/')
	(cd "$X/host/xcrt" && cat $(LC_ALL=C ls -p | grep -v /) | sha256sum | cut -c1-16) > "$W/xcrt.src"
	xcrun -sdk $SIMSDK clang $T27 -O1 -dynamiclib -install_name /usr/lib/libxcrtshim.dylib $F -o "$W/libxcrtshim.dylib" "$X/host/xcrt/xcrtshim.c"
	xcrun -sdk $SIMSDK clang $T27 -O1 -o "$W/batch" "$X/host/xcrt/batch.c"
	mkdir -p "$D" && mv "$W/libxcrtshim.dylib" "$W/batch" "$W/xcrt.src" "$D/" ;;
coremlc)
	# `x86sim tool coremlc`'s compiler (core dev/coremlc): Core ML's model compiler from the iOS runtime, run without a
	# device; iOS only (it compiles for every platform). coremlc.src: the first 16 hex digits of coremlc.m's sha256
	[ -z "$SUF" ] || { echo "coremlc: iOS only" >&2; exit 1; }
	D=$X/host/coremlc/arm64
	sha256sum "$X/host/coremlc/coremlc.m" | cut -c1-16 > "$W/coremlc.src"
	xcrun -sdk $SIMSDK clang $T -O1 -fobjc-arc -framework Foundation -framework CoreML -o "$W/coremlc" "$X/host/coremlc/coremlc.m"
	mkdir -p "$D" && mv "$W/coremlc" "$W/coremlc.src" "$D/" ;;
*) echo "unknown target: $w" >&2; exit 1 ;;
esac; done
file "$X"/host/sim*/arm64$SUF/*/* "$X"/host/sim*/arm64$SUF/*/*/* \
	"$X"/host/metalhostd/arm64$SUF/metalhostd "$X"/host/iosurfaced/arm64$SUF/iosurfaced \
	"$X"/tests/metal/arm64$SUF/mtlprobe "$X"/host/openurl/arm64$SUF/openurl "$X"/host/netconfig/arm64$SUF/netconfig "$X"/host/fpsim2host/arm64$SUF/fpsim2host 2>/dev/null | grep -i mach || true
