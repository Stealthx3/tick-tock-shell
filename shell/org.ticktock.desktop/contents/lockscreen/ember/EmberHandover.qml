// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Tells The Timepiece, when the lock ends, where the picture and the halves of
// its band are, so that it can take over from there (docs/lock-screen.md, "The
// handover"). One call, without waiting for an answer: whether it is there,
// hangs or does not know the call makes no difference here. A file of its own:
// without Plasma's D-Bus module it alone fails.

import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    property real unit: 1
    readonly property bool there: true

    function send(what) {
        DBus.SessionBus.asyncCall({
            service: "org.ticktock.Timepiece",
            path: "/Timepiece",
            iface: "org.ticktock.Timepiece",
            member: "UnlockFrom",
            arguments: [new DBus.string(JSON.stringify(what))],
            signature: "(s)"
        });
    }
}
