#!/bin/bash
# small X2C test on the Otus login node, nice; $1 = runtime dir, $2 = run folder (scf.inp), $3 = MPI ranks, $4 = OpenMP threads
source /etc/profile >/dev/null 2>&1; module load chem CP2K/2026.2-foss-2025b-cpu >/dev/null 2>&1
L=/scratch/hpc-prf-metdyn/eprop2d1_Jan/54_Claude/gw_p43_rpa_rirs_small_cell_full_kp/0000_build_otus_forces/libint_install
R=$1
export OMP_NUM_THREADS=$4 OPENBLAS_NUM_THREADS=1 OMP_STACKSIZE=256M CP2K_DATA_DIR=/scratch/hpc-prf-dyncrys/eprop2d1_Jan/39_gw_p44/0075_x2c_symmetry_fix/source/data LD_LIBRARY_PATH=$R:$L/lib:$LD_LIBRARY_PATH
cd $2 && nice mpirun -np $3 --bind-to none $R/cp2k.psmp -i scf.inp -o scf.out > scf.log 2>&1
/scratch/hpc-prf-dyncrys/eprop2d1_Jan/39_gw_p44/0071_tzvp_linear_dependence/x2c_correction_at_fixed_density/extract_eigenvalues.sh $2
