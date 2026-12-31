test_that("the copyright file names the source file of every example", {
  copyrights <- readLines(system.file("COPYRIGHTS", package = "measure.xrd"))
  prefix <- "# File SHA-256: "
  for (name in xrd_example()) {
    lines <- readLines(xrd_example(name), n = 20)
    digest <- sub(prefix, "", lines[startsWith(lines, prefix)], fixed = TRUE)
    expect_match(digest, "^[0-9a-f]{64}$")
    expect_true(any(grepl(digest, copyrights, fixed = TRUE)), info = name)
  }
})
