#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The package and the boot splash: installing offers ember and ember-still and
# selects neither, an upgrade keeps what the person has, and removing gives the
# boot image back. Runs debian/'s own maintainer scripts and triggers in a
# small stand-in package (two empty themes), so nothing is compiled, with the
# distribution's real Plymouth, update-alternatives and initramfs builder.
#
# It installs packages and changes /etc and /boot: only for a throwaway
# container, as root:
#   podman run --rm -v "$PWD:/src:ro" ubuntu:26.04  sh /src/tests/package/test-boot-splash.sh /src
#   podman run --rm -v "$PWD:/src:ro" debian:trixie sh /src/tests/package/test-boot-splash.sh /src
#   BOOT_IMAGE_BUILDER=dracut   dracut instead of initramfs-tools (Ubuntu)
#   OLD_DEB=, NEW_DEB=          the real package before and after, instead of the
#                               stand-ins; its dependencies must be installable
set -eu

src="${1:?usage: test-boot-splash.sh <source dir>}"
[ -e /run/.containerenv ] || [ -e /.dockerenv ] || { echo "not a container: refusing to run" >&2; exit 2; }
builder="${BOOT_IMAGE_BUILDER:-initramfs-tools}"
themes=/usr/share/plymouth/themes
kernel=9.0.0-0-test
image="/boot/initrd.img-$kernel"
work=$(mktemp -d)
# shellcheck source=/dev/null
. /etc/os-release
export DEBIAN_FRONTEND=noninteractive

pass=0
fail=0
check() { # <what> <command...>
    what=$1; shift
    if "$@"; then pass=$((pass + 1)); echo "ok   $what"; else fail=$((fail + 1)); echo "FAIL $what"; fi
}
not() { ! "$@"; }
quietly() { "$@" >"$work/log" 2>&1 || { echo "failed: $*"; tail -n 20 "$work/log"; exit 1; }; }

# --- the stand-in packages ---------------------------------------------------

control() { # <dir> <name> <version>
    mkdir -p "$1/DEBIAN"
    printf 'Package: %s\nVersion: %s\nArchitecture: all\nMaintainer: Test <test@example.org>\nDescription: stand-in\n' "$2" "$3" >"$1/DEBIAN/control"
}
theme() { # <dir> <theme> <content>
    mkdir -p "$1$themes/$2"
    printf '[Plymouth Theme]\nName=%s\nModuleName=script\n\n[script]\nImageDir=%s\nScriptFile=%s\n' \
        "$2" "$themes/$2" "$themes/$2/$2.script" >"$1$themes/$2/$2.plymouth"
    echo "# $3" >"$1$themes/$2/$2.script"
}
tick_tock() { # <version> <scripts: yes|no>
    d="$work/tick-tock-$1"
    control "$d" tick-tock "$1"
    for t in ember ember-still; do theme "$d" "$t" "$1"; done
    if [ "$2" = yes ]; then
        for s in postinst prerm postrm; do
            sed '/^#DEBHELPER#$/d' "$src/debian/tick-tock.$s" >"$d/DEBIAN/$s"
            chmod 755 "$d/DEBIAN/$s"
        done
        cp "$src/debian/tick-tock.triggers" "$d/DEBIAN/triggers"
    fi
    quietly dpkg-deb --root-owner-group -b "$d" "$work/tick-tock-$1.deb"
}

tick_tock 1 no # as the packages before: the themes' files, no alternatives
tick_tock 2 yes
tick_tock 3 yes
old="${OLD_DEB:-$work/tick-tock-1.deb}"
new="${NEW_DEB:-$work/tick-tock-2.deb}"
newer="${NEW_DEB:-$work/tick-tock-3.deb}"

# A distribution's theme package, with the lowest priority Ubuntu uses.
d="$work/other"
control "$d" other-boot-theme 1
theme "$d" other 1
cat >"$d/DEBIAN/postinst" <<EOF
#!/bin/sh
set -e
update-alternatives --install $themes/default.plymouth default.plymouth $themes/other/other.plymouth 70
EOF
cat >"$d/DEBIAN/postrm" <<EOF
#!/bin/sh
set -e
if [ "\$1" = remove ]; then update-alternatives --remove default.plymouth $themes/other/other.plymouth; fi
EOF
chmod 755 "$d/DEBIAN/postinst" "$d/DEBIAN/postrm"
quietly dpkg-deb --root-owner-group -b "$d" "$work/other.deb"

# --- the system --------------------------------------------------------------

