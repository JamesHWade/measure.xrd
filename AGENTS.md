# AGENTS.md

Guidance for coding agents working in this repository.

## What belongs here

measure.xrd is a technique pack for
[measure](https://github.com/JamesHWade/measure). Core measure owns
records, text import, baseline correction, peak detection, results and
reports. This package owns what needs knowledge of diffraction: the
radiation, the angle convention, spacings, and how to read lines that
overlap.

- Take a `measure_record()` and return a `measure_results()` subclass.
  Use core detection through
  [`measure::get_peak_algorithm()`](https://jameshwade.github.io/measure/reference/get_peak_algorithm.html).
- Never guess the wavelength, its unit, or whether an angle is θ or 2θ,
  degrees or radians. Stop with an error when a declaration is missing.
- Report overlapped and unresolved lines as such. Do not drop them.
- An assignment by position is evidence for a candidate. Do not report
  it as an identified phase.
- Compare numerical results with an independent calculation or a
  certificate. State the tolerance before comparing. `tools/nist` shows
  how.
- Each new claim, such as a line width, a lattice parameter or a phase,
  needs its own measured reference. The files in `inst/extdata` only
  support line positions.

## Commands

``` r

devtools::document()
devtools::test()
devtools::check()   # 0 errors, 0 warnings, 0 notes
```

``` bash
air format .
jarl check .
```

## Workflow

- Work on a branch in your own worktree. Only merge commits go to
  `main`.
- Write tests with testthat edition 3, and add a `NEWS.md` bullet for
  each change users will notice.
- List new exports in `_pkgdown.yml`.
- Examples should plot the signal behind a result, label units and set
  `fig.alt`.
- Check the license before adding measured data. Record its source,
  checksum and changes in the file and in `inst/COPYRIGHTS`.
- Open pull requests ready for review. The maintainer merges them.
- Track work for this package in its
  [issues](https://github.com/JamesHWade/measure.xrd/issues). Work that
  spans packages belongs in the [measure
  backlog](https://github.com/JamesHWade/measure/issues), linked from
  [\#56](https://github.com/JamesHWade/measure/issues/56).
