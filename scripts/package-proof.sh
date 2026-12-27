#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The release proof (plan task 7.4), one command: build the Debian package,
# then in a throwaway container install it, check the files, the QML runtime
# dependencies and the nested-session e2e from the installed files, and purge
# it. Run on a machine with podman and the ubuntu-plasma image (the lab guest):
#   scripts/package-proof.sh <out dir>
# The package, its buildinfo and build.log land in <out dir>. Nothing is built
# inside the checkout. Exit status 0 only if every check passed.
#   PROOF_IMAGE  image to install into (default ticktock-dev:ubuntu-plasma,
#                which has development packages; a plain Ubuntu 26.04 image
#                is the stricter test)
#   PROOF_JOBS   build jobs (default 2)
#   PROOF_SKIP_BUILD=1  prove the package already in <out dir>
set -eu

if [ "${1:-}" = --inside ]; then
    # In the throwaway container, as root: /src is this checkout, /out the package.
    set +e
    fail=0
    check() { if [ "$1" -eq 0 ]; then echo "ok: $2"; else echo "FAIL: $2"; fail=1; fi; }
    export DEBIAN_FRONTEND=noninteractive
    snapshot() { find /usr /etc -xdev \( -type f -o -type l \) | grep -vE '^/etc/ld\.so\.cache|/__pycache__/|\.cache$' | sort; }
    packages() { dpkg -l | awk '/^ii/{print $2}'; }
    apt-get update -qq >/dev/null
    packages >/tmp/packages.before
    snapshot >/tmp/files.before
    apt-get install -y --no-install-recommends /out/tick-tock_*.deb >/tmp/install.log 2>&1
    rc=$?; [ $rc -eq 0 ] || tail -n 20 /tmp/install.log
    check $rc "apt install resolves"

    dpkg -L tick-tock >/tmp/installed
    for f in /usr/share/wayland-sessions/tick-tock.desktop /usr/bin/tick-tock-session \
        /usr/share/tick-tock/supported-plasma.conf /etc/xdg/autostart/ \
        /usr/share/kwin/scripts/ /usr/share/kwin/effects/ /usr/share/kwin/tabbox/ \
        /usr/share/config.kcfg/ /usr/share/plasma/shells/org.ticktock.desktop/; do
        grep -q "^$f" /tmp/installed; check $? "installed: $f"
    done
    # Each autostart component is started again after an abnormal end: its
    # restart drop-in for the unit systemd's xdg-autostart generator makes.
    for u in app-org.ticktock.Notifications@autostart.service \
            app-org.ticktock.Home@autostart.service \
            app-org.ticktock.Timepiece@autostart.service \
            app-org.ticktock.Windows@autostart.service \
            app-org.ticktock.ContextPies@autostart.service; do
        grep -qx "/usr/lib/systemd/user/$u.d/50-tick-tock-restart.conf" /tmp/installed
        check $? "installed: the restart drop-in for $u"
    done
    # Feedback sounds play through Tick-Tock's own PipeWire stream (themes#135).
    grep -q '/plugins/ticktock/ticktock_sound_pipewire\.so$' /tmp/installed
    check $? "installed: the PipeWire sound plugin"
    # The morph from a pie to its control is a shader (themes#154). Built without
    # Qt Shader Tools it is left out, and the package would only cross-fade.
    grep -qx '/usr/share/tick-tock/shaders/morphring.frag.qsb' /tmp/installed
    check $? "installed: the morph's shader"
    # The boot splash themes, once tick-tock-themes has them: installed, with
    # the system's name drawn in, and not chosen by installing.
    if grep -q '^/usr/share/plymouth/themes/ember/' /tmp/installed; then
        for t in ember ember-still; do
            [ -s "/usr/share/plymouth/themes/$t/system-name.png" ] && [ -s "/usr/share/plymouth/themes/$t/system-name@2x.png" ]
            check $? "the $t boot splash shows the system's name"
        done
        ! readlink -f /etc/alternatives/default.plymouth 2>/dev/null | grep -q '/themes/ember' && ! grep -qs 'Theme=ember' /etc/plymouth/plymouthd.conf
        check $? "installing chooses no boot splash"
    fi
    # Ember for GTK apps (tick-tock-themes, docs/gtk-theme.md): the GTK theme
    # for GTK 3 and 4 and libadwaita's file, and the kded module that selects
    # them while TickTockEmber is the color scheme.
    for f in gtk-3.0/gtk.css gtk-3.0/gtk-dark.css gtk-4.0/gtk.css gtk-4.0/gtk-dark.css libadwaita/ember.css; do
        grep -qx "/usr/share/themes/TickTockEmber/$f" /tmp/installed
        check $? "installed: the GTK theme's $f"
    done
    grep -q '/plugins/kf6/kded/ticktockgtk\.so$' /tmp/installed
    check $? "installed: the GTK theme follower (kded module ticktockgtk)"
    # Ember's controls for Qt apps: the Qt style TickTockEmber (tick-tock-themes,
    # docs/qt-style.md), over Breeze's.
    grep -qE '^/usr/lib/[^/]+/qt6/plugins/styles/ticktockember\.so$' /tmp/installed
    check $? "installed: the Qt style TickTockEmber"
    # Runtime only, and no login-manager config (audit SH-10, SH-15).
    ! grep -Eq '^/usr/include/|/cmake/TickTock|\.a$|first-test|FirstTest|-draft\.json$' /tmp/installed
    check $? "no development files, prototype or draft matrix"
    ! grep -q '^/etc/sddm' /tmp/installed; check $? "no login-manager config shipped"
    echo "info: $(grep -c '/kcms/.*\.so$' /tmp/installed) System Settings modules, $(grep -c '/share/tick-tock/pies/.' /tmp/installed) pie descriptors, $(grep -c '/tt-[^/]*\.svg$' /tmp/installed) artbook icons"

    missing=$(grep -E '\.so$|^/usr/bin/' /tmp/installed | while read -r f; do ldd "$f" 2>/dev/null | grep 'not found' | sed "s|^|$f |"; done)
    [ -z "$missing" ] || echo "$missing"
    [ -z "$missing" ]; check $? "no missing libraries"

    # Every QML module imported at run time comes with the package's Depends.
    # A module without a qmldir fails, unless KWin, plasmashell or the screen
    # locker registers it in code (audit SH-15: skipping them hid exactly the
    # modules a missing Depends entry would leave out).
    dpkg-query -W -f '${Depends}' tick-tock | tr ',' '\n' | sed 's/ *(.*//; s/|.*//; s/ //g' >/tmp/depends
    # shellcheck disable=SC2046
    apt-cache depends --recurse --no-recommends --no-suggests --no-conflicts --no-breaks --no-replaces --no-enhances \
        $(cat /tmp/depends) 2>/dev/null | grep '^[a-z0-9]' | sort -u >/tmp/closure
    qmlroot=$(echo /usr/lib/*/qt6/qml)
    uncovered=0
    for m in $(grep -E '\.(qml|js)$|qmldir$' /tmp/installed | xargs grep -hE '^import [A-Za-z][A-Za-z0-9._]*' 2>/dev/null | awk '{print $2}' | grep -v ticktock | sort -u); do
        qmldir="$qmlroot/$(echo "$m" | tr . /)/qmldir"
        if [ ! -f "$qmldir" ]; then
            case "$m" in
                org.kde.kwin|org.kde.plasma.shell|org.kde.plasma.shell.panel|org.kde.kscreenlocker) continue ;;
            esac
            echo "$m: no qmldir in $qmlroot, and not registered by KWin or plasmashell"; uncovered=1; continue
        fi
        owner=$(dpkg -S "$qmldir" | cut -d: -f1)
        grep -qx "$owner" /tmp/closure || { echo "$m: $owner is not covered by Depends"; uncovered=1; }
    done
    check $uncovered "QML imports are covered by Depends"

    useradd -m proof
    su proof -c 'tick-tock-session --check'; check $? "session check"

    # The exact KWin and Qt the build used (audit SH-02, SH-03): the title bar
    # hook's plugin id names the installed KWin, the package pins that libkwin6
    # with "=", and the build's record names the installed KWin and Qt.
    kwin=$(kwin_wayland --version 2>/dev/null | awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^[0-9]+\.[0-9]+/) { print $i; exit } }')
    hook=$(grep 'ticktock-titlebar\.so$' /tmp/installed | head -n 1)
    iid=$(grep -ao 'org\.kde\.kwin\.PluginFactoryInterface[0-9.]*' "$hook" 2>/dev/null | head -n 1 | sed 's/.*Interface//')
    echo "info: KWin $kwin, title bar hook for KWin $iid"
    [ -n "$iid" ] && [ "$iid" = "$kwin" ]; check $? "title bar hook built for the installed KWin"
    dpkg-query -W -f '${Depends}' tick-tock | tr ',' '\n' | grep -q "^ *libkwin6 (= "; check $? "Depends pins libkwin6 exactly"
    grep -qx "kwin=$kwin" /usr/share/tick-tock/built-with; check $? "built-with names the installed KWin"
    qt=$(sed -n 's/^qt=//p' /usr/share/tick-tock/built-with)
    qtcore=$(readlink -f "$(sed -n 's/^qtcore=//p' /usr/share/tick-tock/built-with)")
    [ -n "$qt" ] && [ "${qtcore##*/libQt6Core.so.}" = "$qt" ]; check $? "built-with names the installed Qt ($qt)"

    # The e2e and its nested-session script, against the installed files.
    mkdir /tmp/checkout && cp -r /src/tests /src/scripts /tmp/checkout/ && chmod -R a+rX /tmp/checkout
    su proof -c 'cd /tmp && sh /tmp/checkout/tests/e2e/test-nested-shell-package.sh /tmp/checkout/scripts/nested-session.sh /usr/share org.ticktock.desktop'
    check $? "nested-session e2e from the installed files"

    apt-get purge -y tick-tock >/tmp/purge.log 2>&1; check $? "apt purge"
    apt-get autoremove -y --purge >>/tmp/purge.log 2>&1
    userdel -r proof >/dev/null 2>&1
    packages >/tmp/packages.after
    diff /tmp/packages.before /tmp/packages.after; check $? "no packages left behind"
    snapshot >/tmp/files.after
    left=$(diff /tmp/files.before /tmp/files.after | grep -i 'tick')
    [ -z "$left" ] || echo "$left"
    [ -z "$left" ]; check $? "no Tick-Tock files left behind"
    exit $fail
