lab6_lines <- function(min_prominence = 30) {
  xrd_lines(
    read_example("srm660c-lab6.csv"),
    cu_doublet(),
    min_prominence = min_prominence,
    min_distance = 0.1
  )
}

test_that("the plot marks each line on the measured points", {
  lines <- lab6_lines()
  plot <- autoplot(lines)
  curve <- ggplot2::layer_data(plot, 1)
  marks <- ggplot2::layer_data(plot, 2)
  scan <- read_example("srm660c-lab6.csv")$curves$.measures[[1]]

  expect_equal(curve$x, scan$location)
  expect_equal(curve$y^2, scan$value)
  expect_equal(marks$x, tidy(lines)$two_theta_deg)
  expect_equal(marks$y^2, tidy(lines)$intensity)
  # The scan has 23 skipped ranges, and the curve does not cross them
  expect_equal(length(unique(curve$group)), 24)
  expect_match(plot$labels$y, "counts/s, square-root scale", fixed = TRUE)
})

test_that("negative intensities are drawn on a linear scale", {
  known <- simulated_pattern(30, 100)
  record <- pattern_record(known$angle, known$intensity - 2)
  plot <- autoplot(xrd_lines(record, cu_ka1(), 1, 0))

  expect_equal(min(ggplot2::layer_data(plot, 1)$y), -1)
  expect_equal(plot$labels$y, "Intensity")
})

test_that("the plot can be drawn on the default PDF device", {
  path <- withr::local_tempfile(fileext = ".pdf")
  grDevices::pdf(path)
  withr::defer(grDevices::dev.off())

  expect_no_error(print(autoplot(lab6_lines())))
})

test_that("a pattern without lines still prints and plots", {
  none <- lab6_lines(min_prominence = 1e6)

  expect_equal(nrow(tidy(none)), 0)
  expect_equal(names(tidy(none)), names(tidy(lab6_lines())))
  expect_output(print(none), "Lines: 0")
  expect_no_warning(ggplot2::ggplot_build(autoplot(none)))
})

test_that("printing counts the lines that need attention", {
  expect_snapshot(print(lab6_lines(), n = 6))
})

test_that("the report adds the line table to the core sections", {
  lines <- lab6_lines()
  sections <- measure::measure_report_sections(lines)

  expect_equal(sections[["Line positions"]], tidy(lines))
  expect_equal(
    sections[["Radiation"]]$wavelength_nm,
    c(0.15405929, 0.15444079)
  )
  expect_true("Measurements" %in% names(sections))
})

test_that("the report identifies the source file when there is one", {
  sections <- measure::measure_report_sections(lab6_lines())
  source <- sections[["Source files"]]

  expect_equal(source$source_name, "srm660c-lab6.csv")
  expect_match(source$source_sha256, "^12d6b5de15c0657b224a652abe6453e9c4ff01")

  known <- simulated_pattern(30, 100)
  record <- pattern_record(known$angle, known$intensity)
  sections <- measure::measure_report_sections(
    xrd_lines(record, cu_ka1(), 1, 0)
  )
  expect_null(sections[["Source files"]])
})
