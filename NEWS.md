# measure.xrd 0.0.0.9000

* New `xrd_lines()` finds the lines in a measured powder pattern and returns
  their positions, detection settings and first-order d-spacings. Lines that
  overlap or hide a second wavelength are marked. `autoplot()` shows every line
  on the original pattern (#1).

* New `xrd_radiation()` declares the wavelength, its unit and the component. It
  has no defaults, and Cu Kα wavelengths are checked against published values.
  `xrd_d_spacing()` converts angles with a declared axis and unit (#1).

* `xrd_example()` gives access to one measured pattern each of NIST SRM 640f
  silicon and SRM 660c lanthanum hexaboride (#1).

* The package registers with measure as the X-ray diffraction pack.
