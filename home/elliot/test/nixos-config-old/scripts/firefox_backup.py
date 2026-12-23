#!/usr/bin/env python3
import shutil
import os
from pathlib import Path
import fnmatch

HOME = Path("/home/elliot")
SOURCE = HOME / ".mozilla"
DEST = HOME / "nixos-config/dotfiles/backups/firefox"

EXCLUDES = [
    "cache2/*",
    "startupCache/*",
    "minidumps/*",
    "crashes/*",
    "saved-telemetry-pings/*",
    "datareporting/*",
    "*.sqlite-wal",
    "*.sqlite-shm",
    "storage/default/moz-extension+++*/idb/*",
    ".parentlock",
    "lock",
    ".keep",
    "user.js"
]


def should_exclude(path):
    rel_path = str(path.relative_to(SOURCE))
    return any(fnmatch.fnmatch(rel_path, pattern) for pattern in EXCLUDES)


def copy_filtered(src: Path, dst: Path):
    if not src.exists():
        print(f"⚠ Source {src} does not exist.")
        return

    if dst.exists():
        print(f"🧹 Cleaning existing backup at {dst}")
        shutil.rmtree(dst)

    print(f"📦 Backing up {src} to {dst}")
    for root, dirs, files in os.walk(src):
        root_path = Path(root)
        rel_root = root_path.relative_to(src)
        dest_root = dst / rel_root

        for d in dirs:
            dir_path = root_path / d
            if should_exclude(dir_path):
                dirs.remove(d)

        for file in files:
            file_path = root_path / file
            if should_exclude(file_path) or not file_path.exists():
                continue

            dest_file_path = dest_root / file
            dest_file_path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(file_path, dest_file_path)
            print(f"✅ {file_path.relative_to(src)}")


if __name__ == "__main__":
    copy_filtered(SOURCE, DEST)
