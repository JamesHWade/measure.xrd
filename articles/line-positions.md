# How-to: measure line positions in a powder pattern

This guide finds the lines in a measured silicon pattern, converts them
to d-spacings and checks them against a NIST certificate. A second
pattern, from lanthanum hexaboride, shows what happens when the beam
holds two wavelengths.

``` r

library(measure)
library(measure.xrd)
library(ggplot2)
```

## Read the pattern and declare the angle axis

The package includes one certification scan of NIST Standard Reference
Material 640f, a silicon powder used to calibrate line positions
([data](https://doi.org/10.18434/M32251)). The file starts with its
source and measurement conditions.

``` r

path <- xrd_example("srm640f-silicon.csv")
silicon <- measure_read_delim(
  path,
  location = "two_theta_deg",
  value = c(xrd = "intensity_cps"),
  axis_name = "two_theta",
  axis_unit = "deg",
  value_unit = "counts/s"
)
silicon
#> <measure_record>
#>   Samples: 1
#>   Injections: 1
#>   Channels: 1
#>   Curves: 1
#>   Sources: 1
```

`axis_name` and `axis_unit` are required later. An angle can be θ or 2θ,
in degrees or radians, and most of the wrong combinations still give a
number that looks like a d-spacing.

## Declare the radiation

A Ge 111 monochromator passed only the Cu Kα₁ line. The wavelength is
the one printed on the certificate.

``` r

copper <- xrd_radiation("Cu Ka1", wavelength = 0.15405929, unit = "nm")
copper
#> <xrd_radiation>
#>   Cu Ka1: 0.15405929 nm (defines line positions)
```

There is no default wavelength. A component called `"Cu Ka1"` or
`"Cu Ka2"` must also match its published value, so a slipped unit or the
Kα average stops here:

``` r

xrd_radiation("Cu Ka1", wavelength = 1.5405929, unit = "nm")
#> Error in `xrd_radiation()`:
#> ! "Cu Ka1" must have a wavelength from 0.01 to 0.3 nm.
#> ✖ The declared value is 1.54059 nm.
#> ℹ Check that `unit` is right. 1 nm is 10 angstroms.
xrd_radiation("Cu Ka1", wavelength = 0.15418, unit = "nm")
#> Error in `xrd_radiation()`:
#> ! "Cu Ka1" does not have a wavelength of 0.15418 nm.
#> ℹ The published value is 0.15405929 nm.
#> ℹ Check the unit, the anode and whether the value is a K-alpha average.
```

## Find the lines

You choose how far a line must rise above its surroundings. The
background here is below 1 count/s and the weakest line is near 14, so 5
counts/s separates them.

``` r

lines <- xrd_lines(
  silicon,
  copper,
  min_prominence = 5,
  min_distance = 0.1
)
lines
#> <xrd_lines>
#>   Sample: srm640f-silicon
#>   Angle axis: two_theta in deg
#>   Radiation: Cu Ka1, 0.15405929 nm
#>   Lines: 11 (11 resolved, 0 overlapped, 0 unresolved)
#> # A tibble: 11 × 5
#>     line two_theta_deg component d_spacing_nm status  
#>    <int>     <num:.3!> <chr>        <num:.5!> <chr>   
#>  1     1        28.423 Cu Ka1         0.31376 resolved
#>  2     2        47.285 Cu Ka1         0.19208 resolved
#>  3     3        56.105 Cu Ka1         0.16379 resolved
#>  4     4        69.112 Cu Ka1         0.13580 resolved
#>  5     5        76.358 Cu Ka1         0.12462 resolved
#>  6     6        88.010 Cu Ka1         0.11088 resolved
#>  7     7        94.935 Cu Ka1         0.10453 resolved
#>  8     8       106.689 Cu Ka1         0.09602 resolved
#>  9     9       114.070 Cu Ka1         0.09181 resolved
#> 10    10       127.522 Cu Ka1         0.08588 resolved
#> 11    11       136.874 Cu Ka1         0.08283 resolved
#> Use tidy() for every column, including the detection settings.
```

Check the markers against the measured pattern. Each one should sit on
top of a line, and no line should be without a marker.

``` r

autoplot(lines)
```

![Measured silicon powder pattern from 18 to 157 degrees two-theta.
Eleven narrow lines rise from a flat background, the strongest near 28
degrees, and each has a marker at its
top.](line-positions_files/figure-html/pattern-1.png)

Now look at one line closely. The position comes from a parabola through
the points in the top fifth of the line, so it can fall between two
samples.

``` r

first <- tidy(lines)[1, ]
ggplot(lines$data$pattern[[1]], aes(location, value)) +
  geom_line(colour = "grey70") +
  geom_point(size = 1) +
  geom_vline(xintercept = first$two_theta_deg, linetype = "dashed") +
  geom_vline(xintercept = 28.441, linetype = "dotted") +
  coord_cartesian(xlim = c(28.3, 28.55)) +
  labs(
    x = "Diffraction angle 2θ (degrees)",
    y = "Intensity (counts/s)",
    title = "Silicon 111",
    subtitle = "Dashed: reported position. Dotted: certificate."
  ) +
  theme_minimal()
```

![Measured points of the silicon 111 line between 28.3 and 28.55 degrees
two-theta. The dashed line marks the reported position at 28.423, and
the dotted line marks the certificate position at
28.441.](line-positions_files/figure-html/zoom-1.png)

## Compare with the certificate

NIST certifies the lattice parameter of this powder. The
[certificate](https://tsapps.nist.gov/srmext/certificates/archives/640f.pdf)
also lists the 11 line positions calculated from it for this wavelength.
The limit of 0.05° 2θ was [set before the
comparison](https://github.com/JamesHWade/measure/issues/56#issuecomment-8261886747).

``` r

certificate <- c(
  `111` = 28.441, `220` = 47.301, `311` = 56.120, `400` = 69.127,
  `331` = 76.373, `422` = 88.026, `511` = 94.947, `440` = 106.702,
  `531` = 114.085, `620` = 127.535, `533` = 136.882
)
found <- tidy(lines)
comparison <- data.frame(
  hkl = names(certificate),
  certificate_deg = unname(certificate),
  measured_deg = round(found$two_theta_deg, 3),
  offset_deg = round(found$two_theta_deg - certificate, 3),
  d_nm = round(found$d_spacing_nm, 6),
  row.names = NULL
)
knitr::kable(comparison)
```

| hkl | certificate_deg | measured_deg | offset_deg |     d_nm |
|:----|----------------:|-------------:|-----------:|---------:|
| 111 |          28.441 |       28.423 |     -0.018 | 0.313763 |
| 220 |          47.301 |       47.285 |     -0.016 | 0.192079 |
| 311 |          56.120 |       56.105 |     -0.015 | 0.163794 |
| 400 |          69.127 |       69.112 |     -0.015 | 0.135803 |
| 331 |          76.373 |       76.358 |     -0.015 | 0.124619 |
| 422 |          88.026 |       88.010 |     -0.016 | 0.110879 |
| 511 |          94.947 |       94.935 |     -0.012 | 0.104533 |
| 440 |         106.702 |      106.689 |     -0.013 | 0.096019 |
| 531 |         114.085 |      114.070 |     -0.015 | 0.091811 |
| 620 |         127.535 |      127.522 |     -0.013 | 0.085879 |
| 533 |         136.882 |      136.874 |     -0.008 | 0.082826 |

``` r

stopifnot(all(abs(comparison$offset_deg) <= 0.05))
```

``` r

ggplot(comparison, aes(certificate_deg, offset_deg)) +
  geom_hline(yintercept = c(-0.05, 0.05), linetype = "dashed") +
  geom_hline(yintercept = 0, colour = "grey70") +
  geom_point(size = 2, colour = "#0072B2") +
  labs(
    x = "Certificate position 2θ (degrees)",
    y = "Measured minus certificate (degrees)"
  ) +
  theme_minimal()
```

![Offset from the certificate position for eleven silicon lines. All
offsets are negative, between about -0.02 and -0.01 degrees, inside
dashed limits at plus and minus 0.05
degrees.](line-positions_files/figure-html/offsets-1.png)

Every line sits slightly low. Offsets of this size are normal in an
uncorrected pattern, because specimen height, beam divergence and
absorption each shift the lines by a similar amount.
[`xrd_lines()`](https://jameshwade.github.io/measure.xrd/reference/xrd_lines.md)
reports positions as measured and corrects for none of them. If you need
better than a few hundredths of a degree, measure a standard and correct
for these effects first.

## When the beam holds two wavelengths

The scan of SRM 660c, lanthanum hexaboride, was made with a graphite
analyzer that lets both Cu Kα₁ and Kα₂ through
([data](https://doi.org/10.18434/mds2-2315)). Declare both. The Kα₂
value is from [Mendenhall and others
(2017)](https://doi.org/10.1088/1361-6455/aa6c4a).

``` r

lab6 <- measure_read_delim(
  xrd_example("srm660c-lab6.csv"),
  location = "two_theta_deg",
  value = c(xrd = "intensity_cps"),
  axis_name = "two_theta",
  axis_unit = "deg",
  value_unit = "counts/s"
)
doublet <- xrd_radiation(
  "Cu Ka1", 0.15405929, "nm",
  also_present = c("Cu Ka2" = 0.15444079)
)
lab6_lines <- xrd_lines(
  lab6,
  doublet,
  min_prominence = 30,
  min_distance = 0.1
)
print(lab6_lines, n = 9)
#> <xrd_lines>
#>   Sample: srm660c-lab6
#>   Angle axis: two_theta in deg
#>   Radiation: Cu Ka1, 0.15405929 nm
#>   Radiation: Cu Ka2, 0.15444079 nm
#>   Lines: 45 (40 resolved, 2 overlapped, 3 unresolved)
#> # A tibble: 45 × 5
#>    line two_theta_deg component d_spacing_nm status    
#>   <int>     <num:.3!> <chr>        <num:.5!> <chr>     
#> 1     1        21.382 Cu Ka1         0.41523 unresolved
#> 2     2        30.412 Cu Ka1         0.29368 unresolved
#> 3     3        37.471 Cu Ka1         0.23982 unresolved
#> 4     4        43.536 Cu Ka1         0.20771 overlapped
#> 5     5        43.650 Cu Ka2         0.20771 overlapped
#> 6     6        48.988 Cu Ka1         0.18580 resolved  
#> 7     7        49.113 Cu Ka2         0.18581 resolved  
#> 8     8        54.020 Cu Ka1         0.16961 resolved  
#> 9     9        54.161 Cu Ka2         0.16963 resolved  
#> # ℹ 36 more rows
#> Use tidy() for every column, including the detection settings.
```

The two lines of each pair move apart as the angle grows. Compare the
four panels: one maximum at 21°, two that share a high valley at 43.5°,
and separate lines above that.

``` r

windows <- list(c(21.1, 21.7), c(43.3, 43.9), c(53.7, 54.4), c(95.3, 96.4))
label <- function(w) sprintf("%.1f to %.1f degrees", w[1], w[2])
cut_window <- function(data, angle) {
  parts <- lapply(windows, function(w) {
    part <- data[data[[angle]] >= w[1] & data[[angle]] <= w[2], ]
    part$window <- factor(label(w), vapply(windows, label, ""))
    part
  })
  do.call(rbind, parts)
}
ggplot(
  cut_window(as.data.frame(lab6_lines$data$pattern[[1]]), "location"),
  aes(location, value)
) +
  geom_line(colour = "grey35") +
  geom_point(
    data = cut_window(tidy(lab6_lines), "two_theta_deg"),
    aes(two_theta_deg, intensity, colour = status, shape = component),
    size = 2.5
  ) +
  facet_wrap(vars(window), scales = "free") +
  scale_colour_manual(
    values = c(resolved = "#0072B2", overlapped = "#E69F00", unresolved = "#D55E00")
  ) +
  labs(
    x = "Diffraction angle 2θ (degrees)",
    y = "Intensity (counts/s)",
    colour = "Line",
    shape = "Component"
  ) +
  theme_minimal()
```

![Four windows of the measured lanthanum hexaboride pattern. Near 21.4
degrees there is a single maximum marked unresolved. Near 43.5 degrees
two maxima share a high valley and are marked overlapped. Near 54 and
95.7 degrees the two maxima are separate and marked
resolved.](line-positions_files/figure-html/doublet-plot-1.png)

- **Unresolved** lines (100, 110 and 111) have no separate Kα₂ maximum.
  Their position may be a blend of the two wavelengths, so treat the
  spacing with care.
- **Overlapped** lines (the 200 pair) pull each other’s position inward.
- **Resolved** Kα₂ lines get their own wavelength. Both members of a
  pair then give the same spacing, which is a check on the assignment:

``` r

all_lines <- tidy(lab6_lines)
second <- all_lines[all_lines$component == "Cu Ka2", ]
first <- all_lines[second$partner, ]
summary(abs(second$d_spacing_nm / first$d_spacing_nm - 1))
#>      Min.   1st Qu.    Median      Mean   3rd Qu.      Max. 
#> 1.013e-06 6.361e-06 9.363e-06 1.628e-05 1.619e-05 7.500e-05
```

If you leave out Kα₂, the same maxima are reported as extra Kα₁ lines
with spacings that do not exist in the material.

## What the declarations can and cannot catch

A pattern that covers most of the angle range cannot be read with the
wrong declaration:

``` r

wrong <- silicon
wrong$curves$axis_unit <- "rad"
xrd_lines(wrong, copper, min_prominence = 5, min_distance = 0.1)
#> Error in `xrd_lines()`:
#> ! Diffraction angles must give a 2θ between 0 and 180 degrees.
#> ✖ Read as two_theta in rad, they span 1037.1 to 9004.2 degrees 2θ.
#> ℹ Check the declared axis and unit.

wrong <- silicon
wrong$curves$axis_name <- "theta"
xrd_lines(wrong, copper, min_prominence = 5, min_distance = 0.1)
#> Error in `xrd_lines()`:
#> ! Diffraction angles must give a 2θ between 0 and 180 degrees.
#> ✖ Read as theta in deg, they span 36.2 to 314.31 degrees 2θ.
#> ℹ Check the declared axis and unit.
```

One mistake leaves no trace in the numbers. If a file holds θ and you
declare 2θ, every value is a possible angle and the spacings come out up
to twice as large. Two merged reflections from the specimen also look
like one line. Only a comparison with a known material, like the one
above, shows these.

## Share the result

[`render_measure_report()`](https://jameshwade.github.io/measure/reference/render_measure_report.html)
writes the pattern, the line table, the radiation and the source file
digest to one HTML file.

``` r

render_measure_report(
  lines,
  "silicon-lines.html",
  title = "Silicon line positions"
)
```

The table does not identify a phase, refine a lattice parameter or give
a crystallite size. Those need line shapes, instrument corrections and
reference data that this package does not handle yet.
