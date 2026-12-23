// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Whether the lock screen is Ember's, and whether it keeps still. A file of its
// own, so that without org.ticktock.themes it alone fails, and the lock screen
// is Plasma's.

import QtQuick
import org.ticktock.themes

QtObject {
    readonly property bool ember: GlobalTheme.ember
    /// Ember Still, or Tick-Tock's animations are off.
    readonly property bool still: GlobalTheme.emberStill || ThemeSettings.animationsOff
}
