// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Whether there is a network, in the locked Timepiece: wireless, by cable or
// none. NetworkManager is asked over D-Bus without waiting, and only for these
// two things: no name of a network is read. A file of its own: without Plasma's
// D-Bus module it alone fails.

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.dbus as DBus
import "dial/Geometry.js" as Geometry

Kirigami.Icon {
    id: network
    property real unit: 1
    /// NetworkManager's: 40 and more is connecting or connected, 0 unknown.
    property int link: 0
    property string type
    readonly property bool there: link > 0

    width: 22 * unit
    height: width
    roundToIconSize: false
    isMask: true
    color: Geometry.login.text
    opacity: link >= 50 ? 1 : 0.5
    source: link < 50 ? "tt-offline" : (type === "802-11-wireless" ? "tt-wifi" : "tt-wired")

    function take(name, value) {
        if (name === "State")
            link = Number(value);
        else if (name === "PrimaryConnectionType")
            type = String(value);
    }
    function ask(name) {
        const reply = DBus.SystemBus.asyncCall({
            service: "org.freedesktop.NetworkManager",
            path: "/org/freedesktop/NetworkManager",
            iface: "org.freedesktop.DBus.Properties",
            member: "Get",
            arguments: [new DBus.string("org.freedesktop.NetworkManager"), new DBus.string(name)],
            signature: "(ss)"
        });
        reply.finished.connect(() => {
            if (reply.isValid)
                network.take(name, reply.value);
        });
    }
    Component.onCompleted: {
        ask("State");
        ask("PrimaryConnectionType");
    }
    DBus.SignalWatcher {
        busType: DBus.BusType.System
        service: "org.freedesktop.NetworkManager"
        path: "/org/freedesktop/NetworkManager"
        iface: "org.freedesktop.DBus.Properties"
        // SignalWatcher calls dbus<SignalName> with the signal's arguments.
        function dbusPropertiesChanged(iface, changed) {
            for (const name of ["State", "PrimaryConnectionType"]) {
                if (changed && changed[name] !== undefined)
                    network.take(name, changed[name]);
            }
        }
    }
}
