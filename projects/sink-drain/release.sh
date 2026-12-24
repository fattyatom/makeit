#!/bin/sh
# Export every piece (installed: out/i-*.stl, on the bed: out/p-*.stl), check
# them, and write the bed 3MFs. Usage: projects/sink-drain/release.sh v11
set -e
cd "$(dirname "$0")"
mkdir -p out print
rm -f out/i-*.stl out/p-*.stl
exp() { # name piece segment [more -D]
    n=$1 p=$2 s=$3; shift 3
    openscad -q -o "out/$n.stl" -D "piece=\"$p\"" -D "segment=$s" "$@" model.scad
}
for ps in "sill 0" "sill 1" "strip 0" "strip 1" "strip 2" "plinth 0" "plinth 1"; do
    p=${ps% *} s=${ps#* }
    exp "i-$p-$s" "$p" "$s" &
    exp "p-$p-$s" "$p" "$s" -D 'orient="print"' &
done
exp p-ts-chute strip 1 -D 'clip=[360,410]' -D 'orient="print"' &
exp p-ts-right strip 2 -D 'clip=[395,425]' -D 'orient="print"' &
exp p-ts-sill sill 1 -D 'clip=[378,402]' -D 'orient="print"' &
wait
python check.py
python beds.py "$1"