quietly apt-get update
quietly apt-get install -y --no-install-recommends plymouth plymouth-themes "$builder" kmod
[ -z "${OLD_DEB:-}" ] || { quietly apt-get install -y --no-install-recommends "$OLD_DEB"; quietly dpkg --purge tick-tock; }

# A kernel in name only: the image is built for real, without kernel modules.
mkdir -p "/lib/modules/$kernel/kernel"
for f in order builtin builtin.modinfo; do : >"/lib/modules/$kernel/modules.$f"; done
quietly depmod "$kernel"
: >"/boot/vmlinuz-$kernel"
quietly update-initramfs -c -k "$kernel"
[ -s "$image" ] || { echo "no boot image was made"; exit 1; }
cp -a /etc/plymouth/plymouthd.conf "$work/plymouthd.conf"
echo "info: $PRETTY_NAME, $builder $(dpkg-query -W -f '${Version}' "$builder"), plymouth $(dpkg-query -W -f '${Version}' plymouth)"

list_image() { if command -v lsinitramfs >/dev/null; then lsinitramfs "$image"; else lsinitrd "$image"; fi 2>/dev/null; }
image_has() { list_image >"$work/list" || true; grep -q "plymouth/themes/$1/" "$work/list"; }
mark() { touch -d '2001-01-01' "$image"; }
rebuilt() { [ "$(stat -c %Y "$image")" != "$(date -d '2001-01-01' +%s)" ]; }

query() { update-alternatives --query default.plymouth 2>/dev/null; }
group() { query >/dev/null; }
value() { query | sed -n "s|^Value: $themes/.*/\\(.*\\)\\.plymouth\$|\\1|p"; }
status() { query | sed -n 's/^Status: //p'; }
priority() { query | grep -Fx -A 1 "Alternative: $themes/$1/$1.plymouth" | sed -n 's/^Priority: //p'; }
is() { # <function> [arg] <expected>
    if [ $# -eq 3 ]; then got=$("$1" "$2"); want=$3; else got=$("$1"); want=$2; fi
    [ "$got" = "$want" ] || { echo "     $1: got '$got', want '$want'"; return 1; }
}
offer() { update-alternatives --install "$themes/default.plymouth" default.plymouth "$themes/$1/$1.plymouth" "$2" >/dev/null; }
choose() { update-alternatives --set default.plymouth "$themes/$1/$1.plymouth" >/dev/null 2>&1; }
name_in_conf() { printf '[Daemon]\nTheme=%s\n' "$1" >/etc/plymouth/plymouthd.conf; }
install() { quietly dpkg -i "$1"; }

# Applying a theme on System Settings' Boot Splash page: what plymouthhelper
# (plymouth-kcm 6.6.4, PlymouthHelper::save) runs.
page_apply() {
    name_in_conf "$1"
    offered=$(update-alternatives --list default.plymouth) || return 1
    case "$offered" in
        *"$themes/$1/$1.plymouth"*) choose "$1" ;;
        *) offer "$1" 100 ;;
    esac
    quietly update-initramfs -u
}

