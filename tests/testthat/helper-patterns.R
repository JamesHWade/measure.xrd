# Positions printed on the NIST certificates, degrees 2-theta for Cu K-alpha-1.
# https://tsapps.nist.gov/srmext/certificates/archives/640f.pdf
silicon_certificate <- c(
  28.441,
  47.301,
  56.120,
  69.127,
  76.373,
  88.026,
  94.947,
  106.702,
  114.085,
  127.535,
  136.882
)
# https://tsapps.nist.gov/srmext/certificates/660c.pdf
lab6_certificate <- c(
  21.358,
  30.385,
  37.442,
  43.507,
  48.958,
  53.990,
  63.220,
  67.549,
  71.747,
  75.846,
  79.872,
  83.847,
  87.794,
  95.673,
  99.645,
  103.663,
  107.752,
  111.936,
  116.248,
  120.726,
  130.413,
  135.805,
  141.780,
  148.685
)
silicon_a_nm <- 0.5431144
lab6_a_nm <- 0.4156826

cu_ka1 <- function() xrd_radiation("Cu Ka1", 0.15405929, "nm")
cu_doublet <- function() {
  xrd_radiation(
    "Cu Ka1",
    0.15405929,
    "nm",
    also_present = c("Cu Ka2" = 0.15444079)
  )
}

# Reading 28,099 rows takes seconds, so each file is read once. The declarations
# are set on the record afterwards.
example_records <- new.env()
read_example <- function(file, axis_name = "two_theta", axis_unit = "deg") {
  if (is.null(example_records[[file]])) {
    example_records[[file]] <- measure::measure_read_delim(
      xrd_example(file),
      location = "two_theta_deg",
      value = c(xrd = "intensity_cps"),
      value_unit = "counts/s"
    )
  }
  record <- example_records[[file]]
  record$curves$axis_name <- axis_name
  record$curves$axis_unit <- axis_unit
  record
}

pattern_record <- function(
  angle,
  intensity,
  axis_name = "two_theta",
  axis_unit = "deg"
) {
  measure::measure_record(
    samples = tibble::tibble(sample_id = "s"),
    injections = tibble::tibble(injection_id = "i", sample_id = "s"),
    channels = tibble::tibble(channel_id = "xrd"),
    curves = tibble::tibble(
      curve_id = "c",
      injection_id = "i",
      channel_id = "xrd",
      axis_name = axis_name,
      axis_unit = axis_unit,
      .measures = list(measure::new_measure_tbl(angle, intensity))
    )
  )
}

# Noise-free Gaussian lines, `sd` in degrees 2-theta
simulated_pattern <- function(at, height, sd = 0.03, from = 20, to = 60) {
  angle <- seq(from, to, by = 0.01)
  intensity <- rep(1, length(angle))
  for (i in seq_along(at)) {
    intensity <- intensity + height[i] * exp(-0.5 * ((angle - at[i]) / sd)^2)
  }
  list(angle = angle, intensity = intensity)
}
