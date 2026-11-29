# Lab — tick-tock
_Standard: VM-LAB-STANDARD v1.2 · Created 2026-11-29_

## Host (from lab.sh doctor)
- `lab.sh doctor`: OK (virt-install with cloud-init, virt-manager, KVM, LXC driver all present).
- Network: default (NAT) · Pool: VMDisks (a data drive; never libvirt's default pool, VM-LAB-STANDARD §4).
- Host meets the requirements. Other projects' guests may be running; the maintainer approved running this one as a fourth guest (2026-11-29).
- Real host details, if ever needed, go in git-ignored `docs/LAB.local.md` (PII-REDACTION-STANDARD §6).

## Guest decision (§2)
| Role | Kind | Rule | "Yes" answers | Note |
|---|---|---|---|---|
| main | vm | 2 | Q2, Q3, Q7, Q8 | a real Plasma (Debian's 6.3) for the session check, rootless podman containers for in-range Plasma, nested kwin_wayland; snapshots keep it clean |

## Guests (watch in virt-manager → QEMU/KVM)
| Guest | Kind | Base | vCPU/RAM | Purpose | Snapshots |
|---|---|---|---|---|---|
| lab-tick-tock-main | vm | lab-base-debian13 | 6 / 8 GB, 40 GB disk | builds and tests for all eleven Tick-Tock projects | clean, provisioned |

All eleven projects share this guest: each project's `lab.env` names the same guest (`LAB_PROJECT=tick-tock`) with its own `LAB_DEST=/home/lab/src/<project>`, so the integration build sees every checkout side by side.

## Provisioning
- `scripts/provision.sh` (in tick-tock-shell): podman (rootless, with linger and cgroupfs), git, rsync, shellcheck, reuse, and Debian's own `kwin-wayland` and `plasma-workspace` (Plasma 6.3: outside the supported range, so the session must refuse it). Then it builds three images from `ci/containers/Containerfile` with `ci/install-deps.sh`, the same script CI uses:

| Image | Base | Profile | Plasma |
|---|---|---|---|
| `ticktock-dev:arch-plasma-free` | archlinux:latest | plasma-free | none (the layer check) |
| `ticktock-dev:arch-plasma` | archlinux:latest | plasma | current release (6.8.3 on 2026-11-29) |
| `ticktock-dev:ubuntu-plasma` | ubuntu:26.04 | plasma | 6.6 LTS (6.6.7) |

## Commands
- Sync a project: `scripts/lab.sh push` in that project (or `scripts/lab.sh run '<cmd>'`, which pushes first).
- In a container: `scripts/lab.sh run 'scripts/in-container.sh <image> <project> <command...>'`; every checkout is mounted at `/src`, builds go in the git-ignored `build-lab/` of a project, so a later push does not delete them.
- Integration build without Plasma: `scripts/lab.sh run 'scripts/in-container.sh arch-plasma-free tick-tock-shell sh -c "cmake -S . -B build-lab/free -G Ninja -DBUILD_TESTING=ON -DTICKTOCK_BUILD_HOST=OFF -DTICKTOCK_LOCAL_SOURCES=/src && cmake --build build-lab/free && ctest --test-dir build-lab/free"'`
- With Plasma: the same with `arch-plasma` or `ubuntu-plasma`, `build-lab/arch` or `build-lab/ubuntu`, and without `-DTICKTOCK_BUILD_HOST=OFF`.
- Out-of-range check on Debian's Plasma 6.3: `scripts/lab.sh exec 'sh build-lab/... /tick-tock-session --check'` (see the log).
- Watch: `scripts/lab.sh view`.

## Host exceptions
- None. Only `scripts/lab.sh` (which runs outside the command sandbox, since the sandbox blocks SSH to the guest) and tooling that executes no project code (`pii-scan.mjs`, `progress.mjs`, `phone-alerts.mjs`) run on the host.

## Quirks
- `lab.sh` needs `SSH_AUTH_SOCK=` (empty) in Claude Code sessions: the desktop's SSH agent refuses to sign for them, and the key file itself works.
- Rootless podman over SSH needs `loginctl enable-linger` and `cgroup_manager = "cgroupfs"` (both set by `provision.sh`).
- `kwin_wayland` carries the CAP_SYS_NICE file capability; containers must add it (`--cap-add SYS_NICE`, in `in-container.sh` and CI) or exec fails with "Operation not permitted".
- `plasmashell --version` needs a display: it hangs (Debian 6.3) or crashes (Ubuntu 26.04) without one. The session script reads plasmashell's version from Plasma's `wayland-sessions/plasma.desktop` instead; Ubuntu ships that file in `plasma-session-wayland`.
- The nested session needs `plasma-desktop` (the folder-view containment and the activity switcher QML the copied shell package uses) and must pass `WAYLAND_DISPLAY` to D-Bus-activated services, or kactivitymanagerd aborts.

## Log
- 2026-11-29 — doctor OK; lab-tick-tock-main created on lab-base-debian13 (first SSH took longer than lab.sh's 120 s while cloud-init updated packages; a second `up` found it). Snapshot `clean`. Provisioned with Debian's Plasma 6.3 and the three podman images.
