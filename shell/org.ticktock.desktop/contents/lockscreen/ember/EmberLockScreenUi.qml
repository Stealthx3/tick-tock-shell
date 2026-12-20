// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
// SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Ember's lock screen, in place of Plasma's LockScreenUi.qml (docs/lock-screen.md).
// While nobody is there Ember's dial is a clock. A key, a click or the pointer
// takes it to its place on the login screen, and the login comes in below it.
//
// What talks to the authenticator is LockScreenUi.qml's and MainBlock.qml's, in
// their order; compare them when Plasma's change. Only the greeter ends the lock:
// Qt.quit() does nothing while the authenticator has not unlocked.
//
// The dial, the backdrop, Avatar, LoginField and LoginPill are the login
// screen's, from tick-tock-themes (shell/CMakeLists.txt puts them here).
// `root` is LockScreen.qml; `config`, `wallpaper` and `authenticator` are the
// greeter's. The startup study has no lock screen: what is not the login
// screen's is a PLACEHOLDER.

import QtQuick

import org.kde.config as KConfig
import org.kde.kirigami as Kirigami
import org.kde.kscreenlocker as ScreenLocker
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.private.sessions
import org.kde.plasma.workspace.components as PW

import ".." // PasswordSync
import "dial"
import "dial/Geometry.js" as Geometry

