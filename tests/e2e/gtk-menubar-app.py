#!/usr/bin/env python3
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# A GTK window with a menu bar, for test-nested-gtk-menubar.sh:
#   gtk-menubar-app.py <log> gtk3-widget   a GtkMenuBar packed in the window
#   gtk-menubar-app.py <log> gtk3-app      a GtkApplication menubar (GMenuModel)
#   gtk-menubar-app.py <log> gtk4-app      the same in GTK 4
# After 1.5 s it logs "bar <height>" (0: the bar is not in the window) and
# "modules <gtk-modules>", then quits.
import sys
import gi

log = open(sys.argv[1], "a", buffering=1)
mode = sys.argv[2]
gi.require_version("Gtk", "4.0" if mode == "gtk4-app" else "3.0")
from gi.repository import Gio, GLib, Gtk  # noqa: E402


def menu_model():
    m = Gio.Menu()
    f = Gio.Menu()
    f.append("Open", "app.open")
    m.append_submenu("File", f)
    e = Gio.Menu()
    e.append("Copy", "app.copy")
    m.append_submenu("Edit", e)
    return m


def height3(win):
    def find(w):
        if isinstance(w, Gtk.MenuBar):
            return w
        if isinstance(w, Gtk.Container):
            for c in w.get_children():
                f = find(c)
                if f:
                    return f
        return None
    bar = find(win)
    return bar.get_allocated_height() if bar and bar.get_mapped() else 0


def height4(win):
    def find(w):
        if isinstance(w, Gtk.PopoverMenuBar):
            return w
        c = w.get_first_child()
        while c:
            f = find(c)
            if f:
                return f
            c = c.get_next_sibling()
        return None
    bar = find(win)
    return bar.get_height() if bar and bar.get_mapped() else 0


def report(win, quit):
    s = Gtk.Settings.get_default()
    modules = s.props.gtk_modules if mode != "gtk4-app" else "-"
    log.write("bar %d\nmodules %s\n" % (height4(win) if mode == "gtk4-app" else height3(win), modules or ""))
    quit()
    return False


if mode == "gtk3-widget":
    win = Gtk.Window(title="TT GTK menu bar")
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
    bar = Gtk.MenuBar()
    for name in ("File", "Edit", "View"):
        top = Gtk.MenuItem.new_with_mnemonic("_" + name)
        sub = Gtk.Menu()
        sub.append(Gtk.MenuItem(label="Item"))
        top.set_submenu(sub)
        bar.append(top)
    box.pack_start(bar, False, False, 0)
    box.pack_start(Gtk.Label(label="GTK 3"), True, True, 0)
    win.add(box)
    win.set_default_size(400, 240)
    win.show_all()
    GLib.timeout_add(1500, report, win, Gtk.main_quit)
    Gtk.main()
else:
    app = Gtk.Application(application_id="org.ticktock.test.GtkMenuBar" + ("4" if mode == "gtk4-app" else "3"))

    def startup(a):
        for n in ("open", "copy"):
            a.add_action(Gio.SimpleAction.new(n, None))
        a.set_menubar(menu_model())

    def activate(a):
        if mode == "gtk4-app":
            win = Gtk.ApplicationWindow(application=a, title="TT GTK menu bar", show_menubar=True)
            win.set_child(Gtk.Label(label="GTK 4"))
            win.set_default_size(400, 240)
            win.present()
        else:
            win = Gtk.ApplicationWindow(application=a, title="TT GTK menu bar")
            win.add(Gtk.Label(label="GTK 3"))
            win.set_default_size(400, 240)
            win.show_all()
        GLib.timeout_add(1500, report, win, a.quit)

    app.connect("startup", startup)
    app.connect("activate", activate)
    app.run([])
