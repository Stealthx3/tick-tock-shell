#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The shell package offers nothing a panel-less Table desktop cannot do:
# no "Add Panel" in the edit-mode toolbar (audit LW-66), no "Mouse Actions"
# page and no desktop containment action behind the Table pie (audit LW-67).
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
check "defaults: no containment action on the desktop" \
    '! grep -qF "[Desktop][ContainmentActions]" "$pkg/defaults"'

echo "shell-package: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
