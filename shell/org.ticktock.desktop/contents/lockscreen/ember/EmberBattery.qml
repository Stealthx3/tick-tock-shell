// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The battery, in the locked Timepiece. PLACEHOLDER: amber at 15 % and less, and
// while it charges a bolt. A file of its own: without Plasma's battery module it
// alone fails.

import QtQuick
import org.kde.plasma.private.battery
import "dial/Geometry.js" as Geometry

Row {
    id: battery

    property real unit: 1
    readonly property bool there: model.hasInternalBatteries
    property int percent: model.percent
    property bool pluggedIn: model.pluggedIn
    readonly property bool low: percent <= 15 && !pluggedIn

    spacing: 14 * unit
    Accessible.role: Accessible.StaticText
    Accessible.name: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Battery at %1%", percent)

    BatteryControlModel { id: model }

    Item {
        width: 21 * battery.unit
        height: 12 * battery.unit
        anchors.verticalCenter: parent.verticalCenter
        readonly property color ink: battery.low ? Geometry.login.accent : Geometry.login.text
        Rectangle {
            id: shape
            width: 18 * battery.unit
            height: parent.height
            radius: 3 * battery.unit
            antialiasing: true
            color: "transparent"
            border.width: 1.6 * battery.unit
            border.color: parent.ink
            Rectangle {
                x: 3 * battery.unit
                y: x
                width: Math.max(battery.unit, (parent.width - 2 * x) * battery.percent / 100)
                height: parent.height - 2 * y
                radius: battery.unit
                antialiasing: true
                color: shape.border.color
            }
        }
        Rectangle {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: 2 * battery.unit
            height: 5 * battery.unit
            radius: battery.unit
            antialiasing: true
            color: parent.ink
        }
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: (battery.pluggedIn ? "\u26a1\ufe0e " : "") + i18nd("plasma_lookandfeel_org.kde.lookandfeel", "%1%", battery.percent)
        textFormat: Text.PlainText
        color: battery.low ? Geometry.login.accent : Geometry.login.muted
        font { family: Qt.fontFamilies().indexOf("Figtree") >= 0 ? "Figtree" : "Inter"; weight: Font.Medium; pixelSize: Math.max(1, 16 * battery.unit) }
        Accessible.ignored: true
    }
}