# Every case starts without Tick-Tock, the choice as <themes with priorities>.
fresh() { # <case> [<theme> <priority>]...
    echo "--- $1"; shift
    quietly dpkg --purge tick-tock other-boot-theme
    update-alternatives --remove-all default.plymouth >/dev/null 2>&1 || true
    cp -a "$work/plymouthd.conf" /etc/plymouth/plymouthd.conf
    while [ $# -gt 0 ]; do offer "$1" "$2"; shift 2; done
    quietly update-initramfs -u
}

# --- where the alternative decides (Ubuntu) ----------------------------------

ubuntu_cases() {
    fresh "fresh install, then the Boot Splash page" bgrt 110 spinner 70
    mark; install "$new"
    check "ember is offered, below every other theme" is priority ember 5
    check "ember-still is offered, below every other theme" is priority ember-still 5
    check "the theme is still the distribution's" is value bgrt
    check "the choice is still automatic" is status auto
    check "the boot image was left alone" not rebuilt
    page_apply ember
    check "the page selects ember" is value ember
    check "the boot image has ember" image_has ember
    mark; install "$newer"
    check "an upgrade keeps ember" is value ember
    check "and the choice manual" is status manual
    check "and builds the boot image again" rebuilt
    check "with ember in it" image_has ember
    quietly dpkg --remove tick-tock
    check "removing unregisters ember" is priority ember ""
    check "and ember-still" is priority ember-still ""
    check "the distribution's theme is back" is value bgrt
    check "the boot image has no ember" not image_has ember
    quietly dpkg --purge tick-tock
    check "a purge leaves no theme files" not test -e "$themes/ember"

    fresh "upgrade from the previous package, nothing chosen" bgrt 110 spinner 70
    install "$old"; mark; install "$new"
    check "ember is offered" is priority ember 5
    check "the theme is still the distribution's" is value bgrt
    check "the choice is still automatic" is status auto
    check "the boot image was left alone" not rebuilt
    quietly dpkg --remove tick-tock
    check "removing an unused theme leaves the boot image alone" not rebuilt

    fresh "upgrade with another theme chosen by hand" bgrt 110 spinner 70
    choose spinner; install "$old"; install "$new"
    check "the chosen theme stays" is value spinner
    check "the choice is still manual" is status manual

    fresh "upgrade with ember set by hand" bgrt 110 spinner 70
    install "$old"; offer ember 10; choose ember; quietly update-initramfs -u
    mark; install "$new"
    check "ember stays" is value ember
    check "the choice is still manual" is status manual
    check "its entry is as the person made it" is priority ember 10
    check "ember-still is offered" is priority ember-still 5
    check "the boot image was built again" rebuilt
    check "with ember in it" image_has ember

    fresh "upgrade after the page's half-done state" bgrt 110 spinner 70
    choose bgrt; install "$old"; page_apply ember
    check "before: the page did not select ember" is value bgrt
    check "before: the boot image has no ember" not image_has ember
    mark; install "$new"
    check "the upgrade selects nothing" is value bgrt
    check "the choice is still manual" is status manual
    check "the page's entry stays" is priority ember 100
    check "Theme=ember alone builds no boot image" not rebuilt
    page_apply ember
    check "applying on the page again selects ember" is value ember
    check "the boot image has ember" image_has ember

    fresh "upgrade where the page's entry is the automatic choice" spinner 70
    install "$old"; page_apply ember
    check "before: ember is the automatic choice" is value ember
    install "$new"
    check "ember stays" is value ember
    check "at the page's priority" is priority ember 100
    check "the choice is still automatic" is status auto

    fresh "no other boot theme"
    install "$new"
    check "nothing is registered" not group
    check "there is no default theme" not test -e "$themes/default.plymouth"
    install "$work/other.deb"
    check "a theme that comes later brings ember's entry" is priority ember 5
    check "and is the theme" is value other
    mark; quietly dpkg --purge other-boot-theme
    check "when it goes, ember doesn't take its place" not group
    check "the boot image has no ember" not image_has ember

    fresh "the last other theme goes while ember is chosen"
    install "$work/other.deb"; install "$new"; page_apply ember
    quietly dpkg --purge other-boot-theme
    check "ember stays" is value ember
    check "the boot image has ember" image_has ember

    fresh "the other theme's files are gone, its entry is not"
    mkdir -p "$themes/gone"; : >"$themes/gone/gone.plymouth"; offer gone 110; rm -r "$themes/gone"
    install "$new"
    check "ember is not selected" not is value ember
    check "nor ember-still" not is value ember-still
}

# --- where plymouthd.conf decides (Debian) -----------------------------------

debian_cases() {
    fresh "fresh install"
    before=$(plymouth-set-default-theme)
    mark; install "$new"
    check "nothing is registered" not group
    check "the theme is unchanged" is plymouth-set-default-theme "$before"
    check "the boot image was left alone" not rebuilt
    plymouth-set-default-theme ember; quietly update-initramfs -u
    check "chosen, the boot image has ember" image_has ember
    mark; install "$newer"
    check "an upgrade keeps ember" is plymouth-set-default-theme ember
    check "and builds the boot image again" rebuilt
    check "with ember in it" image_has ember
    quietly dpkg --remove tick-tock
    check "after removing, the boot image has no ember" not image_has ember
    quietly dpkg --purge tick-tock
    check "a purge leaves no theme files" not test -e "$themes/ember"

    fresh "upgrade from the previous package, nothing chosen"
    install "$old"; mark; install "$new"
    check "nothing is registered" not group
    check "the boot image was left alone" not rebuilt

    fresh "upgrade with ember set by hand"
    install "$old"; plymouth-set-default-theme ember; quietly update-initramfs -u
    mark; install "$new"
    check "ember stays" is plymouth-set-default-theme ember
    check "the boot image was built again" rebuilt
    check "with ember in it" image_has ember

    fresh "a theme package that uses the alternative" spinner 70
    install "$new"
    check "ember is offered" is priority ember 5
    check "the alternative's theme stays" is value spinner
}

if [ "$ID" = ubuntu ]; then ubuntu_cases; else debian_cases; fi

echo "boot-splash: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
