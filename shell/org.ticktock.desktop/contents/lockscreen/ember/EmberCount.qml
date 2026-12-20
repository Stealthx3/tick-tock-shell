// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// How many notifications wait, as The Timepiece counts them: one number, its
// RecallCount. Nothing else about them is ever asked for or shown. Asked again
// now and then while nobody is there (The Timepiece announces no change of it),
// without waiting: with no answer it is 0. A file of its own: without Plasma's
// D-Bus module it alone fails.

import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: counter
    property real unit: 1
    readonly property bool there: true
    property bool asking: false
    property int count: 0

    function ask() {
        const reply = DBus.SessionBus.asyncCall({
            service: "org.ticktock.Timepiece",
            path: "/Timepiece",
            iface: "org.freedesktop.DBus.Properties",
            member: "Get",
            arguments: [new DBus.string("org.ticktock.Timepiece"), new DBus.string("RecallCount")],
            signature: "(ss)"
        });
        reply.finished.connect(() => {
            const n = reply.isValid ? Number(reply.value) : 0;
            counter.count = Number.isInteger(n) && n > 0 ? n : 0;
        });
    }
    Timer {
        interval: 10000
        repeat: true
        triggeredOnStart: true
        running: counter.asking
        onTriggered: counter.ask()
    }
}
