# Cu K-alpha wavelengths in nm. K-alpha-1 is the value printed on the NIST SRM
# 640f and 660c certificates. K-alpha-2 is the line maximum in table IV of
# Mendenhall et al. (2017), doi:10.1088/1361-6455/aa6c4a.
known_wavelengths <- c("Cu Ka1" = 0.15405929, "Cu Ka2" = 0.15444079)

# Far above the spread between published Cu values (about 2e-5) and far below
# the offset of the intensity-weighted K-alpha average (8e-4).
known_wavelength_tolerance <- 1e-4

#' Declare the radiation used to measure a pattern
#'
#' A d-spacing is only as good as the wavelength behind it, so measure.xrd has
#' no default wavelength. Declare the component that defines the line positions,
#' its wavelength and the unit. If the beam contained a second component that
#' was not removed, such as Cu K\eqn{\alpha}{alpha}2, declare that too.
#'
#' @param component Name of the component that defines the line positions, such
#'   as `"Cu Ka1"`.
#' @param wavelength Wavelength of that component.
#' @param unit Unit of every wavelength in the call: `"nm"` or `"angstrom"`.
#' @param also_present Optional named vector with the wavelengths of other
#'   components in the beam, as in `c("Cu Ka2" = 0.15444079)`.
#'
#' @details
#' Wavelengths must lie between 0.01 and 0.3 nm. A component named `"Cu Ka1"` or
#' `"Cu Ka2"` must also match its published wavelength to 1 part in 10,000. That
#' catches a wrong unit, a wrong anode and the weighted K\eqn{\alpha}{alpha}
#' average, 0.15418 nm. Wavelengths under any other name are used as declared,
#' and the printed object says that they were not checked.
#'
#' @return An `xrd_radiation` object: a tibble with one row per component and
#'   columns `component`, `wavelength_nm` and `checked`. The first row is the
#'   component that defines the line positions.
#'
#' @references
#' Mendenhall, M. H., et al. (2017). High-precision measurement of the x-ray Cu
#' K\eqn{\alpha}{alpha} spectrum. *Journal of Physics B*, 50, 115004.
#' \doi{10.1088/1361-6455/aa6c4a}
#'
#' @examples
#' # A monochromator passed only one component
#' xrd_radiation("Cu Ka1", 0.15405929, "nm")
#'
#' # A graphite analyzer leaves both
#' xrd_radiation(
#'   "Cu Ka1", 1.5405929, "angstrom",
#'   also_present = c("Cu Ka2" = 1.5444079)
#' )
#' @export
xrd_radiation <- function(component, wavelength, unit, also_present = NULL) {
  if (missing(wavelength) || is.null(wavelength)) {
    cli::cli_abort(c(
      "{.arg wavelength} is required.",
      "i" = "There is no default, because a d-spacing depends on it directly."
    ))
  }
  if (missing(unit) || is.null(unit)) {
    cli::cli_abort(
      "{.arg unit} is required. Use {.val nm} or {.val angstrom}."
    )
  }
  rlang::check_string(component, allow_empty = FALSE)
  rlang::check_number_decimal(wavelength, allow_infinite = FALSE)
  unit <- rlang::arg_match0(unit, c("nm", "angstrom"))
  if (
    !is.null(also_present) &&
      (!is.numeric(also_present) ||
        !length(also_present) ||
        !rlang::is_named(also_present))
  ) {
    cli::cli_abort(
      "{.arg also_present} must be a named numeric vector of wavelengths."
    )
  }

  names <- c(component, names(also_present))
  if (anyDuplicated(names)) {
    cli::cli_abort("Each radiation component must have its own name.")
  }
  nm <- unname(c(wavelength, also_present)) / if (unit == "nm") 1 else 10
  outside <- !is.finite(nm) | nm < 0.01 | nm > 0.3
  if (any(outside)) {
    cli::cli_abort(c(
      "{.val {names[outside]}} must have a wavelength from 0.01 to 0.3 nm.",
      "x" = "The declared value is {signif(nm[outside], 6)} nm.",
      "i" = "Check that {.arg unit} is right. 1 nm is 10 angstroms."
    ))
  }

  known <- known_wavelengths[names]
  wrong <- !is.na(known) & abs(nm / known - 1) > known_wavelength_tolerance
  if (any(wrong)) {
    first <- which(wrong)[1]
    cli::cli_abort(c(
      "{.val {names[first]}} does not have a wavelength of {signif(nm[first], 7)} nm.",
      "i" = "The published value is {known[[first]]} nm.",
      "i" = "Check the unit, the anode and whether the value is a K-alpha average."
    ))
  }

  out <- tibble::tibble(
    component = names,
    wavelength_nm = nm,
    checked = !is.na(unname(known))
  )
  class(out) <- c("xrd_radiation", class(out))
  out
}

#' @export
print.xrd_radiation <- function(x, ...) {
  role <- c("defines line positions", rep("also present", nrow(x) - 1L))
  note <- ifelse(x$checked, "", ", wavelength not checked")
  cat("<xrd_radiation>\n")
  cat(
    sprintf(
      "  %s: %s nm (%s%s)\n",
      x$component,
      format(x$wavelength_nm, digits = 8),
      role,
      note
    ),
    sep = ""
  )
  invisible(x)
}

check_radiation <- function(x, call = rlang::caller_env()) {
  if (!inherits(x, "xrd_radiation")) {
    cli::cli_abort(
      c(
        "{.arg radiation} must come from {.fn xrd_radiation}.",
        "i" = "The wavelength and its unit have to be declared."
      ),
      call = call
    )
  }
}
