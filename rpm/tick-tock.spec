# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The Fedora 45 package (docs/packaging-fedora.md): the same build as debian/,
# from the same checkout and the same version-pins.txt. rpm/build-rpm.sh makes
# the source archive and passes the version from debian/changelog, so the .deb
# and the .rpm of one build carry one version.
#
# The components come from GitHub at the commits in version-pins.txt, so the
# build needs the network, as the .deb's does: build with rpmbuild, not mock.

%{!?ttversion: %global ttversion 0.1.0}

Name:           tick-tock
Version:        %{ttversion}
Release:        1%{?dist}
Summary:        Pie menu shell for Plasma 6 on Wayland
License:        GPL-2.0-or-later AND LGPL-2.0-or-later AND OFL-1.1
URL:            https://github.com/Stealthx3/tick-tock-shell
Source0:        tick-tock-shell.tar.gz

# Kept in step with debian/control's Build-Depends (docs/packaging-fedora.md
# maps each one).
BuildRequires:  gcc-c++
BuildRequires:  git-core
BuildRequires:  ca-certificates
BuildRequires:  cmake
BuildRequires:  ninja-build
BuildRequires:  extra-cmake-modules
BuildRequires:  qt6-qtbase-devel
BuildRequires:  qt6-qtbase-private-devel
BuildRequires:  qt6-qtdeclarative-devel
BuildRequires:  qt6-qtmultimedia-devel
BuildRequires:  qt6-qtshadertools-devel
BuildRequires:  kf6-krunner-devel
BuildRequires:  kf6-kservice-devel
BuildRequires:  kf6-kio-devel
BuildRequires:  kf6-kwindowsystem-devel
BuildRequires:  kf6-kconfig-devel
BuildRequires:  kf6-ki18n-devel
BuildRequires:  kf6-kcolorscheme-devel
BuildRequires:  kf6-kcrash-devel
BuildRequires:  kf6-kpackage-devel
BuildRequires:  kf6-kcmutils-devel
BuildRequires:  kf6-kglobalaccel-devel
BuildRequires:  kf6-kstatusnotifieritem-devel
BuildRequires:  kf6-kdbusaddons-devel
BuildRequires:  kf6-kcoreaddons-devel
BuildRequires:  libkscreen-devel
BuildRequires:  kwin-devel
BuildRequires:  plasma-workspace-devel
# Not in debian/control, which gets both through plasma-workspace-dev: Fedora's
# plasma-workspace-devel needs KF6ItemModels for LibTaskManager's CMake package
# without requiring it, and the session file runs Plasma's
# plasma-dbus-run-session-if-needed, which plasma-workspace has.
BuildRequires:  kf6-kitemmodels-devel
BuildRequires:  plasma-workspace
BuildRequires:  libplasma-devel
BuildRequires:  plasma-activities-stats-devel
BuildRequires:  layer-shell-qt-devel
BuildRequires:  wayland-devel
BuildRequires:  libxkbcommon-devel
BuildRequires:  vulkan-loader-devel
BuildRequires:  wireplumber-devel
# The Timepiece's removable devices glyph (Solid, as Plasma's Disks & Devices).
BuildRequires:  kf6-solid-devel
# The clipboard history in tick-tock-home (KSystemClipboard, as Klipper).
BuildRequires:  kf6-kguiaddons-devel
BuildRequires:  pipewire-devel
BuildRequires:  plasma-wayland-protocols-devel
# Ember for GTK apps (tick-tock-themes, docs/gtk-theme.md).
BuildRequires:  sassc
BuildRequires:  python3-cairo

# The title bar hook loads only into the exact KWin it was built against (its
# plugin interface id carries KWin's full version), and the shell uses Qt's
# private API: pin both exactly, as debian/rules does (audit SH-02). A KWin or
# Qt update then waits until Tick-Tock is rebuilt.
# kwin_evr is empty only before the Build-Requires are installed (dnf builddep
# reads this file then); %%build refuses to go on without it.
%global kwin_evr %(rpm -q --qf '%%{EPOCH}:%%{VERSION}-%%{RELEASE}' kwin-libs 2>/dev/null | grep -v 'not installed' | sed 's/^(none)://')
%if "%{kwin_evr}" != ""
Requires:       kwin-libs%{?_isa} = %{kwin_evr}
%endif
%{?_qt6_version:Requires: qt6-qtbase%{?_isa} = %{_qt6_version}}