fi

out=$(mkdir -p "${1:?usage: package-proof.sh <out dir>}" && cd "$1" && pwd)
src=$(cd "$(dirname "$0")/.." && pwd)
base="localhost/ticktock-dev:ubuntu-plasma"

if [ "${PROOF_SKIP_BUILD:-0}" != 1 ]; then
    rm -f "$out"/tick-tock_*
    # A fresh Ubuntu 26.04 with only the Build-Depends, rebuilt every time
    # (--pull: the archive's current Qt and KWin; audit SH-11).
    ctx=$(mktemp -d) && cp "$src/debian/control" "$ctx/"
    podman build -q --pull=always -f "$src/ci/containers/Containerfile.release" -t localhost/ticktock-dev:release "$ctx" >/dev/null
    rm -r "$ctx"
    echo "building the package (log: $out/build.log)"
    # The tree is copied inside the container, so the build leaves nothing behind.
    podman run --rm --userns=keep-id -e DEB_BUILD_OPTIONS="parallel=${PROOF_JOBS:-2}" \
        -v "$src:/src:ro,z" -v "$out:/out:z" localhost/ticktock-dev:release \
        sh -c 'cp -a /src /tmp/pkg-src && cd /tmp/pkg-src && dpkg-query -W libqt6gui6 libkwin6 >/out/build.log && dpkg-buildpackage -us -uc -b >>/out/build.log 2>&1 && cp ../tick-tock_*.deb ../tick-tock_*.buildinfo /out/' \
        || { tail -n 30 "$out/build.log"; echo "FAIL: build"; exit 1; }
    echo "ok: build"
fi

render=""
[ -e /dev/dri/renderD128 ] && render="--device /dev/dri/renderD128 --group-add keep-groups"
# shellcheck disable=SC2086
if podman run --rm --user 0 --cap-add SYS_NICE $render -v "$src:/src:ro,z" -v "$out:/out:ro,z" \
    "${PROOF_IMAGE:-$base}" sh /src/scripts/package-proof.sh --inside; then
    (cd "$out" && sha256sum tick-tock_*.deb)
    echo "PROOF PASSED"
else
    echo "PROOF FAILED"
    exit 1
fi
