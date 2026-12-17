#!/bin/bash
# writes eigenvalues.txt (one line per k-point: ikp, then all NMO eigenvalues in Ha) and occupations.txt from gw-1_0.mokp
for d in "$@"; do
  awk "/^# BEGIN_KPOINT_SPIN/{ikp=\$(NF-1)} /^# EIGENVALUES/{m=1; printf \"%d\", ikp > \"$d/eigenvalues.txt\"; next} /^# OCCUPATIONS/{m=2; printf \"\n\" > \"$d/eigenvalues.txt\"; printf \"%d\", ikp > \"$d/occupations.txt\"; next} /^# MO_COEFF_RE/{if(m==2) printf \"\n\" > \"$d/occupations.txt\"; m=0} m==1{for(i=1;i<=NF;i++) printf \" %s\", \$i > \"$d/eigenvalues.txt\"} m==2{for(i=1;i<=NF;i++) printf \" %s\", \$i > \"$d/occupations.txt\"}" $d/gw-1_0.mokp
done