Requires:       kwin-wayland
Requires:       plasma-workspace
Requires:       plasma-desktop
Requires:       pipewire
Requires:       wireplumber
# The artbook icons are SVGs in hicolor (tt-*).
Requires:       qt6-qtsvg%{?_isa}
Requires:       hicolor-icon-theme
# Ember's icon theme links to Breeze's icons for the names it does not draw.
Requires:       breeze-icon-theme
# QML modules imported at run time that no library dependency brings.
Requires:       layer-shell-qt%{?_isa}
# Tools tick-tock-session runs (audit SH-13): kreadconfig6/kwriteconfig6 and
# systemctl --user.
Requires:       kf6-kconfig
Requires:       systemd
# Sora, Ember's display face, and Figtree, its text face (both OFL-1.1), are
# not in Fedora 45: the package has the faces Ember uses from tick-tock-themes,
# in /usr/share/fonts/tick-tock-sora/ and tick-tock-figtree/
# (TICKTOCK_THEMES_SORA, TICKTOCK_THEMES_FIGTREE, docs/packaging-fedora.md).
# IBM Plex Mono, its fixed-width face, is Fedora's.
# The window that says why the session refused to start; Ember's font; the
# on-screen keyboard (Qt's, for the login screen, and Plasma Keyboard, which
# KWin shows for text fields when no keyboard is connected); the GTK theme follower (kde-gtk-config), the theme's
# GTK 2 part (gtk2's pixbuf engine) and its SVG check marks (librsvg2);
# Breeze's Qt style, which Ember's (TickTockEmber) draws over.
Recommends:     kdialog
Recommends:     rsms-inter-fonts
Recommends:     ibm-plex-mono-fonts
Recommends:     qt6-qtvirtualkeyboard
Recommends:     plasma-keyboard
Recommends:     kde-gtk-config
Recommends:     gtk2
Recommends:     librsvg2
Recommends:     plasma-breeze
# The boot splash themes (ember, ember-still) are Plymouth script themes;
# Fedora ships that plugin apart from plymouth (Ubuntu's plymouth has it), and
# without it plymouth-set-default-theme refuses them.
Recommends:     plymouth-plugin-script
# The boot splash's text; SDDM for Ember's login screen (Fedora's KDE edition
# starts plasma-login-manager instead, which takes no themes).
Suggests:       plymouth-plugin-label
Suggests:       sddm

%description
A shell for Plasma 6 on Wayland built around pie menus. Installs the
"Tick-Tock" session beside Plasma's own. Plasma's panels and layout are
not touched; the first Tick-Tock login sets a few settings both sessions
share (the Ember theme, Meta+Tab, the title bar middle click), as the
installation guide at the homepage lists.

%prep
%autosetup -n tick-tock-shell

%build
test -n "%{kwin_evr}" || { echo "kwin-libs is not installed: cannot pin KWin" >&2; exit 1; }
# BUILD_SHARED_LIBS: Fedora's %%cmake turns it on, debhelper leaves it unset.
# Unset, as in the .deb: the core libraries are static, and Qt builds the QML
# modules' libraries the way Qt itself is built (shared).
# KDE_INSTALL_LIBEXECDIR: Fedora's folder for such programs. KDE's own default
# is /usr/lib64/libexec, which SELinux labels as libraries (lib_t), not as
# programs (bin_t), and scripts/deploy-dev-unit-fedora.sh starts
# greeter-compositor from /usr/libexec.
%cmake -G Ninja \
    -UBUILD_SHARED_LIBS \
    -DKDE_INSTALL_LIBEXECDIR=%{_libexecdir} \
    -DBUILD_TESTING=OFF \
    -DFETCHCONTENT_FULLY_DISCONNECTED=OFF \
    -DTICKTOCK_THEMES_GTK=ON \
    -DTICKTOCK_THEMES_QT_STYLE=ON \
    -DTICKTOCK_THEMES_SORA=ON
%cmake_build

%install
%cmake_install
# The package is the runtime only (audit SH-10), as debian/rules leaves out:
# the components' development files, the M1 prototype and the draft
# controller matrix.
rm -r %{buildroot}%{_includedir}
rm -r %{buildroot}%{_libdir}/cmake/TickTock*
rm %{buildroot}%{_libdir}/libtick_tock_*.a
rm %{buildroot}%{_bindir}/tick-tock-first-test %{buildroot}%{_datadir}/applications/org.ticktock.FirstTest.desktop
rm -r %{buildroot}%{_datadir}/kwin/scripts/tick-tock-first-test
rm %{buildroot}%{_datadir}/tick-tock/input/controller-release2-draft.json
find %{buildroot}%{_libdir} -type d -empty -delete
# What the components install changes with their pins, so the file list is
# made from the tree: every file and link, and every folder that is ours
# (a Tick-Tock or Ember name in its path, including the restart drop-ins'
# app-org.ticktock.*@autostart.service.d). Folders of others stay theirs.
# Files in /etc are configuration, as dpkg treats them.
(
    cd %{buildroot}
    find . \( -type f -o -type l \) | sed 's|^\.||'
    find . -mindepth 1 -type d | sed 's|^\.||' \
        | grep -Ei '/(tick-?tock[^/]*|(app-)?org\.ticktock[^/]*|ticktock[^/]*|ember[^/]*)(/|$)' \
        | sed 's|^|%%dir |'
) | sed -E 's|^(%%dir )?(.*)$|\1"\2"|' \
  | sed -E 's|^"/etc/|%%config(noreplace) "/etc/|' | sort -u > %{_builddir}/tick-tock.files
