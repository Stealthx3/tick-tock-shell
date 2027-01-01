// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
// SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Ember's lock screen, in place of Plasma's LockScreenUi.qml (docs/lock-screen.md).
// While nobody is there it is a clock, with the locked Timepiece and what plays
// below it. A key, a click or the pointer brings the login: the clock goes up,
// the Timepiece's halves to the corners, and the login comes in between.
//
// What talks to the authenticator is LockScreenUi.qml's and MainBlock.qml's, in
// their order; compare them when Plasma's change. Only the greeter ends the lock:
// Qt.quit() does nothing while the authenticator has not unlocked.
//
// The backdrop, the ring, Avatar, LoginField and LoginPill are the login
// screen's, from tick-tock-themes (shell/CMakeLists.txt puts them here).
// `root` is LockScreen.qml; `config`, `wallpaper` and `authenticator` are the
// greeter's. The startup study has no lock screen: what is not the login
// screen's is a PLACEHOLDER, after the maintainer's plates of 2026-12-20.
//
// The password comes first. Everything that is only nice to have is a file of
// its own, in a Loader of its own, after the field works (`extras`): one that is
// missing, broken or without an answer is not there, and nothing else changes.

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

    /// THE SWITCH for what is behind it all ("chosen": the maintainer, 2026-12-20):
    ///   "ember"      Ember's own backdrop, as on the login screen
    ///   "wallpaper"  the person's lock screen wallpaper, dimmed
    ///   "chosen"     their wallpaper once they have picked one in System
    ///                Settings, Ember's backdrop until then
    property string backdrop: "chosen"
    /// What draws the weather, a file here. None yet, and its place takes no
    /// room: nothing on the computer has it for the greeter to read
    /// (docs/lock-screen.md).
    property string weather: ""
    /// Back to the clock after this long without input, as Plasma's.
    property int idleAfter: 10000
    /// Loaded to its end (LockScreen.qml).
    property bool ready: false
    /// The fonts on this computer. The large time is in Sora, Ember's display
    /// face (the maintainer, 2026-12-22), where it is installed, and in Inter
    /// where it is not. All other text is in Figtree, Ember's text face
    /// (artbook 5.20 pp. 33-34), where it is installed, else Inter.
    property var fontFamilies: Qt.fontFamilies()
    readonly property bool sora: fontFamilies.indexOf("Sora") >= 0
    readonly property string textFamily: fontFamilies.indexOf("Figtree") >= 0 ? "Figtree" : "Inter"

    readonly property var g: Geometry.login
    readonly property bool still: theme.item?.still === true || Kirigami.Units.longDuration <= 1
    /// How large everything is, in one place: the login screen's own rule.
    readonly property real unit: Geometry.unitFor(height, Screen.devicePixelRatio)
    /// The same for all that is not the login itself (Geometry.lock), smaller
    /// where that would not fit.
    readonly property var k: Geometry.lock
    readonly property real ru: Math.min(unit, fits)
    readonly property real fits: Math.min(height / k.height, width / k.width)
    /// The clock at rest is always the same part of the screen: nothing on the
    /// login screen is in its place.
    readonly property real cu: fits
    /// Plasma's settings: the clock while nobody is there, or only with the prompt.
    readonly property bool clockIdle: config.alwaysShowClock && !config.hideClockWhenIdle

    /// Somebody is there: the login shows.
    property bool uiVisible: false
    /// Unlocked without a password: a button instead of the field.
    property bool noPassword: false
    property bool capsLock: capsLockState.locked
    /// 1 while nobody is there, 0 at the login: where everything is that moves.
    property real home: 1
    /// The same for the clock, which is at the login's place where it only comes
    /// with the login.
    readonly property real clockHome: clockIdle ? home : 0
    property real shown: 0
    function between(there, here, at) {
        return there + (here - there) * at;
    }
    /// How many of the parts that can fail may load by now.
    property int extras: 0
    /// A password is on its way, or was the right one: only how it looks.
    property bool checking: false
    property bool leaving: false
    readonly property bool wrong: graceLockTimer.running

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
            lock.checking = false;
            lock.handleMessage(i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Unlocking failed"));
            graceLockTimer.restart();
            notificationRemoveTimer.restart();
            if (!lock.still)
                reject.restart();
        }
        function onSucceeded() {
            lock.checking = false;
            if (authenticator.hadPrompt) {
                lock.leave();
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
            lock.checking = false;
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
        checking = true;
        if (delayed)
            pending = typed;
        else
            authenticator.respond(typed);
    }
    /// The Timepiece hears where the picture and the halves are (EmberHandover.qml).
    /// The lock is over whatever comes of it: nothing waits here, and nothing
    /// that goes wrong here may keep Qt.quit() from coming next.
    function leave() {
        if (leaving)
            return;
        leaving = true;
        try {
            // One screen tells it: the one with the login and the keyboard.
            if (!uiVisible || !Window.active || !handover.item)
                return;
            const at = (item, x, y) => item.mapToItem(lock, x, y);
            const rect = half => {
                const p = at(half, 0, 0);
                return { x: p.x, y: p.y, w: half.width, h: half.height };
            };
            const middle = at(avatar, avatar.width / 2, avatar.height / 2);
            handover.item.send({
                v: 1, screen: Screen.name,
                picture: { x: middle.x, y: middle.y, d: avatar.width, file: avatar.own ? kscreenlocker_userImage : "" },
                left: rect(leftHalf), right: rect(rightHalf), still: still
            });
        } catch (error) {
            console.warn("The Timepiece was not told:", error);
        }
    }
    /// The on-screen keyboard was taken away with a press on the background: it
    /// stays away, whatever moves the focus by itself, until the field is
    /// chosen again (a press in it, Tab to it) or the keyboard's own button or
    /// slice is. A new lock starts without it.
    property bool keyboardDismissed: false
    /// The control that had the focus before (fieldChosen), and whether the
    /// lock screen itself is moving it (focusInput).
    property Item focusBefore: null
    property bool focusing: false
    Connections {
        target: root
        function onLockedChanged() {
            if (root.locked)
                lock.keyboardDismissed = false;
        }
    }
    Connections {
        target: keyboardPanel.item
        ignoreUnknownSignals: true
        function onShownChanged() {
            if (keyboardPanel.item.shown && lock.keyboardDismissed)
                keyboardPanel.item.hide();
        }
    }
    /// The field chosen again: the keyboard comes back, by the button's way, as
    /// KWin shows it by itself only for a field that was not active already.
    function fieldChosen() {
        if (!keyboardDismissed)
            return;
        keyboardDismissed = false;
        if (keyboardPanel.item !== null && !keyboardPanel.item.shown)
            keyboardPanel.item.show();
    }
    Connections {
        target: lock.Window.window
        ignoreUnknownSignals: true
        function onActiveFocusItemChanged() {
            // Into the field from another control a person can reach with Tab
            // (Tab, Shift+Tab, a press on it), not by the lock screen itself
            // (focusInput) nor by the field coming back after being disabled.
            const inField = item => {
                for (let each = item; each !== null; each = each.parent) {
                    if (each === password)
                        return true;
                }
                return false;
            };
            const now = lock.Window.activeFocusItem;
            const before = lock.focusBefore;
            lock.focusBefore = now;
            if (now !== null && inField(now) && !lock.focusing && before !== null && !inField(before) && before.activeFocusOnTab)
                lock.fieldChosen();
        }
    }

    function focusInput() {
        focusing = true;
        if (noPassword)
            unlock.forceActiveFocus();
        else
            password.focusText();
        focusing = false;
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
        pie.shut();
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
        // It went to another screen: the login goes with it. The lock pie takes
        // the hover from here too, until it is gone, but the pointer is still on
        // this screen; so does a finger, which ends the hover with its press.
        onHoveredChanged: {
            const touched = point.device !== null && point.device.type === PointerDevice.TouchScreen;
            if (!hovered && !touched && Qt.application.screens.length > 1 && !keyboardPanel.active && !pie.drawn)
                lock.uiVisible = false;
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: lock.uiVisible ? Qt.ArrowCursor : Qt.BlankCursor
        onPressed: {
            // The background takes the on-screen keyboard away until the
            // field is chosen again (the maintainer, 2026-12-31).
            if (keyboardPanel.active) {
                lock.keyboardDismissed = true;
                keyboardPanel.item.hide();
            }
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
        readonly property int seconds: now.getSeconds()
        /// The ring shows seconds, and only while nobody is there.
        readonly property bool fine: lock.clockIdle && !lock.uiVisible
        onFineChanged: read()
        // The time without seconds, which some languages' short one has, and what
        // stands after it (AM, PM) on its own.
        readonly property string format: Qt.locale().timeFormat(Locale.ShortFormat).replace(/[^\w ]?s+/, "")
        readonly property bool halves: /\s*[aA][pP]?$/.test(format)
        readonly property string time: Qt.formatTime(now, format)
        readonly property string suffix: halves ? Qt.formatTime(now, "AP") : ""
        // Qt makes 12 hours only together with AM or PM.
        readonly property string digits: halves && time.endsWith(suffix) ? time.slice(0, -suffix.length).trim() : time
        readonly property bool split: halves && digits !== time
        readonly property string date: Qt.formatDate(now, lock.withoutYear(Qt.locale().dateFormat(Locale.LongFormat)))
        function read() {
            now = new Date();
            const step = fine ? 1000 : 60000;
            next.interval = step + (fine ? 20 : 50) - now.getTime() % step;
            next.restart();
        }
    }
    /// A language's long date, without the year. One that is written in a way
    /// this does not know keeps it.
    function withoutYear(format) {
        return format.replace(/^y+\s*('[^']*'|[年년])?[.,]?\s*/, "").replace(/[\s,،.]*('[^']*'\s*)?y+\s*('[^']*')?\.?$/, "").replace(/[\s,،]*('de[l]?'\s*)?y+/, "");
    }
    Timer {
        id: next
        onTriggered: clock.read()
    }
    // What is there while nobody is, and moves when somebody comes.
    Item {
        id: stage
        objectName: "stage"
        anchors.fill: parent

        Item {
            id: face
            objectName: "face"
            anchors.fill: parent
            visible: config.alwaysShowClock && opacity > 0
            // Out of the way where the on-screen keyboard moves the login over it.
            readonly property bool covered: column.y - login.over < login.clockBottom - 1
            // And where the lock pie is, whose rim would cut it in two.
            opacity: covered || pie.open ? 0 : 1
            Behavior on opacity {
                enabled: !lock.still && !face.covered
                NumberAnimation { duration: Geometry.ms.goes }
            }
            // A line of text that is drawn once and then only made larger or
            // smaller: its outlines, where the renderer can.
            component Line: Text {
                id: line
                /// Where its baseline is, and how large.
                property real at
                property real factor: 1
                x: (lock.width - width) / 2
                y: at - baselineOffset
                visible: opacity > 0
                textFormat: Text.PlainText
                color: lock.g.text
                renderType: Text.CurveRendering
                transform: Scale { origin.x: line.width / 2; origin.y: line.baselineOffset; xScale: line.factor; yScale: line.factor }
                Accessible.role: Accessible.StaticText
                Accessible.name: text
            }
            // Inside the ring.
            Item {
                id: inside
                readonly property var r: lock.k.ring
                readonly property var t: lock.k.top
                readonly property real centre: lock.height * r.y / lock.k.height
                // The digits are in the middle, AM or PM hangs on their right:
                // so from the middle the right side is the wider one.
                readonly property real wide: digits.implicitWidth + (after.visible ? 2 * (after.implicitWidth + 12 * lock.cu) : 0)
                readonly property real large: Math.min(1, (after.visible ? r.fitSuffix : r.fit) * lock.cu / Math.max(1, wide))
                readonly property real small: Math.min(t.size * lock.ru / (r.time.size * lock.cu), t.fit * lock.ru / Math.max(1, wide))
                readonly property real factor: lock.between(small, large, lock.clockHome)
                opacity: lock.clockIdle ? 1 : lock.shown
                Item {
                    // The time as one thing, its digits in the middle.
                    width: digits.implicitWidth
                    height: 1
                    x: (lock.width - width) / 2
                    y: lock.between(lock.height * inside.t.date / lock.k.height - (inside.t.date - inside.t.time) * lock.ru,
                        inside.centre + (inside.r.time.middle + inside.r.time.size * inside.r.time.capital / 2 * inside.large) * lock.cu, lock.clockHome)
                    scale: inside.factor
                    transformOrigin: Item.Top
                    component Figures: Text {
                        y: -baselineOffset
                        textFormat: Text.PlainText
                        renderType: Text.CurveRendering
                        color: lock.g.text
                    }
                    Figures {
                        id: digits
                        objectName: "time"
                        text: clock.split ? clock.digits : clock.time
                        // Sora by its style name: the distributions' files carry
                        // wrong weights, and Font.ExtraLight would draw ExtraBold
                        // (tick-tock-themes, docs/fonts.md). Its figures are as
                        // high as Inter's (0.73 of the size), so they stay in the
                        // middle of the ring.
                        font { family: lock.sora ? "Sora" : "Inter"; styleName: lock.sora ? "ExtraLight" : ""; weight: Font.ExtraLight; pixelSize: Math.max(1, inside.r.time.size * lock.cu) }
                        Accessible.role: Accessible.StaticText
                        Accessible.name: clock.time
                    }
                    Figures {
                        id: after
                        objectName: "suffix"
                        visible: clock.split
                        x: digits.implicitWidth + 12 * lock.cu
                        text: clock.suffix
                        color: lock.g.muted
                        font { family: digits.font.family; styleName: lock.sora ? "Regular" : ""; pixelSize: Math.max(1, inside.r.time.size * inside.r.time.suffix * lock.cu) }
                        Accessible.ignored: true
                    }
                }
                Line {
                    objectName: "date"
                    // Gone while it crosses the ring.
                    opacity: lock.clockHome > 0 && lock.clockHome < 1 ? Math.max(0, 3 * Math.abs(lock.clockHome - 0.45) - 0.65) : 1
                    at: lock.between(lock.height * inside.t.date / lock.k.height, inside.centre + inside.r.date.line * lock.cu, lock.clockHome)
                    factor: lock.between(Math.min(inside.t.dateSize * lock.ru / (inside.r.date.size * lock.cu), inside.t.fit * lock.ru / Math.max(1, implicitWidth)),
                        Math.min(1, 0.94 * inside.r.fit * lock.cu / Math.max(1, implicitWidth)), lock.clockHome)
                    text: clock.date
                    color: lock.g.muted
                    font { family: lock.textFamily; pixelSize: Math.max(1, inside.r.date.size * lock.cu) }
                }
            }
        }

        // ---- the ring: of seconds round the time, then round the picture
        EmberRing {
            id: seconds
            objectName: "ring"
            readonly property real at: config.alwaysShowClock ? lock.clockHome : 0
            readonly property var p: lock.k.picture
            readonly property var r: lock.k.ring
            x: lock.width / 2
            y: lock.between(column.y + avatar.y + avatar.height / 2, lock.height * r.y / lock.k.height, at)
            // Fainter where the time passes through it.
            opacity: lock.clockIdle ? 1 - 2.4 * at * (1 - at) : lock.shown * column.opacity
            visible: opacity > 0
            radius: lock.between(p.radius * login.u, r.radius * lock.cu, at)
            minorLength: lock.between(p.minor * login.u, r.minor * lock.cu, at)
            majorLength: lock.between(p.major * login.u, r.major * lock.cu, at)
            minorWidth: lock.between(p.minorWidth * login.u, r.minorWidth * lock.cu, at)
            majorWidth: lock.between(p.majorWidth * login.u, r.majorWidth * lock.cu, at)
            time: clock.minutes
            marks: at
            /// The password on its way goes round it once and again.
            property real round: 0
            readonly property bool states: lock.uiVisible && (lock.wrong || lock.checking || lock.leaving)
            lit: lock.wrong && lock.uiVisible || lock.leaving ? 60 : (states ? (lock.still ? 60 : Math.floor(round)) : clock.seconds + 1)
            litStrength: states ? (lock.checking && lock.still ? 0.5 : 1) : at
            leads: !states
            color: lock.wrong ? lock.k.wrong : Geometry.dial.ticks.lit
            NumberAnimation on round {
                running: lock.checking && !lock.still && lock.uiVisible
                from: 1; to: 61
                duration: Geometry.ms.checking
                loops: Animation.Infinite
            }
        }

        Item {
            objectName: "startTyping"
            anchors.fill: parent
            opacity: Math.max(0, lock.still ? lock.home : 2 * lock.home - 1)
            visible: opacity > 0
            Repeater {
                // The chevron.
                model: 2
                Rectangle {
                    required property int index
                    antialiasing: true
                    width: 12 * lock.ru
                    height: 2 * lock.ru
                    radius: height / 2
                    color: lock.g.muted
                    x: lock.width / 2 + (index ? -1 : 1 - width / lock.ru) * lock.ru
                    y: lock.height - lock.k.hint.chevron * lock.ru
                    transformOrigin: index ? Item.Left : Item.Right
                    rotation: index ? 35 : -35
                }
            }
            Text {
                width: lock.width - 40 * lock.ru
                x: 20 * lock.ru
                y: lock.height - lock.k.hint.up * lock.ru - baselineOffset
                text: i18ndc("tick-tock-shell", "@info:usagetip on the lock screen", "Start typing to unlock")
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: lock.g.muted
                font { family: lock.textFamily; pixelSize: Math.max(1, lock.k.hint.size * lock.ru); letterSpacing: 0.5 * lock.ru }
                Accessible.role: Accessible.StaticText
                Accessible.name: text
            }
        }

        // ---- the locked Timepiece: its halves go to the corners, its middle goes
        component Half: Rectangle {
            id: half
            /// Where it is while nobody is there, and at the login.
            property real there
            property real here
            default property alias parts: contents.data
            readonly property alias row: contents
            width: Math.max(lock.k.band.width * lock.ru, contents.width + 2 * contents.x)
            height: lock.k.band.height * lock.ru
            x: lock.between(here, there, lock.home)
            y: lock.height - (lock.k.band.up + lock.k.band.height / 2) * lock.ru
            radius: height / 2
            antialiasing: true
            color: lock.k.band.fill
            border.width: Math.max(1, lock.ru)
            border.color: lock.k.band.edge
            Repeater {
                // The clock's ticks, along its edge.
                model: Math.max(0, Math.floor((half.width - 48 * lock.ru) / (12 * lock.ru)) + 1)
                Rectangle {
                    required property int index
                    width: Math.max(1, lock.ru)
                    height: (index % 5 ? 5 : 9) * lock.ru
                    x: (20 + 12 * index) * lock.ru
                    y: parent.height - height - 2 * lock.ru
                    color: Geometry.dial.ticks.rest
                }
            }
            Row {
                id: contents
                x: 30 * lock.ru
                spacing: 20 * lock.ru
                height: parent.height - 6 * lock.ru
                // What is loaded later comes in softly.
                opacity: 0
                Behavior on opacity { NumberAnimation { duration: Geometry.ms.goes } }
                Component.onCompleted: opacity = Qt.binding(() => lock.extras > 0 ? 1 : 0)
            }
        }
        Half {
            id: leftHalf
            objectName: "left"
            there: lock.width / 2 - (lock.k.band.core.width / 2 - lock.k.band.reach) * lock.ru - width
            here: lock.k.band.side * lock.ru
            Extra { id: network; anchors.verticalCenter: parent.verticalCenter; objectName: "network"; order: 2; file: "EmberNetwork.qml" }
            Extra { id: volume; anchors.verticalCenter: parent.verticalCenter; objectName: "volume"; order: 4; file: "EmberVolume.qml" }
        }
        Half {
            id: rightHalf
            objectName: "right"
            there: lock.width / 2 + (lock.k.band.core.width / 2 - lock.k.band.reach) * lock.ru
            here: lock.width - width - lock.k.band.side * lock.ru
            Extra { id: battery; anchors.verticalCenter: parent.verticalCenter; objectName: "battery"; order: 3; file: "EmberBattery.qml" }
            Rectangle {
                id: layoutChip
                objectName: "layoutChip"
                anchors.verticalCenter: parent.verticalCenter
                visible: layoutName.text !== ""
                width: layoutName.implicitWidth + 24 * lock.ru
                height: 26 * lock.ru
                radius: 5 * lock.ru
                antialiasing: true
                color: "transparent"
                border.width: Math.max(1, lock.ru)
                border.color: lock.g.muted
                Text {
                    id: layoutName
                    anchors.centerIn: parent
                    text: layouts.layoutNames.shortName.toUpperCase()
                    textFormat: Text.PlainText
                    color: lock.g.text
                    font { family: lock.textFamily; weight: Font.DemiBold; pixelSize: Math.max(1, 13 * lock.ru) }
                }
            }
        }
        Rectangle {
            id: core
            objectName: "core"
            readonly property var c: lock.k.band.core
            /// How many notifications wait, and nothing else about them.
            readonly property int count: counter.item ? counter.item.count : 0
            width: c.width * lock.ru
            height: c.height * lock.ru
            radius: height / 2
            antialiasing: true
            x: (lock.width - width) / 2
            y: lock.height - (lock.k.band.up + c.height / 2) * lock.ru
            scale: lock.still ? 1 : Math.max(0, 1.6 * lock.home - 0.6)
            opacity: lock.still ? lock.home : Math.max(0, 2 * lock.home - 1)
            visible: opacity > 0
            color: c.fill
            border.width: Math.max(1, lock.ru)
            border.color: c.edge
            Accessible.role: Accessible.StaticText
            Accessible.name: count > 0 ? i18ndcp("tick-tock-shell", "@info", "%1 notification waits", "%1 notifications wait", count) : i18ndc("tick-tock-shell", "@info", "Locked")
            Rectangle {
                anchors.centerIn: parent
                visible: core.count > 0
                height: core.c.badge * lock.ru
                width: Math.max(height, number.implicitWidth + 20 * lock.ru)
                radius: height / 2
                antialiasing: true
                color: lock.g.accent
                Text {
                    id: number
                    objectName: "count"
                    anchors.centerIn: parent
                    text: core.count > 99 ? "99+" : core.count
                    textFormat: Text.PlainText
                    color: "#0e1116"
                    font { family: lock.textFamily; weight: Font.Bold; pixelSize: Math.max(1, core.c.size * lock.ru) }
                    Accessible.ignored: true
                }
            }
            Glyph {
                objectName: "lockGlyph"
                anchors.centerIn: parent
                visible: core.count === 0
                size: 28
                name: "tt-lockscreen"
            }
        }
        component Glyph: Kirigami.Icon {
            property real size: 22
            property string name
            width: size * lock.ru
            height: width
            roundToIconSize: false
            source: name
            isMask: true
            color: lock.g.text
        }

        // ---- what plays, and the weather: at the bottom left, then at the top
        // left with the weather above. It goes up behind the music.
        Extra {
            id: sky
            objectName: "weather"
            order: 6
            file: lock.weather
            readonly property real room: shows ? lock.k.corner.weather.height + lock.k.corner.gap : 0
            x: lock.k.corner.side * lock.ru
            y: lock.between(lock.k.corner.top * lock.ru, lock.height - (lock.k.corner.up + lock.k.corner.weather.height) * lock.ru, lock.home)
        }
        Extra {
            id: media
            objectName: "media"
            order: 5
            wanted: config.showMediaControls
            file: "EmberMediaControls.qml"
            x: lock.k.corner.side * lock.ru
            y: lock.between((lock.k.corner.top + sky.room) * lock.ru, lock.height - (lock.k.corner.up + lock.k.corner.music.height + sky.room) * lock.ru, lock.home)
            Connections {
                target: media.item
                function onUsed() {
                    if (lock.uiVisible)
                        lock.wake();
                }
            }
        }
    }
    // One of the parts that can fail: it loads when it is its turn, and is there
    // when it says so (`there`). It gets its size from here (`unit`).
    component Extra: Loader {
        id: extra
        required property int order
        required property string file
        property bool wanted: true
        readonly property bool shows: item !== null && item.there === true
        active: wanted && file !== "" && lock.extras >= order
        source: file
        visible: shows
        Binding {
            when: extra.item !== null
            target: extra.item
            property: "unit"
            value: lock.ru
        }
    }
    Extra { id: counter; order: 1; file: "EmberCount.qml"; visible: false }
    Extra { id: handover; order: 1; file: "EmberHandover.qml"; visible: false }
    Binding {
        when: counter.item !== null
        target: counter.item
        property: "asking"
        value: !lock.uiVisible && root.viewVisible
    }
    Timer {
        // One after another, so that a key between two of them is heard.
        interval: 40
        repeat: true
        running: lock.ready && !cover.visible && lock.extras < 6
        onTriggered: ++lock.extras
    }
    PW.KeyboardLayoutSwitcher {
        id: layouts
        acceptedButtons: Qt.NoButton
        width: 0
        height: 0
    }

    // ---- the login, laid out as the login screen's
    Item {
        id: login
        objectName: "login"
        anchors.fill: parent
        // Drawn once under the black at the start: else its first picture comes
        // in the middle of the clock's way up, which stops for it.
        opacity: cover.visible ? 0.01 : lock.shown
        // The field keeps the focus while it is not shown: that is how the first
        // key is not lost, here as in Plasma's.
        visible: opacity > 0

        /// Where the clock above it ends, and where the halves in the corners begin.
        readonly property real clockBottom: lock.height * lock.k.top.date / lock.k.height + lock.k.top.below * lock.ru
        readonly property real footerTop: lock.height - (lock.k.band.up + lock.k.band.height / 2 + 10) * lock.ru
        /// How much higher than on the login screen the picture is, for its ring;
        /// and how far that ring is above the column.
        readonly property real lift: lock.k.picture.radius - lock.g.avatar.size / 2
        readonly property real over: 2 * lift * u
        readonly property real belowField: lock.g.field.y + lock.g.field.height + lock.k.below
        readonly property real room: lock.k.room + (fingerprint.visible && smartcard.visible ? lock.k.hintLine : 0)
        readonly property real needs: belowField + room + (buttons.visible ? lock.k.button.height : 0)
        readonly property real u: Math.min(lock.unit, (footerTop - clockBottom) / (needs + 2 * lift), lock.width / (lock.g.field.width + 60))

        Item {
            id: column
            objectName: "column"
            width: Math.min(600 * login.u, lock.width - 40 * lock.unit)
            height: login.needs * login.u
            // Under the lock pie, which has the picture. The field is still there.
            opacity: pie.open ? 0 : 1
            Behavior on opacity { enabled: !lock.still; NumberAnimation { duration: Geometry.ms.goes } }
            x: (lock.width - width) / 2
            y: {
                const at = Math.max(login.clockBottom + login.over, Math.min(lock.height * lock.g.top, login.footerTop - height));
                if (!keyboardPanel.active)
                    return at;
                // Over the on-screen keyboard: the field, and the buttons under
                // it too where there is room, so the keyboard's own button can
                // take it away again (the maintainer, 2026-12-31).
                const top = lock.height - keyboardPanel.item.height;
                return Math.min(at, Math.max(0, top - height - 24 * login.u), top - (lock.g.field.y + lock.g.field.height + 60) * login.u);
            }

            Avatar {
                id: avatar
                objectName: "avatar"
                anchors.horizontalCenter: parent.horizontalCenter
                y: -login.lift * login.u
                size: lock.g.avatar.size * login.u
                source: lock.picture
                focused: activeFocus
                border.color: lock.wrong ? lock.k.wrong : (focused ? lock.g.text : lock.g.accent)
                // Not dimmed when the password was right: The Timepiece goes on with it
                // as it is here (EmberHandover.qml).
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: i18ndc("tick-tock-shell", "@action:button opens the lock screen's pie: sleep, switch user and more", "More actions")
                Accessible.onPressAction: { pie.byFinger = false; pie.ask(); }
                Keys.onPressed: event => {
                    if ([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter, Qt.Key_Menu].includes(event.key)) {
                        event.accepted = true;
                        pie.byFinger = false;
                        pie.ask();
                    }
                }
                // A click opens the lock pie; a press held opens it too and goes
                // on as its stroke (artbook rule 2.17): aimed as it moves,
                // chosen as it is let go.
                HoldArea {
                    id: picturePress
                    objectName: "picturePress"
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    // The shared values come with the pie, as they are
                    // tick-tock-input's. Until it is there, or without it, the
                    // numbers here, which are the same.
                    holdMs: pie.item !== null && pie.item.holdMs > 0 ? pie.item.holdMs : 500
                    holdDistance: pie.item !== null && pie.item.holdDistance > 0 ? pie.item.holdDistance : 12
                    severalFingers: fingers.several
                    function inLock(mouse) { return mapToItem(lock, mouse.x, mouse.y); }
                    onPressed: {
                        pie.byFinger = touching.active;
                        pie.load();
                    }
                    onTapped: pie.ask()
                    onHeld: (x, y, button) => pie.ask(button === Qt.LeftButton)
                    onPositionChanged: mouse => {
                        if (picturePress.stage === HoldArea.Held)
                            pie.moved(inLock(mouse));
                    }
                    onReleased: mouse => {
                        if (picturePress.stage === HoldArea.Held)
                            pie.letGo(inLock(mouse));
                    }
                    onLost: pie.lost()
                }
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
                font { family: lock.textFamily; weight: Font.Bold; pixelSize: Math.max(1, lock.g.name.size * login.u) }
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
                checking: lock.checking || lock.leaving
                wrong: lock.wrong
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
            // A press in the field, by mouse or finger, also chooses it again
            // (fieldChosen); the press goes on to the field as before. Not
            // over the field's button at its end.
            MouseArea {
                objectName: "fieldChooser"
                x: password.x
                y: password.y
                width: Math.max(0, password.width - password.height)
                height: password.height
                visible: password.visible && lock.keyboardDismissed
                cursorShape: Qt.IBeamCursor
                onPressed: mouse => {
                    lock.fieldChosen();
                    mouse.accepted = false;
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
                // Its room is kept free, so nothing moves when a message comes.
                y: login.belowField * login.u
                width: parent.width
                spacing: 4 * login.u
                Item {
                    width: parent.width
                    height: lock.k.chip * login.u
                    visible: lock.capsLock
                    Rectangle {
                        objectName: "capsLock"
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, capsText.implicitWidth + 36 * login.u)
                        height: 28 * login.u
                        radius: height / 2
                        antialiasing: true
                        color: "#73ffb23f"
                        border.width: Math.max(1, login.u)
                        border.color: lock.g.accent
                        Text {
                            id: capsText
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width - 20 * login.u)
                            text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status", "Caps Lock is on")
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: lock.g.text
                            font { family: lock.textFamily; weight: Font.DemiBold; pixelSize: Math.max(1, 15 * login.u) }
                            Accessible.role: Accessible.AlertMessage
                            Accessible.name: text
                        }
                    }
                }
                Text {
                    id: status
                    objectName: "status"
                    width: parent.width
                    visible: text !== ""
                    height: Math.min(implicitHeight, lock.k.message * login.u)
                    text: lock.leaving ? i18ndc("tick-tock-shell", "@info:status the password was right", "Welcome back")
                        : root.notification || (lock.checking ? i18ndc("tick-tock-shell", "@info:status the password is being checked", "Checking…") : "")
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    fontSizeMode: Text.Fit
                    minimumPixelSize: Math.max(1, 13 * login.u)
                    color: lock.wrong ? lock.k.wrong : (lock.leaving ? lock.g.accent : (root.notification ? lock.g.text : lock.g.muted))
                    font { family: lock.textFamily; weight: Font.DemiBold; pixelSize: Math.max(1, 18 * login.u) }
                    Accessible.role: Accessible.AlertMessage
                    Accessible.name: text
                    NumberAnimation on opacity { id: repeated; running: false; from: 0.2; to: 1; duration: 300 }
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
            }

            // ---- the buttons: each only where there is something for it to do
            component RoundButton: Item {
                id: button
                /// There is something for it to do.
                property bool on: false
                visible: on
                property string icon
                property string letters
                property string caption
                property string label: caption
                signal clicked()
                readonly property var b: lock.k.button
                width: b.apart * login.u
                height: b.height * login.u
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: label
                Accessible.onPressAction: clicked()
                Keys.onSpacePressed: clicked()
                Keys.onReturnPressed: clicked()
                Keys.onEnterPressed: clicked()
                Rectangle {
                    id: disc
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: button.b.size * login.u
                    height: width
                    radius: width / 2
                    antialiasing: true
                    color: mouse.pressed ? "#ff2a303b" : (mouse.containsMouse ? "#f01d222b" : lock.g.field.fill)
                    border.width: Math.max(1, 1.5 * login.u)
                    border.color: button.activeFocus ? lock.g.accent : lock.g.field.edge
                    Kirigami.Icon {
                        visible: button.icon !== ""
                        anchors.centerIn: parent
                        width: 24 * login.u
                        height: width
                        roundToIconSize: false
                        source: button.icon
                        isMask: true
                        color: lock.g.text
                    }
                    Text {
                        visible: button.icon === ""
                        anchors.centerIn: parent
                        text: button.letters
                        textFormat: Text.PlainText
                        color: lock.g.text
                        font { family: lock.textFamily; weight: Font.DemiBold; pixelSize: Math.max(1, 15 * login.u) }
                        Accessible.ignored: true
                    }
                }
                Text {
                    anchors { top: disc.bottom; topMargin: 8 * login.u }
                    width: parent.width
                    text: button.caption
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: Math.max(1, 0.75 * button.b.caption * login.u)
                    color: lock.g.muted
                    font { family: lock.textFamily; pixelSize: Math.max(1, button.b.caption * login.u) }
                    Accessible.ignored: true
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: button.clicked()
                }
            }
            Row {
                id: buttons
                objectName: "buttons"
                anchors.horizontalCenter: parent.horizontalCenter
                y: (login.belowField + login.room) * login.u
                visible: switchUser.on || onScreen.on || layout.on
                RoundButton {
                    id: switchUser
                    objectName: "switchUser"
                    on: lock.session.canSwitchUser
                    icon: "tt-friends"
                    caption: lock.plain(i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Switch &User"))
                    onClicked: lock.act("user")
                }
                RoundButton {
                    id: onScreen
                    objectName: "onScreenKeyboard"
                    on: keyboardPanel.item !== null && keyboardPanel.item.available
                    icon: "tt-keyboard"
                    caption: i18ndc("plasma_shell_org.kde.plasma.desktop", "Button to show/hide virtual keyboard", "Virtual Keyboard")
                    onClicked: lock.act("keyboard")
                }
                RoundButton {
                    id: layout
                    objectName: "layout"
                    on: layouts.hasMultipleKeyboardLayouts
                    letters: layouts.layoutNames.shortName.toUpperCase()
                    caption: i18ndc("tick-tock-shell", "@action:button the next keyboard layout", "Layout")
                    label: i18ndc("plasma_shell_org.kde.plasma.desktop", "Button to change keyboard layout", "Switch layout") + ": " + layouts.layoutNames.longName
                    onClicked: lock.act("layout")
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
            height: lock.k.hintLine * login.u
            text: label
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            color: lock.g.muted
            font { family: lock.textFamily; pixelSize: Math.max(1, 17 * login.u) }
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
    }

    // ---- what the buttons and the pie's slices do
    /// Plasma's session, which says what this system allows (tests put a stand-in here).
    property var session: sessionManagement
    readonly property string picture: kscreenlocker_userImage !== "" ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""
    /// A label without the "&" before the letter that presses it with Alt.
    function plain(words) {
        return words.replace(/\(&.\)|&(?=.)/g, "");
    }
    function act(what) {
        wake();
        focusInput();
        switch (what) {
        case "user":
            session.switchUser();
            break;
        case "keyboard":
            keyboardDismissed = false;
            keyboardPanel.item.showHide();
            break;
        case "layout":
            layouts.keyboardLayout.switchToNextLayout();
            break;
        // Up to Plasma 6.6 the greeter does these two; after that Plasma's own
        // lock screen asks the session, too.
        case "sleep":
            root.suspendToRamSupported ? root.suspendToRam() : session.suspend();
            break;
        case "hibernate":
            root.suspendToDiskSupported ? root.suspendToDisk() : session.hibernate();
            break;
        }
    }
    /// The lock pie's slices, clockwise from 12: what Plasma's lock screen offers,
    /// where it offers it, and the two for the keyboard (as the buttons under the
    /// field have them). No restart, shut down or log out (the maintainer,
    /// 2026-12-20). Only what there is, spread evenly round the circle, as the
    /// engine spreads any pie's items (the maintainer, 2026-12-20): the first at
    /// 12, the rest in this order, with no empty places.
    function slices() {
        const plasma = (context, words) => plain(i18ndc("plasma_shell_org.kde.plasma.desktop", context, words));
        const slice = (id, label, icon, allowed) => allowed ? [{ id: id, label: label, icon: icon, action: { type: id } }] : [];
        return [].concat(
            slice("user", plasma("@action:button", "Switch &User"), "tt-friends", session.canSwitchUser),
            // Shows the on-screen keyboard, or hides it while it is up (the
            // maintainer, 2026-12-31), as the text pie's item draws it. Plasma
            // has words for showing and hiding it only from 6.8 on; its
            // "Virtual Keyboard" is translated everywhere.
            slice("keyboard", plasma("Button to show/hide virtual keyboard", "Virtual Keyboard"), keyboardPanel.active ? "tt-virtualkeyboardoff" : "tt-virtualkeyboard", onScreen.on),
            slice("hibernate", plasma("@action:button", "&Hibernate"), "system-suspend-hibernate", root.suspendToDiskSupported || session.canHibernate),
            slice("sleep", plasma("@action:button", "Slee&p"), "system-suspend", root.suspendToRamSupported || session.canSuspend),
            slice("layout", plasma("Button to change keyboard layout", "Switch layout"), "tt-web", layout.on));
    }

    // ---- the lock pie. Nothing of it, nor of the pie engine, is loaded before
    // the picture is first pressed; where it does not load, that does nothing.
    Loader {
        id: pie
        objectName: "pie"
        anchors.fill: parent
        active: false
        asynchronous: true
        source: "EmberLockPie.qml"
        readonly property bool open: item !== null && item.open
        readonly property bool drawn: item !== null && item.visible
        property bool asked: false
        /// The press that asked is still held: the pie opens under it.
        property bool held: false
        /// That press is a finger's.
        property bool byFinger: false
        function load() {
            if (lock.uiVisible && !lock.leaving)
                active = true;
        }
        function ask(byHold) {
            if (!lock.uiVisible || lock.leaving || open)
                return;
            lock.wake();
            asked = true;
            held = byHold === true;
            active = true;
            if (item !== null)
                show();
        }
        function show() {
            asked = false;
            const all = lock.slices();
            if (lock.uiVisible && !lock.leaving && all.length > 0)
                item.show(all, avatar.mapToItem(lock, avatar.width / 2, avatar.height / 2), login.u, held, byFinger);
        }
        // The held press goes on. Let go before the pie was there, it opens as
        // after a click.
        function moved(at) {
            if (held && open)
                item.moved(at);
        }
        function letGo(at) {
            if (held && open)
                item.letGo(at);
            held = false;
        }
        /// A second finger, or the touch was lost: nothing is chosen.
        function lost() {
            if (held && open)
                item.lost();
            held = asked = false;
        }
        function shut() {
            asked = false;
            if (open)
                item.shut();
        }
        onStatusChanged: {
            if (status === Loader.Error) {
                asked = false;
                console.warn("The lock pie did not load; the rest of the lock screen does without it.");
            }
        }
        onLoaded: {
            item.picture = Qt.binding(() => lock.picture);
            item.still = Qt.binding(() => lock.still);
            item.severalFingers = Qt.binding(() => fingers.several);
            if (asked)
                show();
        }
        Connections {
            target: pie.item
            function onUsed() { lock.wake(); }
            function onChosen(what) { lock.act(what); }
            function onGone() {
                if (lock.uiVisible)
                    lock.focusInput();
            }
            // The password comes first, here too: a letter shuts the pie and is typed.
            function onTyped(text) {
                pie.shut();
                lock.focusInput();
                password.insert(text);
            }
        }
    }

    Fingers { id: fingers }
    // An item of its own: a third handler on that one would follow a third finger.
    Item {
        anchors.fill: parent
        z: 10001
        PointHandler {
            id: touching
            acceptedDevices: PointerDevice.TouchScreen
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
            bottomMargin: (lock.k.band.up + lock.k.band.core.height / 2 + 10) * lock.ru
        }
    }

    // ---- from the clock to the login and back
    function move() {
        for (const each of [toLogin, toClock, fadeToLogin, fadeToClock])
            each.stop();
        if (still)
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
        NumberAnimation { target: lock; property: "home"; to: 1; duration: Geometry.ms.move; easing.type: Easing.InOutCubic }
    }
    SequentialAnimation {
        id: fadeToLogin
        NumberAnimation { target: stage; property: "opacity"; to: 0; duration: Geometry.ms.move / 2 }
        ScriptAction { script: lock.home = 0 }
        ParallelAnimation {
            NumberAnimation { target: stage; property: "opacity"; to: 1; duration: Geometry.ms.login }
            NumberAnimation { target: lock; property: "shown"; to: 1; duration: Geometry.ms.login }
        }
    }
    SequentialAnimation {
        id: fadeToClock
        ParallelAnimation {
            NumberAnimation { target: stage; property: "opacity"; to: 0; duration: Geometry.ms.move / 2 }
            NumberAnimation { target: lock; property: "shown"; to: 0; duration: Geometry.ms.goes }
        }
        ScriptAction { script: lock.home = 1 }
        NumberAnimation { target: stage; property: "opacity"; to: 1; duration: Geometry.ms.login }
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
        focusInput();
        ready = true;
    }
}
