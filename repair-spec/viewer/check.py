"""Verify the proposed F3D dependency build from previously reviewed local archives."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import tempfile

root = Path(__file__).resolve().parent
cache = Path(sys.argv[1]).resolve()
pins = json.loads((root / "inputs.json").read_text())
image = (root / "emsdk.sha").read_text().strip()
if not re.fullmatch(r"sha256:[a-f0-9]{64}", image):
    raise ValueError("Invalid toolchain digest")

def trusted(key):
    digest = pins[key]["sha256"]
    if not re.fullmatch("[a-f0-9]{64}", digest):
        raise ValueError("Invalid digest")
    f = cache / digest
    if f.is_symlink() or not f.is_file() or f.stat().st_size > 150_000_000:
        raise ValueError("Bad archive")
    if hashlib.sha256(f.read_bytes()).hexdigest() != digest:
        raise ValueError("Wrong archive")
    return f

def check_source_pair():
    with tarfile.open(trusted("f3d-src"), "r|gz") as archive:
        for item in archive:
            if item.name != "f3d-4.0.1/.github/workflows/versions.json":
                continue
            if not item.isfile() or item.size > 32_768:
                raise ValueError("Invalid F3D build manifest")
            commit = json.loads(archive.extractfile(item).read())["vtk_commit_sha"]
            if (not re.fullmatch(r"[a-f0-9]{40}", commit)
                    or not pins["vtk-src"]["source"].endswith("/" + commit)):
                raise ValueError("F3D and VTK source mismatch")
            with tarfile.open(trusted("vtk-src"), "r|gz") as vtk:
                entry = vtk.next()
                if not entry or entry.name.rstrip("/") != "VTK-" + commit:
                    raise ValueError("Unexpected VTK archive root")
            return
        raise ValueError("Missing F3D build manifest")

def stage(folder, dest):
    with tarfile.open(trusted(folder), "r|gz") as archive:
        budget = 160_000_000
        for item in archive:
            if not item.isfile():
                continue
            name = item.name.partition("/")[2]
            if folder == "expat" and not name.startswith("expat/"):
                continue
            path = dest / name
            budget -= item.size
            if not name or not path.resolve().is_relative_to(dest) or budget < 0:
                raise ValueError("Refusing archive member")
            path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
            with path.open("xb") as out:
                out.write(archive.extractfile(item).read())

def run(script, mounts, output=None):
    cmd = ["docker","run","--rm","-i","--pull=never","--network=none","--platform=linux/arm64",
           "--cap-drop=ALL","--security-opt=no-new-privileges","--pids-limit=400","--memory=4g",
           "--cpus=3","--entrypoint=/bin/bash"]
    for path, target in mounts:
        cmd += ["--mount", f"type=bind,source={path},target={target},readonly"]
    cmd += ["emscripten/emsdk@" + image, "-se"]
    subprocess.run(cmd, input=(root/script).read_bytes(), stdout=output, check=True)

check_source_pair()
with tempfile.TemporaryDirectory(prefix="manyfold-ports-") as tmp:
    work = Path(tmp).resolve()
    for key in ["zlib","png-source","expat","tiff"]:
        stage(key, work/key)
    (work / "check.c").write_bytes((root/"check.c").read_bytes())
    archive = work / "ports.tar"
    mounts = [(p,"/src/"+p.name) for p in work.iterdir()]
    with archive.open("xb") as out:
        run("make-ports", mounts, out)
    full = work / "ports-hdf.tar"
    with full.open("xb") as out:
        run("build-hdf", [(trusted("hdf5"), "/inputs/hdf5.tar.gz"),
                          (archive, "/inputs/ports.tar"), (root / "probe.c", "/inputs/probe.c")], out)
    run("configure-vtk", [(full, "/inputs/ports.tar"), (root / "probe.c", "/inputs/probe.c"),
                          (root / "check.c", "/inputs/check.c"), (trusted("vtk-src"), "/inputs/vtk.tar.gz")])
