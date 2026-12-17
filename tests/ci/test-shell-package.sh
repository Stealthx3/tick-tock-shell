#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The shell package offers nothing a panel-less Table desktop cannot do:
# no "Add Panel" in the edit-mode toolbar (audit LW-66), no "Mouse Actions"
# page and no Plasma standard menu behind the Table pie (audit LW-67); the
# desktop's right button is the Table pie's own containment action.
# Usage: test-shell-package.sh <source dir>
pkg="$1/shell/org.ticktock.desktop/contents"
pass=0
fail=0
check() { if eval "$2"; then pass=$((pass + 1)); echo "ok   $1"; else fail=$((fail + 1)); echo "FAIL $1"; fi; }

check "edit mode: the Add Panel button is hidden" \
    'awk "/id: addPanelButton/ { f = 1 } f && /visible: false/ { ok = 1 } f && /onClicked/ { exit } END { exit !ok }" "$pkg/views/DesktopEditMode.qml"'
check "containment settings: no Mouse Actions page" \
    '! grep -q "ConfigurationContainmentActions.qml" "$pkg/configuration/ContainmentConfiguration.qml"'
check "defaults: the desktop is the Table" \
    'grep -qx "Containment=org.ticktock.table" "$pkg/defaults"'
# The desktop's one containment action is the Table pie (tick-tock-table's
# org.ticktock.tablepie): nothing on the Table itself, the Table pie on a
# screen whose layout is Plasma's own (the maintainer, 2026-12-17). Never
# Plasma's standard menu (LW-67).
check "defaults: the desktop's right button is the Table pie, nothing else" \
    'test "$(sed -n "/^\[Desktop\]\[ContainmentActions\]/,/^\[/p" "$pkg/defaults" | grep -v "^\[" | grep -v "^$")" = "RightButton;NoModifier=org.ticktock.tablepie"'

echo "shell-package: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
