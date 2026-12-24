#!/bin/sh
# Export every piece (installed: out/i-*.stl, on the bed: out/p-*.stl), check
# them, and write the bed 3MFs. Usage: projects/sink-drain/release.sh v15
set -e
cd "$(dirname "$0")"
mkdir -p out print
rm -f out/i-*.stl out/p-*.stl
exp() { # name piece segment [more -D]
    n=$1 p=$2 s=$3; shift 3
    openscad -q -o "out/$n.stl" -D "piece=\"$p\"" -D "segment=$s" "$@" model.scad
}
for ps in "sill 0" "sill 1" "sill 2" "rack 0" "rack 1" "rack 2" "strip 0" "strip 1" "strip 2" "collar 0" "collar 1" "stop 0" "stop 1"; do
    p=${ps% *} s=${ps#* }
    exp "i-$p-$s" "$p" "$s" &
    exp "p-$p-$s" "$p" "$s" -D 'orient="print"' &
done
exp p-ts-end strip 0 -D 'clip=[0,30]' -D 'orient="print"' &
exp p-ts-join-left strip 0 -D 'clip=[175,230]' -D 'orient="print"' &
exp p-ts-join-right strip 1 -D 'clip=[175,225]' -D 'orient="print"' &
exp p-ts-stop stop 0 -D 'orient="print"' &
exp p-ts-tap strip 2 -D 'clip=[386,456]' -D 'orient="print"' &
wait
python check.py
python beds.py "$1"
