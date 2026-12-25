#!/usr/bin/env python3
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""Every icon the components ask for by name is one Ember draws.

  check_icon_names.py <tick-tock-themes> <component source>...

Reads each component's src/ for icon names: tt- names anywhere, the icon of a
menu item or slice (JSON, QML, C++), each value of a QML or JS lookup table of
icons (`({ camera: "tt-camera", printer: "printer" })[id]`), and Icon= in
desktop files. Each must be

- a tt- glyph of tick-tock-themes,
- a freedesktop name Ember has a glyph for (its icons/freedesktop.txt), or
- in exceptions.txt beside this file, with the reason it is not Ember's.

With Breeze installed, an exception must also exist there: a name that no
theme has draws nothing. And in a static pie, two slices side by side may not
wear one icon, unless exceptions.txt allows it.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BREEZE = "/usr/share/icons/breeze"
NAME = r"([a-z][a-z0-9]*(?:-[a-z0-9]+)+|configure|folder|search|globe|delete|unlock|download)"
PATTERNS = {
    # icon: "x", icon.name: "x", iconName: "x", and both sides of a choice.
    ".qml": [rf'\bicon(?:\.name|Name)?:\s*"{NAME}"', rf'\bicon(?:\.name|Name)?:[^"\n]*\?\s*"{NAME}"', rf'\bicon(?:\.name|Name)?:[^"\n]*\?\s*"[^"]*"\s*:\s*"{NAME}"',
             rf'\?\s*"{NAME}"\s*:\s*"tt-'],
    # item.icon = "x"; {u"icon"_s, u"x"_s}; leaf("id", "Label", "x", ...) and a choice there.
    ".cpp": [rf'\bicon\s*=\s*u?"{NAME}"', rf'"icon"(?:_s)?\s*,\s*u?"{NAME}"', rf'"[a-z0-9-]+",\s*"[A-Z][^"]*",\s*"{NAME}"', rf'\?\s*"{NAME}"\s*:\s*"tt-'],
    ".json": [rf'"[Ii]con"\s*:\s*"{NAME}"'],
    ".desktop": [rf"^Icon={NAME}$"],
}
PATTERNS[".js"] = PATTERNS[".qml"]
PATTERNS[".h"] = PATTERNS[".cpp"]
TT = re.compile(r'"(tt-[a-z0-9]+(?:-[a-z0-9]+)*)"')
# A lookup table of icons in QML or JS, `({ camera: "tt-camera", printer: "printer" })[id]`:
# with one tt- glyph in it, each of its values is an icon name, one word or more.
ICON_MAP = re.compile(r'\(\{([^{}]*"tt-[^{}]*)\}\)\s*\[')
MAP_VALUE = re.compile(r'\b[A-Za-z_][A-Za-z0-9_]*\s*:\s*"([a-z][a-z0-9]*(?:-[a-z0-9]+)*)"')
COMMENT = re.compile(r"^\s*(//|\*|/\*|#)")


def lines(path):
    with open(path, encoding="utf-8", errors="replace") as file:
        return file.read().split("\n")


def rows(path):
    return [line.split("\t") for line in lines(path) if line.strip() and not line.startswith("#")]


def asked(root):
    """Each icon name in a component's sources: name, file, line."""
    for folder, _, files in os.walk(os.path.join(root, "src")):
        for file in sorted(files):
            # The themes' own name tables say what stands in for a glyph.
            if file in ("iconsource.cpp", "demo-menu.json"):
                continue
            suffix = os.path.splitext(file[:-3] if file.endswith(".in") else file)[1]
            if suffix not in PATTERNS:
                continue
            path = os.path.join(folder, file)
            for number, line in enumerate(lines(path), 1):
                if suffix != ".desktop" and COMMENT.match(line):
                    continue
                found = set(TT.findall(line))
                for pattern in PATTERNS[suffix]:
                    found.update(re.findall(pattern, line))
                if suffix in (".qml", ".js"):
                    for table in ICON_MAP.findall(line):
                        found.update(MAP_VALUE.findall(table))
                for name in sorted(found):
                    yield name, os.path.relpath(path, os.path.dirname(root)), number


def pies(root):
    """Each static pie of a component: its file and its slices, level by level."""
    for folder, _, files in os.walk(os.path.join(root, "src")):
        for file in sorted(files):
            if not file.endswith(".json") or not (os.path.basename(folder) == "pies" or file.startswith("pies-")):
                continue
            with open(os.path.join(folder, file), encoding="utf-8") as source:
                stack = [json.load(source)]
            while stack:
                node = stack.pop()
                if isinstance(node, list):
                    if node and all(isinstance(n, dict) and "id" in n for n in node):
                        yield file, node
                    stack += node
                elif isinstance(node, dict):
                    stack += [v for v in node.values() if isinstance(v, (dict, list))]


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    themes = sys.argv[1]
    glyphs = {f[:-4] for f in os.listdir(os.path.join(themes, "icons/hicolor/scalable/actions")) if f.startswith("tt-")}
    glyphs |= {row[0].split("/")[-1] for row in rows(os.path.join(themes, "icons/freedesktop.txt"))}
    allowed = {row[0]: row[1] for row in rows(os.path.join(HERE, "exceptions.txt")) if row[0] != "same"}
    same = {(row[1], frozenset(row[2].split(","))) for row in rows(os.path.join(HERE, "exceptions.txt")) if row[0] == "same"}
    breeze = set()
    if os.path.isdir(BREEZE):
        for _, _, files in os.walk(BREEZE, followlinks=True):
            breeze |= {f[:-4] for f in files if f.endswith(".svg")}

    failed = 0
    used = set()
    count = 0
    for root in sys.argv[2:]:
        for name, file, number in asked(os.path.abspath(root)):
            count += 1
            if name in glyphs:
                continue
            used.add(name)
            if name not in allowed:
                failed += 1
                print(f"{file}:{number}: {name} is not an icon of Ember's. Use its glyph, or give the reason in tests/icons/exceptions.txt")
            elif breeze and name not in breeze and not allowed[name].startswith("nowhere:"):
                failed += 1
                print(f"{file}:{number}: {name} is in no icon theme, Breeze included: it draws nothing")
        for file, level in pies(os.path.abspath(root)):
            wears = {}
            for item in level:
                if item.get("icon"):
                    wears.setdefault(item["icon"], []).append(item["id"])
            for icon, ids in wears.items():
                if len(ids) > 1 and (file, frozenset(ids)) not in same:
                    failed += 1
                    print(f"{file}: {', '.join(ids)} all wear {icon}")
    for name in sorted(set(allowed) - used):
        print(f"note: the exception for {name} is not needed any more")
    print(f"{count} icon names, {len(used & set(allowed))} exceptions, {failed} failed")
    if count < 200:
        sys.exit("too few names: the search no longer finds them")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
