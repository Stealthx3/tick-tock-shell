#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
src=$(realpath "$TT_MATRIX"); src=${src%/tick-tock-input/*}
qml=$TT_OUT/ambiance.qml
cat >"$qml" <<QML
import QtQuick
import "file://$src/tick-tock-table/src/host/packages/org.ticktock.table/contents/ui"
Item { AmbiancePlayer { source: "file://$src/tick-tock-themes/themes/ember/sounds/warm-room-tone.wav"; volume: 1 } }
QML
exec "$TT_TOOLS/ttsoundqml" "$qml"
