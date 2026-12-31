"""Run multiple Claude Desktop accounts at once on macOS, Windows and Linux, with Claude Code shared or separate.

This package only carries the claude-multi-desktop scripts and starts the one for this system: the bash script on
macOS and Linux, the PowerShell script on Windows.
"""
import os
import subprocess
import sys

__version__ = "0.3.0"
HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    if sys.platform == "win32":
        shell = os.path.join(os.environ["SystemRoot"], "System32", "WindowsPowerShell", "v1.0", "powershell.exe")
        script = os.path.join(HERE, "claude-multi-desktop.ps1")
        sys.exit(subprocess.call([shell, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script] + sys.argv[1:]))
    script = os.path.join(HERE, "claude-multi-desktop")
    if sys.platform == "darwin":
        os.execv("/bin/bash", ["/bin/bash", script] + sys.argv[1:])
    os.execvp("bash", ["bash", script] + sys.argv[1:])
