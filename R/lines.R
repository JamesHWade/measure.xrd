#' Find the lines in a powder pattern and convert them to d-spacings
#'
#' Detects lines in one measured pattern with measure's prominence algorithm,
#' locates each top, and applies first-order Bragg's law. The result keeps the
#' pattern, so [ggplot2::autoplot()] can mark every line on the original data.
#'
#' @param record A [measure::measure_record()], for example from
#'   [measure::measure_read_delim()]. The pattern must declare `axis_name`
#'   (`"two_theta"` or `"theta"`) and `axis_unit` (`"deg"` or `"rad"`).
#' @param radiation An [xrd_radiation()] object.
#' @param min_prominence Smallest rise above the surrounding signal that counts
#'   as a line, in the intensity unit of the pattern. There is no default,
#'   because the right value depends on the counting noise.
#' @param min_distance Smallest distance between two lines, in degrees
#'   \eqn{2\theta}. Of two closer maxima, the more prominent one is kept.
#' @param fit_top Fraction of the prominence, measured down from the top, used
#'   to locate the line, from 0 to 0.5. Below half height a parabola no longer
#'   describes a line. Use `0` to report the highest point instead.
#' @param curve_id Which curve to use when the record holds more than one.
#'
#' @section Position:
#' A parabola is fitted by least squares to the points around the highest one
#' that lie within `fit_top` of the prominence, and its vertex is the position.
#' The points stop at the lowest one before a neighboring line.
#' With fewer than four such points, or a vertex outside them, the highest point
#' is reported and `position_method` is `"highest point"`. In a finely sampled
#' pattern that usually means a noise spike. Raise `min_prominence` to drop it.
#'
#' Positions are as measured. Nothing is corrected for specimen displacement,
#' axial divergence, transparency or a zero error, so expect offsets of a few
#' hundredths of a degree from an ordinary laboratory instrument.
#'
#' @section Status:
#' - `"resolved"`: a separate line.
#' - `"overlapped"`: a neighboring line is so close that the signal between
#'   them stays above half the height of the smaller one. Each position is
#'   pulled toward the other line.
#' - `"unresolved"`: the radiation has a second component, but these settings
#'   found no separate maximum where its line should be. The position may be
#'   that of a blend.
#'
#' Two lines that merge into one maximum can only be noticed when the declared
#' radiation predicts both. Two reflections from the specimen that merge
#' completely are reported as one resolved line.
#'
#' @section Second component:
#' With `also_present` radiation, each line also predicts where the same spacing
#' would diffract the other wavelength. A smaller line within a quarter of the
#' separation from there is assigned to that component, and its d-spacing uses
#' that component's wavelength. The assignment rests on position alone.
#'
#' @return An `xrd_lines` object, which extends [measure::measure_results()].
#'   [tidy()] returns one row per line:
#'   - `line`: number in order of angle.
#'   - `two_theta_deg`, `position_method`: position and how it was found.
#'   - `highest_point_deg`, `intensity`, `prominence`: the highest measured
#'     point, its intensity and its rise above the surrounding signal.
#'   - `component`, `wavelength_nm`: radiation used for the spacing.
#'   - `partner`: number of the line with the same spacing from another
#'     component, if there is one. With more than two components, a line shows
#'     its first match, and each match points back to it.
#'   - `d_spacing_nm`, `order`: spacing and diffraction order, always 1.
#'   - `status`: see the section on status.
#'   - `algorithm`, `min_prominence`, `min_distance_deg`, `fit_top`: detection
#'     settings.
#'
#' @examples
#' record <- measure::measure_read_delim(
#'   xrd_example("srm640f-silicon.csv"),
#'   location = "two_theta_deg",
#'   value = c(xrd = "intensity_cps"),
#'   axis_name = "two_theta",
#'   axis_unit = "deg",
#'   value_unit = "counts/s"
#' )
#' lines <- xrd_lines(
#'   record,
#'   xrd_radiation("Cu Ka1", 0.15405929, "nm"),
#'   min_prominence = 5,
#'   min_distance = 0.1
#' )
#' lines
#'
#' # Each marker should sit on the top of a measured line
#' ggplot2::autoplot(lines)
#' @export
xrd_lines <- function(
  record,
  radiation,
  min_prominence,
  min_distance,
  fit_top = 0.2,
  curve_id = NULL
) {
  if (!measure::is_measure_record(record)) {
    cli::cli_abort(c(
      "{.arg record} must be a {.cls measure_record}.",
      "i" = "Read a text export with {.fn measure::measure_read_delim}."
    ))
  }
  if (missing(radiation)) {
    cli::cli_abort(c(
      "{.arg radiation} is required.",
      "i" = "Declare the wavelength with {.fn xrd_radiation}."
    ))
  }
  check_radiation(radiation)
  measure::validate_measure_record(record)
  rlang::check_number_decimal(min_prominence, allow_infinite = FALSE)
  if (min_prominence <= 0) {
    cli::cli_abort("{.arg min_prominence} must be greater than 0.")
  }
  rlang::check_number_decimal(min_distance, min = 0, allow_infinite = FALSE)
  rlang::check_number_decimal(fit_top, min = 0, max = 0.5)

  curve <- one_curve(record, curve_id)
  pattern <- curve$.measures[[1]]
  two_theta <- as_two_theta_deg(
    pattern$location,
    curve$axis_name,
    curve$axis_unit,
    pattern = TRUE
  )
  if (anyNA(pattern$value)) {
    cli::cli_abort("The pattern has missing intensities.")
  }
  by_angle <- order(two_theta)
  x <- two_theta[by_angle]
  y <- pattern$value[by_angle]

  found <- detect_lines(x, y, min_prominence, min_distance, fit_top)
  found <- assign_components(found, radiation)
  found$status <- line_status(found, x, y, radiation)
  found$algorithm <- rep("prominence", nrow(found))
  found$min_prominence <- rep(min_prominence, nrow(found))
  found$min_distance_deg <- rep(min_distance, nrow(found))
  found$fit_top <- rep(fit_top, nrow(found))

  injection <- match(curve$injection_id, record$injections$injection_id)
  data <- tibble::tibble(
    sample_id = record$injections$sample_id[injection],
    curve_id = curve$curve_id,
    pattern = measure::new_measure_list(list(measure::new_measure_tbl(x, y)))
  )
  out <- measure::measure_results(
    data,
    measures = "pattern",
    id_cols = c("sample_id", "curve_id"),
    source_record = record
  )
  out$lines <- found
  out$radiation <- radiation
  out$declared <- list(
    axis_name = curve$axis_name,
    axis_unit = curve$axis_unit,
    value_unit = curve$value_unit
  )
  class(out) <- c("xrd_lines", class(out))
  out
}

