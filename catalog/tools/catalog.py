#!/usr/bin/env python3
"""Compatibility entry point for the Mix catalog tools.

All catalog builds are deterministic plain JSON. A reviewed Git commit binds the
indexes and objects; no signing key or external service is involved.
"""

import subprocess
import sys
from pathlib import Path

COMMANDS = {"new", "graph", "docs", "validate", "build", "import"}


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in COMMANDS:
        print("usage: catalog.py {new|graph|docs|validate|build|import} [options]", file=sys.stderr)
        return 2

    repo = Path(__file__).resolve().parents[2]
    return subprocess.call(["mix", f"catalog.{sys.argv[1]}", *sys.argv[2:]], cwd=repo)


if __name__ == "__main__":
    raise SystemExit(main())
