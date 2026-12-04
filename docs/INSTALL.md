# Installing Tick-Tock on Ubuntu 26.04 (Plasma 6.6)

> **Draft. Not yet tested:** the package has not been built or installed. Do not follow this until the note is removed.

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

## Logs

```sh
journalctl -t tick-tock-session -b     # the session script, including a refusal
journalctl --user -b                   # everything in your session
```

## Known gaps

- Tick-Tock refuses to start on a Plasma outside its supported range (`/usr/share/tick-tock/supported-plasma.conf`) and says why.
- Not yet tried on real hardware: a login through the login manager, crash recovery, haptic touchpads, touchpad twist, pens and touch screens, a real backlight and audio devices (`docs/status.md`, checklist; each component's "Needs real hardware").
- The desktop is empty, with no panel.
