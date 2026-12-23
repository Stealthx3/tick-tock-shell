// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// For lock_screen_test: in place of the lock screen built into kscreenlocker's
// greeter, the last one LockScreen.qml goes to.

import QtQuick

Item {
    property bool locked: false
    TextInput {
        objectName: "fallback"
        focus: true
        visible: parent.locked
        onAccepted: {
            authenticator.startAuthenticating();
            authenticator.respond(text);
        }
    }
    Connections {
        target: authenticator
        function onSucceeded() { Qt.quit(); }
    }
}
