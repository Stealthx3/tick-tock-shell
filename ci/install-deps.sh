#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Install build and test dependencies for the Tick-Tock integration build.
# Used by GitHub Actions and by the lab's containers, so both build the same way.
#
#   ci/install-deps.sh <distro> <profile>
#     distro:  arch | ubuntu | debian
#              neon (KDE neon unstable: the nightly build, plasma only)
#     profile: plasma-free  toolchain, Qt and ECM only (the layer check)
#              plasma       also KWin, plasmashell and the Plasma libraries, and
#                           AT-SPI with python-gobject for the screen-reader e2e
#                           tests (audit SH-01, table X-01), and GTK 3 and 4 with
#                           appmenu-gtk-module and kde-gtk-config for the GTK
#                           menu bar e2e test (e2e.gtk-menubar)
set -eu

distro="${1:?distro: arch | ubuntu | debian}"
profile="${2:?profile: plasma-free | plasma}"

case "$profile" in plasma-free|plasma) ;; *) echo "install-deps: unknown profile $profile" >&2; exit 2 ;; esac

case "$distro" in
arch)
    # Fonts: without any, every letter is a wide box, and the tests that check
    # whether text fits its clock face or pill fail (round 31, 2026-12-16).
    # sassc, python-cairo: tick-tock-themes builds its GTK theme (Ember for
    # GTK apps) as Breeze GTK builds; kdbusaddons, kcoreaddons: its follower,
    # a kded module. gtk3, gtk4, libadwaita and Xvfb run that theme's tests;
    # breeze, qqc2-desktop-style and kirigami its Qt style's (TickTockEmber).
    base="noto-fonts ttf-dejavu inter-font base-devel git cmake ninja extra-cmake-modules qt6-base qt6-declarative qt6-shadertools qt6-svg krunner kconfig ki18n kcolorscheme kdbusaddons kcoreaddons sassc python-cairo reuse"
    plasma="gtk3 gtk4 libadwaita xorg-server-xvfb xorg-xauth qqc2-desktop-style kirigami kwin plasma-workspace plasma-desktop libplasma qt6-multimedia vulkan-headers pipewire wireplumber solid kguiaddons plasma-activities-stats layer-shell-qt plasma-wayland-protocols kpackage kglobalaccel qt6-wayland qt6-tools mesa dbus xorg-xwayland breeze libnotify at-spi2-core python-gobject appmenu-gtk-module kde-gtk-config"
    pkgs="$base"; [ "$profile" = plasma ] && pkgs="$base $plasma"
    # shellcheck disable=SC2086
    pacman -Syu --noconfirm --needed $pkgs
    ;;
ubuntu|debian)
    # As for Arch: the GTK theme's build tools, its follower's frameworks, and
    # GTK, libadwaita, Xvfb and the SVG image loader (the theme's check marks)
    # for its tests; Breeze's Qt style and qqc2-desktop-style for the Qt
    # style's. fonts-sora: the lock screen's clock is in Sora where it is
    # installed (host.lock-screen checks that here, and Inter, its fallback,
    # on Arch, which has no Sora).
    base="build-essential ca-certificates git cmake ninja-build extra-cmake-modules qt6-base-dev qt6-declarative-dev qt6-shadertools-dev qt6-svg-plugins libkf6runner-dev libkf6service-dev libkf6kio-dev libkf6config-dev libkf6i18n-dev libkf6colorscheme-dev libkf6crash-dev libkf6dbusaddons-dev libkf6coreaddons-dev sassc python3-cairo locales reuse"
    plasma="fonts-sora libgtk-3-dev libgtk-4-dev libadwaita-1-dev xvfb xauth librsvg2-common kde-style-breeze qml6-module-org-kde-desktop qml6-module-org-kde-kirigami kwin-wayland kwin-dev plasma-workspace plasma-workspace-dev plasma-desktop libplasma-dev liblayershellqtinterface-dev libwayland-dev libwayland-bin qt6-base-private-dev libxkbcommon-dev libkf6statusnotifieritem-dev libkscreen-dev libkscreen-bin qt6-multimedia-dev libvulkan-dev libwireplumber-0.5-dev libpipewire-0.3-dev libkf6solid-dev libkf6guiaddons-dev pipewire wireplumber libplasmaactivitiesstats-dev libnotify-bin plasma-wayland-protocols libkf6package-dev libkf6kcmutils-dev libkf6globalaccel-dev qt6-wayland qdbus-qt6 dbus-x11 xwayland mesa-utils libgl1-mesa-dri at-spi2-core python3-gi gir1.2-atspi-2.0 gir1.2-gtk-3.0 gir1.2-gtk-4.0 appmenu-gtk3-module kde-config-gtk-style"
    # Ubuntu ships Plasma's session file (wayland-sessions/plasma.desktop) apart.
    [ "$distro" = ubuntu ] && plasma="$plasma plasma-session-wayland"
    pkgs="$base"; [ "$profile" = plasma ] && pkgs="$base $plasma"
    export DEBIAN_FRONTEND=noninteractive
    # The archive mirrors drop the odd download: retry each one, and the
    # whole install once more after a fresh index.
    apt="apt-get -o Acquire::Retries=5"
    $apt update
    # shellcheck disable=SC2086
    $apt install -y --no-install-recommends $pkgs || { $apt update && $apt install -y --no-install-recommends $pkgs; }
    ;;
