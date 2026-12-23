#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The Fedora package on a real Fedora 45 KDE install (the lab guest, role deck,
# snapshot "plasma"): SELinux enforcing, Plymouth and dracut. As root, with the
# package in /tmp: install, labels, session check, choose ember, upgrade,
# os-release trigger, remove. Revert the guest to "plasma" before and after.
set -u
fail=0; ok() { echo "ok: $1"; }; bad() { echo "FAIL: $1"; fail=1; }
img=/boot/initramfs-$(uname -r).img
themes=/usr/share/plymouth/themes
holds_ours() { lsinitrd "$img" 2>/dev/null | grep -Eq 'plymouth/themes/ember(-still)?/'; }
echo "selinux: $(getenforce)"; [ "$(getenforce)" = Enforcing ] && ok "SELinux enforcing" || bad "SELinux not enforcing"
rpm -q plymouth dracut kwin-libs qt6-qtbase
before=$(plymouth-set-default-theme); echo "boot theme before: $before"
start=$(date '+%m/%d/%Y %H:%M:%S')

echo "== install"
dnf -y install /tmp/tick-tock-*.x86_64.rpm >/tmp/i.log 2>&1 || { tail -30 /tmp/i.log; bad install; }
grep -iE 'tick-tock|boot splash|plymouth-plugin' /tmp/i.log | grep -v Installing
[ "$(plymouth-set-default-theme)" = "$before" ] && ok "install selects no boot theme" || bad "boot theme changed on install"
plymouth-set-default-theme --list | grep -qx ember && plymouth-set-default-theme --list | grep -qx ember-still && ok "ember themes listed" || bad "themes not listed"
for t in ember ember-still; do [ -s $themes/$t/system-name.png ] && ok "$t: system name drawn" || bad "$t: no system-name.png"; done
ls -Z $themes/ember/system-name.png /usr/bin/tick-tock-session /usr/libexec/tick-tock/boot-splash-name /usr/share/wayland-sessions/tick-tock.desktop
rl=$(rpm -ql tick-tock | xargs -d '\n' restorecon -nv 2>/dev/null)
[ -z "$rl" ] && ok "every file has its default SELinux label" || { bad "labels differ"; echo "$rl" | head; }
su lab -c "tick-tock-session --check" && ok "session check" || bad "session check"
holds_ours && bad "boot image holds ember after install" || ok "boot image untouched"

echo "== choose ember"
plymouth-set-default-theme -R ember >/dev/null 2>&1
holds_ours && ok "chosen: boot image holds ember" || bad "chosen: image lacks ember"

echo "== upgrade (reinstall) with ember chosen"
t0=$(stat -c %Y "$img"); sleep 2
dnf -y -q reinstall /tmp/tick-tock-*.x86_64.rpm >/tmp/r.log 2>&1 || { tail -20 /tmp/r.log; bad reinstall; }
[ "$(stat -c %Y "$img")" -gt "$t0" ] && ok "upgrade rebuilt the boot image" || bad "upgrade did not rebuild"

echo "== os-release changes"
# The helper redraws only when the name differs from what is drawn: take the
# drawing away, then bring os-release again through the package that owns it.
rm -f $themes/ember/system-name.png $themes/ember/system-name@2x.png
owner=$(rpm -qf --qf '%{NAME}' /usr/lib/os-release); echo "os-release from $owner"
dnf -y -q reinstall "$owner" >/tmp/o.log 2>&1 || { tail -20 /tmp/o.log; bad "reinstall $owner"; }
[ -s $themes/ember/system-name.png ] && ok "trigger redrew the system name" || bad "trigger did not redraw"

echo "== remove"
dnf -y -q remove tick-tock >/tmp/x.log 2>&1 || { tail -20 /tmp/x.log; bad remove; }
after=$(plymouth-set-default-theme); echo "boot theme after removal: $after"
case "$after" in ember|ember-still) bad "theme still ours";; *) ok "boot theme given back ($after)";; esac
holds_ours && bad "boot image still holds ember" || ok "boot image rebuilt without ember"
[ -e $themes/ember ] && { bad "theme folder left"; ls -la $themes/ember; } || ok "themes removed"
ls /etc/xdg/autostart/org.ticktock.* 2>/dev/null && bad "autostart left" || ok "no autostart left"

echo "== SELinux denials since the start"
den=$(ausearch -m avc,user_avc -ts "$start" 2>/dev/null | grep -E 'denied' || :)
[ -z "$den" ] && ok "no AVC denials" || { bad "AVC denials"; echo "$den" | head -20; }
echo "RESULT: $([ $fail = 0 ] && echo passed || echo FAILED)"
exit $fail
