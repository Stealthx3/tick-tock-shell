# The lock screen

With the global theme Tick-Tock Ember, or Ember Still, the lock screen of a Tick-Tock session is Ember's. While nobody is there it shows the time in a ring of seconds, with the locked Timepiece below and what plays at the left. A key, a click, a touch or the pointer brings the login: the ring closes round the picture, the time goes up, the Timepiece's halves go to the corners, the music to the top left, and the name and the password come in. With any other global theme it is Plasma's own lock screen, and a plain Plasma session always has that.

There is nothing to choose or to install: it goes with the global theme. The design is the maintainer's plates and decisions of 2026-12-20.

## What it does

- **The first key counts.** What is typed while everything still moves, the first key included, is in the password. Only Enter, as the first key, just wakes it.
- **Back to the clock** with Escape, or after 10 seconds without input. What was typed is gone then. Plasma's keeps a half-typed password on the screen; here nothing is left behind for the next person.
- **The clock:** the seconds light the ring's ticks, and the hour (light) and the minute (amber) are marked on its rim. The time is in the form of the person's region, with AM or PM small beside it; the date is without the year. The time and its AM or PM are in Sora, Ember's display face (the maintainer, 2026-12-22: Ember's font set of 2026-12-16), ExtraLight and Regular, where Sora is installed, and in Inter where it is not. All other text here is Figtree, Ember's text face (2026-12-26), where it is installed, else Inter; the lock pie's aimed name is Sora SemiBold.
- **The locked Timepiece:** the network, the sound, the battery and the keyboard layout, each where there is one. In the middle is **how many** notifications wait, or a lock where none do. Nothing else about them is asked for or shown: no text, no sender, no app.
- **While the password is checked** the ring fills. **A wrong one:** the ring, the picture's edge and the field are red, the field shakes, "Unlocking failed" is under it, and for three seconds nothing can be typed, as in Plasma's. Caps Lock, PAM's own messages, and the fingerprint and smartcard hints are in the same place.
- **The buttons under the field:** Switch User, the on-screen keyboard where KWin has one, and the keyboard layout where there are several. One press on the keyboard's button brings the keyboard up into the password field, whatever pressed it: a finger, a mouse, a controller's pointer, or Space or Enter on the button. The next press takes it away (the maintainer, 2026-12-31): while the keyboard is up, the login moves up far enough that the buttons stay above it, where the screen has room (else the field still does). It asks KWin as Plasma 6.8's lock screen does (`forceActivate`, and `active` off to hide), not through Qt, which KWin follows only after a finger. On KWin 6.6 it first turns the keyboard on where it is off, and it shows for a mouse only in the Tick-Tock session, whose KWin gets `KWIN_IM_SHOW_ALWAYS` (below).
- **A press on the background** (anywhere that is not a control, the field or the picture), by mouse or finger, takes the on-screen keyboard away, and it stays away whatever moves the focus by itself (the lock screen putting it back in the field, waking, going back to the clock) until the field is chosen again: a press in it, also where it had the focus all along, or Tab or Shift+Tab into it from another control. Then it comes back the way the button brings it (the maintainer, 2026-12-31). Letters typed on keys still go into the password. Where the keyboard was not up, the background only wakes, as before. A new lock starts without this.
- **With no keyboard connected,** the keyboard comes up by itself when the password field gets the focus, by any input. The lock screen runs in the session's KWin, so this is the session's rule: on KWin 6.6 `tick-tock-session` starts KWin with `KWIN_IM_SHOW_ALWAYS=1` (a drop-in on `plasma-kwin_wayland.service` for its own login, `session/systemd/plasma-kwin_wayland.conf`); KWin 6.7 and later have a visibility mode in its place. Whether the keyboard is on at all, with or without a real keyboard, is tick-tock-input's to decide.
- **The lock pie:** a click on the picture (also a right-click, a press and hold, or Enter, Space or Menu while it has the focus). See below.
- **Music:** what plays, with its buttons. On unless it is turned off in System Settings. Only a cover that is a file on this computer is shown: the greeter loads nothing from the network.
- **Several screens:** each has the clock, and the login is on the one that is used. The password is the same on all of them.
- **Without a password** (an account that has none) a button unlocks.
- **Settings:** System Settings, Screen Locking, Appearance. "Show clock" and "Media controls" do what they do in Plasma's. "Never" leaves the time out.
- **Reduced motion:** Ember Still, and Ember where animations are off in Plasma or in Tick-Tock, fade instead of moving.
- **At rest it draws** once a second, when a tick lights, and no more.

