"""Set read access for the unprivileged setup process without changing secrets."""
import os
from pathlib import Path
import stat

root = Path(__file__).resolve().parent.parent / "assets"
files = {".gitkeep", "admin.rb", "admin.sh", "health.sh", "redis.sh", "start.sh"}
if root.is_symlink() or {p.name for p in root.iterdir()} != files:
    raise SystemExit("Review the changed list of packaged assets")
for name in sorted(files):
    path = root / name
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    try:
        s = os.fstat(fd)
        if not stat.S_ISREG(s.st_mode) or s.st_nlink != 1:
            raise SystemExit("Unexpected asset file type")
        if stat.S_IMODE(s.st_mode) != 0o644:
            os.fchmod(fd, 0o644)
    finally:
        os.close(fd)
root.chmod(0o755)
