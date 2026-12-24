#!/usr/bin/env bash
# Takes screenshots of the app in the iOS Simulator, in light and dark mode.
# Runs on macOS (CI: .github/workflows/app.yml).
#
#   scripts/screenshots.sh build/Build/Products/Debug-iphonesimulator/ColorGame.app screenshots
#
# The app reads launch arguments (App/Sources/Launch.swift) to open each screen
# with a fixed board, so the pictures are the same on every run.
set -euo pipefail

app="$1"
out="$2"
bundle_id="com.egenesio.colorgame"
mkdir -p "$out"

# Newest iOS runtime, and a simulator for a device type on it (created if missing).
runtime=$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
rs = [r for r in json.load(sys.stdin)["runtimes"] if r["platform"] == "iOS"]
print(max(rs, key=lambda r: tuple(int(x) for x in r["version"].split(".")))["identifier"])
')
echo "Runtime: $runtime"

# $1: device type name pattern (python regex). Prints a UDID, or nothing if no such type.
simulator() {
  xcrun simctl list -j | python3 -c '
import json, re, sys, subprocess
data = json.load(sys.stdin)
pattern, runtime = sys.argv[1], sys.argv[2]
for d in data["devices"].get(runtime, []):
    if d.get("isAvailable", True) and re.fullmatch(pattern, d["name"]):
        print(d["udid"]); sys.exit()
supported = {t["identifier"] for r in data["runtimes"] if r["identifier"] == runtime for t in r.get("supportedDeviceTypes", [])}
for t in sorted(data["devicetypes"], key=lambda t: t["name"], reverse=True):
    if re.fullmatch(pattern, t["name"]) and (not supported or t["identifier"] in supported):
        print(subprocess.check_output(["xcrun", "simctl", "create", t["name"], t["identifier"], runtime], text=True).strip()); sys.exit()
' "$1" "$runtime"
}

# Prints "blank" if the picture is one flat colour between the status bar and the home indicator,
# else "drawn". Blank means the app hasn't drawn its screen yet.
look() {
  local bmp
  bmp="$(mktemp -d)/shot.bmp"
  sips -s format bmp -z 400 200 "$1" --out "$bmp" >/dev/null
  python3 -c '
import struct, sys
data = open(sys.argv[1], "rb").read()
start = struct.unpack_from("<I", data, 10)[0]
width, height = struct.unpack_from("<ii", data, 18)
size = struct.unpack_from("<H", data, 28)[0] // 8
stride = (width * size + 3) // 4 * 4
rows = range(abs(height))
if height > 0:
    rows = rows[::-1]  # stored bottom up
low, high = [255] * 3, [0] * 3
for y in rows[abs(height) // 10 : abs(height) * 19 // 20]:
    row = data[start + y * stride : start + y * stride + width * size]
    for c in range(3):
        channel = row[c::size]
        low[c], high[c] = min(low[c], min(channel)), max(high[c], max(channel))
print("blank" if max(h - l for h, l in zip(high, low)) < 10 else "drawn")
' "$bmp"
}

# $1 udid, $2 file. Slow runners can still be on the launch screen, so a blank picture is retaken.
capture() {
  local try state
  for try in 1 2 3 4 5; do
    xcrun simctl io "$1" screenshot "$2" >/dev/null
    state=$(look "$2")
    [ "$state" = blank ] || return 0
    echo "$2 is blank (try $try)"
    sleep 4
  done
  echo "::error::$2 stayed blank"
  return 1
}

# $1 udid, $2 label, $3 content size, $4 appearances, $5... shots ("name|args")
shoot() {
  local udid="$1" label="$2" size="$3" appearances="$4"; shift 4
  echo "== $label: $(xcrun simctl list devices | grep "$udid")"
  xcrun simctl boot "$udid" 2>/dev/null || true
  xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl status_bar "$udid" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
  xcrun simctl ui "$udid" content_size "$size"
  xcrun simctl install "$udid" "$app"
  # The first launch on a fresh simulator can take longer than the wait below.
  xcrun simctl launch "$udid" "$bundle_id" >/dev/null
  sleep 10
  for appearance in $appearances; do
    xcrun simctl ui "$udid" appearance "$appearance"
    for shot in "$@"; do
      local name="${shot%%|*}" args="${shot#*|}"
      xcrun simctl terminate "$udid" "$bundle_id" 2>/dev/null || true
      # shellcheck disable=SC2086
      xcrun simctl launch "$udid" "$bundle_id" $args >/dev/null
      sleep 4
      capture "$udid" "$out/$label-$appearance-$name.png"
      echo "$out/$label-$appearance-$name.png"
    done
    # Back on the Home Screen, with the app's icon.
    xcrun simctl terminate "$udid" "$bundle_id" 2>/dev/null || true
    sleep 3
    xcrun simctl io "$udid" screenshot "$out/$label-$appearance-0-icon.png" >/dev/null
  done
  xcrun simctl shutdown "$udid" || true
}

home="1-home|-screen home"
play="2-play|-screen play -seed 3 -demoMoves 1"
shots=(
  "$home"
  "$play"
  "3-play-8x8|-screen play -seed 5 -demoMoves 14"
  "4-over|-screen over -seed 3 -demoMoves 12"
  "5-colorblind|-screen play -seed 5 -demoMoves 14 -colorblind YES"
  "6-settings|-screen settings"
  "7-accent|-screen play -seed 8 -demoMoves 3 -accent violet"
)

# The main set on a 6.3" Pro, light and dark.
shoot "$(simulator 'iPhone \d+ Pro')" pro large "light dark" "${shots[@]}"
# Smallest and largest screens.
small=$(simulator 'iPhone SE.*' || true)
[ -n "$small" ] || small=$(simulator 'iPhone \d+e')
shoot "$small" small large dark "$home" "$play"
shoot "$(simulator 'iPhone \d+ Pro Max')" max large dark "$home" "$play"
# Largest accessibility text size.
shoot "$(simulator 'iPhone \d+ Pro')" a11y-text accessibility-extra-extra-extra-large dark "$home" "$play" "${shots[3]}"
# Each translation, on the screens with the longest texts.
shoot "$(simulator 'iPhone \d+ Pro')" language large light \
  "it-home|-screen home -AppleLanguages (it) -AppleLocale it_IT" \
  "it-settings|-screen settings -AppleLanguages (it) -AppleLocale it_IT" \
  "fr-over|-screen over -seed 3 -demoMoves 12 -AppleLanguages (fr) -AppleLocale fr_FR" \
  "fr-settings|-screen settings -AppleLanguages (fr) -AppleLocale fr_FR" \
  "de-over|-screen over -seed 3 -demoMoves 12 -AppleLanguages (de) -AppleLocale de_DE" \
  "es-over|-screen over -seed 3 -demoMoves 12 -AppleLanguages (es) -AppleLocale es_ES" \
  "ja-home|-screen home -AppleLanguages (ja) -AppleLocale ja_JP" \
  "ja-settings|-screen settings -AppleLanguages (ja) -AppleLocale ja_JP"
