# Work with the lines found in a pattern

Work with the lines found in a pattern

## Usage

``` r
# S3 method for class 'xrd_lines'
tidy(x, ...)

# S3 method for class 'xrd_lines'
print(x, ...)

# S3 method for class 'xrd_lines'
autoplot(object, ...)

# S3 method for class 'xrd_lines'
measure_report_sections(x, ...)
```

## Arguments

- x, object:

  An
  [`xrd_lines()`](https://jameshwade.github.io/measure.xrd/reference/xrd_lines.md)
  result.

- ...:

  Passed to the core methods, or unused.

## Value

[`tidy()`](https://generics.r-lib.org/reference/tidy.html) returns the
table of lines.
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
returns a ggplot of the measured pattern with a marker at the position
and highest intensity of each line. The intensity axis uses a
square-root scale so that weak lines stay visible, unless an intensity
is negative. The curve is broken where the scan skipped a range.
[`measure_report_sections()`](https://jameshwade.github.io/measure/reference/measure_report_sections.html)
adds the line table, the radiation and the source file digests to the
core sections, for use with
[`measure::render_measure_report()`](https://jameshwade.github.io/measure/reference/render_measure_report.html).
