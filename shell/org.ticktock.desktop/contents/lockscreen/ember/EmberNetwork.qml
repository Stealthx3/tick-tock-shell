// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Whether there is a network, in the locked Timepiece: wireless, by cable or
// none. NetworkManager is asked over D-Bus now and then, without waiting, and
// only for these two things: no name of a network is read. A file of its own:
// where it does not load, or without NetworkManager, nothing is there.

import QtQuick
import org.kde.kirigami as Kirigami
import org.ticktock.themes
import "dial/Geometry.js" as Geometry

Kirigami.Icon {
    property real unit: 1
    /// NetworkManager's: 50 and more is connected, 0 unknown.
    readonly property int link: state.value ?? 0
    readonly property bool there: link > 0

    width: 22 * unit
    height: width
    roundToIconSize: false
    isMask: true
    color: Geometry.login.text
    opacity: link >= 50 ? 1 : 0.5
    source: link < 50 ? "tt-offline" : (type.value === "802-11-wireless" ? "tt-wifi" : "tt-wired")

    component Asked: BusProperty {
        system: true
        service: "org.freedesktop.NetworkManager"
        path: "/org/freedesktop/NetworkManager"
        iface: "org.freedesktop.NetworkManager"
    }
    Asked { id: state; name: "State" }
    Asked { id: type; name: "PrimaryConnectionType" }
    Timer {
        interval: 10000
        repeat: true
        triggeredOnStart: true
        running: true
        onTriggered: {
            state.read();
            type.read();
        }
    }
}
