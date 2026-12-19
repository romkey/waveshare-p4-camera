#!/usr/bin/env python3
"""Check the case model and the committed STL/3MF files.

- clash_* parts must be empty: assembled parts and boards do not overlap
- hold_* parts must not be empty: the snaps catch when parts are pulled apart
- every committed STL/3MF is one watertight body sitting on z = 0
- stl/ and 3mf/ match what the OpenSCAD source produces now

Needs OpenSCAD with the Manifold backend (2024 or later) and
`pip install -r requirements.txt`. Set OPENSCAD to the command to run.
"""

import os
import re
import shlex
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
import trimesh

HERE = Path(__file__).resolve().parent
SCAD = "p4-camera-case.scad"
BUILD = HERE / ".build"
OPENSCAD = shlex.split(os.environ.get("OPENSCAD", "openscad"))


def render(part):
    """Export a part; return its mesh, or None if it is empty."""
    out = BUILD / f"{part}.stl"
    out.unlink(missing_ok=True)
    run = subprocess.run(
        [*OPENSCAD, "--backend=manifold", "-D", f'part="{part}"', "-o", f".build/{part}.stl", SCAD],
        cwd=HERE, capture_output=True, text=True, check=False,
    )
    log = run.stdout + run.stderr
    # Newer versions report this as an error, so look for it first
    if "top level object is empty" in log:
        return None
    if "WARNING" in log or "ERROR" in log:
        raise RuntimeError(log)
    if run.returncode or not out.exists():
        raise RuntimeError(log or f"exit code {run.returncode}")
    return trimesh.load(out, force="mesh")


def same(a, b):
    return np.allclose(a.bounds, b.bounds, atol=0.02) and abs(a.volume - b.volume) < 0.001 * a.volume


def check(part):
    mesh = render(part)
    if part.startswith("clash_"):
        # Faces that only touch can come out as a flat, zero-volume sheet
        touching = mesh is None or abs(mesh.volume) < 0.001
        return [] if touching else [f"parts overlap at {mesh.bounds.round(2).tolist()}"]
    if part.startswith("hold_"):
        return ["snap does not catch"] if mesh is None or mesh.volume < 0.01 else []
    if mesh is None:
        return ["part is empty"]
    # Be strict about the committed files, which are what gets printed. Some
    # OpenSCAD versions add zero-thickness folds where solids meet, so the
    # fresh render is only compared with them by size and volume.
    problems = []
    for kind in ("stl", "3mf"):
        path = HERE / kind / f"{part}.{kind}"
        if not path.exists():
            problems.append(f"{kind} is missing; run make")
            continue
        saved = trimesh.load(path, force="mesh")
        if not saved.is_watertight:
            problems.append(f"{kind} is not watertight")
        if saved.body_count != 1:
            problems.append(f"{kind} has {saved.body_count} separate bodies")
        if abs(saved.bounds[0][2]) > 0.01:
            problems.append(f"{kind} does not sit on z = 0")
        if not same(mesh, saved):
            problems.append(f"{kind} is out of date; run make")
    return problems


def main():
    BUILD.mkdir(exist_ok=True)
    source = (HERE / SCAD).read_text()
    tests = re.findall(r'part == "((?:clash|hold)_\w+)"', source)
    printable = re.search(r"^PARTS = (.+)$", (HERE / "Makefile").read_text(), re.M)[1].split()
    failed = False
    with ThreadPoolExecutor(min(4, os.cpu_count() or 1)) as pool:
        jobs = {p: pool.submit(check, p) for p in printable + tests}
        for part, job in jobs.items():
            try:
                problems = job.result()
            except RuntimeError as err:
                problems = [str(err).strip()]
            failed |= bool(problems)
            print(f"{'FAIL' if problems else 'ok  '} {part}", *problems, sep="  ")
    return failed


if __name__ == "__main__":
    sys.exit(main())
