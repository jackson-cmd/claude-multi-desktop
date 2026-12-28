"""Print the CLAUDE_CONFIG_DIR a running process was started with, or "none": claude_env.py PID (as root on Linux).

On Linux it prints every value it finds, one per line: next to the real one there can be pieces of it."""
import re
import sys

pid = int(sys.argv[1])
if sys.platform == "win32":
    import psutil

    print(psutil.Process(pid).environ().get("CLAUDE_CONFIG_DIR") or "none")
else:  # Chromium writes its title over /proc/PID/environ, so look for the variable in the process's memory
    found = set()
    with open(f"/proc/{pid}/maps") as maps, open(f"/proc/{pid}/mem", "rb", 0) as mem:
        for line in maps:
            m = re.match(r"([0-9a-f]+)-([0-9a-f]+) rw", line)
            if not m or "[v" in line or int(m[2], 16) - int(m[1], 16) > 1 << 28:
                continue
            try:
                mem.seek(int(m[1], 16))
                data = mem.read(int(m[2], 16) - int(m[1], 16))
            except (OSError, ValueError, OverflowError):
                continue
            found |= {x.decode() for x in re.findall(rb"CLAUDE_CONFIG_DIR=(/[\x21-\x7e]{1,200})", data)}
    print("\n".join(sorted(found)) or "none")
