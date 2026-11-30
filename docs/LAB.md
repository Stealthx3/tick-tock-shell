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

## The lab display (what virt-manager shows)

Debian's cloud kernel has no graphics driver, so the VM's screen could only show a text console. `scripts/provision.sh` therefore installs Debian's standard kernel (virtio-gpu) as the boot default. After a reboot, tty1 runs a sway session on the VM's screen (`/usr/local/bin/tick-tock-lab-display`, started from `/etc/profile.d/zy-tick-tock-lab-display.sh`) with a terminal showing the live log of every lab command (Ctrl-C for a shell). Open it with `scripts/lab.sh view`, or double-click lab-tick-tock-main in virt-manager. If the display cannot start, tty1 falls back to the text feed; `/tmp/tick-tock-lab-display.log` in the guest says why.

**Nested test sessions as windows: not yet.** `scripts/in-container.sh` can hand the display's socket to a container (`TICKTOCK_LAB_WINDOWS=1`), and `scripts/nested-session.sh` and the end-to-end tests then start their nested KWin in a window there. KWin 6.8 refuses to: nested on Wayland it needs `wp_single_pixel_buffer_manager_v1` (missing in Debian's KWin 6.3, hence sway) and GPU compositing; nested on X11 it needs DRI3. The VM has no 3D, so tests stay headless by default.

Giving the VM 3D (virgl on the host's NVIDIA card) was tried on 2026-11-30: QEMU's EGL failed to initialise (`eglInitialize failed: EGL_NOT_INITIALIZED`, `render node init failed`) and the VM did not start, so the setting was reverted. The likely cause is that libvirt gives QEMU a private `/dev` holding only the render node, while NVIDIA's EGL also needs `/dev/nvidiactl`, `/dev/nvidia0` and `/dev/nvidia-modeset`. Fixing it means adding those to `cgroup_device_acl` in the host's `/etc/libvirt/qemu.conf` (or setting `namespaces = []`) and restarting libvirtd: a host change for the maintainer to make. Then: `virt-xml lab-tick-tock-main --edit --video model.type=virtio,model.acceleration.accel3d=yes` and `--edit --graphics type=spice,listen=none,gl.enable=yes,gl.rendernode=/dev/dri/renderD128`, drop `WLR_RENDERER=pixman` from the display script, and set `TICKTOCK_LAB_WINDOWS=1`.

## The Dell lab (live test hardware)

A disposable physical machine, a Dell Latitude E5470 with Intel HD 530 graphics, is the lab for anything that needs real hardware: watching the shell live, real input (touchpad, pen, keyboard), real GPU compositing, and the Linux machine checklist. The maintainer set it up on 2026-11-30 and allows anything on it, including replacing its KDE and Plasma builds, if it helps development.

- **Reach:** the ssh_config host `ticktock-dell`, with a dedicated key on the workstation. `scripts/dell.sh push | exec | run | pull | ssh` works from any Tick-Tock checkout, the same way as `lab.sh`. Commands are logged to `~/ticktock-lab/run.log` on the Dell.
- **System:** Ubuntu 26.10, Plasma 6.7.5 (the "previous" release in `supported-plasma.conf`), Qt 6.11. Build dependencies come from `ci/install-deps.sh ubuntu plasma`. Passwordless sudo is on.
- **Builds are native,** in `build-dell/` of a project (git-ignored). The integration build from `main` lives in `~/src/tick-tock-shell-main` and is installed in `/usr`, so "Tick-Tock" is a session at the Dell's login screen.
- **Shared:** every thread uses the same machine, and the maintainer may be using its screen. Don't log out the maintainer's session or reinstall the session package without asking the integration session.

The VM guest stays in use for the Arch (Plasma 6.8) and Ubuntu 26.04 (Plasma 6.6 LTS) containers.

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
- File drag and drop in the containers: with every URL drag, Qt offers a document-portal file transfer (`application/vnd.portal.filetransfer`). The receiving Qt app then reads `text/uri-list` only through the portal, with no fallback. The containers have no `/dev/fuse`, so the receiver gets no URLs at all. In tests, offer the URLs as `text/x-moz-url` (UTF-16 "URL\ntitle" pairs), which Qt Wayland turns into `text/uri-list` without the portal. Example: tick-tock-table's `tests/e2e/drag-source.cpp`.

## Log
- 2026-11-29 — Lab display (asked for by the maintainer: the work was not visible in virt-manager): standard kernel for virtio-gpu, then sway on tty1 with the live log. Nested KWin windows need 3D.
- 2026-11-30 — virgl 3D tried and reverted (QEMU EGL failed on the NVIDIA render node); see "The lab display".
- 2026-11-29 — doctor OK; lab-tick-tock-main created on lab-base-debian13 (first SSH took longer than lab.sh's 120 s while cloud-init updated packages; a second `up` found it). Snapshot `clean`. Provisioned with Debian's Plasma 6.3 and the three podman images.
