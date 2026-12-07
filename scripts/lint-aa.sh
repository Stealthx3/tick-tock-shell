#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Anti-aliasing lint (audit OC-4; fix-pass rule 5): every QML Shape asks for
# the curve renderer, and no Canvas clips a path, because both stair-step
# visible edges at 1x.
#   scripts/lint-aa.sh [--known <file>] <file or folder>...
# Fails (exit 1) on:
#   - a `Shape {` (also `Alias.Shape {`) whose own block has no
#     `preferredRendererType: Shape.CurveRenderer`, or that asks for another
#     renderer (GeometryRenderer, SoftwareRenderer, ...);
#   - a Canvas context `.clip(` call in a .qml or .js file.
# A line that must stay as it is carries `lint-aa: allow <why>` in a comment
# (on the Shape's line or the clip's line); the reason is printed.
# --known <file>: problems already reported elsewhere, one per line,
#   "<path ending> <shape|clip> <why>"; they print as notes, not errors.
# Exit 2 on a usage error. Needs python3.
[ $# -gt 0 ] || { echo "usage: lint-aa.sh <file or folder>..." >&2; exit 2; }
exec python3 -I - "$@" <<'PY'
import os, re, sys

def blank(src):
    """Comments and string contents become spaces; newlines stay."""
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if src.startswith("//", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif src.startswith("/*", i):
            j = src.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", src[i:j])); i = j
        elif c in "\"'`":
            j = i + 1
            while j < n and src[j] != c:
                j += 2 if src[j] == "\\" else 1
            j = min(j + 1, n)
            out.append(c + re.sub(r"[^\n]", " ", src[i + 1:j - 1]) + (c if j - 1 > i else "")); i = j
        else:
            out.append(c); i += 1
    return "".join(out)

SHAPE = re.compile(r"(?<![\w.])(?:[A-Za-z_]\w*\.)?Shape\s*\{")
RENDERER = re.compile(r"\bpreferredRendererType\s*:\s*([\w.]+)")
CLIP = re.compile(r"\.\s*clip\s*\(")

problems, allowed = [], []
known = []
args = sys.argv[1:]
if args[:1] == ["--known"]:
    if len(args) < 3:
        print("usage: lint-aa.sh [--known <file>] <file or folder>...", file=sys.stderr)
        sys.exit(2)
    for line in open(args[1], encoding="utf-8"):
        f = line.split(None, 2)
        if f and not f[0].startswith("#") and len(f) >= 2:
            known.append((f[0], f[1], f[2].strip() if len(f) > 2 else ""))
    args = args[2:]

def report(path, ln, kind, what, lines):
    why = allow(lines, ln)
    if not why:
        for suffix, k, reason in known:
            if k == kind and (path == suffix or path.endswith("/" + suffix)):
                why = "known: " + (reason or "listed")
                break
    (allowed if why else problems).append((path, ln, what + (" (%s)" % why if why else "")))

def lineno(text, pos):
    return text.count("\n", 0, pos) + 1

def allow(lines, ln):
    m = re.search(r"lint-aa:\s*allow\b\s*(.*)", lines[ln - 1])
    return ("allowed: " + (m.group(1).strip() or "no reason given")) if m else None

def own_body(code, start):
    """Text of the block opened at code[start] == '{', nested blocks blanked."""
    depth, body, i = 0, [], start
    while i < len(code):
        c = code[i]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                break
        body.append(c if depth == 1 or c == "\n" else " ")
        i += 1
    return "".join(body)

def check(path):
    src = open(path, encoding="utf-8", errors="replace").read()
    code = blank(src)
    lines = src.split("\n")
    if path.endswith(".qml"):
        for m in SHAPE.finditer(code):
            ln = lineno(code, m.start())
            body = own_body(code, m.end() - 1)
            r = RENDERER.search(body)
            what = None
            if not r:
                what = "Shape without preferredRendererType: Shape.CurveRenderer"
            elif not r.group(1).endswith("CurveRenderer"):
                what = "Shape with preferredRendererType: %s, not Shape.CurveRenderer" % r.group(1)
            if what:
                report(path, ln, "shape", what, lines)
    for m in CLIP.finditer(code):
        report(path, lineno(code, m.start()), "clip", "Canvas clip() (draw the edge as a path instead)", lines)

files = []
if not args:
    print("usage: lint-aa.sh [--known <file>] <file or folder>...", file=sys.stderr)
    sys.exit(2)
for arg in args:
    if os.path.isdir(arg):
        for root, dirs, names in os.walk(arg):
            dirs[:] = sorted(d for d in dirs if not d.startswith(".") and not d.startswith("build"))
            files += [os.path.join(root, f) for f in sorted(names) if f.endswith((".qml", ".js"))]
    elif os.path.isfile(arg):
        files.append(arg)
    else:
        print("lint-aa: no such file or folder: %s" % arg, file=sys.stderr)
        sys.exit(2)
for f in files:
    check(f)
for p, ln, what in allowed:
    print("%s:%d: note: %s" % (p, ln, what))
for p, ln, what in problems:
    print("%s:%d: error: %s" % (p, ln, what))
print("lint-aa: %d files, %d problems, %d allowed" % (len(files), len(problems), len(allowed)))
sys.exit(1 if problems else 0)
PY
