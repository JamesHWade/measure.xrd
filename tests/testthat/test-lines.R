silicon <- function(...) {
  xrd_lines(
    read_example("srm640f-silicon.csv", ...),
    cu_ka1(),
    min_prominence = 5,
    min_distance = 0.1
  )
}
lab6 <- function(radiation = cu_doublet()) {
  xrd_lines(
    read_example("srm660c-lab6.csv"),
    radiation,
    min_prominence = 30,
    min_distance = 0.1
  )
}

test_that("measured silicon lines agree with the NIST certificate", {
  lines <- tidy(silicon())

  expect_equal(nrow(lines), 11)
  expect_equal(unique(lines$status), "resolved")
  expect_equal(unique(lines$position_method), "parabola")
  # Limit posted in measure #56 before the first comparison
  offset <- lines$two_theta_deg - silicon_certificate
  expect_lt(max(abs(offset)), 0.05)

  d_limit <- 0.025 * pi / 180 / tan(silicon_certificate / 2 * pi / 180)
  d <- silicon_a_nm / sqrt(c(3, 8, 11, 16, 19, 24, 27, 32, 35, 40, 43))
  expect_true(all(abs(lines$d_spacing_nm / d - 1) < d_limit))
})

test_that("measured LaB6 lines agree with the NIST certificate", {
  lines <- tidy(lab6())
  first <- lines[lines$component == "Cu Ka1", ]

  expect_equal(nrow(first), 24)
  # The specimen sat 0.07877 mm off axis at a radius of 217.5 mm
  allowance <- 2 * 0.07877 * cos(lab6_certificate / 2 * pi / 180) / 217.5
  limit <- 0.05 + allowance * 180 / pi
  expect_true(all(abs(first$two_theta_deg - lab6_certificate) < limit))
})

test_that("K-alpha-2 lines are paired and use their own wavelength", {
  lines <- tidy(lab6())
  second <- lines[lines$component == "Cu Ka2", ]
  first <- lines[second$partner, ]

  expect_equal(nrow(second), 21)
  expect_equal(unique(first$component), "Cu Ka1")
  expect_equal(first$partner, second$line)
  expect_equal(unique(second$wavelength_nm), 0.15444079)
  # Two wavelengths, one spacing
  expect_equal(second$d_spacing_nm, first$d_spacing_nm, tolerance = 2e-4)
})

test_that("a doublet that is not separated is reported", {
  lines <- tidy(lab6())

  # 100, 110 and 111 show one maximum. The 200 pair has a shallow valley.
  expect_equal(lines$status[1:3], rep("unresolved", 3))
  expect_equal(lines$status[4:5], rep("overlapped", 2))
  expect_equal(unique(lines$status[-(1:5)]), "resolved")
  expect_equal(lines$partner[1:3], rep(NA_integer_, 3))
})

test_that("an undeclared second component shows up as extra lines", {
  lines <- tidy(lab6(cu_ka1()))

  expect_equal(nrow(lines), 45)
  expect_equal(unique(lines$component), "Cu Ka1")
})

test_that("the settings and wavelength travel with each line", {
  lines <- tidy(silicon())

  expect_equal(unique(lines$algorithm), "prominence")
  expect_equal(unique(lines$min_prominence), 5)
  expect_equal(unique(lines$min_distance_deg), 0.1)
  expect_equal(unique(lines$fit_top), 0.2)
  expect_equal(unique(lines$wavelength_nm), 0.15405929)
  expect_equal(unique(lines$order), 1L)
})

test_that("a pattern without a declared angle axis is rejected", {
  expect_error(silicon(axis_name = NA_character_), "axis is not declared")
  expect_error(silicon(axis_unit = NA_character_), "unit is not declared")
  expect_error(silicon(axis_name = "retention_time"), "must be")
})

test_that("a wrong angle declaration does not give a silent result", {
  # 2-theta read as theta, and degrees read as radians
  expect_error(silicon(axis_name = "theta"), "0 and 180")
  expect_error(silicon(axis_unit = "rad"), "0 and 180")

  # Radians read as degrees
  scan <- read_example("srm640f-silicon.csv")$curves$.measures[[1]]
  radians <- pattern_record(scan$location * pi / 180, scan$value)
  expect_error(
    xrd_lines(radians, cu_ka1(), min_prominence = 5, min_distance = 0),
    "Angles in radians look like this"
  )

  # Theta read as 2-theta cannot be seen in the numbers. The certificate
  # comparison is what catches it.
  theta <- pattern_record(scan$location / 2, scan$value)
  lines <- xrd_lines(theta, cu_ka1(), min_prominence = 5, min_distance = 0.05)
  expect_gt(min(abs(tidy(lines)$two_theta_deg - silicon_certificate)), 10)
})

test_that("a K-alpha average under another name fails the comparison", {
  average <- xrd_radiation("Cu Ka mean", 0.15418, "nm")
  lines <- xrd_lines(
    read_example("srm640f-silicon.csv"),
    average,
    min_prominence = 5,
    min_distance = 0.1
  )
  d_limit <- 0.025 * pi / 180 / tan(136.882 / 2 * pi / 180)

  expect_gt(
    abs(tidy(lines)$d_spacing_nm[11] / (silicon_a_nm / sqrt(43)) - 1),
    d_limit
  )
})

