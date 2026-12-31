# The Fedora 45 package

Every package build makes a Fedora 45 RPM next to the Ubuntu 26.04 `.deb`, from
the same checkout and the same `version-pins.txt` (the maintainer, 2026-12-22).
The distribution plan's main edition is built on Fedora, so this is also the
first Tick-Tock build on the base that edition uses.

- `rpm/tick-tock.spec`: the package.
- `rpm/build-rpm.sh`: builds it in a fresh `fedora:45` that gets only the
  spec's `BuildRequires`, then runs `rpmlint`.
- `rpm/install-check.sh`: installs it into a plain `fedora:45`, checks it and
  removes it.
- `.github/workflows/package.yml`: the job "Build, lint and install the .rpm
  (Fedora 45)", artifact `tick-tock-rpm`, beside the `.deb`'s `tick-tock-deb`.

Locally, with podman (nothing is installed on the machine):

```sh
mkdir -p out
podman run --rm -v "$PWD:/src:ro" -v "$PWD/out:/out" registry.fedoraproject.org/fedora:45 sh /src/rpm/build-rpm.sh /src /out
podman run --rm --cap-add=SYS_NICE -v "$PWD:/src:ro" -v "$PWD/out:/out:ro" registry.fedoraproject.org/fedora:45 sh /src/rpm/install-check.sh /out
```

## What Fedora 45 ships

Read on 2026-12-22 from Fedora's repositories (`fedora` and `updates`) with
`dnf repoquery` in `registry.fedoraproject.org/fedora:45`.

| Part | Package | Version |
|---|---|---|
| Plasma | `plasma-workspace`, `plasma-desktop` | 6.8.4 |
| KWin | `kwin`, `kwin-libs` | 6.8.4 |
| Qt | `qt6-qtbase` | 6.12.1 |
| KDE Frameworks | `kf6-*` | 6.33.0 |
| Login manager (KDE edition) | `plasma-login-manager` | 6.8.4 |
| SDDM (still packaged) | `sddm` | 0.21.0 |
| Plymouth | `plymouth` | 26.134.222 |
| Boot image builder | `dracut` | 111 |
| PipeWire | `pipewire` | 1.6.12 |
| WirePlumber | `wireplumber` | 0.5.19 |
| Kernel | `kernel` | 7.3.10 |

## The supported range

`session/supported-plasma.conf` lists 6.8 (current), 6.7 (previous) and 6.6
(LTS); `tick-tock-session` refuses any other Plasma, and CI fails when a leg's
Plasma leaves the range. **Fedora 45's Plasma 6.8.4 is inside it, as the
current release.** The package's install check runs the session's own version
check (`tick-tock-session --check`) against Fedora's real KWin and plasmashell.

What follows later: Fedora updates Plasma within a release. When Plasma 6.9
ships (planned for 23 February 2027) and reaches Fedora 45, the range must move
to 6.9 / 6.8 / 6.6 in the same Tick-Tock release, or the session refuses to
start on an updated Fedora. The weekly `Package` run builds against Fedora's
newest packages and shows it the day the update lands.

## Dependencies: debian/control to Fedora

Each Fedora name was checked with `dnf repoquery --whatprovides` on the CMake
or pkg-config name the build looks for.

### Build-Depends

