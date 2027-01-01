#!/bin/bash
# uji.sh layar|kepala argumen...   contoh: uji.sh layar mulai=2 sampai=2 foto=4 dir=/tmp/x
G=${GODOT:-/tmp/claude-0/s/323022667348/scratchpad/gd/Godot_v4.4.1-stable_linux.x86_64}
M=$1; shift; cd "$(dirname "$0")/../game"; export XDG_DATA_HOME=${DATA:-/tmp/uji_data_$$}; mkdir -p $XDG_DATA_HOME
for a in "$@"; do case $a in dir=*) mkdir -p "${a#dir=}";; esac; done
if [ "$M" = layar ]; then xvfb-run -a -s "-screen 0 1280x720x24" $G --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps ${FPS:-30} --resolution 1280x720 -- uji "$@"
else $G --headless --path . --audio-driver Dummy --fixed-fps ${FPS:-30} -- uji "$@"; fi 2>&1 | grep -vE "^Godot Engine|^OpenGL|^$"
