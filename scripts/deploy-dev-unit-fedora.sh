#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Make a Fedora machine a Timespace OS development unit's login: SDDM with
# Ember's login screen, in place of plasma-login-manager (the maintainer,
# 2026-12-22: the lab's Fedora guest and the Steam Deck are development units
# for the distribution, whose plan chose SDDM). The tick-tock RPM never does
# this; it only suggests sddm (docs/packaging-fedora.md).
#
# Only for development units: never on the workstation, the Dell or anyone's
# own Fedora. Run inside the unit, as root, with the tick-tock RPM installed:
#   sudo scripts/deploy-dev-unit-fedora.sh --dev-unit [--profile handheld|desk]
# SDDM preselects Tick-Tock where it remembers no session; Plasma stays listed.
# --profile handheld (also the living-room profile): SDDM logs the unit's
# user straight into the Tick-Tock session. --profile desk: no autologin.
# Without --profile, autologin stays as it is.
# Safe to run again. It logs what it installs and removes in
# /var/log/tick-tock/deploy-dev-unit.log. Takes effect at the next boot, or
# at once with: systemctl restart display-manager (ends a running session).
#   TT_LOGIN_THEME      ticktock-ember (default) or ticktock-ember-still
#   TT_AUTOLOGIN_USER   the user for --profile handheld (default: the first
#                       person's account, UID 1000 and up, with a login shell)
set -eu

[ "${1:-}" = --dev-unit ] || { echo "deploy-dev-unit: development units only; pass --dev-unit" >&2; exit 2; }
shift
profile=""
case "${1:-}" in
    "") ;;
    --profile)
        profile="${2:-}"
        case "$profile" in handheld|desk) ;; *) echo "deploy-dev-unit: --profile handheld or desk" >&2; exit 2 ;; esac ;;
    *) echo "deploy-dev-unit: unknown option $1" >&2; exit 2 ;;
esac
[ "$(id -u)" -eq 0 ] || { echo "deploy-dev-unit: run as root" >&2; exit 2; }
. /etc/os-release
[ "${ID:-}" = fedora ] || { echo "deploy-dev-unit: this is for Fedora, not ${ID:-unknown}" >&2; exit 2; }
rpm -q tick-tock >/dev/null || { echo "deploy-dev-unit: install the tick-tock RPM first" >&2; exit 2; }

theme="${TT_LOGIN_THEME:-ticktock-ember}"
[ -f "/usr/share/sddm/themes/$theme/metadata.desktop" ] || { echo "deploy-dev-unit: no SDDM theme $theme" >&2; exit 1; }

logdir=/var/log/tick-tock
log="$logdir/deploy-dev-unit.log"
mkdir -p "$logdir"
say() { echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) $*" | tee -a "$log"; }
say "start: theme $theme, tick-tock $(rpm -q --qf '%{VERSION}-%{RELEASE}' tick-tock)"

dnf="dnf -y -q --setopt=retries=5"

# 1. SDDM first, so a display manager is there before the other one goes:
# SDDM with KWin's Wayland greeter (sddm-wayland-plasma) and Fedora's KDE
# settings for it, the System Settings page, Breeze's login screen as the
# fallback SDDM shows if a theme fails, and the on-screen keyboard the theme
# offers (the Deck has no keyboard).
want="sddm sddm-wayland-plasma kde-settings-sddm sddm-kcm sddm-breeze qt6-qtvirtualkeyboard"
missing=""
for p in $want; do rpm -q "$p" >/dev/null 2>&1 || missing="$missing $p"; done
if [ -n "$missing" ]; then
    # shellcheck disable=SC2086
    $dnf install $missing
    for p in $missing; do say "installed: $(rpm -q "$p")"; done
fi

# 2. plasma-login-manager, its System Settings page and its settings package.
# dnf may take packages that need them with them: every package that goes is
# logged with its version.
old=""
for p in plasma-login-manager kcm-plasmalogin kde-settings-plasmalogin; do
    rpm -q "$p" >/dev/null 2>&1 && old="$old $p"
done
if [ -n "$old" ]; then
    systemctl disable plasmalogin.service >/dev/null 2>&1 || :
    rpm -qa --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' | sort >/tmp/deploy-dev-unit.before
    # shellcheck disable=SC2086
    $dnf remove $old
    rpm -qa --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' | sort >/tmp/deploy-dev-unit.after
    comm -23 /tmp/deploy-dev-unit.before /tmp/deploy-dev-unit.after | while read -r p; do say "removed: $p"; done
    rm -f /tmp/deploy-dev-unit.before /tmp/deploy-dev-unit.after
fi
# Configuration the removed packages leave behind (.rpmsave) stays, and is named.
for f in /etc/plasmalogin.conf.rpmsave /etc/plasmalogin.conf.d /etc/plasmalogin; do
    [ -e "$f" ] && say "left in place: $f"
done

