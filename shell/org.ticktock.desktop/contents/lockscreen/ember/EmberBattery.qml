// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The battery, as one of the pills in the bottom row. It is not a button.
// PLACEHOLDER: the study has none. Amber at 15 % and less, and while it charges
// a bolt. A file of its own: without Plasma's battery module it alone fails.

import QtQuick
import org.kde.plasma.private.battery
import "dial/Geometry.js" as Geometry

Rectangle {
    id: pill

    property real unit: 1
    readonly property bool there: model.hasInternalBatteries
    property int percent: model.percent
    property bool pluggedIn: model.pluggedIn
    readonly property color ink: percent <= 15 && !pluggedIn ? Geometry.login.accent : Geometry.login.text

    BatteryControlModel { id: model }

    height: Geometry.login.pill.height * unit
    width: row.width + 48 * unit
    radius: height / 2
    antialiasing: true
    color: Geometry.login.field.fill
    Accessible.role: Accessible.StaticText
    Accessible.name: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Battery at %1%", percent)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 12 * pill.unit
        Item {
            width: 36 * pill.unit
            height: 18 * pill.unit
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                width: 32 * pill.unit
                height: parent.height
                radius: 5 * pill.unit
                antialiasing: true
                color: "transparent"
                border.width: 2 * pill.unit
                border.color: pill.ink
                Rectangle {
                    x: 4 * pill.unit
                    y: x
                    width: Math.max(2 * pill.unit, (parent.width - 2 * x) * pill.percent / 100)
                    height: parent.height - 2 * y
                    radius: 2 * pill.unit
                    antialiasing: true
                    color: pill.ink
                }
            }
            Rectangle {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: 3 * pill.unit
                height: 8 * pill.unit
                radius: 1.5 * pill.unit
                antialiasing: true
                color: pill.ink
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: (pill.pluggedIn ? "\u26a1\ufe0e " : "") + i18nd("plasma_lookandfeel_org.kde.lookandfeel", "%1%", pill.percent)
            textFormat: Text.PlainText
            color: pill.ink
            font { family: "Inter"; pixelSize: Math.max(1, Geometry.login.pill.size * pill.unit) }
            Accessible.ignored: true
        }
    }
}
