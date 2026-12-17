#!/bin/bash
# table of all test cases: largest spread of a point-group degenerate level (meV) at any of the 8 k-points,
# X2C of the current CP2K master and with the fix; a case counts as right when the spread is below 1e-3 meV
# (non-relativistic runs of the same crystal and basis: below 2e-4 meV)
cd $(dirname $0)/..
echo "| crystal | basis | nonrel | X2C current master | X2C with fix |"
echo "|---|---|---|---|---|"
for c in AlAs AlSb CdTe ZnO ZnTe; do
  for b in DZVP TZVP; do
    r=benchmark/$c/$b
    s() { python3 scripts/degeneracy_spread.py $r/nonrel $r/$1 0 | awk '{print $(NF-3)}'; }
    echo "| $c | aug-$b-MOLOPT-GTH tier 2 cv20 | $(s nonrel) | $(s master) | $(s fix) |"
  done
done