one_curve <- function(record, curve_id, call = rlang::caller_env()) {
  ids <- record$curves$curve_id
  if (is.null(curve_id)) {
    if (length(ids) != 1L) {
      cli::cli_abort(
        c(
          "{.arg record} must hold one curve, not {length(ids)}.",
          "i" = "Choose one with {.arg curve_id}."
        ),
        call = call
      )
    }
    curve_id <- ids
  }
  rlang::check_string(curve_id, call = call)
  if (!curve_id %in% ids) {
    cli::cli_abort("{.arg record} has no curve {.val {curve_id}}.", call = call)
  }
  record$curves[match(curve_id, ids), ]
}

detect_lines <- function(x, y, min_prominence, min_distance, fit_top) {
  detect <- measure::get_peak_algorithm("prominence")$algorithm_fn
  peaks <- detect(
    x,
    y,
    min_prominence = min_prominence,
    min_distance = min_distance
  )
  apex <- match(peaks$location, x)
  # The bases are absent when no line was found
  bases <- pmax(
    y[match(peaks[["prominence_left_base"]], x)],
    y[match(peaks[["prominence_right_base"]], x)]
  )
  prominence <- y[apex] - bases
  valleys <- vapply(
    seq_len(max(length(apex) - 1L, 0L)),
    function(i) apex[i] - 1L + which.min(y[apex[i]:apex[i + 1L]]),
    numeric(1)
  )
  from <- c(1L, valleys)
  to <- c(valleys, length(y))
  tops <- lapply(seq_along(apex), function(i) {
    own <- from[i]:to[i]
    locate_top(
      x[own],
      y[own],
      apex[i] - from[i] + 1L,
      y[apex[i]] - fit_top * prominence[i]
    )
  })
  tibble::tibble(
    line = seq_along(apex),
    two_theta_deg = vapply(tops, `[[`, numeric(1), "position"),
    position_method = vapply(tops, `[[`, character(1), "method"),
    highest_point_deg = x[apex],
    intensity = y[apex],
    prominence = prominence
  )
}

