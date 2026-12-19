# Installing Tick-Tock on Ubuntu 26.04 (Plasma 6.6)

> **Tested (2026-12-06):** in a container, install, the session's version check, the shell package loading in a nested KWin with the Timepiece, home pie, notifications, context pies and window pie registered on the bus, `lintian` with no errors, and purge. The Dell test machine logs in to the Tick-Tock session from the login screen every day, from a source install of the same code.

Tick-Tock installs as a second login session beside Plasma's own. Plasma's panels and desktop layout are not touched, but a few of your own settings are shared by both sessions, and the first Tick-Tock login changes them (see "What the first login changes" below).

## Install

```sh
sha256sum tick-tock_*.deb          # compare with the checksum you were given
sudo apt install ./tick-tock_*.deb
```

## Start it

At the login screen, open the session list and pick **Tick-Tock**, then log in.

## Get back to Plasma

Press Ctrl+Alt+Del to leave the session, pick **Plasma (Wayland)** at the login screen and log in. If the screen is unresponsive, switch to a text console (Ctrl+Alt+F3), log in and run `loginctl terminate-user "$USER"`, which ends all your sessions.

Tick-Tock keeps its settings in `~/.config/tick-tock`, `~/.config/ticktockrc`, the components' own `~/.config/tick-tock-*rc` files and its desktop layout `~/.config/plasma-org.ticktock.desktop-appletsrc`.

## What the first login changes

Some settings live in files both sessions read, so these reach a plain Plasma login too:

- the global theme and colours: Ember (`~/.config/kdeglobals` `LookAndFeelPackage`, `~/.config/kdedefaults`) and its sound theme (`kdeglobals` `[Sounds] Theme`);
- Meta+Tab: taken from KWin's Walk Through Windows and Plasma's Walk through activities, and given to Tick-Tock's window overview (`~/.config/kglobalshortcutsrc`);
- a title bar's middle click opens the window menu, if you had not set it (`~/.config/kwinrc` `[MouseBindings]`);
- the current activity is set when none was saved (`~/.config/kactivitymanagerdrc`).

One more shared setting changes only while a Tick-Tock session runs: if a Plasma login with its global menu left `appmenu-gtk-module` and `gtk-shell-shows-menubar` in GTK's settings (`~/.config/gtk-3.0/settings.ini`, `~/.gtkrc-2.0`), each Tick-Tock login takes them out, so GTK apps keep their menu bars in their windows, and puts them back when it ends. If a Tick-Tock session crashes before that, the next Plasma login with the global menu puts them back from the second login on; `tick-tock-session --restore-plasma` puts them back at once.

Tick-Tock's own defaults (KWin settings, the touchpad's click method, Copy To and Move To in Dolphin's menus, shortcuts of its KWin scripts) live in `/usr/share/tick-tock/xdg` and `~/.config/tick-tock`, which only the Tick-Tock session reads.

## GTK apps

The package installs Ember's GTK theme (`/usr/share/themes/TickTockEmber`) and a kded module, `ticktockgtk`, in both sessions. Installing selects nothing. While the colour scheme is TickTockEmber (the Ember global theme, or Look and Sound's "Ember also sets dark colors for apps"), the module asks kde-gtk-config (`kde-config-gtk-style`, recommended) for the GTK theme TickTockEmber and adds Ember's colours and controls for libadwaita apps to `~/.config/gtk-4.0/gtk.css`. Choosing another colour scheme brings back the GTK theme you had and removes that line. A GTK theme you pick yourself in System Settings stays. Details: tick-tock-themes' `docs/gtk-theme.md`.

## Uninstall

```sh
sudo apt purge tick-tock
sudo apt autoremove
```

Use `purge`, not `remove`: the autostart entries in `/etc/xdg/autostart` are configuration files, and `remove` leaves them behind. Your own settings stay until you delete `~/.config/tick-tock` and `~/.config/ticktockrc`.

Before the purge, put back the settings your first Tick-Tock login changed in files Plasma reads too: Meta+Tab for Walk Through Windows and Walk through activities, the title bar's middle click, and the global and sound theme you had before Ember. Run this as yourself, from a Plasma session or a text console:

```sh
tick-tock-session --restore-plasma
```

Then log out and in again. A setting you changed yourself after Tick-Tock set it is left as you set it. Leaving Ember's colours this way also brings back the GTK theme you had, while the package is still installed: purge it only afterwards, or GTK apps keep asking for a theme that is gone and fall back to GTK's own. With no theme saved from before (Ember came with your first login on this account), it applies Breeze.

## When apt holds back Qt or KWin

The package is built for one exact Qt and one exact KWin. Tick-Tock's platform theme uses Qt's private API, and the title bar hook loads only into the KWin release it was built for. So the package depends on those versions exactly (`qt6-base-private-abi (= …)`, `libkwin6 (= …)`).

- **`apt upgrade`** then holds back a Qt or KWin update ("The following packages have been kept back") until a Tick-Tock package built against the new versions is installed. Rebuild it from the same source with `scripts/package-proof.sh <out dir>`, which builds the .deb and proves it, then install the new .deb and run the upgrade again.
- **`apt full-upgrade`** and **`do-release-upgrade`** remove `tick-tock` to make room for the update. The Tick-Tock session is then gone from the login screen until you install a rebuilt package. Plasma's own session is not affected.
- **A source install has no such pin.** At every login `tick-tock-session` compares the installed Qt and KWin with the ones in `/usr/share/tick-tock/built-with`:
  - If Qt differs, it leaves Qt apps on Plasma's own theme, so context pies in Qt apps' menus are off.
  - If KWin differs, it logs that the title bar opens KWin's menu, not the window pie.
  - Both messages are in `journalctl -t tick-tock-session -b`, and both last until you rebuild.

## Logs

```sh
journalctl -t tick-tock-session -b     # the session script, including a refusal
journalctl --user -b                   # everything in your session
```

## Known gaps

- A package built from pins older than the System Settings modules and the artbook icons has neither.
- Not yet installed on a minimal Ubuntu: the container used for testing already had the development packages.
- Tick-Tock refuses to start on a Plasma outside its supported range (`/usr/share/tick-tock/supported-plasma.conf`) and says why.
- Not yet tried on real hardware: a login through the login manager, crash recovery, haptic touchpads, touchpad twist, pens and touch screens, a real backlight and audio devices (`docs/status.md`, checklist; each component's "Needs real hardware").
- There is no panel: the Table is the desktop.
