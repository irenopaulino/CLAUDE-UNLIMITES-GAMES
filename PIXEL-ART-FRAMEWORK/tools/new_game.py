#!/usr/bin/env python3
"""Create an independent copy, preserving the framework and original refs."""
import argparse
import re
import shutil
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("name")
parser.add_argument("destination", type=Path)
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
dest = args.destination.resolve()
if dest.exists() or root == dest or root in dest.parents:
    parser.error("Choose a new directory outside the framework.")
name = args.name.strip()
if not name or any(c in name for c in ('"', '\\', '\n', '\r')):
    parser.error("Invalid project name.")
slug = re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_") or "game"
shutil.copytree(root, dest, ignore=shutil.ignore_patterns(".godot", ".git", "exports", "__pycache__", "*.tmp"))
p = dest / "project.godot"
p.write_text(p.read_text().replace('config/name="PIXEL ART FRAMEWORK"', f'config/name="{name}"'),encoding="utf-8")
p = dest / "examples" / "showcase.gd"
p.write_text(p.read_text().replace('Progress.new("pixel_art_framework")', f'Progress.new("{slug}")'),encoding="utf-8")
print(f"Created {dest}. Open project.godot in Godot; replace examples with your gameplay.")