# Vertex of a least-squares parabola through the points above `threshold`
locate_top <- function(x, y, apex, threshold) {
  highest <- list(position = x[apex], method = "highest point")
  low <- which(y < threshold)
  from <- max(c(low[low < apex], 0L)) + 1L
  to <- min(c(low[low > apex], length(y) + 1L)) - 1L
  top <- from:to
  if (length(top) < 4L) {
    return(highest)
  }
  u <- x[top] - x[apex]
  fit <- stats::lm.fit(cbind(1, u, u^2), y[top])$coefficients
  if (anyNA(fit) || fit[[3]] >= 0) {
    return(highest)
  }
  vertex <- -fit[[2]] / (2 * fit[[3]])
  if (vertex < min(u) || vertex > max(u)) {
    return(highest)
  }
  list(position = x[apex] + vertex, method = "parabola")
}

# Pairs each line with the smaller line that another component would produce
assign_components <- function(lines, radiation) {
  n <- nrow(lines)
  component <- rep(1L, n)
  partner <- rep(NA_integer_, n)
  for (k in seq_len(nrow(radiation))[-1]) {
    expected <- second_position(lines$two_theta_deg, radiation, k)
    for (i in seq_len(n)) {
      if (component[i] != 1L || is.nan(expected[i])) {
        next
      }
      reach <- abs(expected[i] - lines$two_theta_deg[i]) / 4
      off <- abs(lines$two_theta_deg - expected[i])
      free <- component == 1L &
        is.na(partner) &
        lines$intensity < lines$intensity[i]
      match <- which(free & seq_len(n) != i & off <= reach)
      if (length(match)) {
        match <- match[which.min(off[match])]
        component[match] <- k
        partner[match] <- lines$line[i]
        if (is.na(partner[i])) {
          partner[i] <- lines$line[match]
        }
      }
    }
  }
  lines$component <- radiation$component[component]
  lines$partner <- partner
  lines$wavelength_nm <- radiation$wavelength_nm[component]
  lines$order <- rep(1L, n)
  lines$d_spacing_nm <- bragg_d(lines$two_theta_deg, lines$wavelength_nm)
  lines
}

second_position <- function(two_theta_deg, radiation, k) {
  d <- bragg_d(two_theta_deg, radiation$wavelength_nm[[1]])
  bragg_two_theta(d, radiation$wavelength_nm[[k]])
}

line_status <- function(lines, x, y, radiation) {
  n <- nrow(lines)
  status <- rep("resolved", n)

  # A declared component without a maximum of its own may be inside the line
  first <- lines$component == radiation$component[[1]]
  for (k in seq_len(nrow(radiation))[-1]) {
    paired <- lines$partner[lines$component == radiation$component[[k]]]
    diffracts <- !is.nan(second_position(lines$two_theta_deg, radiation, k))
    status[first & diffracts & !lines$line %in% paired] <- "unresolved"
  }

  for (i in seq_len(max(n - 1L, 0L))) {
    pair <- c(i, i + 1L)
    big <- pair[which.max(lines$intensity[pair])]
    background <- lines$intensity[big] - lines$prominence[big]
    between <- x >= lines$highest_point_deg[i] &
      x <= lines$highest_point_deg[i + 1L]
    valley <- min(y[between]) - background
    if (valley > (min(lines$intensity[pair]) - background) / 2) {
      status[pair][status[pair] == "resolved"] <- "overlapped"
    }
  }
  status
}