Item {
    id: lock
    objectName: "ember"

    /// THE SWITCH for what is behind the dial:
    ///   "ember"      Ember's own backdrop, as on the login screen
    ///   "wallpaper"  the person's lock screen wallpaper, dimmed
    ///   "chosen"     their wallpaper once they have picked one in System
    ///                Settings, Ember's backdrop until then
    property string backdrop: "ember"
    /// Back to the clock after this long without input, as Plasma's.
    property int idleAfter: 10000
    /// Loaded to its end (LockScreen.qml).
    property bool ready: false

    readonly property var g: Geometry.login
    readonly property bool still: theme.item?.still === true || Kirigami.Units.longDuration <= 1
    readonly property real unit: Geometry.radiusFor(Math.round(height * Screen.devicePixelRatio)) / Screen.devicePixelRatio / Geometry.dial.radius
    readonly property real clockUnit: Math.min(unit, height / Geometry.lock.least)
    /// Plasma's settings: the clock while nobody is there, or only with the prompt.
    readonly property bool clockIdle: config.alwaysShowClock && !config.hideClockWhenIdle

    /// Somebody is there: the login shows.
    property bool uiVisible: false
    /// Unlocked without a password: a button instead of the field.
    property bool noPassword: false
    property bool capsLock: capsLockState.locked
    /// 1 where the clock is, 0 in the dial's place on the login screen.
    property real home: clockIdle ? 1 : 0
    property real shown: 0

    // ---- the authenticator, as LockScreenUi.qml has it
    // From Plasma 6.8 on it can be one of several, works only while it is asked
    // again and again, and takes no password during PAM's delay after a wrong one.
    // (Its own lock screen also asks for that as pamTimeout.)
    readonly property bool selectable: authenticator.authenticator !== undefined
    readonly property bool delayed: authenticator.pamTimeout === true || authenticator.inPasswordDelay === true
    property string pending
    onDelayedChanged: {
        if (!delayed && pending !== "") {
            authenticator.respond(pending);
            pending = "";
        }
    }
    Timer {
        interval: 1000
        repeat: true
        running: lock.selectable && lock.uiVisible && !lock.noPassword && !graceLockTimer.running
        onTriggered: authenticator.startAuthenticating()
    }
    function handleMessage(msg) {
        if (!msg)
            return;
        if (!root.notification) {
            root.notification += msg;
        } else if (root.notification.includes(msg)) {
            root.notificationRepeated();
        } else {
            root.notification += "\n" + msg;
        }
    }
    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) { // if this is coming from the noninteractive authenticators
                return;
            }
            lock.handleMessage(i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Unlocking failed"));
            graceLockTimer.restart();
            notificationRemoveTimer.restart();
            if (!lock.still)
                reject.restart();
        }
        function onSucceeded() {
            if (authenticator.hadPrompt) {
                Qt.quit();
            } else {
                if (lock.selectable)
                    authenticator.stopAuthenticating();
                root.notification = "";
                lock.noPassword = true;
                lock.focusInput();
            }
        }
        function onInfoMessageChanged() {
            lock.handleMessage(authenticator.infoMessage);
        }
        function onErrorMessageChanged() {
            lock.handleMessage(authenticator.errorMessage);
        }
        function onPromptChanged() {
            lock.handleMessage(authenticator.prompt);
        }
        function onPromptForSecretChanged() {
            password.revealed = false;
            lock.focusInput();
        }
    }
    Timer {
        id: notificationRemoveTimer
        interval: 3000
        onTriggered: root.notification = ""
    }
    Timer {
        id: graceLockTimer
        interval: 3000
        onTriggered: {
            root.clearPassword();
            authenticator.startAuthenticating();
        }
    }
    SessionManagement {
        id: sessionManagement
    }
    Connections {
        target: sessionManagement
        function onAboutToSuspend() {
            root.clearPassword();
        }
        function onResumingFromSuspend() {
            clock.read();
        }
    }
    KeyboardIndicator.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
    }
    Connections {
        target: root
        function onClearPassword() {
            lock.pending = "";
            password.clear();
            lock.focusInput();
        }
        function onNotificationRepeated() {
            repeated.restart();
        }
    }
    // The same password on every screen.
    Binding {
        target: PasswordSync
        property: "password"
        value: password.text
    }

    function send() {
        const typed = password.text;
        password.flash();
        password.release();
        if (delayed)
            pending = typed;
        else
            authenticator.respond(typed);
    }
    function focusInput() {
        if (noPassword)
            unlock.forceActiveFocus();
        else
            password.focusText();
    }

    // ---- somebody is there, or not
    function wake() {
        uiVisible = true;
        idle.restart();
    }
    /// Nothing typed is left behind.
    function rest() {
        if (!uiVisible)
            return;
        if (keyboardPanel.active)
            keyboardPanel.item.showHide();
        root.clearPassword();
        uiVisible = false;
    }
    /// Every key, before anything else has it. The first one is typed too,
    /// but it neither sends a password nor presses the button.
    function pressed(event) {
        if (event.key === Qt.Key_Escape) {
            // While the clock shows the greeter turns the screen off.
            rest();
            event.accepted = true;
            return;
        }
        const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter || (noPassword && event.key === Qt.Key_Space);
        const tab = event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab;
        event.accepted = !uiVisible && (enter || tab);
        // As Plasma's password field: no undo (QTBUG-103934), and a key that clears it.
        if (event.matches(StandardKey.Undo)) {
            event.accepted = true;
        } else if (event.key === Qt.Key_U && event.modifiers === (Qt.ControlModifier | Qt.ShiftModifier)) {
            password.clear();
            event.accepted = true;
        }
        wake();
    }
    onUiVisibleChanged: {
        if (uiVisible) {
            Window.window.requestActivate();
            clock.read();
        } else {
            idle.stop();
        }
        if (selectable && !uiVisible)
            authenticator.stopAuthenticating();
        else
            authenticator.startAuthenticating();
        move();
    }
    Timer {
        id: idle
        interval: lock.idleAfter
        onTriggered: keyboardPanel.active ? restart() : lock.rest()
    }
    Keys.onPressed: event => {
        pressed(event);
        // A letter that nothing here wanted: wherever the focus was, the next
        // one is typed.
        if (!event.accepted && event.text >= " " && !graceLockTimer.running)
            focusInput();
    }

    HoverHandler {
        id: pointer
        property point last
        property bool seen: false
        onPointChanged: {
            // The first is where it was when the screen was locked.
            const at = point.scenePosition;
            if (hovered && seen && (at.x !== last.x || at.y !== last.y))
                lock.wake();
            seen = seen || hovered;
            last = at;
        }
        // It went to another screen: the login goes with it.
        onHoveredChanged: {
            if (!hovered && Qt.application.screens.length > 1 && !keyboardPanel.active)
                lock.uiVisible = false;
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: lock.uiVisible ? Qt.ArrowCursor : Qt.BlankCursor
        onPressed: {
            lock.wake();
            lock.focusInput();
        }
    }

    // ---- what is behind it
    Rectangle {
        id: behind
        objectName: "backdrop"
        anchors.fill: parent
        readonly property Item theirs: typeof wallpaper !== "undefined" ? wallpaper : null
        readonly property bool picked: theirs !== null && (theirs.pluginName !== "org.kde.image" || (theirs.configuration?.Image ?? "") !== "")
        readonly property bool own: theirs === null || lock.backdrop === "ember" || (lock.backdrop === "chosen" && !picked)
        color: own ? "black" : Geometry.lock.dim
        EmberBackdrop {
            anchors.fill: parent
            visible: behind.own
        }
        Binding {
            // It need not be drawn behind Ember's.
            when: behind.own && behind.theirs !== null
            target: behind.theirs
            property: "visible"
            value: false
        }
    }

    // ---- the clock
    QtObject {
        id: clock
        property date now: new Date()
        readonly property int minutes: now.getHours() * 60 + now.getMinutes()
        function read() {
            now = new Date();
            next.interval = 60050 - now.getTime() % 60000;
            next.restart();
        }
    }
    Timer {
        id: next
        onTriggered: clock.read()
    }
    Item {
        id: face
        objectName: "face"
        anchors.fill: parent
        visible: config.alwaysShowClock && opacity > 0
        // Out of the way where the on-screen keyboard moves the login over it.
        readonly property bool covered: column.y < login.dialBottom - 1
        Item {
            opacity: face.covered ? 0 : 1
            EmberDial {
                id: dial
                objectName: "dial"
                opacity: lock.clockIdle ? 1 : lock.shown
                still: lock.still
                time: clock.minutes
                // The minutes of this hour, gone by the time it is at the login.
                fill: clock.minutes % 60 / 60 * lock.home
                x: lock.width / 2
                y: lock.height * (lock.g.centerY + (Geometry.lock.centerY - lock.g.centerY) * lock.home)
                radius: Geometry.dial.radius * (lock.g.scale * lock.unit + (Geometry.lock.scale * lock.clockUnit - lock.g.scale * lock.unit) * lock.home)
            }
        }
        component Line: Text {
            required property var place
            width: lock.width - 40 * lock.clockUnit
            x: 20 * lock.clockUnit
            y: lock.height * Geometry.lock.centerY + place.y * lock.clockUnit - baselineOffset
            visible: opacity > 0
            opacity: lock.still ? lock.home : Math.max(0, 2 * lock.home - 1)
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 8
            color: lock.g.text
            font { family: "Inter"; pixelSize: Math.max(1, place.size * lock.clockUnit) }
            Accessible.role: Accessible.StaticText
            Accessible.name: text
        }
        Line {
            objectName: "time"
            place: Geometry.lock.time
            // Some languages' short time has seconds; this one changes by the minute.
            text: Qt.formatTime(clock.now, Qt.locale().timeFormat(Locale.ShortFormat).replace(/[^\w ]?s+/, ""))
            font.weight: Font.Light
            font.letterSpacing: place.spacing * lock.clockUnit
        }
        Line {
            objectName: "date"
            place: Geometry.lock.date
            text: Qt.formatDate(clock.now, Qt.locale(), Locale.LongFormat)
        }
    }

    // ---- the login, laid out as the login screen's
    Item {
        id: login
        objectName: "login"
        anchors.fill: parent
        // Drawn once under the black at the start: else its first picture comes
        // in the middle of the dial's way up, which stops for it.
        opacity: cover.visible ? 0.01 : lock.shown
        // The field keeps the focus while it is not shown: that is how the first
        // key is not lost, here as in Plasma's.
        visible: opacity > 0

        readonly property real dialBottom: lock.height * lock.g.centerY + (lock.g.scale * Geometry.dial.radius + 24) * lock.unit
        readonly property real pillUnit: Math.min(lock.unit, lock.width / 1000)
        readonly property real footerTop: lock.height - (lock.g.pill.bottom + lock.g.pill.height + 10) * pillUnit
        /// What the column needs: the login screen's, and more where there is more.
        readonly property real needs: Math.max(lock.g.height, lock.g.field.y + lock.g.field.height + Geometry.lock.below + Geometry.lock.message
            + (fingerprint.visible ? Geometry.lock.hint : 0) + (smartcard.visible ? Geometry.lock.hint : 0) + (media.visible ? Geometry.lock.media : 0))
        readonly property real u: Math.min(lock.unit, (footerTop - dialBottom) / needs, lock.width / (lock.g.field.width + 60))

        Item {
            id: column
            objectName: "column"
            width: Math.min(600 * login.u, lock.width - 40 * lock.unit)
            height: login.needs * login.u
            x: (lock.width - width) / 2
            y: {
                const at = Math.max(login.dialBottom, Math.min(lock.height * lock.g.top, login.footerTop - height));
                return keyboardPanel.active ? Math.min(at, lock.height - keyboardPanel.item.height - (lock.g.field.y + lock.g.field.height + 60) * login.u) : at;
            }

            Avatar {
                objectName: "avatar"
                anchors.horizontalCenter: parent.horizontalCenter
                size: lock.g.avatar.size * login.u
                source: kscreenlocker_userImage !== "" ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""
            }
            Text {
                objectName: "name"
                width: parent.width
                y: lock.g.name.y * login.u - baselineOffset
                text: kscreenlocker_userName
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: Math.max(1, 20 * login.u)
                color: lock.g.text
                font { family: "Inter"; weight: Font.Bold; pixelSize: Math.max(1, lock.g.name.size * login.u) }
                Accessible.role: Accessible.StaticText
                Accessible.name: text
            }
            LoginField {
                id: password
                objectName: "password"
                visible: !lock.noPassword
                enabled: !graceLockTimer.running && !authenticator.graceLocked
                focus: true
                unit: login.u
                secret: true
                button: true
                buttonLabel: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button accessible only", "Unlock")
                revealable: KConfig.KAuthorized.authorize("lineedit_reveal_password")
                revealLabel: qsTranslate("PasswordField", "Show Password")
                text: PasswordSync.password
                hint: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:placeholder in text field", "Password")
                x: (parent.width - width) / 2 + shake
                y: lock.g.field.y * login.u
                property real shake: 0
                onKeyPressed: event => lock.pressed(event)
                onAccepted: if (lock.uiVisible) lock.send()
                // Typed without keys: the on-screen keyboard. On the screens that
                // only follow this one nothing wakes.
                onTextChanged: if (text !== "" && lock.Window.active) lock.wake()
                function clear() {
                    text = "";
                    text = Qt.binding(() => PasswordSync.password);
                }
            }
            LoginPill {
                id: unlock
                objectName: "unlock"
                visible: lock.noPassword
                anchors.horizontalCenter: parent.horizontalCenter
                y: password.y
                unit: login.u * lock.g.field.height / lock.g.pill.height
                width: implicitWidth + 2 // never a hair too narrow for the word
                text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button no-password unlock", "Unlock")
                // The first press only wakes.
                Keys.onPressed: event => lock.pressed(event)
                onClicked: lock.uiVisible ? Qt.quit() : lock.wake()
            }

            Column {
                id: below
                y: (lock.g.field.y + lock.g.field.height + Geometry.lock.below) * login.u
                width: parent.width
                Item {
                    // Kept free, so nothing moves when a message comes.
                    width: parent.width
                    height: Geometry.lock.message * login.u
                    Text {
                        id: status
                        objectName: "status"
                        width: parent.width
                        text: {
                            const parts = [];
                            if (lock.capsLock)
                                parts.push(i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Caps Lock is on"));
                            if (root.notification)
                                parts.push(root.notification);
                            return parts.join(" • ");
                        }
                        textFormat: Text.PlainText
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        fontSizeMode: Text.Fit
                        minimumPixelSize: Math.max(1, 15 * login.u)
                        height: parent.height
                        color: root.notification ? lock.g.accent : lock.g.text
                        font { family: "Inter"; pixelSize: Math.max(1, 22 * login.u) }
                        Accessible.role: Accessible.AlertMessage
                        Accessible.name: text
                        Accessible.ignored: text === ""
                        NumberAnimation on opacity { id: repeated; running: false; from: 0.2; to: 1; duration: 300 }
                    }
                }
                Hint {
                    id: fingerprint
                    objectName: "fingerprint"
                    kind: ScreenLocker.Authenticator.Fingerprint
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:usagetip", "(or scan your fingerprint on the reader)")
                }
                Hint {
                    id: smartcard
                    objectName: "smartcard"
                    kind: ScreenLocker.Authenticator.Smartcard
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:usagetip", "(or scan your smartcard)")
                }
                Item {
                    // As high as the rest of its room.
                    id: media
                    objectName: "media"
                    visible: mediaLoader.item !== null && mediaLoader.item.playing
                    width: parent.width
                    height: Geometry.lock.media * login.u
                    Loader {
                        id: mediaLoader
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
                        active: config.showMediaControls
                        source: "EmberMediaControls.qml"
                        Binding {
                            when: mediaLoader.item !== null
                            target: mediaLoader.item
                            property: "unit"
                            value: login.u
                        }
                        Connections {
                            target: mediaLoader.item
                            function onUsed() { lock.wake(); }
                        }
                    }
                }
            }
        }
        // MainBlock.qml's FailableLabel: what another reader offers, and for a
        // moment what it says instead.
        component Hint: Text {
            id: hint
            required property int kind
            required property string label
            visible: (authenticator.authenticatorTypes & kind) !== 0 && !lock.noPassword
            width: parent.width
            height: Geometry.lock.hint * login.u
            text: label
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            color: lock.g.muted
            font { family: "Inter"; pixelSize: Math.max(1, 20 * login.u) }
            Accessible.role: Accessible.StaticText
            Accessible.name: text
            Connections {
                target: authenticator
                function onNoninteractiveError(kind, reader) {
                    if (kind & hint.kind) {
                        hint.text = Qt.binding(() => reader.errorMessage);
                        hint.color = lock.g.accent;
                        said.restart();
                    }
                }
            }
            Timer {
                id: said
                interval: Kirigami.Units.humanMoment
                onTriggered: {
                    hint.text = Qt.binding(() => hint.label);
                    hint.color = lock.g.muted;
                }
            }
        }
        SequentialAnimation {
            id: reject
            readonly property real far: 14 * login.u
            NumberAnimation { target: password; property: "shake"; to: reject.far; duration: Geometry.ms.reject / 6; easing.type: Easing.OutQuad }
            NumberAnimation { target: password; property: "shake"; to: -0.65 * reject.far; duration: Geometry.ms.reject / 3; easing.type: Easing.InOutQuad }
            NumberAnimation { target: password; property: "shake"; to: 0.3 * reject.far; duration: Geometry.ms.reject / 4; easing.type: Easing.InOutQuad }
            NumberAnimation { target: password; property: "shake"; to: 0; duration: Geometry.ms.reject / 4; easing.type: Easing.InOutQuad }
        }

        // ---- the bottom row. Where the words are too long for the screen, the
        // ones on the right get shorter.
        readonly property real rightRoom: lock.width - 2 * left.x - left.width - left.spacing
        readonly property real rightWidth: taken(switchUser) + taken(sleep) + taken(hibernate)
        readonly property real rightMaximum: rightWidth <= rightRoom ? Infinity : rightRoom / 3 - left.spacing
        function taken(pill) {
            return pill.visible ? pill.implicitWidth + left.spacing : 0;
        }
        Row {
            id: left
            objectName: "left"
            spacing: 12 * login.pillUnit
            x: lock.g.pill.side * login.pillUnit
            y: lock.height - (lock.g.pill.bottom + lock.g.pill.height) * login.pillUnit
            LoginPill {
                id: layout
                objectName: "layout"
                unit: login.pillUnit
                visible: layouts.hasMultipleKeyboardLayouts
                text: layouts.layoutNames.shortName.toUpperCase()
                label: i18ndc("plasma_shell_org.kde.plasma.desktop", "Button to change keyboard layout", "Switch layout") + ": " + layouts.layoutNames.longName
                onClicked: {
                    layouts.keyboardLayout.switchToNextLayout();
                    lock.wake();
                    lock.focusInput();
                }
                PW.KeyboardLayoutSwitcher {
                    id: layouts
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                }
            }
            LoginPill {
                id: onScreen
                objectName: "onScreenKeyboard"
                unit: login.pillUnit
                visible: keyboardPanel.item !== null && keyboardPanel.item.available
                icon: "images/keyboard.png"
                label: i18ndc("plasma_shell_org.kde.plasma.desktop", "Button to show/hide virtual keyboard", "Virtual Keyboard")
                onClicked: {
                    lock.wake();
                    lock.focusInput();
                    keyboardPanel.item.showHide();
                }
            }
            Loader {
                id: battery
                objectName: "battery"
                visible: item !== null && item.there
                source: "EmberBattery.qml"
                Binding {
                    when: battery.item !== null
                    target: battery.item
                    property: "unit"
                    value: login.pillUnit
                }
            }
        }
        component ActionPill: LoginPill {
            id: action
            /// With an "&" before the letter that presses it with Alt.
            required property string words
            unit: login.pillUnit
            maximumWidth: login.rightMaximum
            text: Kirigami.MnemonicData.plainTextLabel
            Kirigami.MnemonicData.enabled: visible
            Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.ActionElement
            Kirigami.MnemonicData.label: action.words
            Shortcut {
                enabled: action.visible
                sequence: action.Kirigami.MnemonicData.sequence
                onActivated: action.clicked()
            }
        }
        Row {
            id: right
            objectName: "right"
            spacing: left.spacing
            x: lock.width - width - left.x
            y: left.y
            ActionPill {
                id: switchUser
                objectName: "switchUser"
                visible: sessionManagement.canSwitchUser
                words: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Switch &User")
                onClicked: sessionManagement.switchUser()
            }
            // Up to Plasma 6.6 the greeter does these; after that Plasma's own
            // lock screen asks the session, too.
            ActionPill {
                id: sleep
                objectName: "sleep"
                visible: root.suspendToRamSupported || sessionManagement.canSuspend
                words: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Slee&p")
                onClicked: root.suspendToRamSupported ? root.suspendToRam() : sessionManagement.suspend()
            }
            ActionPill {
                id: hibernate
                objectName: "hibernate"
                visible: root.suspendToDiskSupported || sessionManagement.canHibernate
                words: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "&Hibernate")
                onClicked: root.suspendToDiskSupported ? root.suspendToDisk() : sessionManagement.hibernate()
            }
        }
    }

    Loader {
        id: keyboardPanel
        readonly property bool active: item !== null && item.shown
        source: "EmberKeyboard.qml"
    }
    Loader {
        active: root.viewVisible
        source: "../LockOsd.qml"
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: Kirigami.Units.gridUnit
        }
    }

    // ---- from the clock to the login and back
    function move() {
        for (const each of [toLogin, toClock, fadeToLogin, fadeToClock])
            each.stop();
        if (still && clockIdle)
            (uiVisible ? fadeToLogin : fadeToClock).start();
        else
            (uiVisible ? toLogin : toClock).start();
    }
    ParallelAnimation {
        id: toLogin
        NumberAnimation { target: lock; property: "home"; to: 0; duration: Geometry.ms.move; easing.type: Easing.InOutCubic }
        SequentialAnimation {
            PauseAnimation { duration: lock.home > 0 ? Geometry.ms.comesAt : 0 }
            NumberAnimation { target: lock; property: "shown"; to: 1; duration: Geometry.ms.login; easing.type: Easing.OutCubic }
        }
    }
    SequentialAnimation {
        id: toClock
        NumberAnimation { target: lock; property: "shown"; to: 0; duration: Geometry.ms.goes }
        NumberAnimation { target: lock; property: "home"; to: lock.clockIdle ? 1 : 0; duration: Geometry.ms.move; easing.type: Easing.InOutCubic }
    }
    SequentialAnimation {
        id: fadeToLogin
        NumberAnimation { target: face; property: "opacity"; to: 0; duration: Geometry.ms.move / 2 }
        ScriptAction { script: lock.home = 0 }
        ParallelAnimation {
            NumberAnimation { target: face; property: "opacity"; to: 1; duration: Geometry.ms.login }
            NumberAnimation { target: lock; property: "shown"; to: 1; duration: Geometry.ms.login }
        }
    }
    SequentialAnimation {
        id: fadeToClock
        ParallelAnimation {
            NumberAnimation { target: face; property: "opacity"; to: 0; duration: Geometry.ms.move / 2 }
            NumberAnimation { target: lock; property: "shown"; to: 0; duration: Geometry.ms.goes }
        }
        ScriptAction { script: lock.home = 1 }
        NumberAnimation { target: face; property: "opacity"; to: 1; duration: Geometry.ms.login }
    }
    // From black, as the login screen comes. Keys arrive under it; a press here
    // must not reach a button nobody sees yet.
    Rectangle {
        id: cover
        objectName: "cover"
        anchors.fill: parent
        color: "black"
        visible: opacity > 0
        NumberAnimation on opacity { from: 1; to: 0; duration: Geometry.ms.fromBlack }
        MouseArea {
            anchors.fill: parent
            onPressed: lock.wake()
        }
    }

    Component.onCompleted: {
        clock.read();
        dial.settle();
        focusInput();
        ready = true;
    }
}
