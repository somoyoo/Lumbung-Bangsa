#!/bin/bash
# uji_bagian.sh BAB "0 1 2" [argumen]  : uji tiap bagian bersamaan (maks 3), foto ke $S/b<BAB>_<bagian>
S=${S:-/tmp/claude-0/s/323022667348/scratchpad}; A=$(dirname $(realpath $0)); B=$1; L=$2; shift 2; P=()
$A/impor.sh | grep -A3 'SCRIPT\|Parse' && exit 1
n=0; for g in $L; do n=$((n+1)); [ $((n%4)) = 0 ] && wait -n
  rm -rf $S/b${B}_$g; DATA=$S/data_$B$g timeout 200 $A/uji.sh layar mulai=$B bagian=$g sampai=$B foto=3 dir=$S/b${B}_$g "$@" henti=$((g+1)) 2>&1 | grep -v "^ *at: set\|^WARN\|sandbox\|^ *at: cle\|resources still" > $S/b${B}_$g.log &
done; wait
for g in $L; do echo "== $B.$g"; cat $S/b${B}_$g.log; $A/lembar.sh $S/b${B}_$g $S/l${B}_$g >/dev/null 2>&1; done
