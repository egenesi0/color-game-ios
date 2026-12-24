#!/usr/bin/env bash
# Checks that every text in the app is translated into all its languages.
# Runs on macOS after a build (CI: .github/workflows/app.yml).
#
#   scripts/strings.sh build build/Build/Products/Debug-iphonesimulator/ColorGame.app
#
# The compiler lists the texts it finds in .stringsdata files (SWIFT_EMIT_LOC_STRINGS). Xcode's
# xcstringstool merges them into a copy of the catalog, as Xcode does on a build, so a text that
# isn't in the catalog yet shows up there without translations.
set -euo pipefail

build="$1"
app="$2"
languages="it fr de es ja"

for language in en $languages; do
  [ "$language" = en ] || [ -f "$app/$language.lproj/Localizable.strings" ] ||
    { echo "::error::The app has no $language texts"; exit 1; }
done

copy="$(mktemp -d)/Localizable.xcstrings"
cp App/Resources/Localizable.xcstrings "$copy"
args=()
while IFS= read -r file; do
  args+=(--stringsdata "$file")
done < <(find "$build/Build/Intermediates.noindex/ColorGame.build" -name '*.stringsdata')
[ ${#args[@]} -gt 0 ] || { echo "::error::The build made no .stringsdata files"; exit 1; }
xcrun xcstringstool sync "$copy" "${args[@]}"

python3 "$(dirname "$0")/check_strings.py" "$copy" $languages
