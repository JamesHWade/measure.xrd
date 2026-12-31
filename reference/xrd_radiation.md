# Declare the radiation used to measure a pattern

A d-spacing is only as good as the wavelength behind it, so measure.xrd
has no default wavelength. Declare the component that defines the line
positions, its wavelength and the unit. If the beam contained a second
component that was not removed, such as Cu K\\\alpha\\2, declare that
too.

## Usage

``` r
xrd_radiation(component, wavelength, unit, also_present = NULL)
```

## Arguments

- component:

  Name of the component that defines the line positions, such as
  `"Cu Ka1"`.

- wavelength:

  Wavelength of that component.

- unit:

  Unit of every wavelength in the call: `"nm"` or `"angstrom"`.

- also_present:

  Optional named vector with the wavelengths of other components in the
  beam, as in `c("Cu Ka2" = 0.15444079)`.

## Value

An `xrd_radiation` object: a tibble with one row per component and
columns `component`, `wavelength_nm` and `checked`. The first row is the
component that defines the line positions.

## Details

Wavelengths must lie between 0.01 and 0.3 nm. A component named
`"Cu Ka1"` or `"Cu Ka2"` must also match its published wavelength to 1
part in 10,000. That catches a wrong unit, a wrong anode and the
weighted K\\\alpha\\ average, 0.15418 nm. Wavelengths under any other
name are used as declared, and the printed object says that they were
not checked.

## References

Mendenhall, M. H., et al. (2017). High-precision measurement of the
x-ray Cu K\\\alpha\\ spectrum. *Journal of Physics B*, 50, 115004.
[doi:10.1088/1361-6455/aa6c4a](https://doi.org/10.1088/1361-6455/aa6c4a)

## Examples

``` r
# A monochromator passed only one component
xrd_radiation("Cu Ka1", 0.15405929, "nm")
#> <xrd_radiation>
#>   Cu Ka1: 0.15405929 nm (defines line positions)

# A graphite analyzer leaves both
xrd_radiation(
  "Cu Ka1", 1.5405929, "angstrom",
  also_present = c("Cu Ka2" = 1.5444079)
)
#> <xrd_radiation>
#>   Cu Ka1: 0.15405929 nm (defines line positions)
#>   Cu Ka2: 0.15444079 nm (also present)
```
