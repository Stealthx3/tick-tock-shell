# The lock screen

With the global theme Tick-Tock Ember, or Ember Still, the lock screen of a Tick-Tock session is Ember's. While nobody is there, Ember's dial is a clock, with the time and the date below it. A key, a click, a touch or the pointer takes the dial to its place on the login screen, and the picture, the name and the password come in below, as there. With any other global theme it is Plasma's own lock screen, and a plain Plasma session always has that.

There is nothing to choose or to install: it goes with the global theme.

## What it does

- **The first key counts.** What is typed while the dial still moves, the first key included, is in the password. Only Enter, as the first key, just wakes it.
- **Back to the clock** with Escape, or after 10 seconds without input. What was typed is gone then. Plasma's keeps a half-typed password on the screen; here nothing is left behind for the next person.
- **A wrong password:** the field shakes, "Unlocking failed" is under it, and for three seconds nothing can be typed, as in Plasma's. Caps Lock, PAM's own messages, and the fingerprint and smartcard hints are in the same place.
- **The bottom row:** the keyboard layout where there are several, the on-screen keyboard where KWin has one, the battery; and Switch User, Sleep and Hibernate where the system allows them. As in Plasma's, KWin shows the on-screen keyboard for a finger, not for a mouse.
- **Several screens:** each has the clock, and the login is on the one that is used. The password is the same on all of them.
- **Without a password** (an account that has none) a button unlocks.
- **Settings:** System Settings, Screen Locking, Appearance. "Show clock" and "Media controls" do what they do in Plasma's. "Never" leaves the dial out.
- **Reduced motion:** Ember Still, and Ember where animations are off in Plasma or in Tick-Tock, fade instead of moving.
- **At rest it draws nothing** but once a minute, when a tick lights.

Everything that is not the login screen's is a PLACEHOLDER until the artbook has a lock screen.

## What is behind the dial

One switch, `backdrop` in `ember/EmberLockScreenUi.qml`:

| `backdrop` | |
| --- | --- |
| `"ember"` (now) | Ember's backdrop, as on the login screen. Plasma's setting for a lock screen wallpaper does nothing. |
| `"wallpaper"` | The wallpaper from Plasma's setting, dimmed. Who never set one gets Plasma's default picture. |
| `"chosen"` | Ember's backdrop until a wallpaper is picked in that setting, then that one, dimmed. |

## There is always a place for the password

`LockScreen.qml` tries one after another until one loads:

1. `ember/EmberLockScreenUi.qml`, with Ember or Ember Still. It also says itself that it has come to its end.
2. `LockScreenUi.qml` in this package: Plasma 6.6's, unchanged.
3. The installed Plasma's own (`org.kde.plasma.desktop`).
4. The one built into kscreenlocker's greeter.

Where `LockScreen.qml` itself does not load, the greeter goes to its built-in one by itself.

- **Plasma 6.8 needs the third.** 6.6's `LockScreenUi.qml` does not load there (`VirtualKeyboardLoader` is gone). Before this chain a Tick-Tock session fell to the greeter's built-in lock screen, and 6.8.4's did not take the right password when tested, in a container.
- **More than one way to unlock.** From 6.8 on a person can turn on a security key, a smartcard or a face, with buttons to pick one. Ember has no such buttons yet, so then Plasma's lock screen shows (`Authenticators.qml`).
- **The lock ends in the greeter only.** `Qt.quit()` does nothing while the authenticator has not unlocked, so no mistake in these files can open the session.

If a lock screen ever does not take the password: from another console (Ctrl+Alt+F3), log in and run `loginctl unlock-session` with the session's number from `loginctl`.

## Where it comes from

`shell/org.ticktock.desktop/contents/lockscreen/ember/`, and the login screen's parts (the dial, the backdrop, the field, the picture, the pills) from tick-tock-themes at its pin: the build puts them in the same folder (`shell/CMakeLists.txt`). They are not in this repository.

What talks to the authenticator follows Plasma's `LockScreenUi.qml` and `MainBlock.qml`. When Plasma's change, compare them.

Tests: `host.lock-screen` (stand-ins for the greeter) and `e2e.lock-screen` (the greeter itself, in a nested KWin). To see it, and to unlock it for real, without locking anything:

```sh
scripts/nested-session.sh --data build/share -- \
    env QML_IMPORT_PATH=$PWD/build/bin $(find /usr/lib* -name kscreenlocker_greet) --testing --shell org.ticktock.desktop
```

It asks for your own password, and shows Plasma's lock screen unless `LookAndFeelPackage=org.ticktock.ember.desktop` is under `[KDE]` in `~/.cache/tick-tock-nested/config/kdeglobals`.
