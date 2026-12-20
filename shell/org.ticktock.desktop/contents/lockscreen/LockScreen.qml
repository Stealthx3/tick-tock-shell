/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

Item {
    id: root
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()

    // These are magical properties that kscreenlocker looks for
    property bool viewVisible: false
    property bool suspendToRamSupported: false
    property bool suspendToDiskSupported: false

    // These are magical signals that kscreenlocker looks for
    signal suspendToDisk()
    signal suspendToRam()

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    implicitWidth: 800
    implicitHeight: 600

    // Tick-Tock: with the global theme Ember or Ember Still the lock screen is
    // Ember's (ember/, docs/lock-screen.md); with any other it is Plasma's. The
    // loader goes on to the next of `choices` while one does not load, so there
    // is always a place for the password: this package's LockScreenUi.qml
    // (Plasma 6.6's, unchanged; a later Plasma may not have all it needs), the
    // installed Plasma's own, and the greeter's built-in one. The greeter itself
    // goes to that last one only when this file does not load.
    property bool locked: false // the greeter writes it; its own lock screen asks for it
    Loader {
        id: theme
        source: "EmberTheme.qml"
    }
    Loader {
        id: authenticators
        source: "Authenticators.qml"
    }
    Loader {
        id: ui
        objectName: "ui"
        anchors.fill: parent
        focus: true

        // From Plasma 6.8 on a person can have other ways to unlock than the
        // password, with buttons to pick one. Ember has none yet, so they get Plasma's.
        readonly property bool ember: theme.item?.ember === true && !(authenticators.item?.several === true)
        readonly property var choices: [
            "ember/EmberLockScreenUi.qml",
            "LockScreenUi.qml",
            "../../../org.kde.plasma.desktop/contents/lockscreen/LockScreenUi.qml",
            "file:///usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/LockScreenUi.qml",
            "qrc:/fallbacktheme/LockScreen.qml"
        ]
        property int choice: -1
        property bool trying: false
        // Ember's says so itself when it has come to its end.
        function works() {
            return status === Loader.Ready && (choice !== 0 || item.ready === true);
        }
        // One after another here, not from the status' signal: an error after an
        // error is no change, and has none.
        function load(first) {
            trying = true;
            for (choice = first; choice < choices.length; ++choice) {
                source = "";
                source = choices[choice];
                if (status === Loader.Loading || works())
                    break;
                console.warn("The lock screen did not load:", choices[choice]);
            }
            trying = false;
        }
        // Files load at once; should one ever not, it goes on from here.
        onStatusChanged: if (!trying && (status === Loader.Ready || status === Loader.Error) && !works()) load(choice + 1)
        Component.onCompleted: load(ember ? 0 : 1)

        Binding {
            when: ui.status === Loader.Ready && ui.choice === ui.choices.length - 1
            target: ui.item
            property: "locked"
            value: root.locked
        }
    }
}
