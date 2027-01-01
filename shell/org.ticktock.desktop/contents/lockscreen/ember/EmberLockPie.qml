// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The lock pie: the pie engine's own, in the theme's look, with the picture as
// its hub. It only draws and reports what was chosen (`chosen`); what that does
// is EmberLockScreenUi.qml's, which loads this when the picture is first
// pressed.
//
// It leaves nothing behind: no size is remembered, and what it dims is not
// recorded for System Settings.

import QtQuick
import org.ticktock.input
import org.ticktock.pieengine
import org.ticktock.themes
import "dial/Geometry.js" as Geometry

Item {
    id: layer
    readonly property bool sora: Qt.fontFamilies().indexOf("Sora") >= 0

    property string picture
    property bool still: false
    readonly property bool open: controller.open
    /// The shared press and hold, for the picture; 0 from an input module that
    /// does not have it (before its matrix format 16).
    readonly property int holdMs: typeof GestureValues === "undefined" ? 0 : GestureValues.pressHoldMs
    readonly property real holdDistance: typeof GestureValues === "undefined" ? 0 : GestureValues.pressHoldDistance
    /// More than one finger is on the screen.
    property bool severalFingers: false
    onSeveralFingersChanged: if (!severalFingers && over) stroke = over = false
    /// The press that opened the pie is still held, and is the pie's; `over`
    /// once it can choose nothing any more.
    property bool stroke: false
    property bool over: false
    /// What a slice does, by its id; a letter that was typed; anything was done;
    /// the pie is gone.
    signal chosen(string what)
    signal typed(string text)
    signal used()
    signal gone()

    /// `slices` round `at`, where a length of the login's is `unit`; `held` when
    /// the press that asked for it is still down, for moved(), letGo() and lost();
    /// `touch` when that is a finger: the pie opens in the touch screen's mode
    /// in the input matrix (child rings on a PC handheld), else, and with an
    /// input module that does not say, in the node chain.
    function show(slices, at, unit, held, touch) {
        // Without the input rows nothing could be chosen in it.
        if (input.lastError !== "") {
            console.warn("The lock pie takes no input:", input.lastError);
            return;
        }
        stage.scale = Geometry.lock.pie.scale * unit;
        hub.unit = unit;
        hub.at = at;
        const menu = { format: "org.ticktock.menu", version: 2, menu: { id: "lock", label: i18ndc("tick-tock-shell", "@info", "Locked"), items: slices } };
        let mode = touch === true && typeof input.modeFor === "function" ? input.modeFor("touch-screen") : -1;
        if (mode === PieController.ChildRing)
            controller.input = "touch"; // the press stays with the picture
        else
            mode = PieController.NodeChain;
        if (!controller.summonJson(JSON.stringify(menu), at.x / stage.scale, at.y / stage.scale, mode, false, held, "", "pie")) {
            console.warn("The lock pie did not open:", controller.lastError);
            return;
        }
        input.resetPointer();
        input.forceActiveFocus();
        stroke = held;
        over = false;
    }
    function moved(at) {
        if (stroke && !over)
            controller.pointerMoved(at.x / stage.scale, at.y / stage.scale);
    }
    function letGo(at) {
        if (!stroke || over)
            return;
        stroke = false;
        controller.pointerReleased(at.x / stage.scale, at.y / stage.scale);
    }
    function lost() {
        if (!stroke)
            return;
        controller.pointerCancelled();
        over = severalFingers;
        stroke = over;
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
            onClosed: {
                layer.stroke = layer.over = false;
                layer.gone();
            }
        }
        PieView {
            id: view
            anchors.fill: parent
            controller: controller
            look: ActiveTheme.look
            motionScale: layer.still ? 0 : -1
            soundMuted: true
        }
        PieInputArea {
            id: input
            objectName: "lockPieInput"
            anchors.fill: parent
            enabled: controller.open
            controller: controller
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

    // While that press is held, and until the second finger that ended it is up,
    // another finger reaches nothing of the pie.
    MultiPointTouchArea {
        anchors.fill: parent
        mouseEnabled: false
        enabled: layer.stroke
    }

    // What is pointed at, by its name beside its slice: the hub has no room.
    Rectangle {
        id: name
        objectName: "pieName"
        readonly property var level: controller.levels.length > 0 ? controller.levels[0] : null
        readonly property var slice: level === null ? null : (level.slices.find(one => one.aimed === true) ?? null)
        readonly property real angle: slice === null ? 0 : slice.center * Math.PI / 180
        /// Past the rim and what is drawn round it, as far as its own edge.
        readonly property real far: level === null ? 0 : (1.129 * level.radius + 8) * stage.scale
        visible: controller.open && slice !== null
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
            // The aimed slice's name in Sora SemiBold, as every hub's (artbook
            // 5.20 p. 33), where installed; by its style name, since
            // fonts-sora's weights are wrong (tick-tock-themes docs/fonts.md).
            font { family: layer.sora ? "Sora" : "Inter"; styleName: layer.sora ? "SemiBold" : ""; weight: Font.DemiBold; pixelSize: Math.max(1, Geometry.lock.pie.name.size * hub.unit) }
            Accessible.ignored: true
        }
    }
}