# 3. SDDM is the display manager, and the machine boots to it.
systemctl enable --force sddm.service >/dev/null 2>&1
systemctl set-default graphical.target >/dev/null 2>&1
dm=$(readlink -f /etc/systemd/system/display-manager.service || :)
[ "$dm" = /usr/lib/systemd/system/sddm.service ] || { say "FAIL: display-manager.service is $dm"; exit 1; }
say "display manager: sddm"

# 4. Ember's login screen. A file of our own, after Fedora's settings
# (/usr/lib/sddm/sddm.conf.d) and before what System Settings writes
# (kde_settings.conf in /etc/sddm.conf.d), so a choice made there wins.
conf=/etc/sddm.conf.d/10-tick-tock-dev-unit.conf
mkdir -p /etc/sddm.conf.d
new=$(printf '# Written by tick-tock-shell scripts/deploy-dev-unit-fedora.sh (development units).\n[Theme]\nCurrent=%s\n' "$theme")
if [ "$(cat "$conf" 2>/dev/null)" != "$new" ]; then
    printf '%s\n' "$new" >"$conf"
    say "login theme: $theme ($conf)"
fi
restorecon -F "$conf" 2>/dev/null || :

# The session SDDM preselects: SDDM 0.21 has no default-session setting and
# preselects the session in its state file. Tick-Tock is written there unless
# a person (UID 1000 and up) chose one; on Fedora the first-run wizard's own
# account (plasma-setup) leaves Plasma there, and that is no one's choice.
state=/var/lib/sddm/state.conf
tt=/usr/share/wayland-sessions/tick-tock.desktop
last_user=$(sed -n 's/^User=//p' "$state" 2>/dev/null | head -n 1)
last_session=$(sed -n 's/^Session=//p' "$state" 2>/dev/null | head -n 1)
uid=$(id -u "$last_user" 2>/dev/null || echo 0)
if [ "$last_session" != "$tt" ] && { [ -z "$last_session" ] || [ "$uid" -lt 1000 ]; }; then
    mkdir -p /var/lib/sddm
    if grep -q '^\[Last\]' "$state" 2>/dev/null; then
        sed -i -e '/^Session=/d' -e "/^\[Last\]/a Session=$tt" "$state"
    else
        printf '[Last]\nSession=%s\n' "$tt" >>"$state"
    fi
    chown sddm:sddm "$state" 2>/dev/null || :
    restorecon -F "$state" 2>/dev/null || :
    say "default session: tick-tock, was '${last_session:-none}' of '${last_user:-nobody}' ($state)"
fi

# Autologin, by profile, in a file of its own so desk can take it away.
auto=/etc/sddm.conf.d/11-tick-tock-autologin.conf
case "$profile" in
    handheld)
        user="${TT_AUTOLOGIN_USER:-$(awk -F: '$3 >= 1000 && $3 < 60000 && $7 !~ /(nologin|false)$/ { print $1; exit }' /etc/passwd)}"
        [ -n "$user" ] && id "$user" >/dev/null 2>&1 || { say "FAIL: no user to log in automatically"; exit 1; }
        new=$(printf '# Written by tick-tock-shell scripts/deploy-dev-unit-fedora.sh --profile handheld.\n[Autologin]\nUser=%s\nSession=tick-tock.desktop\nRelogin=false\n' "$user")
        if [ "$(cat "$auto" 2>/dev/null)" != "$new" ]; then
            printf '%s\n' "$new" >"$auto"
            restorecon -F "$auto" 2>/dev/null || :
            say "profile handheld: autologin of $user into Tick-Tock ($auto)"
        fi
        ;;
    desk)
        if [ -e "$auto" ]; then
            rm -f "$auto"
            say "profile desk: autologin off ($auto removed)"
        fi
        ;;
esac

# 5. Fedora's first-run wizard (plasma-setup.service) runs before the display
# manager until /etc/plasma-setup-done exists, so SDDM never shows while it
# waits. Its job is to make the first user; a development unit has one
# already, so the wizard is marked done then (and only then).
if [ ! -e /etc/plasma-setup-done ] && systemctl cat plasma-setup.service >/dev/null 2>&1; then
    user=$(awk -F: '$3 >= 1000 && $3 < 60000 && $7 !~ /(nologin|false)$/ { print $1; exit }' /etc/passwd)
    if [ -n "$user" ]; then
        : >/etc/plasma-setup-done
        restorecon -F /etc/plasma-setup-done 2>/dev/null || :
        say "first-run wizard marked done (/etc/plasma-setup-done): user $user exists"
    else
        say "first-run wizard left on: no user yet, it makes the first one before SDDM shows"
    fi
fi

# 6. What SDDM will list: the Tick-Tock session and Plasma's.
for s in tick-tock plasma; do
    [ -f "/usr/share/wayland-sessions/$s.desktop" ] || { say "FAIL: no session file $s.desktop"; exit 1; }
done
say "done: sessions tick-tock and plasma listed"
