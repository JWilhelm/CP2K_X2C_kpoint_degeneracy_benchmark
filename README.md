# Benchmark: X2C with k-points breaks degenerate levels in all-electron crystals

CP2K's scalar-relativistic X2C Hamiltonian (`&DFT &RELATIVISTIC METHOD X2C`) with k-points splits levels that the
point group of the crystal makes degenerate. The splitting is 0.01-0.34 meV with the default thresholds and grows to eV
with a looser `EPS_DEFAULT`.

## Cause

X2C decouples the Dirac Hamiltonian in an orthonormal one-centre space for each atom and each angular momentum l. In the
current CP2K master this space is built from the primitive Gaussians, and it keeps combinations down to an overlap
eigenvalue of 1e-14 times the largest one. All-electron basis sets with nearly equal exponents give combinations with
coefficients up to 1e6. The rounding errors of their integrals are about 1e-16 / eigenvalue, and these errors do not
have the symmetry of the point group.

## Fix

The pull request builds the one-centre space from the atomic orbitals of the basis set (the contracted functions), and
adds only those further primitive combinations whose overlap eigenvalue is above 1e-8 of the largest one. The atomic
orbitals are always inside this space, so only rounding errors are left. The patch is `x2c_one_centre_atomic_orbitals.patch`.

## Test set

The set is five zinc-blende crystals (AlAs, AlSb, CdTe, ZnO, ZnTe) with two all-electron basis sets,
aug-DZVP-MOLOPT-GTH tier 2 and aug-TZVP-MOLOPT-GTH tier 2, with core and valence functions separated (cutoff 20;
`BASIS_ALL_ELECTRON_CORE_VALENCE_SEPARATED`). Nothing was left out. Each case is run three times: non-relativistic,
X2C with the current CP2K master, and X2C with the fix. The calculations use GAPW, PBE, a `2x2x2` Γ-centred mesh,
`EPS_DEFAULT 1e-12`, and one Kohn-Sham step from the atomic guess (X2C enters the core Hamiltonian). The degenerate
levels are taken from the non-relativistic run of the same case. For each X2C run, the largest spread of such a level
at any of the 8 k-points is computed with `scripts/degeneracy_spread.py`.

## Example: CdTe, aug-DZVP-MOLOPT-GTH tier 2, Γ, bands 43-47 (eV)

| run | band 43 | band 44 | band 45 | band 46 | band 47 |
|---|---|---|---|---|---|
| non-relativistic | -1.169933 | -1.169933 | -1.169933 | -0.878560 | -0.878560 |
| X2C, current CP2K master | -1.851806 | -1.851705 | -1.851466 | -1.579959 | -1.579888 |
| X2C, with the fix | -1.851641 | -1.851641 | -1.851641 | -1.579785 | -1.579785 |

## A table of all test cases: largest spread of a degenerate level (meV)

| crystal | basis | non-relativistic | X2C current master | X2C with fix |
|---|---|---|---|---|
| AlAs | aug-DZVP-MOLOPT-GTH tier 2 | 0.000008 | 0.024545 | 0.000109 |
| AlAs | aug-TZVP-MOLOPT-GTH tier 2 | 0.000008 | 0.021443 | 0.000027 |
| AlSb | aug-DZVP-MOLOPT-GTH tier 2 | 0.000003 | 0.335437 | 0.000898 |
| AlSb | aug-TZVP-MOLOPT-GTH tier 2 | 0.000003 | 0.071321 | 0.000054 |
| CdTe | aug-DZVP-MOLOPT-GTH tier 2 | 0.000003 | 0.339896 | 0.000272 |
| CdTe | aug-TZVP-MOLOPT-GTH tier 2 | 0.000003 | 0.139763 | 0.000272 |
| ZnO | aug-DZVP-MOLOPT-GTH tier 2 | 0.000000 | 0.007619 | 0.000054 |
| ZnO | aug-TZVP-MOLOPT-GTH tier 2 | 0.000000 | 0.009197 | 0.000054 |
| ZnTe | aug-DZVP-MOLOPT-GTH tier 2 | 0.000003 | 0.253142 | 0.000544 |
| ZnTe | aug-TZVP-MOLOPT-GTH tier 2 | 0.000003 | 0.286808 | 0.002721 |

In the current CP2K master, all 10 cases split degenerate levels by more than 1e-6 eV (0.008-0.34 meV), and the
largest splittings are in the valence bands. With the fix, every split level is degenerate to within the printed
precision of the eigenvalues: 10 significant digits, that is 1e-7 Ha = 0.0027 meV for the deep core levels below
-100 Ha. The 0.0027 meV of ZnTe aug-TZVP is the Te 2p level at -4406 eV, which differs in the last printed digit.

## Regtest

`regtest/Ar-x2c-kp-bands.inp` (fcc Ar, `2x2x2`, `EPS_DEFAULT 1e-6`, all-electron basis with nearly equal exponents)
checks bands 10 and 14 at Γ. The current CP2K master gives a spurious level at -7.52 eV for band 10 (a copy of band 9)
and 19.24 eV for band 14. With the fix they are 1.263338 and 25.246174 eV (non-relativistic: 1.307 and 25.364 eV). Both
outputs are in `regtest/`.

## Files

- `benchmark/<crystal>/<basis>/{nonrel,master,fix}/`: `scf.inp`, `scf.out`, and `eigenvalues.txt` / `occupations.txt`
  (one line per k-point: index, then all eigenvalues in Ha), extracted from the `.mokp` file with
  `scripts/extract_eigenvalues.sh`
- `BASIS_ALL_ELECTRON_CORE_VALENCE_SEPARATED`, `ALL_POTENTIALS`: basis sets and potentials (`POTENTIAL ALL`) of the inputs
- `scripts/make_benchmark.sh` (writes the inputs), `run_benchmark_login.sh`, `run_login.sh` (run them),
  `degeneracy_spread.py`, `table_of_all_test_cases.sh` (makes the table above)