test_that("the declarations are equivalent when they are right", {
  scan <- read_example("srm640f-silicon.csv")$curves$.measures[[1]]
  theta_radians <- pattern_record(
    scan$location * pi / 360,
    scan$value,
    axis_name = "theta",
    axis_unit = "rad"
  )
  lines <- xrd_lines(
    theta_radians,
    cu_ka1(),
    min_prominence = 5,
    min_distance = 0.1
  )

  expect_equal(
    tidy(lines)$two_theta_deg,
    tidy(silicon())$two_theta_deg,
    tolerance = 1e-9
  )
})

test_that("a descending scan gives the same lines", {
  scan <- read_example("srm640f-silicon.csv")$curves$.measures[[1]]
  reversed <- pattern_record(rev(scan$location), rev(scan$value))
  lines <- xrd_lines(
    reversed,
    cu_ka1(),
    min_prominence = 5,
    min_distance = 0.1
  )

  expect_equal(tidy(lines)$two_theta_deg, tidy(silicon())$two_theta_deg)
})

test_that("a position between samples is recovered", {
  known <- simulated_pattern(c(30.0043, 45.2971), c(100, 40))
  record <- pattern_record(known$angle, known$intensity)

  fitted <- tidy(xrd_lines(record, cu_ka1(), 1, 0))
  # Within 2% of the 0.01 degree step
  expect_lt(max(abs(fitted$two_theta_deg - c(30.0043, 45.2971))), 2e-4)

  highest <- tidy(xrd_lines(record, cu_ka1(), 1, 0, fit_top = 0))
  expect_equal(highest$two_theta_deg, c(30, 45.3))
  expect_equal(unique(highest$position_method), "highest point")
})

test_that("neighbors with a shallow valley are both marked", {
  close <- simulated_pattern(c(30, 30.09), c(100, 90))
  apart <- simulated_pattern(c(30, 30.3), c(100, 90))
  status <- function(x) {
    record <- pattern_record(x$angle, x$intensity)
    tidy(xrd_lines(record, cu_ka1(), 1, 0))$status
  }

  expect_equal(status(close), c("overlapped", "overlapped"))
  expect_equal(status(apart), c("resolved", "resolved"))
})

test_that("lines outside the reach of a component are not unresolved", {
  # Spacing below half of the K-alpha-2 wavelength
  edge <- simulated_pattern(175.5, 100, from = 170, to = 179)
  record <- pattern_record(edge$angle, edge$intensity)
  lines <- tidy(xrd_lines(record, cu_doublet(), 1, 0))

  expect_equal(lines$status, "resolved")
})

test_that("three components are each matched to the line they belong to", {
  # One spacing, with K-beta below and K-alpha-2 above the main line
  d <- 0.12
  wavelengths <- c(0.15405929, 0.15444079, 0.1392)
  at <- 2 * asin(wavelengths / (2 * d)) * 180 / pi
  known <- simulated_pattern(at, c(100, 50, 20), from = 65, to = 85)
  radiation <- xrd_radiation(
    "Cu Ka1",
    wavelengths[1],
    "nm",
    also_present = c("Cu Ka2" = wavelengths[2], "Cu Kb" = wavelengths[3])
  )
  record <- pattern_record(known$angle, known$intensity)
  lines <- tidy(xrd_lines(record, radiation, 1, 0))

  expect_equal(lines$component, c("Cu Kb", "Cu Ka1", "Cu Ka2"))
  expect_equal(lines$partner, c(2L, 3L, 2L))
  expect_equal(lines$d_spacing_nm, rep(d, 3), tolerance = 1e-5)
  expect_equal(lines$status, rep("resolved", 3))
})

test_that("inputs that cannot be used are rejected", {
  flat <- simulated_pattern(30, 100)
  record <- pattern_record(flat$angle, flat$intensity)

  expect_error(xrd_lines(flat, cu_ka1(), 1, 0), "measure_record")
  expect_error(xrd_lines(record, min_prominence = 1, min_distance = 0), "wavel")
  expect_error(xrd_lines(record, 0.154, 1, 0), "xrd_radiation")
  expect_error(xrd_lines(record, cu_ka1(), min_distance = 0), "min_prominence")
  expect_error(xrd_lines(record, cu_ka1(), min_prominence = 1), "min_distance")
  expect_error(xrd_lines(record, cu_ka1(), 0, 0), "greater than 0")
  expect_error(xrd_lines(record, cu_ka1(), 1, 0, curve_id = "z"), "no curve")

  gap <- pattern_record(flat$angle, replace(flat$intensity, 5, NA))
  expect_error(xrd_lines(gap, cu_ka1(), 1, 0), "missing intensities")
  expect_error(
    xrd_lines(measure::measure_record(), cu_ka1(), 1, 0),
    "one curve"
  )
})

test_that("a line is located from its own points only", {
  # The valley between these two is above half height
  close <- simulated_pattern(c(30, 30.13), c(100, 99), sd = 0.05)
  record <- pattern_record(close$angle, close$intensity)
  lines <- tidy(xrd_lines(record, cu_ka1(), 1, 0, fit_top = 0.5))

  expect_equal(nrow(lines), 2)
  expect_lt(max(abs(lines$two_theta_deg - c(30, 30.13))), 0.02)
  expect_equal(lines$status, c("overlapped", "overlapped"))
})

test_that("a fit that would reach the background is rejected", {
  pattern <- simulated_pattern(c(30, 50), c(100, 100))
  record <- pattern_record(pattern$angle, pattern$intensity)

  expect_error(xrd_lines(record, cu_ka1(), 1, 0, fit_top = 1), "0 and 0.5")
  lines <- tidy(xrd_lines(record, cu_ka1(), 1, 0, fit_top = 0.5))
  expect_equal(lines$two_theta_deg, c(30, 50), tolerance = 1e-6)
})
