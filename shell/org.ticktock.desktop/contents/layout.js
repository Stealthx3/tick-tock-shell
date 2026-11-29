// SPDX-FileCopyrightText: Tick-Tock contributors
// SPDX-License-Identifier: GPL-2.0-or-later
//
// Default layout of the Tick-Tock shell package (milestone M0).
// Placeholder: it creates no panels and no widgets, so the session starts with
// an empty desktop. The real layout (the empty Table, its pie and the widget
// overlay) belongs to tick-tock-table (plan section 5.9; AB rule 7.1).
var desktopsArray = desktopsForActivity(currentActivity());
print("tick-tock: empty layout on " + desktopsArray.length + " desktop(s)");
