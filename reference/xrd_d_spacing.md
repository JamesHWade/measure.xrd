# Convert a diffraction angle to a d-spacing

Applies Bragg's law in first order, \\d = \lambda / (2 \sin\theta)\\.
You have to say whether the angle is \\\theta\\ or \\2\theta\\ and
whether it is in degrees or radians, because either mistake gives a
believable number.

## Usage

``` r
xrd_d_spacing(angle, radiation, axis, unit)
```

## Arguments

- angle:

  Numeric vector of angles.

- radiation:

  An
  [`xrd_radiation()`](https://jameshwade.github.io/measure.xrd/reference/xrd_radiation.md)
  object. The first component supplies the wavelength.

- axis:

  `"two_theta"` or `"theta"`.

- unit:

  `"deg"` or `"rad"`.

## Value

A numeric vector of d-spacings in nanometers.

## Examples

``` r
cu <- xrd_radiation("Cu Ka1", 0.15405929, "nm")

# The 111 line of silicon, 0.31357 nm
xrd_d_spacing(28.441, cu, axis = "two_theta", unit = "deg")
#> [1] 0.3135694
```
