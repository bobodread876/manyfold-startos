"""Verify an existing context or assemble one from hash-pinned inputs."""
from pathlib import Path
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile


def digest(path):
    with path.open("rb") as source:
        h = hashlib.sha256()
        for block in iter(lambda: source.read(1024 * 1024), b""):
            h.update(block)
        return h.hexdigest()


def read_manifest(spec):
    source = (spec / "context.json").read_bytes()
    entries = json.loads(source)
    for filename, sha in entries.items():
        path = Path(filename)
        if (path.is_absolute() or len(path.parts) < 2 or ".." in path.parts
                or str(path) != filename or path.parts[0] not in {"browser", "x86_64", "aarch64"}
                or not re.fullmatch("[a-f0-9]{64}", sha)):
            raise ValueError("Invalid build input")
    return entries


def stage(cache, dest):
    if dest.is_symlink() or dest.exists():
        raise ValueError("Existing build context left intact")
    spec = Path(__file__).resolve().parent
    entries = read_manifest(spec)
    with tempfile.TemporaryDirectory(dir=dest.parent) as temp:
        root = Path(temp) / "repair"
        for name, expected in entries.items():
            src = cache / expected
            if (src.is_symlink() or not src.is_file() or src.stat().st_size > 120_000_000
                    or digest(src) != expected):
                raise ValueError(f"Missing or unverified input for {name}")
            target = root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            with src.open("rb") as inp, target.open("xb") as out:
                shutil.copyfileobj(inp, out)
            if digest(target) != expected:
                raise ValueError("Cache changed during copy")
        verify(root)
        root.rename(dest)


def verify(root):
    spec = Path(__file__).resolve().parent
    entries = read_manifest(spec)
    seen = set()
    if not root.is_dir() or root.is_symlink():
        raise ValueError("Supply the verified repair context")
    for path in root.rglob("*"):
        name = path.relative_to(root).as_posix()
        if path.is_symlink():
            raise ValueError("Symlink in build context")
        if path.is_dir():
            continue
        if name not in entries or not path.is_file() or digest(path) != entries[name]:
            raise ValueError(f"Unverified input {name}")
        seen.add(name)
    if seen != set(entries):
        raise ValueError("Incomplete build context")


import concurrent.futures
import re
import time
import urllib.request
import zipfile


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        raise ValueError("Unexpected redirect for pinned dependency")


def source(name):
    p = Path(name)
    if not re.fullmatch(r'[a-zA-Z0-9_.+-]+', p.name):
        raise ValueError("Bad archive name")
    if p.suffix == '.apk' and p.parts[0] in ('aarch64', 'x86_64'):
        return 'https://dl-cdn.alpinelinux.org/alpine/v3.24/main/' + p.parts[0] + '/' + p.name
    if p.suffix == '.gem':
        return 'https://rubygems.org/gems/' + p.name
    raise ValueError("Input missing from verified local distribution")


def fetch(item):
    name, h, dest = item
    url = source(name)
    client = urllib.request.build_opener(NoRedirect())
    for attempt in range(3):
        try:
            with client.open(url, timeout=90) as r:
                if r.status != 200 or r.url != url:
                    raise ValueError("Unexpected source")
                data = r.read(120_000_001)
            break
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2 ** attempt)
    if len(data) > 120_000_000 or hashlib.sha256(data).hexdigest() != h:
        raise ValueError(f"Invalid archive for {name}")
    with dest.open("xb") as f:
        f.write(data)


def prepare(output, mirror):
    spec = Path(__file__).resolve().parent
    if output.exists() or output.is_symlink():
        verify(output)
        return
    records = read_manifest(spec)
    archives = json.loads((spec / 'archives.json').read_bytes())
    with tempfile.TemporaryDirectory(dir=output.parent) as scratch:
        cache = Path(scratch)
        for n, expected in archives.items():
            if not re.fullmatch('[a-z]+[.]zip', n):
                raise ValueError("Invalid archive name")
            src = spec / 'built' / n
            if src.is_symlink() or digest(src) != expected:
                raise ValueError("Archive mismatch")
            with zipfile.ZipFile(src) as z:
                for member in z.infolist():
                    h = records[member.filename]
                    if member.file_size > 120_000_000:
                        raise ValueError("Oversize input")
                    with z.open(member) as inp, (cache / h).open("xb") as out:
                        shutil.copyfileobj(inp, out)
                    if digest(cache / h) != h:
                        raise ValueError("Component mismatch")
        jobs = {}
        for name, h in records.items():
            target = cache / h
            src = spec / name
            if target.exists() or h in jobs:
                continue
            if src.is_file() and not src.is_symlink() and digest(src) == h:
                shutil.copyfile(src, target)
                continue
            source(name)
            if mirror:
                cached = mirror / h
                if cached.is_symlink() or not cached.is_file() or digest(cached) != h:
                    raise ValueError(f"Missing verified offline input {name}")
                shutil.copyfile(cached, target)
            else:
                jobs[h] = (name, h, target)
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            list(pool.map(fetch, jobs.values()))
        stage(cache, output)


if __name__ == "__main__":
    os.umask(0o077)
    dest = Path(__file__).resolve().parent.parent / "repair"
    if sys.argv[1:] == ["--check"]:
        verify(dest)
    elif sys.argv[1:] == ["--prepare"]:
        prepare(dest, None)
    elif len(sys.argv) == 3 and sys.argv[1] == "--offline":
        prepare(dest, Path(sys.argv[2]).resolve(strict=True))
    elif len(sys.argv) == 2:
        stage(Path(sys.argv[1]).resolve(strict=True), dest)
    else:
        raise SystemExit("Use --check or provide a verified artifact directory")