Everything is as large as on the login screen: a share of the screen's height, or the display's own scale where it has one (`Geometry.unitFor` in tick-tock-themes; one line, `unit`, in `ember/EmberLockScreenUi.qml`). Only the clock at rest is always the same share of the screen: its ring is 56 % of the height across, less where the screen is narrower than 32:27.

Sizes, places and times are PLACEHOLDERS until the artbook has a lock screen.

## The lock pie

It has what Plasma's lock screen offers, where that offers it, and the two for the keyboard. **No Restart, Shut down or Log out** (the maintainer, 2026-12-20), and nothing in these files can ask for them.

Only what is there is in it, and those share the circle evenly (the maintainer, 2026-12-20), as the pie engine spreads any pie's items: the first at 12 o'clock, the rest clockwise in this order, with no empty place.

| Order | Slice | There when |
| --- | --- | --- |
| 1 | Switch User | Plasma's session can switch |
| 2 | Virtual Keyboard: shows the on-screen keyboard (`tt-virtualkeyboard`), or hides it while it is up (`tt-virtualkeyboardoff`) | KWin has one (as the button under the field) |
| 3 | Hibernate | the greeter or Plasma's session says it can |
| 4 | Sleep | the greeter or Plasma's session says it can |
| 5 | Switch layout | there are several layouts (as the button under the field) |

Choosing Virtual Keyboard, with a mouse, a controller's pointer or a key, shuts the pie, puts the focus in the password field and brings the keyboard up; the pie closing leaves it up. KWin has a keyboard on Fedora (its kde-settings choose Plasma Keyboard) and, in the Tick-Tock session, also on Ubuntu, whose session defaults choose it (`session/xdg/kwinrc`, `[Wayland] InputMethod`); a choice in System Settings, "None" too, wins.

