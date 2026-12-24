"""Fails if a string catalog has missing or unused texts, or translations whose values don't match.

    python3 scripts/check_strings.py App/Resources/Localizable.xcstrings it fr de es ja
"""
import json
import re
import sys

PLACEHOLDER = re.compile(r"%(?:(\d+)\$)?(lld|@|d|lf)")


def placeholders(text):
    """The values a text shows, by position: "%2$lld %1$@" gives {1: "@", 2: "lld"}."""
    found = PLACEHOLDER.findall(text)
    return {int(position or i): kind for i, (position, kind) in enumerate(found, start=1)}


def problems(catalog, languages):
    for key, entry in sorted(catalog["strings"].items()):
        if entry.get("extractionState") == "stale":
            yield f"not used in the app any more: {key!r}"
        if not key.strip() or entry.get("shouldTranslate") is False:
            continue
        for language in languages:
            unit = entry.get("localizations", {}).get(language, {}).get("stringUnit", {})
            if unit.get("state") != "translated" or not unit.get("value"):
                yield f"no {language} translation: {key!r}"
            elif placeholders(unit["value"]) != placeholders(key):
                yield f"{language} shows different values: {key!r} -> {unit['value']!r}"


with open(sys.argv[1], encoding="utf-8") as file:
    catalog = json.load(file)
found = list(problems(catalog, sys.argv[2:]))
for problem in found:
    print(f"::error::{problem}")
print(f"{len(catalog['strings'])} texts, {len(sys.argv) - 2} translations each, {len(found)} problems")
sys.exit(1 if found else 0)
