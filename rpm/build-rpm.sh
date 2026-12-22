#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Build the Fedora 45 package (rpm/tick-tock.spec) in a fresh, fully upgraded
# fedora:45 that gets only the spec's BuildRequires, then rpmlint it. Run as
# root inside the container, with the checkout read-only at <src>:
#   podman run --rm -v "$PWD:/src:ro" -v "$PWD/out:/out" \
#       registry.fedoraproject.org/fedora:45 sh /src/rpm/build-rpm.sh /src /out
# The version is debian/changelog's, so the .deb and the .rpm of one build
# carry the same one. The build needs the network (version-pins.txt).
#   RPM_JOBS  build jobs (default: all processors)
set -eu

src="${1:?checkout}"
out="${2:?output folder}"
mkdir -p "$out"

dnf="dnf -y --setopt=install_weak_deps=False --setopt=retries=5"
$dnf -q upgrade --refresh >/dev/null
$dnf -q install rpm-build rpmlint dnf5-plugins git-core >/dev/null

version=$(sed -n '1s/^tick-tock (\([^)]*\)).*/\1/p' "$src/debian/changelog")
[ -n "$version" ] || { echo "build-rpm: no version in debian/changelog" >&2; exit 1; }

top=$(mktemp -d)
mkdir -p "$top/SOURCES" "$top/SPECS"
# The checkout as it is, uncommitted changes included, without build trees.
tar -C "$(dirname "$src")" --transform "s|^$(basename "$src")|tick-tock-shell|" \
    --exclude=.git --exclude=build --exclude=out -czf "$top/SOURCES/tick-tock-shell.tar.gz" "$(basename "$src")"
cp "$src/rpm/tick-tock.spec" "$top/SPECS/"

$dnf builddep --define "ttversion $version" "$top/SPECS/tick-tock.spec" >/dev/null
rpm -q --qf '%{NAME} %{EVR}\n' qt6-qtbase kwin-libs plasma-workspace | tee "$out/versions.txt"

jobs="${RPM_JOBS:-$(nproc)}"
if ! rpmbuild -bb --define "_topdir $top" --define "ttversion $version" --define "_smp_build_ncpus $jobs" "$top/SPECS/tick-tock.spec" >"$out/build.log" 2>&1; then
    tail -n 60 "$out/build.log"
    exit 1
fi
cp "$top"/RPMS/*/tick-tock-*.rpm "$out/"
rpm -qp --requires "$out"/tick-tock-[0-9]*.x86_64.rpm | grep -E '^(kwin-libs|qt6-qtbase)' | tee "$out/pins.txt"
[ "$(wc -l <"$out/pins.txt")" -eq 2 ] || { echo "build-rpm: the KWin or Qt pin is missing" >&2; exit 1; }

# Errors fail the build; warnings are listed in the log.
cfg=""; [ -f "$src/rpm/rpmlint.toml" ] && cfg="-r $src/rpm/rpmlint.toml"
rc=0
# shellcheck disable=SC2086
rpmlint $cfg "$out"/tick-tock-[0-9]*.x86_64.rpm >"$out/rpmlint.txt" 2>&1 || rc=$?
cat "$out/rpmlint.txt"
exit "$rc"