neon)
    # KDE neon unstable names KDE Frameworks "kf6-*"; its image has the
    # repository set up already.
    pkgs="build-essential ca-certificates git cmake ninja-build kf6-extra-cmake-modules qt6-base-dev qt6-base-private-dev qt6-declarative-dev qt6-declarative-private-dev qt6-multimedia-dev kf6-krunner-dev kf6-kservice-dev kf6-kio-dev kf6-kconfig-dev kf6-ki18n-dev kf6-kcolorscheme-dev kf6-kcrash-dev kf6-kdbusaddons-dev kf6-kcoreaddons-dev sassc python3-cairo libgtk-3-dev libgtk-4-dev libadwaita-1-dev xvfb xauth librsvg2-common kf6-kpackage-dev kf6-kcmutils-dev kf6-kglobalaccel-dev kf6-kstatusnotifieritem-dev libkf6screen-dev libkf6screen-bin kwin-wayland kwin-dev plasma-workspace plasma-workspace-dev plasma-desktop libplasma-dev liblayershellqtinterface-dev libplasmaactivitiesstats-dev libwayland-dev libwayland-bin libxkbcommon-dev libvulkan-dev libwireplumber-0.5-dev libpipewire-0.3-dev kf6-solid-dev kf6-kguiaddons-dev pipewire wireplumber plasma-wayland-protocols libnotify-bin qt6-wayland qdbus-qt6 dbus-x11 xwayland mesa-utils libgl1-mesa-dri fuse3 at-spi2-core python3-gi gir1.2-atspi-2.0 gir1.2-gtk-3.0 gir1.2-gtk-4.0 appmenu-gtk3-module kde-config-gtk-style locales"
    export DEBIAN_FRONTEND=noninteractive
    apt="apt-get -o Acquire::Retries=5"
    $apt update
    # The image can hold newer builds of Ubuntu packages (firefox) than the
    # archive: allow the downgrade.
    $apt -y --allow-downgrades full-upgrade
    # shellcheck disable=SC2086
    $apt install -y --no-install-recommends $pkgs || { $apt update && $apt install -y --no-install-recommends $pkgs; }
    ;;
*)
    echo "install-deps: unknown distro $distro" >&2; exit 2 ;;
esac

# One installed locale besides C: gettext ignores the language it is given in
# C and C.UTF-8, which is all these images have, so translation tests
# (tick-tock-table's host.i18n) would only ever skip.
if ! command -v locale-gen >/dev/null 2>&1; then
    echo "install-deps: no locale-gen here; translation tests will skip" >&2
elif [ -f /etc/locale.gen ]; then
    # Arch and Debian: enable the line, then generate what is enabled.
    sed -i 's/^# *\(en_US\.UTF-8 UTF-8\)/\1/' /etc/locale.gen
    grep -q '^en_US.UTF-8 UTF-8' /etc/locale.gen || echo 'en_US.UTF-8 UTF-8' >>/etc/locale.gen
    locale-gen >/dev/null || echo "install-deps: locale-gen failed; translation tests will skip" >&2
else
    # Ubuntu: locale-gen takes the locale itself.
    locale-gen en_US.UTF-8 >/dev/null || echo "install-deps: locale-gen failed; translation tests will skip" >&2
fi
locale -a 2>/dev/null | grep -qi '^en_US\.utf-\?8$' && echo "install-deps: en_US.UTF-8 available"

# The layer check: a plasma-free install must not have pulled in any Plasma package.
if [ "$profile" = plasma-free ]; then
    for bin in kwin_wayland plasmashell; do
        if command -v "$bin" >/dev/null 2>&1; then
            echo "install-deps: $bin is installed, but profile plasma-free must have no Plasma" >&2
            exit 1
        fi
    done
fi
echo "install-deps: $distro $profile ready"
