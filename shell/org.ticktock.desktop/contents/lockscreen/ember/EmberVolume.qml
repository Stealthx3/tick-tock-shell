// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Whether the sound is on, in the locked Timepiece. A file of its own: without
// Plasma's audio module it alone fails.

import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.volume as Audio
import "dial/Geometry.js" as Geometry

Kirigami.Icon {
    property real unit: 1
    readonly property var sink: Audio.PreferredDevice.sink
    readonly property bool there: sink !== null && sink !== undefined

    width: 22 * unit
    height: width
    roundToIconSize: false
    isMask: true
    color: Geometry.login.text
    opacity: there && sink.muted ? 0.5 : 1
    source: there && sink.muted ? "tt-mute" : "tt-volume"
}
