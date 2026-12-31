test_that("a wavelength and its unit have to be declared", {
  expect_error(xrd_radiation("Cu Ka1"), "wavelength.*required")
  expect_error(xrd_radiation("Cu Ka1", unit = "nm"), "wavelength.*required")
  expect_error(xrd_radiation("Cu Ka1", 0.15405929), "unit.*required")
  expect_error(xrd_radiation("Cu Ka1", 0.15405929, "pm"), "nm")
  expect_error(xrd_radiation("Cu Ka1", NA_real_, "nm"))
})

test_that("nanometers and angstroms give the same radiation", {
  angstrom <- xrd_radiation(
    "Cu Ka1",
    1.5405929,
    "angstrom",
    also_present = c("Cu Ka2" = 1.5444079)
  )

  expect_equal(angstrom, cu_doublet())
  expect_equal(angstrom$wavelength_nm, c(0.15405929, 0.15444079))
  expect_equal(angstrom$checked, c(TRUE, TRUE))
})

test_that("a swapped unit is rejected in both directions", {
  expect_error(xrd_radiation("Cu Ka1", 1.5405929, "nm"), "0.01 to 0.3 nm")
  expect_error(xrd_radiation("Cu Ka1", 0.15405929, "angstrom"), "published")
})

test_that("a named copper line has to have its own wavelength", {
  # Weighted K-alpha average, Mo K-alpha-1, and K-alpha-2 under the wrong name
  expect_error(xrd_radiation("Cu Ka1", 0.15418, "nm"), "published")
  expect_error(xrd_radiation("Cu Ka1", 0.0709317, "nm"), "published")
  expect_error(xrd_radiation("Cu Ka1", 0.15444079, "nm"), "published")
  expect_error(
    xrd_radiation("Cu Ka1", 0.15405929, "nm", c("Cu Ka2" = 0.1541)),
    "Cu Ka2"
  )
  # The older tabulated value, 1.54056 angstroms, is close enough
  expect_no_error(xrd_radiation("Cu Ka1", 1.54056, "angstrom"))
})

test_that("other radiation is used as declared and marked as unchecked", {
  synchrotron <- xrd_radiation("beamline", 0.0413, "nm")

  expect_equal(synchrotron$wavelength_nm, 0.0413)
  expect_false(synchrotron$checked)
  expect_output(print(synchrotron), "not checked")
})

test_that("other components need names of their own", {
  expect_error(xrd_radiation("a", 0.1, "nm", also_present = 0.11), "named")
  expect_error(xrd_radiation("a", 0.1, "nm", c(a = 0.11)), "own name")
})
