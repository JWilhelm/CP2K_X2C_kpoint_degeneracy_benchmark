# Splitting of degenerate levels at one k-point by X2C.
# Degenerate groups (point-group multiplets) are taken from the non-relativistic run of the same crystal,
# basis and k-mesh (levels closer than 5e-9 Ha = 0.14 µeV); the X2C run must have the same multiplets. Prints, for every
# group of the occupied bands and the first empty bands, the X2C energies and their spread.
# usage: python3 degeneracy_spread.py <nonrel folder> <x2c folder> [ikp (default 1 = Gamma; 0 = all k-points)] [n bands]
import itertools
import sys

hartree_in_ev = 27.211386


def kpoints(path):
    return [int(line.split()[0]) for line in open(path) if line.split()]


def row_of_kpoint(path, ikp):
    for line in open(path):
        numbers = line.split()
        if numbers and int(numbers[0]) == ikp:
            return [float(x) for x in numbers[1:]]
    raise ValueError(f"k-point {ikp} not in {path}")


nonrel_folder, x2c_folder = sys.argv[1], sys.argv[2]
ikp = int(sys.argv[3]) if len(sys.argv) > 3 else 1


def largest_spread_at_kpoint(ikp, verbose):
    e_nonrel = row_of_kpoint(f"{nonrel_folder}/eigenvalues.txt", ikp)
    e_x2c = row_of_kpoint(f"{x2c_folder}/eigenvalues.txt", ikp)
    n_occ = int(round(sum(row_of_kpoint(f"{x2c_folder}/occupations.txt", ikp)) / 2))
    nbands = int(sys.argv[4]) if len(sys.argv) > 4 else n_occ + 8
    # multiplets of the nonrel run; nearby multiplets (closer than 0.5 eV; X2C swaps a singlet and a doublet 62 meV apart in AlSb) form a cluster, inside which
    # relativity may change the order of the multiplets: the X2C levels of a cluster are split into
    # consecutive blocks with the multiplicities of the nonrel multiplets in the order that gives the
    # smallest largest spread
    multiplets, start = [], 0
    for i in range(1, nbands + 1):
        if i == nbands or abs(e_nonrel[i] - e_nonrel[i - 1]) > 5.0e-9:
            multiplets.append((start, i))
            start = i
    clusters, current = [], [multiplets[0]]
    for m in multiplets[1:]:
        if abs(e_nonrel[m[0]] - e_nonrel[current[-1][1] - 1]) < 0.5 / hartree_in_ev:
            current.append(m)
        else:
            clusters.append(current)
            current = [m]
    clusters.append(current)
    largest = 0.0
    if verbose:
        print(f"k-point {ikp}: {n_occ} occupied bands, {len(multiplets)} levels in the first {nbands} bands")
        print("   bands     E_nonrel [eV]   E_X2C [eV]                                     spread X2C [meV]")
    for cluster in clusters:
        first, last = cluster[0][0], cluster[-1][1]
        if all(b - a < 2 for a, b in cluster):
            continue
        levels = sorted(e_x2c[first:last])
        best = None
        for order in set(itertools.permutations([b - a for a, b in cluster])):
            spreads, i = [], 0
            for d in order:
                spreads.append((levels[i + d - 1] - levels[i]) * hartree_in_ev * 1000)
                i += d
            if best is None or max(spreads) < max(best[1]):
                best = (order, spreads)
        spread = max(best[1])
        largest = max(largest, spread)
        if verbose:
            energies = " ".join(f"{e * hartree_in_ev:.5f}" for e in levels)
            print(f"{first + 1:4d}-{last:<4d} {e_nonrel[first] * hartree_in_ev:14.4f}   {energies:52s} {spread:10.4f}")
    return largest


if ikp > 0:
    print(f"largest spread of a degenerate level: {largest_spread_at_kpoint(ikp, True):.4f} meV")
else:
    spreads = [(largest_spread_at_kpoint(k, False), k) for k in kpoints(f"{nonrel_folder}/eigenvalues.txt")]
    print(f"largest spread of a degenerate level at all {len(spreads)} k-points: {max(spreads)[0]:.6f} meV"
          f" (k-point {max(spreads)[1]})")
