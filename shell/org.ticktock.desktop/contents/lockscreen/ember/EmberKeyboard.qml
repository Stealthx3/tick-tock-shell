// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// KWin's on-screen keyboard, as Plasma's lock screen drives it (6.8's
// LockScreenUi.qml and loginlockscreen/Footer.qml).
// A file of its own: without Plasma's keyboard module it alone fails.

import QtQuick
import org.kde.plasma.workspace.keyboardlayout as Keyboards

Item {
    readonly property bool available: Keyboards.KWinVirtualKeyboard.available
    readonly property bool shown: Keyboards.KWinVirtualKeyboard.visible
    height: InputMethod.keyboardRectangle.height

    /// One press shows it, the next hides it, whatever pressed: a finger, a
    /// mouse, a controller's pointer or a key. The password field must have
    /// the focus first: the keyboard types there.
    function showHide() {
        if (shown)
            hide();
        else
            show();
    }
    function show() {
        const kwin = Keyboards.KWinVirtualKeyboard;
        // KWin 6.6 runs the keyboard only while it is enabled (tick-tock-input
        // turns it off while a real keyboard is connected); 6.7 and later have
        // no such switch, and forceActivate shows it whatever its mode.
        if (kwin.enabled === false)
            kwin.enabled = true;
        // Not Qt.inputMethod.show(): KWin takes that only after a finger.
        kwin.forceActivate();
    }
    function hide() {
        Keyboards.KWinVirtualKeyboard.active = false;
    }
}
