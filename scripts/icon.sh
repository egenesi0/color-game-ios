#!/usr/bin/env bash
# Checks that the built app has the Liquid Glass icon, and renders the icon in every style
# with Icon Composer's command line tool (part of Xcode 26).
#
#   scripts/icon.sh build/Build/Products/Debug-iphonesimulator/ColorGame.app screenshots
set -euo pipefail

app="$1"
out="$2"
icon="App/Resources/AppIcon.icon"
mkdir -p "$out"

name=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName' "$app/Info.plist")
[ "$name" = AppIcon ] || { echo "::error::The app has no AppIcon (got '$name')"; exit 1; }
info=$(xcrun assetutil --info "$app/Assets.car")
grep -q 'IconImageStack' <<<"$info" || { echo "::error::Assets.car has no layered icon"; exit 1; }
echo "Layered AppIcon found"

ictool="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
if [ ! -x "$ictool" ]; then
  echo "::warning::Icon Composer's ictool isn't in this Xcode, so the icon wasn't rendered"
  exit 0
fi
for style in Default Dark ClearLight ClearDark TintedLight TintedDark; do
  "$ictool" "$icon" --export-image --output-file "$out/icon-$style.png" \
    --platform iOS --rendition "$style" --width 1024 --height 1024 --scale 1 \
    || echo "::warning::Couldn't render the $style icon"
done
