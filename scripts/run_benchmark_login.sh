#!/bin/bash
# X2C symmetry benchmark on the login node: 30 runs, 8 MPI x 2 OMP each (nice); TZVP first.
# At most 2 runs at a time: the user memory limit of the login node is 300 GB (cgroup), 8 ranks x up to 11 GB per run.
B=/scratch/hpc-prf-dyncrys/eprop2d1_Jan/39_gw_p44/0075_x2c_symmetry_fix
for d in $(ls -d $B/benchmark/*/TZVP/* $B/benchmark/*/DZVP/*); do
  [ -s $d/eigenvalues.txt ] && continue
  while [ $(jobs -r | wc -l) -ge 2 ]; do sleep 5; done
  rm -f $d/scf.out $d/scf.log $d/*.mokp
  v=$(basename $d); R=$B/runtime_$v; [ $v = nonrel ] && R=$B/runtime_master
  ( s0=$(date +%s); $B/run_login.sh $R $d 8 2 > /dev/null 2>&1; echo "$d $(( $(date +%s) - s0 )) s" ) &
done
wait
echo BENCHMARK_DONE
