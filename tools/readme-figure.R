# Draws man/figures/README-silicon.png with the code shown in README.md.
# Run from the package root: Rscript tools/readme-figure.R
pkgload::load_all(quiet = TRUE)
pattern <- measure::measure_read_delim(
  xrd_example("srm640f-silicon.csv"),
  location = "two_theta_deg",
  value = c(xrd = "intensity_cps"),
  axis_name = "two_theta",
  axis_unit = "deg",
  value_unit = "counts/s"
)
lines <- xrd_lines(
  pattern,
  xrd_radiation("Cu Ka1", wavelength = 0.15405929, unit = "nm"),
  min_prominence = 5,
  min_distance = 0.1
)
ggplot2::ggsave(
  "man/figures/README-silicon.png",
  ggplot2::autoplot(lines),
  width = 7,
  height = 4,
  dpi = 144
)
