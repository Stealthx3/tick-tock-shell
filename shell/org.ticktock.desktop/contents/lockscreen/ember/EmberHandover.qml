// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Tells The Timepiece, when the lock ends, where the picture and the halves of
// its band are, so that it can take over from there (docs/lock-screen.md, "The
// handover"). One call, without waiting for an answer: whether it is there,
// hangs or does not know the call makes no difference here. Not Plasma's
// asyncCall(): the greeter ends before that has left. A file of its own: should
// it ever not load, there is no handover, and nothing else changes.

import QtQuick
import org.ticktock.themes

Item {
    property real unit: 1
    readonly property bool there: true

    function send(what) {
        LastCall.send("org.ticktock.Timepiece", "/Timepiece", "org.ticktock.Timepiece", "UnlockFrom", JSON.stringify(what));
    }
}
