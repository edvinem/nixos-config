#!/usr/bin/env python3
import shutil
import os
from pathlib import Path

HOME = Path("/home/elliot")
SOURCE = HOME / "nixos-config/dotfiles/firefox/"
DEST = HOME / ".mozilla/"

def apply_firefox_config(src: Path, dst: Path):
    if not src.exists():
        print(f"❌ Source {src} does not exist.")
        return

    if dst.exists():
        print(f"⚠️ {dst} already exists. Aborting to avoid overwriting current Firefox data.")
        return

    print(f"🚀 Restoring Firefox config from {src} to {dst}")
    shutil.copytree(src, dst, symlinks=True)

    # Retrieve the UID and GID of the destination directory
    stat_info = os.stat(dst)
    uid = stat_info.st_uid
    gid = stat_info.st_gid

    # Walk through the directory and set ownership
    for root, dirs, files in os.walk(dst):
        for momo in dirs:
            os.chown(os.path.join(root, momo), uid, gid)
        for momo in files:
            os.chown(os.path.join(root, momo), uid, gid)

    print("✅ Done.")

if __name__ == "__main__":
    apply_firefox_config(SOURCE, DEST)
