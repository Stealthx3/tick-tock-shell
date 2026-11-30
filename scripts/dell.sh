#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# dell.sh: the Dell lab, a disposable physical machine with Intel graphics
# that runs Tick-Tock as its real session (docs/LAB.md, "The Dell lab").
# Reached over SSH as $TICKTOCK_DELL (default: the ssh_config host
# "ticktock-dell"). Use it from any Tick-Tock checkout, like lab.sh:
#   scripts/dell.sh push              copy this checkout to ~/src/<project> there
#   scripts/dell.sh exec 'CMD'        run CMD in ~/src/<project> there
#   scripts/dell.sh run 'CMD'         push, then exec
#   scripts/dell.sh pull PATH DIR     copy PATH (on the Dell) into DIR here
#   scripts/dell.sh ssh               a shell there
# Native builds: Ubuntu with Plasma from the distribution, the Tick-Tock
# session installed in /usr. Every command is logged to ~/ticktock-lab/run.log
# on the Dell. It is shared by every thread; keep builds in build-dell/.
set -euo pipefail
host="${TICKTOCK_DELL:-ticktock-dell}"
root="$(git rev-parse --show-toplevel)"
project="$(basename "$root")"
dest="src/$project"
ssh_dell() { SSH_AUTH_SOCK= ssh -o BatchMode=yes -o ConnectTimeout=10 "$host" "$@"; }

push() {
    ssh_dell "mkdir -p '$dest'"
    SSH_AUTH_SOCK= rsync -az --delete --exclude .git --filter=':- .gitignore' \
        -e "ssh -o BatchMode=yes" "$root/" "$host:$dest/"
}
run_there() {
    # Logged like lab.sh's live log; the exit status is the command's.
    ssh_dell "mkdir -p ~/ticktock-lab; cd '$dest' && { echo \"== \$(date +%T) $project: \$*\"; } >>~/ticktock-lab/run.log; ( $1 ) 2>&1 | tee -a ~/ticktock-lab/run.log; exit \${PIPESTATUS[0]}"
}

cmd="${1:-}"; shift || true
case "$cmd" in
    push) push ;;
    exec) run_there "${*:?command}" ;;
    run)  push; run_there "${*:?command}" ;;
    pull) mkdir -p "${2:?local dir}"; SSH_AUTH_SOCK= rsync -az -e "ssh -o BatchMode=yes" "$host:${1:?path}" "$2/" ;;
    ssh)  SSH_AUTH_SOCK= exec ssh "$host" ;;
    *) sed -n '4,17p' "$0"; exit 2 ;;
esac
