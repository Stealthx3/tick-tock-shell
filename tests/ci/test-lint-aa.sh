#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# scripts/lint-aa.sh (audit OC-4) on small QML and JS samples.
# Usage: test-lint-aa.sh <source dir>
SRC="$1"
command -v python3 >/dev/null 2>&1 || { echo "python3 not installed: skipped"; exit 77; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pass=0
fail=0
expect() { # expect <name> <exit status> <file>  [extra lint arguments first]
    name="$1"; want="$2"; shift 2
    out=$(sh "$SRC/scripts/lint-aa.sh" "$@" 2>&1); rc=$?
    if [ "$rc" -eq "$want" ]; then pass=$((pass + 1)); echo "ok   $name"
    else fail=$((fail + 1)); echo "FAIL $name (exit $rc, wanted $want)"; echo "$out" | sed 's/^/     /'; fi
}
qml() { printf 'import QtQuick\nimport QtQuick.Shapes\nItem {\n%s\n}\n' "$2" >"$work/$1"; }

qml good.qml '    Shape {
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: 2; PathLine { x: 10; y: 10 } }
    }'
expect "a Shape on the curve renderer passes" 0 "$work/good.qml"

qml bare.qml '    Shape {
        ShapePath { strokeWidth: 2 }
    }'
expect "a Shape with no renderer fails" 1 "$work/bare.qml"

qml geometry.qml '    Shape { preferredRendererType: Shape.GeometryRenderer; ShapePath {} }'
expect "a Shape on the geometry renderer fails" 1 "$work/geometry.qml"

qml alias.qml '    QQS.Shape {
        ShapePath {}
    }'
expect "an aliased Shape (QQS.Shape) is checked too" 1 "$work/alias.qml"

qml nested.qml '    Shape {
        ShapePath {}
        Shape { preferredRendererType: Shape.CurveRenderer; ShapePath {} }
    }'
expect "a child Shape with the renderer does not cover its parent" 1 "$work/nested.qml"

qml comment.qml '    // Shape { } in a comment
    Text { text: "Shape { and ctx.clip() in a string" }
    /* Shape {
       ctx.clip() */'
expect "comments and strings are ignored" 0 "$work/comment.qml"

qml shapepath.qml '    Item { clip: true }
    ShapePath { }'
expect "ShapePath alone and the clip property pass" 0 "$work/shapepath.qml"

qml canvas.qml '    Canvas {
        onPaint: {
            const ctx = getContext("2d")
            ctx.beginPath(); ctx.arc(5, 5, 5, 0, 7)
            ctx.clip()
        }
    }'
expect "a Canvas clip() fails" 1 "$work/canvas.qml"
printf 'function paint(ctx) {\n    ctx.clip()\n}\n' >"$work/paint.js"
expect "a clip() in a .js file fails" 1 "$work/paint.js"

qml allowed.qml '    Shape { // lint-aa: allow invisible hit area, never drawn
        ShapePath {}
    }'
expect "lint-aa: allow on the line passes" 0 "$work/allowed.qml"

printf '# known\ncanvas.qml clip routed elsewhere\n' >"$work/known"
expect "--known turns a listed problem into a note" 0 --known "$work/known" "$work/canvas.qml"
expect "--known matches the kind too" 1 --known "$work/known" "$work/bare.qml"

mkdir -p "$work/tree/build-x" "$work/tree/src"
cp "$work/bare.qml" "$work/tree/build-x/"
cp "$work/good.qml" "$work/tree/src/"
expect "folders are walked, build folders skipped" 0 "$work/tree"
expect "a missing path is a usage error" 2 "$work/none"

echo "lint-aa: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
