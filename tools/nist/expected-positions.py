"""Expected first-order Cu K-alpha-1 and K-alpha-2 positions for SRM 640f and 660c.

Usage: python3 -I expected-positions.py > expected-positions.csv

Independent of the R package: standard library only, starting from the certified
lattice parameters. Exits with an error if any position differs from the
certificate table by more than 0.001 degrees 2-theta.
"""

import math
from itertools import product

KA1, KA2 = 0.15405929, 0.15444079  # nm
CERTIFICATES = {
    # https://tsapps.nist.gov/srmext/certificates/archives/640f.pdf
    "srm640f": (0.5431144, "diamond", {
        "111": 28.441, "220": 47.301, "311": 56.120, "400": 69.127,
        "331": 76.373, "422": 88.026, "511": 94.947, "440": 106.702,
        "531": 114.085, "620": 127.535, "533": 136.882,
    }),
    # https://tsapps.nist.gov/srmext/certificates/660c.pdf
    "srm660c": (0.4156826, "primitive", {
        "100": 21.358, "110": 30.385, "111": 37.442, "200": 43.507,
        "210": 48.958, "211": 53.990, "220": 63.220, "300": 67.549,
        "310": 71.747, "311": 75.846, "222": 79.872, "320": 83.847,
        "321": 87.794, "400": 95.673, "410": 99.645, "330": 103.663,
        "331": 107.752, "420": 111.936, "421": 116.248, "332": 120.726,
        "422": 130.413, "500": 135.805, "510": 141.780, "511": 148.685,
    }),
}


def allowed(lattice, h, k, l):
    if lattice == "primitive":
        return True
    parity = {h % 2, k % 2, l % 2}
    return parity == {1} or (parity == {0} and (h + k + l) % 4 == 0)


def two_theta(d, wavelength):
    return 2 * math.degrees(math.asin(wavelength / (2 * d)))


def main():
    print("srm,hkl,d_nm,two_theta_ka1,two_theta_ka2,certificate")
    for srm, (a, lattice, table) in CERTIFICATES.items():
        top = max(table.values()) + 0.01
        found = {}
        for h, k, l in product(range(9), repeat=3):
            if h >= k >= l and h and allowed(lattice, h, k, l):
                d = a / math.sqrt(h * h + k * k + l * l)
                if 2 * d > KA1 and two_theta(d, KA1) <= top:
                    found.setdefault(h * h + k * k + l * l, []).append((h, k, l, d))
        if len(found) != len(table):
            raise SystemExit(f"{srm}: {len(found)} lines, certificate has {len(table)}")
        for key in sorted(found):
            names = {f"{h}{k}{l}": d for h, k, l, d in found[key]}
            hkl = next(name for name in names if name in table)
            d = names[hkl]
            t1, t2 = two_theta(d, KA1), two_theta(d, KA2)
            if abs(t1 - table[hkl]) > 0.001:
                raise SystemExit(f"{srm} {hkl}: {t1} differs from the certificate")
            print(f"{srm},{hkl},{d:.9f},{t1:.5f},{t2:.5f},{table[hkl]:.3f}")


main()
