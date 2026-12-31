#!/usr/bin/env python3
"""Build the Debian package of a release into OUT (default dist/): claude-multi-desktop_VERSION_all.deb.

The package installs the script as /usr/bin/claude-multi-desktop, for Ubuntu and Debian with Claude Desktop from
Anthropic's package. It depends on python3, which the script uses on Linux. A .deb is an ar archive of three files; they
are written here by hand, so the macOS runner that builds a release needs no dpkg. tests/test_deb.sh installs the result.

Usage: python3 packaging/build_deb.py [OUT]
"""
import gzip
import io
import pathlib
import re
import sys
import tarfile
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "claude-multi-desktop"
NAME = "claude-multi-desktop"
DESCRIPTION = """Run several Claude Desktop accounts at the same time
 Each account opens in its own window with its own sign-in and its own entry
 in the applications menu. Claude Code is shared between the accounts, or kept
 separate for the accounts you choose. It needs Claude Desktop from Anthropic's
 package and never modifies it.
 .
 Start with: claude-multi-desktop add Work
 .
 Unofficial; not affiliated with Anthropic."""


def tar_gz(files, mtime):
    """files: [(path inside the package, bytes, mode)]. Folders are added once each, before what they hold."""
    raw = io.BytesIO()
    with gzip.GzipFile(fileobj=raw, mode="wb", mtime=0) as zipped, tarfile.open(fileobj=zipped, mode="w", format=tarfile.GNU_FORMAT) as tar:
        made = set()

        def add(path, data=None, mode=0o755):
            info = tarfile.TarInfo(path)
            info.mtime, info.mode, info.uname, info.gname = mtime, mode, "root", "root"
            if data is None:
                info.type = tarfile.DIRTYPE
                tar.addfile(info)
            else:
                info.size = len(data)
                tar.addfile(info, io.BytesIO(data))

        add("./")
        for path, data, mode in files:
            parts = path.split("/")[:-1]
            for i in range(1, len(parts) + 1):
                folder = "./" + "/".join(parts[:i]) + "/"
                if folder not in made:
                    made.add(folder)
                    add(folder)
            add("./" + path, data, mode)
    return raw.getvalue()


def ar(members, mtime):
    out = io.BytesIO()
    out.write(b"!<arch>\n")
    for name, data in members:
        out.write(f"{name:<16}{mtime:<12}{0:<6}{0:<6}{'100644':<8}{len(data):<10}`\n".encode("ascii"))
        out.write(data)
        if len(data) % 2:
            out.write(b"\n")
    return out.getvalue()


def main():
    out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "dist")
    out.mkdir(parents=True, exist_ok=True)
    script = SCRIPT.read_bytes()
    version = re.search(rb'^VERSION="(.*)"$', script, re.M).group(1).decode()
    mtime = int(time.time())
    data = [
        ("usr/bin/" + NAME, script, 0o755),
        (f"usr/share/doc/{NAME}/copyright", (ROOT / "LICENSE").read_bytes(), 0o644),
    ]
    control = f"""Package: {NAME}
Version: {version}
Architecture: all
Maintainer: claude-multi-desktop maintainers <59384665+jackson-cmd@users.noreply.github.com>
Installed-Size: {sum(len(d) for _, d, _ in data) // 1024 + 1}
Depends: python3
Section: utils
Priority: optional
Homepage: https://github.com/jackson-cmd/claude-multi-desktop
Description: {DESCRIPTION}
"""
    deb = out / f"{NAME}_{version}_all.deb"
    deb.write_bytes(ar([
        ("debian-binary", b"2.0\n"),
        ("control.tar.gz", tar_gz([("control", control.encode(), 0o644)], mtime)),
        ("data.tar.gz", tar_gz(data, mtime)),
    ], mtime))
    print(deb)


if __name__ == "__main__":
    main()
