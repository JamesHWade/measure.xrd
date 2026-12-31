# Find the lines in a powder pattern and convert them to d-spacings

Detects lines in one measured pattern with measure's prominence
algorithm, locates each top, and applies first-order Bragg's law. The
result keeps the pattern, so
[`ggplot2::autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
can mark every line on the original data.

## Usage

``` r
xrd_lines(
  record,
  radiation,
  min_prominence,
  min_distance,
  fit_top = 0.2,
  curve_id = NULL
)
```

## Arguments

- record:

  A
  [`measure::measure_record()`](https://jameshwade.github.io/measure/reference/measure_record.html),
  for example from
  [`measure::measure_read_delim()`](https://jameshwade.github.io/measure/reference/measure_read_delim.html).
  The pattern must declare `axis_name` (`"two_theta"` or `"theta"`) and
  `axis_unit` (`"deg"` or `"rad"`).

- radiation:

  An
  [`xrd_radiation()`](https://jameshwade.github.io/measure.xrd/reference/xrd_radiation.md)
  object.

- min_prominence:

  Smallest rise above the surrounding signal that counts as a line, in
  the intensity unit of the pattern. There is no default, because the
  right value depends on the counting noise.

- min_distance:

  Smallest distance between two lines, in degrees \\2\theta\\. Of two
  closer maxima, the more prominent one is kept.

- fit_top:

  Fraction of the prominence, measured down from the top, used to locate
  the line, from 0 to 0.5. Below half height a parabola no longer
  describes a line. Use `0` to report the highest point instead.

- curve_id:

  Which curve to use when the record holds more than one.

## Value

An `xrd_lines` object, which extends
[`measure::measure_results()`](https://jameshwade.github.io/measure/reference/measure_results.html).
[`tidy()`](https://generics.r-lib.org/reference/tidy.html) returns one
row per line:

- `line`: number in order of angle.

- `two_theta_deg`, `position_method`: position and how it was found.

- `highest_point_deg`, `intensity`, `prominence`: the highest measured
  point, its intensity and its rise above the surrounding signal.

- `component`, `wavelength_nm`: radiation used for the spacing.

- `partner`: number of the line with the same spacing from another
  component, if there is one. With more than two components, a line
  shows its first match, and each match points back to it.

- `d_spacing_nm`, `order`: spacing and diffraction order, always 1.

- `status`: see the section on status.

- `algorithm`, `min_prominence`, `min_distance_deg`, `fit_top`:
  detection settings.

## Position

A parabola is fitted by least squares to the points around the highest
one that lie within `fit_top` of the prominence, and its vertex is the
position. The points stop at the lowest one before a neighboring line.
With fewer than four such points, or a vertex outside them, the highest
point is reported and `position_method` is `"highest point"`. In a
finely sampled pattern that usually means a noise spike. Raise
`min_prominence` to drop it.

Positions are as measured. Nothing is corrected for specimen
displacement, axial divergence, transparency or a zero error, so expect
offsets of a few hundredths of a degree from an ordinary laboratory
instrument.

## Status

- `"resolved"`: a separate line.

- `"overlapped"`: a neighboring line is so close that the signal between
  them stays above half the height of the smaller one. Each position is
  pulled toward the other line.

- `"unresolved"`: the radiation has a second component, but these
  settings found no separate maximum where its line should be. The
  position may be that of a blend.

Two lines that merge into one maximum can only be noticed when the
declared radiation predicts both. Two reflections from the specimen that
merge completely are reported as one resolved line.

## Second component

With `also_present` radiation, each line also predicts where the same
spacing would diffract the other wavelength. A smaller line within a
quarter of the separation from there is assigned to that component, and
its d-spacing uses that component's wavelength. The assignment rests on
position alone.

## Examples

``` r
record <- measure::measure_read_delim(
  xrd_example("srm640f-silicon.csv"),
  location = "two_theta_deg",
  value = c(xrd = "intensity_cps"),
  axis_name = "two_theta",
  axis_unit = "deg",
  value_unit = "counts/s"
)
lines <- xrd_lines(
  record,
  xrd_radiation("Cu Ka1", 0.15405929, "nm"),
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

# Each marker should sit on the top of a measured line
ggplot2::autoplot(lines)
```
