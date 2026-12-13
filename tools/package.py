"""Validate source and create a deterministic Forever runtime ZIP.

Adapted from Brandon Henness's GPL-3.0 Questie Zone Completion tooling.
BigWigs output and local archives use the same explicit runtime allowlist.
"""

from __future__ import annotations

import argparse
import hashlib
import re
import stat
import subprocess
import zipfile
from pathlib import Path, PurePosixPath

ADDON = "OpenMapExploration"
TOC = f"{ADDON}.toc"
INTERFACE = "16001"
RUNTIME = ["OpenMapShade.lua", "OpenMapAdapter.lua", "OpenMapMenu.lua", "Core.lua"]
SEMVER = re.compile(r"v?(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(?:-(alpha|beta)\.([1-9][0-9]*))?\Z")


def release_type(version: str) -> str:
    match = SEMVER.fullmatch(version)
    if not match:
        raise ValueError("Use vMAJOR.MINOR.PATCH, optionally -alpha.N or -beta.N")
    return match.group(4) or "release"


def validate_tag_source(root: Path, tag: str, expected_sha: str = "") -> None:
    release_type(tag)
    if not tag.startswith("v"):
        raise ValueError("Release tags must start with v")
    def git(*arguments: str) -> str:
        return subprocess.check_output(["git", "-C", str(root), *arguments], text=True).strip()
    head = git("rev-parse", "HEAD")
    if git("rev-parse", f"refs/tags/{tag}^{{commit}}") != head or (expected_sha and expected_sha != head):
        raise ValueError("Release tag and workflow SHA must identify the checked-out source")
    if git("diff", "--name-only", "HEAD"):
        raise ValueError("Release source has tracked modifications")


def read_manifest(root: Path) -> tuple[dict[str, str], list[str]]:
    metadata: dict[str, str] = {}
    files: list[str] = []
    for line in (root / TOC).read_text(encoding="utf-8-sig").splitlines():
        if line.startswith("##"):
            key, sep, value = line[2:].partition(":")
            if sep:
                key = key.strip()
                if key in metadata:
                    raise ValueError(f"Duplicate TOC field: {key}")
                metadata[key] = value.strip()
        elif line.strip() and not line.lstrip().startswith("#"):
            name = line.strip().replace("\\", "/")
            path = PurePosixPath(name)
            if path.is_absolute() or ".." in path.parts or ":" in name or path.suffix != ".lua" or path.as_posix() != name:
                raise ValueError(f"Unsafe or unsupported TOC path: {name}")
            if name in files:
                raise ValueError(f"Duplicate TOC entry: {name}")
            files.append(name)
    return metadata, files


def validate_source(root: Path) -> list[str]:
    metadata, files = read_manifest(root)
    if metadata.get("Interface") != INTERFACE:
        raise ValueError(f"Expected Forever Interface {INTERFACE}; reconfirm in client before publication")
    if metadata.get("Title") != "OpenMap Exploration":
        raise ValueError("Manifest title must be OpenMap Exploration")
    release_type(metadata.get("Version", ""))
    required = {part.strip() for key in ("Dependencies", "RequiredDeps")
                for part in metadata.get(key, "").split(",") if part.strip()}
    if required != {"OpenMap"} or metadata.get("OptionalDeps"):
        raise ValueError("OpenMap must be the sole required dependency")
    if metadata.get("SavedVariables") != "OpenMapExplorationDB" or metadata.get("SavedVariablesPerCharacter"):
        raise ValueError("Expected dedicated OpenMapExplorationDB SavedVariables")
    if files != RUNTIME:
        raise ValueError("Expected OpenMapShade.lua, OpenMapAdapter.lua, OpenMapMenu.lua and Core.lua in that order")
    allowed = sorted([TOC, "LICENSE", *files])
    for name in allowed:
        path = root / name
        if path.is_symlink() or not path.is_file() or not path.resolve().is_relative_to(root.resolve()):
            raise ValueError(f"Missing, linked, or out-of-tree runtime file: {name}")
        if not path.read_bytes():
            raise ValueError(f"Empty runtime file: {name}")
    return allowed


def runtime_bytes(root: Path, name: str, version: str | None = None) -> bytes:
    data = (root / name).read_bytes().replace(b"\r\n", b"\n")
    if name == TOC and version:
        release_type(version)
        data = re.sub(rb"(?m)^## Version:.*$", f"## Version: {version.removeprefix('v')}".encode(), data)
    return data


def validate_zip(archive: Path, root: Path, version: str | None = None, *, stamp_version: bool = False) -> dict[str, bytes]:
    expected = {f"{ADDON}/{name}": name for name in validate_source(root)}
    contents: dict[str, bytes] = {}
    with zipfile.ZipFile(archive) as zipped:
        for item in zipped.infolist():
            if item.is_dir():
                if item.filename != f"{ADDON}/":
                    raise ValueError(f"Unexpected archive directory: {item.filename}")
                continue
            if item.filename in contents or item.filename not in expected:
                raise ValueError(f"Duplicate or unexpected archive entry: {item.filename}")
            if stat.S_ISLNK(item.external_attr >> 16) or item.file_size > 2 * 1024 * 1024:
                raise ValueError(f"Invalid archive file: {item.filename}")
            data = zipped.read(item).replace(b"\r\n", b"\n")
            source = runtime_bytes(root, expected[item.filename], version)
            # BigWigs may leave a literal source version on a prerelease tag.
            # Stamping is allowed only for normalization, never final validation.
            if expected[item.filename] == TOC and version and stamp_version:
                data = re.sub(rb"(?m)^## Version:.*$", f"## Version: {version.removeprefix('v')}".encode(), data)
            if data != source:
                raise ValueError(f"Packaged content differs from validated source: {item.filename}")
            contents[item.filename] = data
    if set(contents) != set(expected):
        raise ValueError(f"Missing archive entries: {sorted(set(expected) - set(contents))}")
    return contents


def write_zip(output: Path, contents: dict[str, bytes]) -> str:
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zipped:
        for name, data in sorted(contents.items()):
            item = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = 0o100644 << 16
            item.compress_type = zipfile.ZIP_DEFLATED
            zipped.writestr(item, data, compresslevel=9)
    digest = hashlib.sha256(output.read_bytes()).hexdigest()
    output.with_suffix(".zip.sha256").write_bytes(f"{digest}  {output.name}\n".encode("ascii"))
    return digest


def build(root: Path, output: Path, version: str | None = None, source_zip: Path | None = None) -> str:
    files = validate_source(root)
    if version:
        release_type(version)
    contents = validate_zip(source_zip, root, version, stamp_version=True) if source_zip else {
        f"{ADDON}/{name}": runtime_bytes(root, name, version) for name in files
    }
    digest = write_zip(output, contents)
    validate_zip(output, root, version)
    return digest


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--version", help="Release tag; replaces packaged manifest version")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--from-zip", type=Path, help="Validate and normalize a BigWigs-built ZIP")
    parser.add_argument("--verify-tag", help="Require tag to identify checked-out unmodified source")
    parser.add_argument("--expected-sha", default="")
    args = parser.parse_args()
    if args.verify_tag:
        validate_tag_source(args.root, args.verify_tag, args.expected_sha)
    if args.output:
        print(f"{args.output}: sha256 {build(args.root, args.output, args.version, args.from_zip)}")
    else:
        print(f"Validated {len(validate_source(args.root))} runtime files")


if __name__ == "__main__":
    main()
