// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// The pie, the controls and the active look (Ember), put together as
// tick-tock-home does, for steady_motion_test.cpp.

import QtQuick
import org.ticktock.pieengine
import org.ticktock.controls
import org.ticktock.themes

Window {
    id: win
    width: 1280
    height: 800
    color: "black"
    /// Slower than life: more frames to look at on a slow machine.
    property real motion: 3
    readonly property string menu: {
        const leaf = (id, label, more) => Object.assign({ id: id, label: label, icon: "tt-apps", action: { type: "none" } }, more || {});
        const apps = [];
        for (let i = 0; i < 60; ++i)
            apps.push(leaf("a" + i, String.fromCharCode(65 + i % 26) + "pplication " + i));
        return JSON.stringify({ format: "org.ticktock.menu", version: 2, menu: { id: "steady", label: "Steady", items: [
            { id: "apps", label: "Apps", icon: "tt-apps", items: apps },
            { id: "more", label: "More", icon: "tt-settings", items: [leaf("m1", "One"), leaf("m2", "Two"), leaf("m3", "Three"), leaf("m4", "Four")] },
            { id: "volume", label: "Volume", icon: "tt-volume", control: { type: "dial", binding: "volume" } },
            { id: "colour", label: "Colour", icon: "tt-color", control: { type: "color-wheel", binding: "accent" } },
            { id: "night", label: "Night light", icon: "tt-sun", control: { type: "hub-pad", binding: "night" } },
            { id: "delete", label: "Delete", icon: "tt-power", control: { type: "pull" }, action: { type: "none" } },
            leaf("w", "Windows"), leaf("f", "Favorites")] } });
    }
    function summon() { return pie.summonJson(menu, 640, 400, PieController.NodeChain, false, false); }
    function act(name, argument) {
        switch (name) {
        case "summon": return summon();
        case "choose": return pie.chooseItem(argument);
        case "zoom": return controls.zoomBy(argument);
        case "turn": return controls.turn(argument);
        case "back": return controls.back();
        case "step": return controls.step(argument);
        case "dismiss": return pie.dismiss();
        case "pull": return pie.setPullAngle(5, argument);
        case "endPull": return pie.endPull();
        case "aim": return controls.pointerMoved(640 + 100 * Math.sin(argument * Math.PI / 180), 400 - 100 * Math.cos(argument * Math.PI / 180));
        }
        return false;
    }
    /// What a motion changes: one that leaves all of it as it was did nothing.
    readonly property string state: [pie.open ? "open" : "closed", controls.activeType, pie.levels.length, pie.aimedIndex, pie.zoom.toFixed(2), pie.controlZoom.toFixed(2), pie.ringTurn.toFixed(1),
        controls.reel ? controls.reel.position.toFixed(2) : "", controls.dial ? controls.dial.fraction.toFixed(2) : ""].join(" ")

    PieController {
        id: pie
        screen: Qt.rect(0, 0, win.width, win.height)
        rememberZoom: false
    }
    ControlHost {
        id: controls
        pie: pie
        MemoryBinding { bindingId: "volume"; current: 0.5; step: 0.02; page: 0.1; hasToggle: true; text: "Speakers" }
        MemoryBinding { bindingId: "accent"; kind: "color"; currentColor: Qt.hsva(200 / 360, 0.5, 0.8, 1); text: "Accent" }
        MemoryBinding { bindingId: "night"; kind: "pair"; text: "Night light"; current: 0.5; current2: 0.5; step: 0.05; page: 0.2; step2: 0.05
            padTop: "brighter"; padLeft: "cool"; padRight: "warm"; presets: [{ label: "Day", value: 1, value2: 0 }, { label: "Night", value: 0.3, value2: 1 }] }
    }
    PieView { anchors.fill: parent; controller: pie; look: ActiveTheme.look; motionScale: win.motion; soundMuted: true }
    ControlLayer { anchors.fill: parent; host: controls; motionScale: win.motion; soundMuted: true }
}