| debian/control | Fedora 45 |
|---|---|
| `debhelper-compat (= 13)` | `rpm-build` (with `redhat-rpm-config`), not a `BuildRequires` |
| `git`, `ca-certificates` | `git-core`, `ca-certificates` |
| `cmake`, `ninja-build` | `cmake`, `ninja-build` |
| `extra-cmake-modules` | `extra-cmake-modules` |
| `qt6-base-dev` | `qt6-qtbase-devel` |
| `qt6-base-private-dev` | `qt6-qtbase-private-devel` |
| `qt6-declarative-dev` | `qt6-qtdeclarative-devel` |
| `qt6-multimedia-dev` | `qt6-qtmultimedia-devel` |
| `qt6-shadertools-dev` | `qt6-qtshadertools-devel` |
| `libkf6runner-dev` | `kf6-krunner-devel` |
| `libkf6service-dev` | `kf6-kservice-devel` |
| `libkf6kio-dev` | `kf6-kio-devel` |
| `libkf6windowsystem-dev` | `kf6-kwindowsystem-devel` |
| `libkf6globalaccel-dev` | `kf6-kglobalaccel-devel` |
| `libkf6config-dev` | `kf6-kconfig-devel` |
| `libkf6i18n-dev` | `kf6-ki18n-devel` |
| `libkf6colorscheme-dev` | `kf6-kcolorscheme-devel` |
| `libkf6crash-dev` | `kf6-kcrash-devel` |
| `libkf6package-dev` | `kf6-kpackage-devel` |
| `libkf6kcmutils-dev` | `kf6-kcmutils-devel` |
| `libkf6statusnotifieritem-dev` | `kf6-kstatusnotifieritem-devel` |
| `libkscreen-dev` | `libkscreen-devel` |
| `kwin-dev` | `kwin-devel` |
| `plasma-workspace-dev` | `plasma-workspace-devel` |
| `libplasma-dev` | `libplasma-devel` |
| `libplasmaactivitiesstats-dev` | `plasma-activities-stats-devel` |
| `liblayershellqtinterface-dev` | `layer-shell-qt-devel` |
| `libwayland-dev`, `libwayland-bin` | `wayland-devel` (has `wayland-scanner`) |
| `libxkbcommon-dev` | `libxkbcommon-devel` |
| `libvulkan-dev` | `vulkan-loader-devel` |
| `libwireplumber-0.5-dev` | `wireplumber-devel` |
| `libpipewire-0.3-dev` | `pipewire-devel` |
| `plasma-wayland-protocols` | `plasma-wayland-protocols-devel` |
| `sassc` | `sassc` |
| `python3-cairo` | `python3-cairo` |
| `libkf6dbusaddons-dev` | `kf6-kdbusaddons-devel` |
| `libkf6coreaddons-dev` | `kf6-kcoreaddons-devel` |

The compiler (`build-essential` on Debian) is `gcc-c++`, which Fedora's
packaging guidelines want listed. Two more that `debian/control` gets through
`plasma-workspace-dev`: `kf6-kitemmodels-devel` (Fedora's
`plasma-workspace-devel` needs it without requiring it) and `plasma-workspace`
(the session file runs its `plasma-dbus-run-session-if-needed`).

### Depends, Recommends, Suggests

