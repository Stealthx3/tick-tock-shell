// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Whether there is more than one way to unlock to pick from (Plasma 6.8 and
// later: a security key, a smartcard, a face). A file of its own: where the
// greeter has no list of them, it has none, or this alone fails.

import QtQml
import org.kde.kscreenlocker as ScreenLocker

Instantiator {
    readonly property bool several: count > 1
    model: ScreenLocker.AuthenticatorModel
    delegate: QtObject {}
}