# The boot splash names the helper draws (%%post) belong to the package too.
for t in ember ember-still; do
    [ -d %{buildroot}%{_datadir}/plymouth/themes/$t ] || continue
    for f in system-name.png system-name@2x.png; do
        echo "%%ghost %%attr(0644,root,root) \"%{_datadir}/plymouth/themes/$t/$f\"" >> %{_builddir}/tick-tock.files
    done
done

%check
# Tests run on the integration build in CI and in the lab, not while packaging.

# The boot splash themes (ember, ember-still) show the system's own name.
# Plymouth cannot read it at boot, so tick-tock-themes' helper draws it into
# the themes here, and again when os-release changes (the file trigger below).
# Installing selects no boot theme: Fedora has no default.plymouth alternative,
# plymouth-set-default-theme and System Settings' Boot Splash page list every
# installed theme. The boot image is rebuilt only when it carries one of these
# themes and the theme changed. Nothing here may fail the installation.
%global tt_boot_theme_is_ours \
tt_boot_theme_is_ours() { \
    command -v plymouth-set-default-theme >/dev/null 2>&1 || return 1; \
    case "$(plymouth-set-default-theme 2>/dev/null)" in ember|ember-still) return 0 ;; esac; \
    return 1; \
}

%global tt_draw_system_name \
tt_draw_system_name() { \
    helper=%{_libexecdir}/tick-tock/boot-splash-name; \
    [ -x "$helper" ] || return 1; \
    rc=0; \
    timeout -k 5 30 "$helper" </dev/null || rc=$?; \
    case "$rc" in \
        0) return 0 ;; \
        3) return 1 ;; \
        *) echo "tick-tock: the boot splash shows no system name ($helper: $rc)" >&2; return 1 ;; \
    esac; \
}

# Fedora's boot image is made by dracut; only the running kernel's is rebuilt,
# as update-initramfs -u does the newest on Debian.
%global tt_rebuild_initramfs \
tt_rebuild_initramfs() { \
    command -v dracut >/dev/null 2>&1 || return 0; \
    dracut -f >/dev/null 2>&1 || echo "tick-tock: dracut failed; the boot splash is unchanged" >&2; \
}

%post
%{tt_boot_theme_is_ours}
%{tt_draw_system_name}
%{tt_rebuild_initramfs}
tt_draw_system_name || :
# An upgrade changes the themes themselves too.
if [ "$1" -gt 1 ] && tt_boot_theme_is_ours; then tt_rebuild_initramfs; fi
exit 0

%transfiletriggerin -- /usr/lib
# The system's name changed. rpm matches a file trigger's prefix as a folder,
# so a trigger on /usr/lib/os-release itself never runs (seen on Fedora 45):
# take /usr/lib and look for os-release in the files rpm lists on stdin.
grep -qx /usr/lib/os-release || exit 0
%{tt_boot_theme_is_ours}
%{tt_draw_system_name}
%{tt_rebuild_initramfs}
if tt_draw_system_name && tt_boot_theme_is_ours; then tt_rebuild_initramfs; fi
exit 0

%preun
# Before the boot themes go: give the boot splash back to the distribution's
# theme if one of them was chosen. The names %%post drew go with them.
if [ "$1" -eq 0 ]; then
    %{tt_boot_theme_is_ours}
    if tt_boot_theme_is_ours; then
        plymouth-set-default-theme --reset >/dev/null 2>&1 || :
    fi
fi
exit 0

%postun
# The boot image still holds a boot theme of ours if the person had chosen it:
# rebuild it without. Told from the image itself, as the choice is gone by now.
if [ "$1" -eq 0 ] && command -v lsinitrd >/dev/null 2>&1; then
    %{tt_rebuild_initramfs}
    for image in /boot/initramfs-*.img; do
        [ -r "$image" ] || continue
        if lsinitrd "$image" 2>/dev/null | grep -Eq 'plymouth/themes/ember(-still)?/'; then
            tt_rebuild_initramfs
            break
        fi
    done
fi
exit 0

%files -f %{_builddir}/tick-tock.files
%license LICENSES/*
%doc README.md docs/INSTALL.md

%changelog
* Tue Dec 22 2026 Tick-Tock contributors <6005279+Stealthx3@users.noreply.github.com> - %{version}-%{release}
- First Fedora 45 package, from the same pins as the Ubuntu 26.04 .deb.
