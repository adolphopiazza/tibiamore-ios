#!/usr/bin/env python3
"""Checks Localizable.xcstrings against the project's languages and the Swift code.

Reports three things:
  1. Keys without a finished translation in a supported language.
  2. Keys used in code but absent from the catalog.
  3. Text that is probably shown to the user but isn't in the catalog. These come
     from plain String properties, so a person has to decide (Tibia names such as
     Rashid stay untranslated).

Exits with 1 when it finds anything in 1 or 2.
"""

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(subprocess.check_output(
    ["git", "-C", str(Path(__file__).parent), "rev-parse", "--show-toplevel"], text=True).strip())
CATALOG = ROOT / "Tibia More/Common/Localizable.xcstrings"
PROJECT = ROOT / "Tibia More.xcodeproj/project.pbxproj"
SOURCES = ROOT / "Tibia More"

STRING = r'"((?:[^"\\\n]|\\.)*)"'

# SwiftUI calls whose first unlabelled string is a localization key.
LOCALIZED_CALL = re.compile(
    r'(?:\b(?:Text|Button|Label|Section|LabeledContent|Picker|TextField|SecureField|Toggle|'
    r'ProgressView|ContentUnavailableView|Link|Menu|NavigationLink|DisclosureGroup|GroupBox|'
    r'LocalizedStringKey|LocalizedStringResource)|'
    r'\.(?:navigationTitle|alert|confirmationDialog|accessibilityLabel|accessibilityHint|'
    r'accessibilityValue|help))\(\s*' + STRING)
LOCALIZED_ARGUMENT = re.compile(r'\b(?:prompt|String\(localized):\s*' + STRING)
LOCALIZED_SUFFIX = re.compile(STRING + r'\.localized\b')

# Plain String properties and arguments that usually end up on screen.
TITLE_PROPERTY = re.compile(
    r'\b(?:viewTitle|title|description)\b\s*(?::\s*String\s*)?[=:]\s*' + STRING)
TITLE_COMPUTED = re.compile(r'\bvar\s+(?:title|description|name)\s*:\s*String\s*\{')
RETURNED = re.compile(r'(?:\breturn\s+|^\s*)' + STRING + r'\s*$', re.MULTILINE)

SPECIFIER = re.compile(r'%(?:\d+\$)?(?:lld|llu|ld|lu|lf|[@dufg])')
PLACEHOLDER = "\0"


def block_end(text, start):
    """Index just after the brace that closes the one at `start`."""
    depth = 0
    for index in range(start, len(text)):
        if text[index] == "{":
            depth += 1
        elif text[index] == "}":
            depth -= 1
            if depth == 0:
                return index + 1
    return len(text)


def blank(match):
    return re.sub(r"[^\n]", " ", match.group(0))


def without_previews_and_comments(text):
    text = re.sub(r"/\*.*?\*/", blank, text, flags=re.DOTALL)
    text = re.sub(r"(?m)(^|\s)//.*$", blank, text)
    while (start := text.find("#Preview")) != -1:
        brace = text.find("{", start)
        end = block_end(text, brace) if brace != -1 else len(text)
        text = text[:start] + re.sub(r"[^\n]", " ", text[start:end]) + text[end:]
    return text


def normalized(key):
    """Makes `\\(value)` in code comparable with `%@` or `%1$lld` in the catalog."""
    result, index = "", 0
    while index < len(key):
        if key.startswith("\\(", index):
            depth, index = 1, index + 2
            while index < len(key) and depth:
                depth += {"(": 1, ")": -1}.get(key[index], 0)
                index += 1
            result += PLACEHOLDER
        else:
            result += key[index]
            index += 1
    result = result.replace('\\"', '"').replace("\\n", "\n").replace("\\\\", "\\")
    return SPECIFIER.sub(PLACEHOLDER, result)


def is_translated(localization):
    """True when every string, including plural and device variations, is finished."""
    if not localization:
        return False
    units = []

    def collect(node):
        for name, child in node.items():
            if name == "stringUnit":
                units.append(child)
            elif isinstance(child, dict):
                collect(child)

    collect(localization)
    return bool(units) and all(
        unit.get("state") == "translated" and unit.get("value", "").strip() for unit in units)


def project_languages(source):
    regions = re.search(r"knownRegions = \((.*?)\);", PROJECT.read_text(), re.DOTALL).group(1)
    languages = [region.strip().strip('"') for region in regions.split(",")]
    return [language for language in languages if language not in ("", "Base", source)]


def missing_translations(catalog, languages):
    source = catalog["sourceLanguage"]
    for key, entry in catalog["strings"].items():
        if entry.get("shouldTranslate") is False or not key.strip():
            continue
        localizations = entry.get("localizations", {})
        missing = [language for language in languages
                   if not is_translated(localizations.get(language))]
        # A key such as "Rashid.Alert" isn't readable, so it needs source text as well.
        if re.fullmatch(r"\w+(\.\w+)+", key) and not is_translated(localizations.get(source)):
            missing.insert(0, source)
        if missing:
            yield key, missing


def strings_in_code():
    """Yields (key, file:line, certain) for each string that looks user-facing."""
    for path in sorted(SOURCES.rglob("*.swift")):
        text = without_previews_and_comments(path.read_text())

        def location(offset):
            return f"{path.relative_to(ROOT)}:{text.count(chr(10), 0, offset) + 1}"

        for pattern in (LOCALIZED_CALL, LOCALIZED_ARGUMENT, LOCALIZED_SUFFIX):
            for match in pattern.finditer(text):
                yield match.group(1), location(match.start(1)), True
        for match in TITLE_PROPERTY.finditer(text):
            yield match.group(1), location(match.start(1)), False
        for match in TITLE_COMPUTED.finditer(text):
            body_start = match.end() - 1
            body = text[body_start:block_end(text, body_start)]
            for returned in RETURNED.finditer(body):
                yield returned.group(1), location(body_start + returned.start(1)), False


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--language", action="append", metavar="CODE",
                        help="check this language instead of the project's (repeatable), "
                             "for example a planned one such as de")
    arguments = parser.parse_args()

    catalog = json.loads(CATALOG.read_text())
    languages = arguments.language or project_languages(catalog["sourceLanguage"])
    known = {normalized(key) for key in catalog["strings"]}

    missing = list(missing_translations(catalog, languages))
    absent, possible = {}, {}
    for key, where, certain in strings_in_code():
        plain = normalized(key)
        if plain in known or not re.search(r"[^\W\d_]", plain.replace(PLACEHOLDER, "")):
            continue
        (absent if certain else possible).setdefault(key, []).append(where)
    possible = {key: where for key, where in possible.items() if key not in absent}

    print(f"Languages: {catalog['sourceLanguage']} (source), {', '.join(languages)}")
    print(f"Keys in catalog: {len(catalog['strings'])}")

    print(f"\nMissing translations: {len(missing)}")
    for key, missing_languages in missing:
        print(f"  {json.dumps(key, ensure_ascii=False)}: {', '.join(missing_languages)}")

    for title, found in (("Used in code but not in the catalog", absent),
                         ("Probably shown to the user but not in the catalog (check by hand)", possible)):
        print(f"\n{title}: {len(found)}")
        for key, places in sorted(found.items()):
            print(f'  "{key}"')
            for place in places:
                print(f"    {place}")

    return 1 if missing or absent else 0


if __name__ == "__main__":
    sys.exit(main())
