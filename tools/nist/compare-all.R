# Compare every NIST certification scan with the independently calculated
# positions, and write one row per reference line and scan.
#
# Usage: Rscript tools/nist/compare-all.R DOWNLOAD_DIR
#
# DOWNLOAD_DIR holds the two archives named in make-extdata.py. The limits were
# posted before the comparison:
# https://github.com/JamesHWade/measure/issues/56#issuecomment-8261886747

suppressMessages(devtools::load_all(quiet = TRUE))

archives <- c(
  srm640f = "srm640f_cifs_20200601a.zip",
  srm660c = "srm_660c_cifs_20201029_081700.zip"
)
sha256 <- c(
  srm640f = "f135999e3c1639a9825b3d09c464756db569fab7d690ef028992daad8ffe0b96",
  srm660c = "92034d06498161db365420831fe35d91ec18bad4ed17385329a1761658da2c42"
)
radiation <- list(
  srm640f = xrd_radiation("Cu Ka1", 0.15405929, "nm"),
  srm660c = xrd_radiation(
    "Cu Ka1",
    0.15405929,
    "nm",
    also_present = c("Cu Ka2" = 0.15444079)
  )
)
# Counts per second. Chosen from the intensities and noise, not from agreement
# with the reference positions.
min_prominence <- c(srm640f = 5, srm660c = 30)
radius_mm <- 217.5

# The _meas or _calc block of a NIST pdCIF, as a record
read_block <- function(lines, kind) {
  start <- grep(paste0("^data_pd_proc_.*_", kind, "$"), lines)
  loop <- start + which(trimws(lines[-seq_len(start)]) == "loop_")[1]
  n <- grep("^_pd_proc_number_of_points", lines)
  n <- as.integer(sub("\\S+\\s+", "", lines[n[n > start][1]]))
  block <- utils::read.table(text = lines[loop + 3 + seq_len(n)])
  stopifnot(
    nrow(block) == n,
    identical(
      trimws(lines[loop + 1:2]),
      c("_pd_proc_2theta_corrected", "_pd_proc_intensity_total")
    )
  )
  measure::measure_record(
    samples = tibble::tibble(sample_id = "scan"),
    injections = tibble::tibble(injection_id = "scan", sample_id = "scan"),
    channels = tibble::tibble(channel_id = "xrd"),
    curves = tibble::tibble(
      curve_id = kind,
      injection_id = "scan",
      channel_id = "xrd",
      axis_name = "two_theta",
      axis_unit = "deg",
      .measures = list(measure::new_measure_tbl(block$V1, block$V2))
    )
  )
}

field <- function(lines, name) {
  as.numeric(sub(
    "\\S+\\s+",
    "",
    grepv(paste0("^", name, "\\s"), lines)[1]
  ))
}

compare_scan <- function(lines, srm, file, expected) {
  find <- function(kind) {
    all <- tidy(xrd_lines(
      read_block(lines, kind),
      radiation[[srm]],
      min_prominence = min_prominence[[srm]],
      min_distance = 0.1
    ))
    all[all$component == "Cu Ka1", ]
  }
  measured <- find("meas")
  model <- find("calc")
  nearest <- function(x, target) {
    vapply(target, function(t) which.min(abs(x - t)), integer(1))
  }
  measured_row <- nearest(measured$two_theta_deg, expected$two_theta_ka1)
  row <- measured[measured_row, ]
  angle <- read_block(lines, "meas")$curves$.measures[[1]]$location
  at <- match(row$highest_point_deg, angle)

  displacement <- field(lines, "_pd_spec_vertical_displacement_mm")
  theta <- expected$two_theta_ka1 / 2 * pi / 180
  allowance <- 2 * abs(displacement) * cos(theta) / radius_mm * 180 / pi
  limit <- 0.05 + if (srm == "srm660c") allowance else 0
  model_position <- model$two_theta_deg[
    nearest(model$two_theta_deg, row$two_theta_deg)
  ]
  data.frame(
    srm,
    file,
    displacement_mm = displacement,
    hkl = expected$hkl,
    expected_deg = expected$two_theta_ka1,
    observed_deg = round(row$two_theta_deg, 5),
    limit_deg = round(limit, 5),
    d_expected_nm = expected$d_nm,
    d_observed_nm = round(row$d_spacing_nm, 8),
    d_limit = signif(limit / 2 * pi / 180 / tan(theta), 4),
    nist_profile_deg = round(model_position, 5),
    step_deg = round(angle[at + 1] - angle[at], 4),
    status = row$status,
    other_ka1_lines = nrow(measured) - length(unique(measured_row))
  )
}

download <- commandArgs(TRUE)[1]
here <- "tools/nist"
expected <- utils::read.csv(
  file.path(here, "expected-positions.csv"),
  colClasses = c(hkl = "character")
)
out <- list()
for (srm in names(archives)) {
  path <- file.path(download, archives[[srm]])
  stopifnot(digest::digest(file = path, algo = "sha256") == sha256[[srm]])
  members <- utils::unzip(path, list = TRUE)$Name
  members <- sort(members[!grepl("__MACOSX", members) & grepl("cif$", members)])
  for (member in members) {
    con <- unz(path, member)
    lines <- readLines(con, warn = FALSE)
    close(con)
    out[[member]] <- compare_scan(
      lines,
      srm,
      member,
      expected[expected$srm == srm, ]
    )
  }
}
out <- do.call(rbind, out)
utils::write.csv(
  out,
  file.path(here, "comparison.csv"),
  row.names = FALSE,
  quote = FALSE
)

for (srm in names(archives)) {
  x <- out[out$srm == srm, ]
  offset <- abs(x$observed_deg - x$expected_deg)
  spacing <- abs(x$d_observed_nm / x$d_expected_nm - 1)
  model <- abs(x$observed_deg - x$nist_profile_deg)
  cat(sprintf(
    paste0(
      "%s: %d scans, %d lines\n",
      "  position within limit: %d (largest offset %.4f deg)\n",
      "  spacing within limit: %d (largest difference %.3f%%)\n",
      "  within two steps of the NIST profile: %d (largest %.4f deg)\n",
      "  scans with other K-alpha-1 lines: %d\n"
    ),
    srm,
    length(unique(x$file)),
    nrow(x),
    sum(offset <= x$limit_deg),
    max(offset),
    sum(spacing <= x$d_limit),
    100 * max(spacing),
    sum(model <= 2 * x$step_deg),
    max(model),
    length(unique(x$file[x$other_ka1_lines > 0]))
  ))
}
