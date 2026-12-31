test_that("spacings match the certified silicon lattice", {
  hkl_squared <- c(3, 8, 11, 16, 19, 24, 27, 32, 35, 40, 43)
  expected <- silicon_a_nm / sqrt(hkl_squared)

  d <- xrd_d_spacing(silicon_certificate, cu_ka1(), "two_theta", "deg")

  # The certificate rounds to 0.0005 degrees, up to 3 parts in 100,000 in d
  expect_equal(d, expected, tolerance = 3e-5)
})

test_that("every way of writing an angle gives the same spacing", {
  cu <- cu_ka1()
  d <- xrd_d_spacing(28.441, cu, "two_theta", "deg")

  expect_equal(xrd_d_spacing(28.441 / 2, cu, "theta", "deg"), d)
  expect_equal(xrd_d_spacing(28.441 * pi / 180, cu, "two_theta", "rad"), d)
  expect_equal(xrd_d_spacing(28.441 * pi / 360, cu, "theta", "rad"), d)
  expect_equal(xrd_d_spacing(28.441, cu, "2\u03b8", "\u00b0"), d)
})

test_that("the axis and unit are never assumed", {
  expect_error(xrd_d_spacing(28.4, cu_ka1()), "axis is not declared")
  expect_error(
    xrd_d_spacing(28.4, cu_ka1(), axis = "two_theta"),
    "unit is not declared"
  )
  expect_error(xrd_d_spacing(28.4, cu_ka1(), "angle", "deg"), "must be")
  expect_error(xrd_d_spacing(28.4, 0.154, "two_theta", "deg"), "xrd_radiation")
})

test_that("angles that no diffraction line can have are rejected", {
  expect_error(xrd_d_spacing(95, cu_ka1(), "theta", "deg"), "0 and 180")
  expect_error(xrd_d_spacing(28.4, cu_ka1(), "two_theta", "rad"), "0 and 180")
  expect_error(xrd_d_spacing(0, cu_ka1(), "two_theta", "deg"), "0 and 180")
})
