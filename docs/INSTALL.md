# Installing Tick-Tock on Ubuntu 26.04 (Plasma 6.6)

> **Tested only in a container (2026-12-06):** install, the session's version check, the shell package loading in a nested KWin with the Timepiece, home pie, notifications, context pies and window pie registered on the bus, `lintian` with no errors, and purge. Nobody has logged in to this session from a login screen yet.

Tick-Tock installs as a second login session. Plasma's own session stays as it was.

## Install

```sh
sha256sum tick-tock_*.deb          # compare with the checksum you were given
sudo apt install ./tick-tock_*.deb
```

## Start it

At the login screen, open the session list and pick **Tick-Tock**, then log in.

## Get back to Plasma

Press Ctrl+Alt+Del to leave the session, pick **Plasma (Wayland)** at the login screen and log in. If the screen is unresponsive, switch to a text console (Ctrl+Alt+F3), log in and run `loginctl terminate-user "$USER"`, which ends all your sessions.

Tick-Tock keeps its settings in `~/.config/tick-tock` and `~/.config/ticktockrc`.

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

Then log out and in again. A setting you changed yourself after Tick-Tock set it is left as you set it. With no theme saved from before (Ember came with your first login on this account), it applies Breeze.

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
- The desktop is empty, with no panel.
