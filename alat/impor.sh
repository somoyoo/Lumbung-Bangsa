#!/bin/bash
# impor proyek tanpa layar, tampilkan galat saja
G=${GODOT:-/tmp/claude-0/s/323022667348/scratchpad/gd/Godot_v4.4.1-stable_linux.x86_64}
cd "$(dirname "$0")/../game" && $G --headless --path . --import 2>&1 | grep -E "ERROR|WARNING|at:|Error" | sort | uniq -c | sort -rn | head -${1:-30}