So with all five they are 72° apart (Switch User at 12, Sleep at about 7 o'clock); without Hibernate, four at 12, 3, 6 and 9 (Sleep at 6); with Switch User, Sleep and Switch layout only, three at 12, 4 and 8. With one, that one is the whole ring: the click on the picture still only opens the pie, and a click anywhere round it chooses that one. With none, the click on the picture does nothing.

A letter typed over the pie shuts it and goes into the password. The pie engine is loaded when the picture is first pressed; where it or its input rows are missing, the click does nothing.

**Press and hold** on the picture is the gesture vocabulary's (`docs/design/gesture-vocabulary.md`): 500 ms within 12 px, for a finger, a pen and the mouse's button alike. It goes on as one stroke (rule 2.17): the pie opens under the held press, a slide aims, and the lift chooses. Lifted where it is, it leaves the pie open, as a click does. A second finger, or a touch that is lost, chooses nothing; the pie stays. Where the press ends before the pie is loaded (the first time), the pie opens as after a click.

**The pie's mode** is that of the input that asked: for a finger the touch screen's row of the input matrix (child rings on a PC handheld), for everything else the node chain. The lock pie has no submenus, so it looks and works the same in both. Without tick-tock-input nothing here is asked.

The two numbers are tick-tock-input's (`GestureValues`), and come with the pie. Until it is loaded, or where it does not load, the picture has the same two of its own in `ember/EmberLockScreenUi.qml`: nothing that the password field needs asks for tick-tock-input. `host.lock-screen` checks that they agree.

## The parts that can fail

The password comes first. These are files of their own, loaded one after another once the field works. One that is missing, broken or without an answer is not there, and nothing else changes: `EmberCount`, `EmberHandover`, `EmberNetwork`, `EmberBattery`, `EmberVolume`, `EmberMediaControls`, `EmberKeyboard`, `EmberLockPie`. What they ask over D-Bus they ask without waiting.

tick-tock-input is needed by `EmberLockPie` only. Without it, or with a broken one, there is no lock pie, and the password works (`host.lock-screen` `withoutTheInputModule`, `e2e.lock-screen`). `HoldArea` and `Fingers`, the picture's press and hold, need only Qt Quick; they are among the files without which Plasma's own lock screen comes up instead.

**The weather** is not among them yet: neither Tick-Tock nor Plasma keeps it anywhere the greeter could read it (Plasma's weather widget fetches it into its own memory), and the greeter makes no network request. Its place is ready and takes no room: a file here that draws it, named in `weather` in `ember/EmberLockScreenUi.qml`, with `unit` and `there` as the others have them.

## The handover

When the right password is in, the greeter sends The Timepiece one D-Bus call, without waiting for an answer, and ends at once:

`org.ticktock.Timepiece`, `/Timepiece`, `org.ticktock.Timepiece.UnlockFrom(s)`, with JSON:

```json
{"v":1,"screen":"DP-1","picture":{"x":960,"y":460,"d":160,"file":""},"left":{"x":24,"y":998,"w":160,"h":48},"right":{"x":1704,"y":998,"w":192,"h":48},"still":false}
```

Numbers are logical pixels from the top left of that screen; the picture's `x` and `y` are its middle, `file` is empty without a picture of the person's own. It comes from the screen with the login and the keyboard. Where nobody had woken the screen (a fingerprint on the clock), there is no call, as there is no picture to start from. The number of waiting notifications is The Timepiece's property `RecallCount`, read every 10 seconds while nobody is there.

## What is behind it

One switch, `backdrop` in `ember/EmberLockScreenUi.qml`:

| `backdrop` | |
| --- | --- |
| `"chosen"` (now; the maintainer, 2026-12-20) | Ember's backdrop until a wallpaper is picked in Plasma's setting for the lock screen, then that one, dimmed. |
| `"ember"` | Ember's backdrop, as on the login screen. Plasma's setting does nothing. |
| `"wallpaper"` | The wallpaper from Plasma's setting, dimmed. Who never set one gets Plasma's default picture. |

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

## Sora

The packages bring it: `fonts-sora` is a Recommends of the `.deb` (Debian 13, Ubuntu 26.04 and 26.10); Fedora 45 has no Sora, so the RPM has the two faces itself, from tick-tock-themes (`fonts/sora/`, `-DTICKTOCK_THEMES_SORA=ON`), in `/usr/share/fonts/tick-tock-sora/`. Both are where fontconfig finds them for every user, so the greeter, which runs as the person, has them, and so would SDDM's.

The faces are picked by their style names (`ExtraLight`, `Regular`), not their weights: `fonts-sora`'s files carry wrong weights, and Qt, asked for `Font.ExtraLight`, draws ExtraBold (tick-tock-themes, `docs/fonts.md`). Without Sora, `fontFamilies` in `ember/EmberLockScreenUi.qml` has no "Sora", and the time is Inter ExtraLight, as before. Sora's figures are as high as Inter's (0.73 of the size), so the time stays in the middle of the ring; Sora is wider, so a wide time is made a little smaller to fit it.

## Where it comes from

`shell/org.ticktock.desktop/contents/lockscreen/ember/`, and the login screen's parts (the backdrop, the ring, the field, the picture, the pill) from tick-tock-themes at its pin: the build puts them in the same folder (`shell/CMakeLists.txt`). They are not in this repository.

What talks to the authenticator follows Plasma's `LockScreenUi.qml` and `MainBlock.qml`. When Plasma's change, compare them.

Tests: `host.lock-screen` (stand-ins for the greeter, The Timepiece and the session, on a D-Bus of its own) and `e2e.lock-screen` (the greeter itself, in a nested KWin). To see it, and to unlock it for real, without locking anything:

```sh
scripts/nested-session.sh --data build/share -- \
    env QML_IMPORT_PATH=$PWD/build/bin $(find /usr/lib* -name kscreenlocker_greet) --testing --shell org.ticktock.desktop
```

It asks for your own password, and shows Plasma's lock screen unless `LookAndFeelPackage=org.ticktock.ember.desktop` is under `[KDE]` in `~/.cache/tick-tock-nested/config/kdeglobals`.
