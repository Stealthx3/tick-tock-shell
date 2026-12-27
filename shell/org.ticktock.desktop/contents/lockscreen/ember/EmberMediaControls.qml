// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>
// SPDX-License-Identifier: GPL-2.0-or-later
//
// What is playing, as a card: Plasma's MediaControls.qml in the shape of the
// maintainer's plate, with how far it has played as ticks. A file of its own:
// without Plasma's player module it alone fails.

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "dial/Geometry.js" as Geometry

Item {
    id: controls

    property real unit: 1
    readonly property bool there: players.count > 0
    /// A button was pressed.
    signal used()

    width: Geometry.lock.corner.music.width * unit
    height: Geometry.lock.corner.music.height * unit

    Repeater {
        id: players
        model: Mpris.MultiplexerModel {}

        Rectangle {
            id: player
            required property var model
            readonly property bool running: model.playbackStatus === Mpris.PlaybackStatus.Playing
            readonly property int ticks: 31
            /// How many of them have played. The player is asked as often as
            /// one more can have.
            readonly property real length: model.length ?? 0
            readonly property int played: length > 0 ? Math.max(0, Math.min(ticks, Math.ceil(ticks * (model.position ?? 0) / length))) : 0

            anchors.fill: parent
            radius: 14 * controls.unit
            antialiasing: true
            color: Geometry.lock.band.fill
            border.width: Math.max(1, controls.unit)
            border.color: Geometry.lock.band.edge
            enabled: model.canControl

            Timer {
                interval: Math.max(1000, player.length / 1000 / player.ticks)
                repeat: true
                triggeredOnStart: true
                running: player.running && player.length > 0 && controls.visible
                onTriggered: player.model.container.updatePosition()
            }

            Rectangle {
                id: art
                x: 14 * controls.unit
                width: 100 * controls.unit
                height: width
                anchors.verticalCenter: parent.verticalCenter
                radius: 6 * controls.unit
                color: "#ff1b232e"
                Kirigami.Icon {
                    anchors.centerIn: parent
                    visible: cover.status !== Image.Ready
                    width: 40 * controls.unit
                    height: width
                    roundToIconSize: false
                    source: "tt-music"
                    isMask: true
                    color: Geometry.login.muted
                }
                Image {
                    id: cover
                    anchors.fill: parent
                    visible: status === Image.Ready
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    source: player.model.artUrl.toString().startsWith("file:") ? player.model.artUrl : ""
                    sourceSize.height: height * Screen.devicePixelRatio
                    clip: true
                }
            }
            Text {
                objectName: "track"
                x: 132 * controls.unit
                width: parent.width - x - 16 * controls.unit
                y: 36 * controls.unit - baselineOffset
                text: player.model.track.length > 0 ? player.model.track
                    : (player.model.playbackStatus > Mpris.PlaybackStatus.Stopped
                        ? i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "No title")
                        : i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "No media playing"))
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Geometry.login.text
                font { family: Qt.fontFamilies().indexOf("Figtree") >= 0 ? "Figtree" : "Inter"; weight: Font.DemiBold; pixelSize: Math.max(1, 18 * controls.unit) }
            }
            Text {
                x: 132 * controls.unit
                width: parent.width - x - 16 * controls.unit
                y: 60 * controls.unit - baselineOffset
                text: player.model.artist || player.model.identity
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Geometry.login.muted
                font { family: Qt.fontFamilies().indexOf("Figtree") >= 0 ? "Figtree" : "Inter"; pixelSize: Math.max(1, 14.5 * controls.unit) }
            }
            Repeater {
                model: player.length > 0 ? player.ticks : 0
                Rectangle {
                    required property int index
                    x: (132 + 8 * index) * controls.unit
                    y: 73 * controls.unit
                    width: Math.max(1, 1.6 * controls.unit)
                    height: 8 * controls.unit
                    color: index < player.played ? Geometry.login.accent : Geometry.dial.ticks.rest
                }
            }
            Row {
                x: (230 - 87) * controls.unit
                y: 84 * controls.unit
                component Button: Item {
                    id: button
                    required property string icon
                    required property string label
                    property bool main: false
                    signal clicked()
                    width: 58 * controls.unit
                    height: 40 * controls.unit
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
                        width: 34 * controls.unit
                        height: width
                        radius: width / 2
                        antialiasing: true
                        color: button.main ? (mouse.pressed ? "#ffe09a30" : Geometry.login.accent)
                            : (mouse.pressed ? "#ff2a303b" : (mouse.containsMouse ? "#f01d222b" : "transparent"))
                        border.width: Math.max(1, 2 * controls.unit)
                        border.color: button.activeFocus ? (button.main ? Geometry.login.text : Geometry.login.accent) : "transparent"
                    }
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 20 * controls.unit
                        height: width
                        roundToIconSize: false
                        source: button.icon
                        isMask: true
                        color: button.main ? "#0e1116" : Geometry.login.text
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
                    icon: "tt-previous"
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Accessible only", "Previous track")
                    onClicked: player.model.container.Previous()
                }
                Button {
                    objectName: "playPause"
                    main: true
                    icon: player.running ? "tt-pause" : "tt-play"
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Accessible only", "Play or Pause media")
                    onClicked: player.model.container.PlayPause()
                }
                Button {
                    visible: player.model.canGoBack || player.model.canGoNext
                    enabled: player.model.canGoNext
                    icon: "tt-next"
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Accessible only", "Next track")
                    onClicked: player.model.container.Next()
                }
            }
        }
    }
}
