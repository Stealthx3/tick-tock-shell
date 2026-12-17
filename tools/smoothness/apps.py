# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""apps.py <XDG_DATA_HOME> <n>: n launchers with real icon names, spread over the alphabet and the menu folders
(after tick-tock-home-search's measurement of 2026-12-16)."""
import glob
import os
import random
import sys

random.seed(7)
out, n = sys.argv[1] + "/applications", int(sys.argv[2])
os.makedirs(out, exist_ok=True)
icons = sorted({os.path.splitext(os.path.basename(f))[0] for f in glob.glob("/usr/share/icons/breeze/apps/48/*.svg") if not os.path.islink(f)}) or ["application-x-executable"]
random.shuffle(icons)
cats = ["Network", "Office", "AudioVideo", "Graphics", "Game", "Development", "System", "Utility", "Education"]
heads = "Audio Backup Calendar Disk Editor Font Graph Hex Image Journal Key Log Map Note Office Photo Query Record Sound Text Update Video Web Xray Yarn Zip".split()
tails = "Manager,Studio,Viewer,Tools,Center,Player,Browser,Designer Professional,Converter,Monitor".split(",")
for i in range(n):
    with open(f"{out}/org.tt.bench{i:03d}.desktop", "w") as f:
        f.write(f"[Desktop Entry]\nType=Application\nName={heads[i % 26]} {tails[(i // 26) % 10]}\nGenericName={tails[i % 10]}\nExec=true\n"
                f"Icon={icons[i % len(icons)]}\nCategories={cats[i % len(cats)]};\nStartupNotify=false\n")