| debian/control | Fedora 45 | Kind |
|---|---|---|
| `${shlibs:Depends}` | found by rpm from the ELF files | automatic |
| `${kwin:Depends}`: `libkwin6 (= …)` | `kwin-libs = <EVR at build time>` | Requires |
| `qt6-base-private-abi` (through shlibs) | `qt6-qtbase = %{_qt6_version}` | Requires |
| `kwin-wayland` | `kwin-wayland` (provided by `kwin`) | Requires |
| `plasma-workspace` | `plasma-workspace` | Requires |
| `plasma-desktop` | `plasma-desktop` | Requires |
| `plasma-session-wayland` | none: `plasma-workspace` has `wayland-sessions/plasma.desktop` | — |
| `pipewire`, `wireplumber` | `pipewire`, `wireplumber` | Requires |
| `qt6-svg-plugins` | `qt6-qtsvg` | Requires |
| `hicolor-icon-theme` | `hicolor-icon-theme` | Requires |
| none (Plasma brings it) | `breeze-icon-theme`: Ember's icons link into it | Requires |
| `qml6-module-org-kde-layershell` | `layer-shell-qt` (has the QML module) | Requires |
| `libkf6config-bin` | `kf6-kconfig` (has `kreadconfig6`, `kwriteconfig6`) | Requires |
| `systemd` | `systemd` | Requires |
| `kdialog` | `kdialog` | Recommends |
| `fonts-inter` | `rsms-inter-fonts` | Recommends |
| `fonts-sora` | none in Fedora 45: the package has Sora ExtraLight and Regular itself (`-DTICKTOCK_THEMES_SORA=ON`, tick-tock-themes `fonts/sora/`), in `/usr/share/fonts/tick-tock-sora/`, so `License` adds `OFL-1.1` | in the package |
| `qml6-module-qtquick-virtualkeyboard` | `qt6-qtvirtualkeyboard` | Recommends |
| `plasma-keyboard` | `plasma-keyboard`: the on-screen keyboard KWin shows for text fields | Recommends |
| `kde-config-gtk-style` | `kde-gtk-config` | Recommends |
| `gtk2-engines-pixbuf` | `gtk2` (has the pixmap engine) | Recommends |
| `librsvg2-common` | `librsvg2` | Recommends |
| `kde-style-breeze` | `plasma-breeze` | Recommends |
| none (Ubuntu's `plymouth` has it) | `plymouth-plugin-script`: the boot themes are script themes | Recommends |
| `plymouth-label` | `plymouth-plugin-label` | Suggests |
| `sddm` | `sddm` | Suggests |
| `fonts-ubuntu` | none in Fedora 45 | dropped |

## Ubuntu-isms and how the spec handles them

**Install paths.** Fedora's libraries are in `/usr/lib64`, Ubuntu's in
`/usr/lib/x86_64-linux-gnu`. The build uses ECM's `KDEInstallDirs6`, which
takes both from the system, so nothing in the sources changes; the spec's
removals use `%{_libdir}` where `debian/rules` uses `usr/lib/*`. Qt's plugins
and QML modules go to `/usr/lib64/qt6/{plugins,qml}`. The boot splash helper is
in `/usr/libexec/tick-tock` on both. tick-tock-input's on-screen keyboard
helpers (`keyboard-present`, `greeter-compositor`, `keyboard-watcher`) go to
`<libexecdir>/tick-tock`, which is `/usr/libexec/tick-tock` in the RPM and
`/usr/lib/x86_64-linux-gnu/libexec/tick-tock` with KDE's defaults in the
`.deb`; the session's autostart entry for the watcher gets its path from the
build, so nothing names one path for both.

**`BUILD_SHARED_LIBS`.** Fedora's `%cmake` turns it on; debhelper leaves it
unset. The spec unsets it, so the build is the `.deb`'s: the core libraries
are static, and Qt builds the QML modules' libraries shared, as Qt itself is
(set to OFF, they came out as static archives in `/usr/lib64`).

**The file list** is made from the installed tree, because what the components
install changes with their pins. The package owns every file and every folder
with a Tick-Tock or Ember name; folders of others (`/usr/share/icons/hicolor`,
`/usr/share/wayland-sessions`, …) stay theirs. Files in `/etc` (the autostart
entries and the Plasma env script) are `%config(noreplace)`, as dpkg treats
them.

**Plymouth: no `update-alternatives`.** Ubuntu keeps the boot theme in the
alternative `default.plymouth`, and `debian/tick-tock.postinst` registers
`ember` and `ember-still` there so System Settings' Boot Splash page can select
them. Fedora has no such alternative: `plymouth-set-default-theme` and the page
list every folder in `/usr/share/plymouth/themes` and write `Theme=` in
`/etc/plymouth/plymouthd.conf`. So the spec registers nothing, and installing
still selects nothing. The rest is the `.deb`'s, in Fedora's terms:

- `%post` draws the system's name into the themes with the same helper; on an
  upgrade it rebuilds the boot image if one of our themes is the chosen one.
- `%transfiletriggerin -- /usr/lib` draws the name again when a package
  brings `/usr/lib/os-release` (the `.deb`'s trigger on that file). rpm matches
  a file trigger's prefix as a folder: a trigger on the file itself never ran
  on Fedora 45, so the script looks for it in the list rpm passes on stdin. The
  `.deb`'s second trigger, on `/usr/share/plymouth/themes`, only keeps the
  alternative in step and has no Fedora counterpart.
- `%preun` (removal only) gives the boot splash back with
  `plymouth-set-default-theme --reset` if one of ours was chosen.
- `%postun` rebuilds the boot image if any `/boot/initramfs-*.img` still holds
  one of our themes (`lsinitrd`, the dracut counterpart of `lsinitramfs`).
- The drawn `system-name.png` files are `%ghost` entries, so removal takes them.

**dracut, not initramfs-tools.** Fedora builds the boot image with dracut;
`update-initramfs -u` becomes `dracut -f` (the running kernel's image).

**SELinux.** Fedora enforces SELinux. Everything the package installs is under
`/usr` and `/etc` in folders whose default labels fit (`bin_t`, `lib_t`,
`usr_t`, `etc_t`), and rpm labels files as it installs them, so the package
needs no policy module and no `restorecon`. The PNGs the helper draws in a
scriptlet get the folder's `usr_t`, which plymouthd reads. The session runs as
the user (`unconfined_t`), as Plasma's own does. Not checked yet: a real login
with SELinux enforcing (containers run without it); that belongs on the first
Fedora test sheet on the Dell.

**systemd presets.** The package installs no systemd units: the two files in
`/usr/share/tick-tock/systemd` are drop-ins that `tick-tock-session` links
into the user's own configuration for the session's run, and the autostart
entries go through systemd's xdg-autostart generator. So there is nothing to
preset or enable, and no `%systemd_*` scriptlets.

**The exact Qt and KWin pins.** The `.deb` depends on `qt6-base-private-abi`
(through shlibs) and on `libkwin6 (= <version at build time>)`, because the
title bar hook loads only into the exact KWin it was built against, and the
shell uses Qt's private API (audit SH-02). In the spec:

- `Requires: kwin-libs%{?_isa} = <EVR>`, read with `rpm -q` while building.
  `%build` refuses to go on without it, and `rpm/build-rpm.sh` fails if the
  package lacks either pin.
- `Requires: qt6-qtbase%{?_isa} = %{_qt6_version}`, Fedora's own rule for
  packages that use Qt's private API (as `kwin` itself does). rpm also adds
  `libQt6Gui.so.6(Qt_6.12_PRIVATE_API)` on its own.

What follows is the same as on Ubuntu: a Qt or KWin update in Fedora waits
until Tick-Tock is rebuilt. Fedora updates both within a release more often
than Ubuntu's LTS does, so on Fedora `dnf upgrade` will hold KWin and Qt back
(or ask to remove Tick-Tock) every time until a new RPM is out. The weekly
`Package` run builds against the newest; a repository that serves the RPM
must be rebuilt on each KWin or Qt update in Fedora.

## The login screen: plasma-login-manager, not SDDM

Fedora 45 still ships SDDM 0.21.0 in its `fedora` repository, but the KDE
edition uses **plasma-login-manager** 6.8.4. A Fedora 45 install with
`dnf group install kde-desktop-environment` (the lab's Fedora guest) has
`display-manager.service` pointing to `plasmalogin.service`, with
`kcm-plasmalogin` and `kde-settings-plasmalogin`, and **SDDM is not
installed**. plasma-login-manager is KDE's own login manager (it started from
SDDM). It has a Plasma greeter whose only setting is the wallpaper, and it
reads no SDDM themes (tick-tock-themes `docs/login-screen.md`).

What it means:

- On a stock Fedora 45 KDE install, Ember's login screen (`ticktock-ember`, an
  SDDM theme) is installed but never shown. The Tick-Tock session still
  appears in the login screen's session list, because plasma-login-manager
  reads `/usr/share/wayland-sessions` like SDDM.
- The distribution plan chose SDDM for Timespace OS (16 December 2026). Fedora
  45 ships it, so Timespace OS can take it from Fedora for now; the plan's open
  point on whether Fedora keeps shipping SDDM gets a first answer: yes, in the
  repository, but not in the KDE install.
- The package never changes anyone's login manager. It **suggests** `sddm`, a
  hint that dnf does not install. Switching is the person's own step:

  ```sh
  sudo dnf install sddm sddm-kcm
  sudo systemctl disable plasmalogin.service
  sudo systemctl enable sddm.service
  # Then pick "Tick-Tock Ember" in System Settings, Login Screen (SDDM), or set
  # Current=ticktock-ember under [Theme] in /etc/sddm.conf.d/
  ```

  and back with `systemctl disable sddm.service` and
  `systemctl enable plasmalogin.service`.

**Decided (the maintainer, 2026-12-22):** the package stays as it is, with
`Suggests: sddm`. It never switches an ordinary Fedora user's login manager.
Timespace OS development units (the lab's Fedora guest, the Steam Deck) are
switched to SDDM by a script of their own, fully and without asking.

### Development units: `scripts/deploy-dev-unit-fedora.sh`

Run inside the unit, as root, with the tick-tock RPM installed:

```sh
sudo scripts/deploy-dev-unit-fedora.sh --dev-unit [--profile handheld|desk]
```

It refuses without `--dev-unit`, on anything but Fedora, and without the RPM.
Never on the workstation or the Dell. It is safe to run again, and it logs
what it installs and removes in `/var/log/tick-tock/deploy-dev-unit.log`:

1. Installs SDDM with KWin's Wayland greeter and Fedora's settings for it
   (`sddm`, `sddm-wayland-plasma`, `kde-settings-sddm`), its System Settings
   page (`sddm-kcm`), Breeze's login screen as the fallback (`sddm-breeze`)
   and the on-screen keyboards (`qt6-qtvirtualkeyboard` for the theme,
   `plasma-keyboard` for KWin).
2. Removes `plasma-login-manager`, `kcm-plasmalogin` and
   `kde-settings-plasmalogin`, logging every package that goes.
3. Makes SDDM the display manager (`display-manager.service`) and boots to
   the graphical target.
4. Selects Ember's login screen in `/etc/sddm.conf.d/10-tick-tock-dev-unit.conf`
   (`TT_LOGIN_THEME=ticktock-ember-still` for the still one); a choice made
   later in System Settings wins over it. The same file starts the greeter's
   KWin through `/usr/libexec/tick-tock/greeter-compositor` (tick-tock-input),
   which shows Plasma Keyboard for every text field when no real keyboard is
   connected: `[Wayland] CompositorCommand=` the wrapper with the arguments of
   Fedora's own command in `sddm-wayland-plasma`'s `plasma-wayland.conf`
   (today `--no-global-shortcuts --no-lockscreen --inputmethod plasma-keyboard
   --locale1`), so the greeter is otherwise Fedora's. Where the wrapper is not
   installed, Fedora's command stays and the log says so. The RPM itself
   changes no login manager.
5. Marks Fedora's first-run wizard done (`/etc/plasma-setup-done`) when a
   user already exists. `plasma-setup.service` runs before the display
   manager until then, so SDDM never shows while it waits; on the lab guest
   it was what came up after the switch.
6. Makes Tick-Tock the session SDDM preselects. SDDM 0.21 has no setting for
   a default session; it preselects the one in its state file
   (`/var/lib/sddm/state.conf`). The script writes Tick-Tock there unless a
   person (UID 1000 and up) chose a session. Fedora's first-run wizard leaves
   Plasma there under its own account (`plasma-setup`), which counts as no
   one's choice. Plasma stays in the list.
7. `--profile handheld` (the plan's handheld and living-room profiles): SDDM
   logs the unit's user (`TT_AUTOLOGIN_USER`, or the first account with UID
   1000 and up) straight into the Tick-Tock session, from
   `/etc/sddm.conf.d/11-tick-tock-autologin.conf`. `--profile desk` removes
   that file: no autologin. Without `--profile`, autologin stays as it is.
8. Checks that the Tick-Tock and Plasma session files are there.

On the lab's Fedora 45 guest (2026-12-22): after a reboot SDDM runs
`sddm-greeter-qt6 --theme /usr/share/sddm/themes/ticktock-ember` on KWin, the
login screen is Ember's, the session menu lists Plasma and Tick-Tock, the three
plasma-login-manager packages are gone, SELinux is enforcing with no AVC
denials, and a second run changes nothing. The guest's snapshot
`timespace-dev` holds that state; `plasma` is unchanged.

With the profiles, on the same guest from `timespace-dev` (2026-12-22): the
greeter preselects "Session: Tick-Tock" with Plasma still listed;
`--profile handheld` then `desk` adds and removes the autologin file, each
logged, and runs that change nothing log nothing; with `--profile handheld`
the guest boots straight into the Tick-Tock session (`sddm-autologin`,
plasmashell with `PLASMA_DEFAULT_SHELL=org.ticktock.desktop`, no greeter), with
no AVC denials. Snapshot `timespace-dev-handheld`.

**Lab guests:** the lab's console hook (`/etc/profile.d/zz-lab-console.sh`
from `scripts/lab.sh`) runs `tail -F` in every login shell of the lab user on
tty1. SDDM starts the autologin session on VT1 through a login shell, so the
hook stopped the session before it began (a black screen, any session). It
needs `[ "${XDG_SESSION_TYPE:-tty}" = tty ]` in its condition; the guest's
`timespace-dev-handheld` has that edit, and the lab standard's master gets the
fix.

## Results

First local run, 2026-12-22, in podman with `fedora:45` (package
`tick-tock-0.1.0~20261219.1-1.fc45.x86_64.rpm`, built against Qt 6.12.1 and
KWin 6.8.4):

- Builds from the pins with the spec's `BuildRequires` only. Two had to be
  added that `debian/control` gets through `plasma-workspace-dev`:
  `kf6-kitemmodels-devel` (Fedora's `plasma-workspace-devel` needs it for
  `LibTaskManager`'s CMake package but does not require it) and
  `plasma-workspace` (the session file runs its
  `plasma-dbus-run-session-if-needed`).
- `rpmlint`: no errors and no warnings once `rpm/rpmlint.toml` filters four
  expected findings, each with its reason there.
- Requires carry both exact pins: `kwin-libs(x86-64) = 6.8.4-3.fc45` and
  `qt6-qtbase(x86-64) = 6.12.1`.
- Install check: installs into a plain `fedora:45` without weak dependencies;
  `rpm -V` passes; every tool the session calls and the session file are
  there; no program or plugin has an unresolved library;
  `tick-tock-session --check` accepts Fedora's KWin and plasmashell as a
  normal user; removal leaves none of the package's files and no autostart
  entries.

On the lab's Fedora 45 KDE guest (Plasma 6.8.4, plasma-login-manager,
SELinux enforcing, Plymouth theme `bgrt`), 2026-12-22, with
`tests/package/test-rpm-fedora-guest.sh`: every check passed.

- Install brings `plymouth-plugin-script` (Recommends) and selects no boot
  theme; `ember` and `ember-still` are listed and carry the drawn system name.
- Every installed file has its default SELinux label (`restorecon -n` changes
  nothing), and there were no AVC denials over the whole test.
- `tick-tock-session --check` as a normal user: "Plasma 6.8.4 is supported".
- Choosing `ember` puts it in the boot image; an upgrade then rebuilds the
  image; bringing `/usr/lib/os-release` again redraws the name.
- Removal gives the boot splash back (`bgrt`), rebuilds the image without
  `ember`, and leaves no theme folder and no autostart entries.

The guest run found two faults that the containers could not show, both fixed:

- `ember` and `ember-still` are Plymouth script themes. Fedora ships the script
  plugin as `plymouth-plugin-script` (Ubuntu's `plymouth` has it), and without
  it `plymouth-set-default-theme` refuses them. The package recommends it.
- A file trigger on `/usr/lib/os-release` never ran: rpm matches the prefix as
  a folder. The trigger is on `/usr/lib` and looks for the file in its input.

## A CI leg on Fedora 45 (proposed, not added)

The whole-shell suite could run on Fedora 45 as a fifth `plasma` leg in
`ci.yml`, for about the cost of the Arch leg: it needs a `fedora` case in
`ci/install-deps.sh` (the `BuildRequires` above, plus the test tools the other
legs use: GTK 3 and 4, libadwaita, Xvfb, AT-SPI with python-gobject, Xwayland,
Mesa), and nothing else in `ci/run-plasma.sh`. It would test the base the
main edition is built on. Not added in this change.
