// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>
// SPDX-License-Identifier: GPL-2.0-or-later
//
// What is playing, under the prompt: Plasma's MediaControls.qml in the shape of
// the password field. PLACEHOLDER: the study has none. A file of its own:
// without Plasma's player module it alone fails.

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "dial/Geometry.js" as Geometry

Item {
    id: controls

    property real unit: 1
    readonly property bool playing: players.count > 0
    /// A button was pressed.
    signal used()

    width: Geometry.login.field.width * unit
    height: 76 * unit

    Repeater {
        id: players
        model: Mpris.MultiplexerModel {}

        Rectangle {
            id: player
            required property var model
            readonly property bool running: model.playbackStatus === Mpris.PlaybackStatus.Playing

            anchors.fill: parent
            radius: height / 2
            antialiasing: true
            color: Geometry.login.field.fill
            border.width: 2 * controls.unit
            border.color: Geometry.login.field.edge
            enabled: model.canControl

            Image {
                id: art
                x: 30 * controls.unit
                width: 44 * controls.unit
                height: width
                anchors.verticalCenter: parent.verticalCenter
                visible: status === Image.Ready
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                source: player.model.artUrl
                sourceSize.height: height * Screen.devicePixelRatio
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: art.visible ? art.x + art.width + 12 * controls.unit : 45 * controls.unit
                width: buttons.x - x - 8 * controls.unit
                Text {
                    objectName: "track"
                    width: parent.width
                    text: player.model.track.length > 0 ? player.model.track
                        : (player.model.playbackStatus > Mpris.PlaybackStatus.Stopped
                            ? i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "No title")
                            : i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "No media playing"))
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Geometry.login.text
                    font { family: "Inter"; pixelSize: Math.max(1, 20 * controls.unit) }
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: player.model.artist || player.model.identity
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Geometry.login.muted
                    font { family: "Inter"; pixelSize: Math.max(1, 17 * controls.unit) }
                }
            }
            Row {
                id: buttons
                anchors { right: parent.right; rightMargin: 14 * controls.unit; verticalCenter: parent.verticalCenter }
                component Button: Item {
                    id: button
                    required property string icon
                    required property string label
                    signal clicked()
                    width: 44 * controls.unit
                    height: 48 * controls.unit
                    opacity: enabled ? 1 : 0.4
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: label
                    Accessible.onPressAction: press()
                    Keys.onSpacePressed: press()
                    Keys.onReturnPressed: press()
                    Keys.onEnterPressed: press()
                    function press() {
                        controls.used();
                        clicked();
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: 44 * controls.unit
                        height: width
                        radius: width / 2
                        antialiasing: true
                        color: mouse.pressed ? "#ff2a303b" : (mouse.containsMouse ? "#f01d222b" : "transparent")
                        border.width: 2 * controls.unit
                        border.color: button.activeFocus ? Geometry.login.accent : "transparent"
                    }
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 26 * controls.unit
                        height: width
                        source: button.icon
                        isMask: true
                        color: Geometry.login.text
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: button.press()
                    }
                }
                Button {
                    visible: player.model.canGoBack || player.model.canGoNext
                    enabled: player.model.canGoPrevious
                    icon: "media-skip-backward"
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Accessible only", "Previous track")
                    onClicked: player.model.container.Previous()
                }
                Button {
                    objectName: "playPause"
                    icon: player.running ? "media-playback-pause" : "media-playback-start"
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Accessible only", "Play or Pause media")
                    onClicked: player.model.container.PlayPause()
                }
                Button {
                    visible: player.model.canGoBack || player.model.canGoNext
                    enabled: player.model.canGoNext
                    icon: "media-skip-forward"
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Accessible only", "Next track")
                    onClicked: player.model.container.Next()
                }
            }
        }
    }
}
