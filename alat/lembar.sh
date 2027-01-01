#!/bin/bash
# lembar.sh folder keluaran : gabungkan tangkapan layar jadi lembar kontak
rm -f $2_*.jpg; cd $1; montage -label '%t' *.jpg -tile ${K:-4}x${B:-6} -geometry 470x264+3+2 $2_%d.jpg; ls $2_*
