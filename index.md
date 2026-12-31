# measure.xrd

measure.xrd extends [measure](https://github.com/JamesHWade/measure) to
X-ray powder diffraction. It finds the lines in a measured pattern,
marks them on the data and converts their positions to d-spacings.

``` r

library(measure)
library(measure.xrd)

pattern <- measure_read_delim(
  xrd_example("srm640f-silicon.csv"),
  location = "two_theta_deg",
  value = c(xrd = "intensity_cps"),
  axis_name = "two_theta",
  axis_unit = "deg",
  value_unit = "counts/s"
)
lines <- xrd_lines(
  pattern,
  xrd_radiation("Cu Ka1", wavelength = 0.15405929, unit = "nm"),
  min_prominence = 5,
  min_distance = 0.1
)
lines
autoplot(lines)
```

![Measured powder pattern of silicon from 18 to 157 degrees two-theta.
Eleven sharp lines rise above a flat background, each marked at its
top.](reference/figures/README-silicon.png)

Measured powder pattern of silicon from 18 to 157 degrees two-theta.
Eleven sharp lines rise above a flat background, each marked at its top.

This is one NIST certification scan of silicon. All eleven lines are
marked at the positions
[`xrd_lines()`](https://jameshwade.github.io/measure.xrd/reference/xrd_lines.md)
reported. The square-root scale keeps the weak lines at high angles
visible.

The wavelength, its unit and the angle axis have to be declared. Nothing
is guessed from the numbers. If the beam also held Cu Kα₂, declare it
and each line is reported as resolved, overlapped or unresolved.

## How it was checked

Line positions were compared with calculated positions for all 40
certification scans that NIST published for SRM 640f (silicon) and SRM
660c (LaB₆). All 700 lines fell within limits [posted before the
comparison](https://github.com/JamesHWade/measure/issues/56#issuecomment-8261886747).
The largest offset was 0.027° 2θ for silicon and 0.065° for LaB₆,
without any instrument correction. The script and the results are in
[`tools/nist`](https://github.com/JamesHWade/measure.xrd/tree/main/tools/nist).

## Limits

- One 1D pattern at a time. Text exports are read by measure. There is
  no reader for CIF, `.brml`, `.xrdml` or `.raw` files yet.
- Positions are reported as measured, with no correction for specimen
  displacement, axial divergence or zero error.
- No profile fitting, lattice refinement, phase identification or
  crystallite size.

## Installation

``` r

# install.packages("pak")
pak::pak("JamesHWade/measure.xrd")
```

The example patterns are NIST data. Their terms are in
[`inst/COPYRIGHTS`](https://github.com/JamesHWade/measure.xrd/blob/main/inst/COPYRIGHTS).
