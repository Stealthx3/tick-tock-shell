// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// How many notifications wait, as The Timepiece counts them: one number, its
// RecallCount. Nothing else about them is ever asked for or shown. Asked again
// now and then while nobody is there (The Timepiece announces no change of it),
// without waiting: with no answer it is 0. A file of its own: should it ever not
// load, the lock is shown in the number's place.

import QtQuick
import org.ticktock.themes

Item {
    id: counter
    property real unit: 1
    readonly property bool there: true
    property bool asking: false
    readonly property int count: Number.isInteger(recall.value) && recall.value > 0 ? recall.value : 0

    BusProperty {
        id: recall
        service: "org.ticktock.Timepiece"
        path: "/Timepiece"
        iface: "org.ticktock.Timepiece"
        name: "RecallCount"
    }
    Timer {
        interval: 10000
        repeat: true
        triggeredOnStart: true
        running: counter.asking
        onTriggered: recall.read()
    }
}
