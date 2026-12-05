#!/bin/bash
# On the Mac: run Xcode's actool symbol generation for one case. args: outdir platform device min ext frameworks backdeploy catalogs...
set -u
out=$1 plat=$2 dev=$3 min=$4 ext=$5 fw=$6 bd=$7; shift 7
mkdir -p "$out/compile"
a=( "$@" --compile "$out/compile" --output-format human-readable-text --notices --warnings
    --export-dependency-info "$out/deps" --output-partial-info-plist "$out/partial.plist"
    --compress-pngs --enable-on-demand-resources NO --development-region en )
for d in $dev; do a+=(--target-device "$d"); done
a+=(--minimum-deployment-target "$min" --platform "$plat"); [ -z "${NOBUNDLE:-}" ] && a+=(--bundle-identifier com.example.probe)
[ "$ext" != - ] && a+=(--generate-swift-asset-symbol-extensions "$ext")
if [ "$fw" != - ]; then IFS=+ read -ra fws <<< "$fw"; for x in ${fws[@]+"${fws[@]}"}; do a+=(--generate-asset-symbol-framework-support "$x"); done; fi
[ "$bd" != - ] && a+=(--generate-asset-symbol-backwards-deployment-support "$bd")
a+=(--generate-swift-asset-symbols "$out/GeneratedAssetSymbols.swift" --generate-objc-asset-symbols "$out/GeneratedAssetSymbols.h" --generate-asset-symbol-index "$out/GeneratedAssetSymbols-Index.plist")
xcrun actool "${a[@]}" > "$out/stdout" 2> "$out/stderr"
echo $? > "$out/status"
