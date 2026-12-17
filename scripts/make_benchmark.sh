#!/bin/bash
# benchmark of the X2C symmetry fix: five zinc-blende crystals x two basis sets x (nonrel, X2C master, X2C fix),
# 2x2x2 Gamma-centred mesh, one Kohn-Sham step from the atomic guess (the X2C correction enters the core Hamiltonian)
B=/scratch/hpc-prf-dyncrys/eprop2d1_Jan/39_gw_p44/0075_x2c_symmetry_fix
T=$B/cdte_2x2x2/DZVP_eps12/scf.inp
declare -A HALF=( [CdTe]=3.241 [ZnTe]=3.05185 [ZnO]=2.292 [AlAs]=2.83025 [AlSb]=3.06775 )
for m in CdTe ZnTe ZnO AlAs AlSb; do
  a=$(echo $m | sed -E 's/^([A-Z][a-z]?)([A-Z][a-z]?)$/\1/'); b=$(echo $m | sed -E 's/^([A-Z][a-z]?)([A-Z][a-z]?)$/\2/')
  h=${HALF[$m]}
  for basis in DZVP TZVP; do
    for v in nonrel master fix; do
      d=$B/benchmark/$m/$basis/$v; mkdir -p $d
      sed -e "s/A 0 3.241 3.241/A 0 $h $h/; s/B 3.241 0 3.241/B $h 0 $h/; s/C 3.241 3.241 0/C $h $h 0/" \
          -e "s/Cd 0 0 0/$a 0 0 0/; s/Te 0.25 0.25 0.25/$b 0.25 0.25 0.25/; s/&KIND Cd/\&KIND $a/; s/&KIND Te/\&KIND $b/" \
          -e "s/aug-DZVP-MOLOPT-GTH-tier-2/aug-$basis-MOLOPT-GTH-tier-2/" $T > $d/scf.inp
      [ $v = nonrel ] && sed -i '/&RELATIVISTIC/,/&END RELATIVISTIC/d' $d/scf.inp
    done
  done
done
find $B/benchmark -name scf.inp | wc -l
