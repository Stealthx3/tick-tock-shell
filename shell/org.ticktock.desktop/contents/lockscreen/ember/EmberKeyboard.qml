// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// KWin's on-screen keyboard, as Plasma's VirtualKeyboard_wayland.qml drives it.
// A file of its own: without Plasma's keyboard module it alone fails.

import QtQuick
import org.kde.plasma.workspace.keyboardlayout as Keyboards

Item {
    readonly property bool available: Keyboards.KWinVirtualKeyboard.available
    readonly property bool shown: Keyboards.KWinVirtualKeyboard.visible
    height: InputMethod.keyboardRectangle.height

    /// The password field must have the focus: the keyboard types there.
    function showHide() {
        if (shown) {
            Qt.inputMethod.hide();
        } else {
            Keyboards.KWinVirtualKeyboard.enabled = true;
            Qt.inputMethod.show();
        }
    }
}
