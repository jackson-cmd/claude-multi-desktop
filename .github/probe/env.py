"""Look for CLAUDE_CONFIG_DIR in a running process's memory (Chromium overwrites /proc/PID/environ with its title)."""
import re, sys
for pid in sys.argv[1:]:
    found = set()
    with open(f"/proc/{pid}/maps") as maps, open(f"/proc/{pid}/mem", "rb", 0) as mem:
        for line in maps:
            m = re.match(r"([0-9a-f]+)-([0-9a-f]+) rw", line)
            if not m or "[v" in line: continue
            a, b = int(m[1], 16), int(m[2], 16)
            if b - a > 1 << 28: continue
            try: mem.seek(a); data = mem.read(b - a)
            except (OSError, ValueError, OverflowError): continue
            found |= {x.decode() for x in re.findall(rb"CLAUDE_CONFIG_DIR=[\x21-\x7e]{1,80}", data)}
    print(pid, sorted(found) or "not set")
