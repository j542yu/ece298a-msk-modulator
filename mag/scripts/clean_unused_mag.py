#!/usr/bin/env python3
"""
clean_unused_mag.py - find (and optionally remove) Magic .mag files that are
not reachable from the top-level cell.

Put this in mag/scripts/ and run it from anywhere. By default it looks at the
.mag files in the parent folder (mag/), starts at tt_um_ece298a_msk_modulator.mag,
follows every `use <cellname> <instname> [path]` line recursively, and reports
which .mag files in mag/ are never reached.

Cells that are not in mag/ (e.g. sky130 standard cells / PDK cells) are noted
and skipped, never treated as errors.

Usage:
    python3 clean_unused_mag.py              # dry run: only lists files
    python3 clean_unused_mag.py --trash      # move unused files to mag/_unused_trash/
    python3 clean_unused_mag.py --delete     # permanently delete unused files
Options:
    --mag-dir DIR    folder holding the .mag files (default: parent of this script)
    --top NAME       top cell, with or without .mag (default: tt_um_ece298a_msk_modulator)
    --keep NAME      extra cell to treat as a root (repeatable), e.g. a testbench layout
    --trash-dir DIR  where --trash moves files (default: <mag-dir>/_unused_trash)
    -y, --yes        skip the confirmation prompt for --delete / --trash
    -v, --verbose    print the hierarchy as it is walked
"""

import argparse
import re
import shutil
import sys
from pathlib import Path

DEFAULT_TOP = "tt_um_ece298a_msk_modulator"
USE_RE = re.compile(r"^\s*use\s+(\S+)\s+(\S+)")


def cell_name(arg: str) -> str:
    """Strip any directory part and a trailing .mag from a cell name."""
    name = Path(arg).name
    return name[:-4] if name.endswith(".mag") else name


def subcells(mag_file: Path):
    """Return the cell names used in a .mag file, in order, without duplicates."""
    seen = []
    with open(mag_file, "r", errors="replace") as fh:
        for line in fh:
            m = USE_RE.match(line)
            if m:
                name = cell_name(m.group(1))
                if name not in seen:
                    seen.append(name)
    return seen


def walk(mag_dir: Path, roots, verbose=False):
    """Breadth-first walk of the hierarchy. Returns (reachable, external)."""
    local = {p.stem: p for p in mag_dir.glob("*.mag") if p.is_file()}
    reachable, external = set(), set()
    queue = list(roots)
    while queue:
        cell = queue.pop(0)
        if cell in reachable or cell in external:
            continue
        if cell not in local:
            external.add(cell)
            continue
        reachable.add(cell)
        children = subcells(local[cell])
        if verbose:
            print(f"  {cell}: {', '.join(children) if children else '(leaf)'}")
        queue.extend(children)
    return local, reachable, external


def main():
    script_dir = Path(__file__).resolve().parent
    ap = argparse.ArgumentParser(description="Remove .mag files not used by the top cell.")
    ap.add_argument("--mag-dir", type=Path, default=script_dir.parent)
    ap.add_argument("--top", default=DEFAULT_TOP)
    ap.add_argument("--keep", action="append", default=[])
    group = ap.add_mutually_exclusive_group()
    group.add_argument("--delete", action="store_true", help="permanently delete unused files")
    group.add_argument("--trash", action="store_true", help="move unused files to a trash folder")
    ap.add_argument("--trash-dir", type=Path)
    ap.add_argument("-y", "--yes", action="store_true")
    ap.add_argument("-v", "--verbose", action="store_true")
    args = ap.parse_args()

    mag_dir = args.mag_dir.resolve()
    top = cell_name(args.top)
    if not (mag_dir / f"{top}.mag").is_file():
        sys.exit(f"Error: top cell {top}.mag not found in {mag_dir}")

    roots = [top] + [cell_name(k) for k in args.keep]
    print(f"Magic folder: {mag_dir}")
    print(f"Root cell(s): {', '.join(roots)}")
    if args.verbose:
        print("Hierarchy:")
    local, reachable, external = walk(mag_dir, roots, args.verbose)

    unused = sorted(set(local) - reachable)
    print(f"\n{len(local)} .mag files in folder, {len(reachable)} used, {len(unused)} unused.")
    if external:
        print(f"Skipped {len(external)} cell(s) not in this folder (PDK/std cells etc.):")
        for c in sorted(external):
            print(f"    {c}")

    if not unused:
        print("\nNothing to remove.")
        return

    print("\nUnused .mag files:")
    for c in unused:
        print(f"    {local[c].name}")

    if not (args.delete or args.trash):
        print("\nDry run only. Re-run with --trash (recoverable) or --delete to remove them.")
        return

    if args.trash:
        trash = (args.trash_dir or mag_dir / "_unused_trash").resolve()
        action = f"Move {len(unused)} file(s) to {trash}"
    else:
        action = f"PERMANENTLY delete {len(unused)} file(s)"
    if not args.yes:
        reply = input(f"\n{action}? [y/N] ").strip().lower()
        if reply not in ("y", "yes"):
            print("Aborted, nothing changed.")
            return

    if args.trash:
        trash.mkdir(parents=True, exist_ok=True)
    for c in unused:
        f = local[c]
        if args.trash:
            shutil.move(str(f), str(trash / f.name))
        else:
            f.unlink()
    print(f"Done: {'moved' if args.trash else 'deleted'} {len(unused)} file(s).")


if __name__ == "__main__":
    main()
