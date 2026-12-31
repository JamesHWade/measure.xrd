# Changelog

## measure.xrd 0.0.0.9000

- New
  [`xrd_lines()`](https://jameshwade.github.io/measure.xrd/reference/xrd_lines.md)
  finds the lines in a measured powder pattern and returns their
  positions, detection settings and first-order d-spacings. Lines that
  overlap or hide a second wavelength are marked.
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  shows every line on the original pattern
  ([\#1](https://github.com/JamesHWade/measure.xrd/issues/1)).

- New
  [`xrd_radiation()`](https://jameshwade.github.io/measure.xrd/reference/xrd_radiation.md)
  declares the wavelength, its unit and the component. It has no
  defaults, and Cu Kα wavelengths are checked against published values.
  [`xrd_d_spacing()`](https://jameshwade.github.io/measure.xrd/reference/xrd_d_spacing.md)
  converts angles with a declared axis and unit
  ([\#1](https://github.com/JamesHWade/measure.xrd/issues/1)).

- [`xrd_example()`](https://jameshwade.github.io/measure.xrd/reference/xrd_example.md)
  gives access to one measured pattern each of NIST SRM 640f silicon and
  SRM 660c lanthanum hexaboride
  ([\#1](https://github.com/JamesHWade/measure.xrd/issues/1)).

- The package registers with measure as the X-ray diffraction pack.
