#' Work with the lines found in a pattern
#'
#' @param x,object An [xrd_lines()] result.
#' @param ... Passed to the core methods, or unused.
#'
#' @return `tidy()` returns the table of lines. `autoplot()` returns a ggplot of
#'   the measured pattern with a marker at the position and highest intensity
#'   of each line. The intensity axis uses a square-root scale so that weak
#'   lines stay visible, unless an intensity is negative. The curve is broken
#'   where the scan skipped a range. `measure_report_sections()` adds the line
#'   table, the radiation and the source file digests to the core sections, for
#'   use with [measure::render_measure_report()].
#' @name xrd_lines_methods
NULL

#' @rdname xrd_lines_methods
#' @export
tidy.xrd_lines <- function(x, ...) {
  x$lines
}

#' @rdname xrd_lines_methods
#' @export
print.xrd_lines <- function(x, ...) {
  lines <- x$lines
  count <- function(status) sum(lines$status == status)
  cat("<xrd_lines>\n")
  cat("  Sample: ", x$data$sample_id, "\n", sep = "")
  cat(
    "  Angle axis: ",
    x$declared$axis_name,
    " in ",
    x$declared$axis_unit,
    "\n",
    sep = ""
  )
  cat(
    sprintf(
      "  Radiation: %s, %s nm\n",
      x$radiation$component,
      format(x$radiation$wavelength_nm, digits = 8)
    ),
    sep = ""
  )
  cat(
    sprintf(
      "  Lines: %d (%d resolved, %d overlapped, %d unresolved)\n",
      nrow(lines),
      count("resolved"),
      count("overlapped"),
      count("unresolved")
    )
  )
  shown <- lines[c("line", "two_theta_deg", "component", "d_spacing_nm")]
  shown$two_theta_deg <- tibble::num(shown$two_theta_deg, digits = 3)
  shown$d_spacing_nm <- tibble::num(shown$d_spacing_nm, digits = 5)
  shown$status <- lines$status
  print(shown, ...)
  cat("Use tidy() for every column, including the detection settings.\n")
  invisible(x)
}

#' @rdname xrd_lines_methods
#' @export
autoplot.xrd_lines <- function(object, ...) {
  pattern <- tibble::as_tibble(object$data$pattern[[1]])
  step <- diff(pattern$location)
  pattern$run <- cumsum(c(TRUE, step > 10 * stats::median(step)))
  lines <- object$lines
  lines$status <- factor(
    lines$status,
    c("resolved", "overlapped", "unresolved")
  )
  several <- nrow(object$radiation) > 1L
  sqrt_scale <- min(pattern$value) >= 0
  unit <- c(
    if (!is.na(object$declared$value_unit)) object$declared$value_unit,
    if (sqrt_scale) "square-root scale"
  )

  plot <- ggplot2::ggplot(
    pattern,
    ggplot2::aes(.data$location, .data$value)
  ) +
    ggplot2::geom_line(
      ggplot2::aes(group = .data$run),
      linewidth = 0.3,
      colour = "grey35"
    ) +
    ggplot2::labs(
      # Plotmath, because R's default PDF device cannot draw a literal theta
      x = quote("Diffraction angle " * 2 * theta * " (degrees)"),
      y = paste0(
        "Intensity",
        if (length(unit)) paste0(" (", toString(unit), ")")
      )
    ) +
    ggplot2::theme_minimal()
  if (sqrt_scale) {
    plot <- plot + ggplot2::scale_y_sqrt()
  }
  if (!nrow(lines)) {
    return(plot)
  }
  plot +
    ggplot2::geom_point(
      data = lines,
      ggplot2::aes(
        .data$two_theta_deg,
        .data$intensity,
        colour = .data$status,
        shape = if (several) .data$component
      ),
      size = 2
    ) +
    ggplot2::scale_colour_manual(
      values = c(
        resolved = "#0072B2",
        overlapped = "#E69F00",
        unresolved = "#D55E00"
      )
    ) +
    ggplot2::labs(colour = "Line", shape = if (several) "Component")
}

#' @rdname xrd_lines_methods
#' @export
measure_report_sections.xrd_lines <- function(x, ...) {
  sections <- NextMethod()
  sections[["Line positions"]] <- x$lines
  sections[["Radiation"]] <- tibble::as_tibble(unclass(x$radiation))
  sources <- x$provenance$sources
  if (nrow(sources)) {
    sections[["Source files"]] <- sources[c("source_name", "source_sha256")]
  }
  sections
}
