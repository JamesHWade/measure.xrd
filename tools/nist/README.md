# Comparison with NIST SRM 640f and 660c

These files check measure.xrd against measured certification scans. The package
does not need them at run time.

| File | Purpose |
| --- | --- |
| `expected-positions.py` | Calculates the expected positions from the certified lattice parameters. Python standard library only, independent of the package. |
| `expected-positions.csv` | Its output: 11 silicon and 24 LaB₆ lines. |
| `compare-all.R` | Runs `xrd_lines()` on all 40 scans and compares every line. |
| `comparison.csv` | Its output: 700 rows. |
| `make-extdata.py` | Rebuilds the two example files in `inst/extdata`. |

## Result

The limits were [posted in measure #56](https://github.com/JamesHWade/measure/issues/56#issuecomment-8261886747)
before any observed line was compared.

| Check | Silicon | LaB₆ |
| --- | --- | --- |
| Position within its limit | 220 of 220, largest offset 0.027° 2θ | 480 of 480, largest offset 0.065° 2θ |
| d-spacing within its limit | 220 of 220, largest difference 0.093% | 480 of 480, largest difference 0.279% |
| Within two steps of the profile NIST fitted to the same scan | 219 of 220 | 480 of 480 |

The one miss is silicon 400 in `cif_gen_20180613_103139.10.0.tan.cif`: 0.0096°
against a limit of 0.0080°. Both flanks of the measured line are shifted from the
fitted profile there, so the scan itself differs from the fit.

The LaB₆ scans use a minimum prominence of 30 counts/s. A first run at 20 also
reported 13 noise spikes in 10 of the scans, all on the tails of the two lowest
lines. The positions of the 480 reference lines were identical.

## Run it again

Download `srm640f_cifs_20200601a.zip` from
<https://data.nist.gov/od/id/mds2-2251> and
`srm_660c_cifs_20201029_081700.zip` from
<https://data.nist.gov/od/id/mds2-2315> into one directory. The scripts verify
both checksums. From the package root:

```bash
python3 -I tools/nist/expected-positions.py > tools/nist/expected-positions.csv
Rscript tools/nist/compare-all.R DOWNLOAD_DIR
python3 -I tools/nist/make-extdata.py DOWNLOAD_DIR inst/extdata
```
