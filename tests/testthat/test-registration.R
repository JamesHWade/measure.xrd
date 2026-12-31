test_that("loading the package registers one X-ray diffraction pack", {
  packs <- measure::measure_packs()
  pack <- packs[packs$name == "measure.xrd", ]

  expect_equal(nrow(pack), 1)
  expect_equal(pack$technique, "X-ray diffraction")
})

test_that("loading the package again keeps a single registration", {
  .onLoad(NULL, "measure.xrd")

  expect_equal(sum(measure::measure_packs()$name == "measure.xrd"), 1)
})
