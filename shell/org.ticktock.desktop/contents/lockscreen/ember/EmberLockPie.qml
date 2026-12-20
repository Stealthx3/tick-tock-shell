// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The lock pie: the pie engine's own, in the theme's look, with the picture as
// its hub. It only draws and reports what was chosen (`chosen`); what that does
// is EmberLockScreenUi.qml's, which loads this when the picture is first
// pressed. Restart and Shut down are the engine's pull slices: a click, Enter or
// a stroke only points at them, and they go when pulled past the rim.
//
// It leaves nothing behind: no size is remembered, and what it dims is not
// recorded for System Settings.

import QtQuick
import QtQuick.Shapes
import org.ticktock.controls
import org.ticktock.input
import org.ticktock.pieengine
import org.ticktock.themes
import "dial/Geometry.js" as Geometry

Item {
    id: layer

    property string picture
    property bool still: false
    readonly property bool open: controller.open
    /// What a slice does, by its id; a letter that was typed; anything was done;
    /// the pie is gone.
    signal chosen(string what)
    signal typed(string text)
    signal used()
    signal shutDown()

    /// `slices` round `at`, where a length of the login's is `unit`.
    function show(slices, at, unit) {
        // Without the input rows nothing could be chosen in it.
        if (input.lastError !== "") {
            console.warn("The lock pie takes no input:", input.lastError);
            return;
        }
        stage.scale = Geometry.lock.pie.scale * unit;
        hub.unit = unit;
        hub.at = at;
        const menu = { format: "org.ticktock.menu", version: 2, menu: { id: "lock", label: i18ndc("tick-tock-shell", "@info", "Locked"), items: slices } };
        if (!controller.summonJson(JSON.stringify(menu), at.x / stage.scale, at.y / stage.scale, PieController.NodeChain, false, false, "", "pie")) {
            console.warn("The lock pie did not open:", controller.lastError);
            return;
        }
        input.resetPointer();
        input.forceActiveFocus();
    }
    function shut() {
        controller.dismiss();
    }

    visible: controller.open || view.closing || dim.opacity > 0

    Rectangle {
        id: dim
        anchors.fill: parent
        color: "black"
        opacity: controller.open ? Geometry.lock.pie.dim : 0
        Behavior on opacity { NumberAnimation { duration: Geometry.ms.goes } }
    }

    Item {
        // The engine's lengths are for the desktop's pies.
        id: stage
        transformOrigin: Item.TopLeft
        width: layer.width / scale
        height: layer.height / scale

        PieController {
            id: controller
            screen: Qt.rect(0, 0, stage.width, stage.height)
            rememberZoom: false
            recordDims: false
            homeEnabled: false
            onActivated: (path, type) => layer.chosen(type)
            onChanged: layer.used()
            onPointerChanged: layer.used()
            onClosed: layer.shutDown()
        }
        ControlHost {
            id: controls
            pie: controller
        }
        PieView {
            id: view
            anchors.fill: parent
            controller: controller
            look: ActiveTheme.look
            motionScale: layer.still ? 0 : -1
            soundMuted: true
        }
        ControlLayer {
            anchors.fill: parent
            host: controls
            motionScale: view.speed.controls
        }
        PieInputArea {
            id: input
            objectName: "lockPieInput"
            anchors.fill: parent
            enabled: controller.open
            controller: controls
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: event => {
                layer.used();
                // Its size is the picture's: no zoom.
                if (event.modifiers & Qt.ControlModifier)
                    event.accepted = true;
                else if (event.text > " " && event.key !== Qt.Key_Delete) {
                    event.accepted = true;
                    layer.typed(event.text);
                }
            }
        }
        MouseArea {
            // No zoom by the wheel either.
            anchors.fill: parent
            enabled: controller.open
            acceptedButtons: Qt.NoButton
            onWheel: wheel => wheel.accepted = true
        }
    }

    // Where a pull has to go, outside the rim of the slices that need one.
    Repeater {
        model: name.level === null || !controller.open ? [] : name.level.slices.filter(one => one.control === "pull" && one.enabled)
        Shape {
            id: notch
            required property var modelData
            readonly property real r: name.level.radius * 1.129 * stage.scale + 14 * hub.unit
            readonly property real half: Math.min(18, (modelData.to - modelData.from) / 2 - 8)
            function at(angle, radius) {
                return Qt.point(hub.at.x + Math.sin(angle * Math.PI / 180) * radius, hub.at.y - Math.cos(angle * Math.PI / 180) * radius);
            }
            objectName: "pieNotch"
            visible: !controller.held
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Geometry.login.accent
                strokeWidth: Math.max(1, 2 * hub.unit)
                fillColor: "transparent"
                startX: notch.at(notch.modelData.center - notch.half, notch.r - 10 * hub.unit).x
                startY: notch.at(notch.modelData.center - notch.half, notch.r - 10 * hub.unit).y
                PathLine {
                    x: notch.at(notch.modelData.center - notch.half, notch.r).x
                    y: notch.at(notch.modelData.center - notch.half, notch.r).y
                }
                PathArc {
                    x: notch.at(notch.modelData.center + notch.half, notch.r).x
                    y: notch.at(notch.modelData.center + notch.half, notch.r).y
                    radiusX: notch.r
                    radiusY: notch.r
                }
                PathLine {
                    x: notch.at(notch.modelData.center + notch.half, notch.r - 10 * hub.unit).x
                    y: notch.at(notch.modelData.center + notch.half, notch.r - 10 * hub.unit).y
                }
            }
        }
    }

    // The picture is the hub. Pressed again it shuts the pie.
    Avatar {
        id: hub
        property point at
        property real unit: 1
        size: Geometry.login.avatar.size * unit
        x: at.x - width / 2
        y: at.y - height / 2
        source: layer.picture
        opacity: controller.open ? 1 : 0
        MouseArea {
            anchors.fill: parent
            enabled: controller.open
            onClicked: controller.dismiss()
        }
    }

    // What is pointed at, by its name beside its slice: the hub has no room.
    Rectangle {
        id: name
        objectName: "pieName"
        readonly property var level: controller.levels.length > 0 ? controller.levels[0] : null
        readonly property var slice: level === null ? null : (level.slices.find(one => one.aimed === true) ?? null)
        readonly property real angle: slice === null ? 0 : slice.center * Math.PI / 180
        /// Past the rim and what is drawn round it, as far as its own edge.
        readonly property real far: level === null ? 0 : (1.129 * level.radius + (slice !== null && slice.control === "pull" ? 24 : 8)) * stage.scale
        visible: controller.open && slice !== null && !controller.held
        width: words.implicitWidth + 44 * hub.unit
        height: Geometry.lock.pie.name.height * hub.unit
        radius: height / 2
        antialiasing: true
        color: Geometry.login.field.fill
        border.width: Math.max(1, 1.5 * hub.unit)
        border.color: Geometry.login.accent
        x: Math.max(0, Math.min(layer.width - width, hub.at.x + Math.sin(angle) * (far + width / 2) - width / 2))
        y: Math.max(0, Math.min(layer.height - height, hub.at.y - Math.cos(angle) * (far + height / 2) - height / 2))
        Text {
            id: words
            anchors.centerIn: parent
            text: name.slice === null ? "" : name.slice.label
            textFormat: Text.PlainText
            color: Geometry.login.text
            font { family: "Inter"; weight: Font.DemiBold; pixelSize: Math.max(1, Geometry.lock.pie.name.size * hub.unit) }
            Accessible.ignored: true
        }
    }
}
