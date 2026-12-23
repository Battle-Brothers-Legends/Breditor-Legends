#!/usr/bin/env python3
"""
Builds Breditor (Legends) the way Legends' build_legends_mod.py builds Legends:
zips the mod into the Battle Brothers data folder. The mod has no brushes, so there is nothing to pack.

usage: python build_mod.py [bb_dir] [--no-copy]
Settings can also go in .build_config.py next to this script (BB_DIR, BUILD_DIR).
"""

import argparse
import json
import os
import platform
import re
import shutil
import sys
import time
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent

# what goes into the archive, folder in the repository -> folder in the archive
SOURCES = [
	("gfx", "gfx"),
	("scripts", "scripts"),
	("ui", "ui"),
]

# single files at the repository root that go into the archive
ROOT_FILES = []

# files that never belong in the archive
SKIP_NAMES = {"Thumbs.db", "desktop.ini", ".DS_Store"}

ZIP_PREFIX = "mod_legends_breditor"


class BuildError(Exception):
	pass


def load_config():
	config = {"BB_DIR": None, "BUILD_DIR": "./build"}
	path = ROOT / ".build_config.py"
	if path.exists():
		values = {}
		exec(path.read_text(), values)
		config.update({k: v for k, v in values.items() if k in config})
	return config


def default_bb_dir():
	if platform.system() == "Windows":
		for candidate in (r"C:\Steam\steamapps\common\Battle Brothers\data", r"C:\Program Files (x86)\Steam\steamapps\common\Battle Brothers\data"):
			if os.path.isdir(candidate):
				return candidate
		return r"C:\Program Files (x86)\Steam\steamapps\common\Battle Brothers\data"
	return os.path.expanduser("~/.local/share/Steam/steamapps/common/Battle Brothers/data")


def scan_files(directory):
	"""(path inside directory, Path) of every file under directory, sorted"""
	found = []
	for dirpath, dirnames, filenames in os.walk(directory):
		dirnames.sort()
		for name in filenames:
			if name in SKIP_NAMES:
				continue
			full = Path(dirpath) / name
			found.append((full.relative_to(directory).as_posix(), full))
	found.sort()
	return found


def read_version():
	"""the version is set on the ::Breditor table in mod_breditor.nut"""
	text = (ROOT / "scripts" / "!mods_preload" / "mod_breditor.nut").read_text(encoding="utf-8")
	version = re.search(r'Version\s*=\s*"([^"]+)"', text)
	if version is None:
		raise BuildError("could not read the Version from mod_breditor.nut")
	return ZIP_PREFIX, version.group(1)


class BreditorBuilder:
	def __init__(self, bb_dir=None, build_dir=None):
		config = load_config()
		self.bb_dir = Path(bb_dir or config["BB_DIR"] or default_bb_dir())
		self.build_dir = (ROOT / (build_dir or config["BUILD_DIR"])).resolve()
		self.mod_id, self.version = read_version()

		print(f"Battle Brothers directory: {self.bb_dir}")
		print(f"Build directory: {self.build_dir}")
		print(f"Building {self.mod_id} {self.version}")

	def collect_files(self):
		files = {}
		for src_name, arc_dir in SOURCES:
			for rel_path, path in scan_files(ROOT / src_name):
				files[f"{arc_dir}/{rel_path}"] = path
		for name in ROOT_FILES:
			if (ROOT / name).exists():
				files[name] = ROOT / name
		return files

	def create_zip(self):
		zip_name = f"{ZIP_PREFIX}_{self.version}.zip"
		self.build_dir.mkdir(parents=True, exist_ok=True)
		zip_path = self.build_dir / zip_name
		files = self.collect_files()

		with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
			for arc_name in sorted(files):
				zf.write(files[arc_name], arc_name)
		print(f"Wrote {len(files)} files to {zip_name}")
		return zip_path

	def install(self, zip_path):
		if not self.bb_dir.is_dir():
			raise BuildError(f"{self.bb_dir} does not exist, pass the data folder or set BB_DIR in .build_config.py")
		shutil.copy2(zip_path, self.bb_dir / zip_path.name)
		print(f"Copied {zip_path.name} to {self.bb_dir}")

		others = [p.name for p in self.bb_dir.glob(f"{ZIP_PREFIX}*.zip") if p.name != zip_path.name]
		if others:
			print(f"Warning: other versions are also in the data folder: {', '.join(sorted(others))}")

	def build(self, copy=True):
		start = time.time()
		zip_path = self.create_zip()
		if copy:
			self.install(zip_path)

		print(f"Build completed in {time.time() - start:.1f}s")


def main():
	parser = argparse.ArgumentParser(description="Build Breditor (Legends)")
	parser.add_argument("bb_dir", nargs="?", help="Battle Brothers data folder (default: from .build_config.py or auto-detect)")
	parser.add_argument("--build-dir", help="where the archive is written (default: ./build)")
	parser.add_argument("--no-copy", action="store_true", help="only write the archive to the build folder")
	args = parser.parse_args()

	try:
		BreditorBuilder(args.bb_dir, args.build_dir).build(not args.no_copy)
	except BuildError as e:
		print(f"Build failed: {e}")
		sys.exit(1)


if __name__ == "__main__":
	main()
