#' Convert a diffraction angle to a d-spacing
#'
#' Applies Bragg's law in first order, \eqn{d = \lambda / (2 \sin\theta)}. You
#' have to say whether the angle is \eqn{\theta} or \eqn{2\theta} and whether it
#' is in degrees or radians, because either mistake gives a believable number.
#'
#' @param angle Numeric vector of angles.
#' @param radiation An [xrd_radiation()] object. The first component supplies
#'   the wavelength.
#' @param axis `"two_theta"` or `"theta"`.
#' @param unit `"deg"` or `"rad"`.
#'
#' @return A numeric vector of d-spacings in nanometers.
#'
#' @examples
#' cu <- xrd_radiation("Cu Ka1", 0.15405929, "nm")
#'
#' # The 111 line of silicon, 0.31357 nm
#' xrd_d_spacing(28.441, cu, axis = "two_theta", unit = "deg")
#' @export
xrd_d_spacing <- function(angle, radiation, axis, unit) {
  if (!is.numeric(angle)) {
    cli::cli_abort("{.arg angle} must be numeric.")
  }
  check_radiation(radiation)
  if (missing(axis)) {
    axis <- NULL
  }
  if (missing(unit)) {
    unit <- NULL
  }
  two_theta <- as_two_theta_deg(angle, axis, unit)
  bragg_d(two_theta, radiation$wavelength_nm[[1]])
}

bragg_d <- function(two_theta_deg, wavelength_nm) {
  wavelength_nm / (2 * sinpi(two_theta_deg / 360))
}

# NaN where the spacing is too small to diffract this wavelength
bragg_two_theta <- function(d_nm, wavelength_nm) {
  s <- wavelength_nm / (2 * d_nm)
  s[s > 1] <- NaN
  2 * asin(s) * 180 / pi
}

axis_names <- c(
  two_theta = "two_theta",
  "2theta" = "two_theta",
  "2\u03b8" = "two_theta",
  theta = "theta",
  "\u03b8" = "theta"
)
axis_units <- c(
  deg = "deg",
  degree = "deg",
  degrees = "deg",
  "\u00b0" = "deg",
  rad = "rad",
  radian = "rad",
  radians = "rad"
)

match_declaration <- function(x, choices, what, options, call) {
  if (is.null(x) || (length(x) == 1L && is.na(x))) {
    cli::cli_abort(
      c(
        "The {what} is not declared.",
        "i" = "Declare it as {.or {.val {options}}}. It is never guessed from the numbers."
      ),
      call = call
    )
  }
  found <- if (is.character(x) && length(x) == 1L) {
    unname(choices[tolower(x)])
  } else {
    NA_character_
  }
  if (is.na(found)) {
    cli::cli_abort(
      "The {what} must be {.or {.val {options}}}, not {.val {x}}.",
      call = call
    )
  }
  found
}

# Returns 2-theta in degrees. Rejects values that the declaration rules out.
as_two_theta_deg <- function(
  angle,
  axis,
  unit,
  pattern = FALSE,
  call = rlang::caller_env()
) {
  axis <- match_declaration(
    axis,
    axis_names,
    "angle axis",
    c("two_theta", "theta"),
    call
  )
  unit <- match_declaration(
    unit,
    axis_units,
    "angle unit",
    c("deg", "rad"),
    call
  )
  out <- angle * if (axis == "theta") 2 else 1
  out <- out * if (unit == "rad") 180 / pi else 1

  known <- out[!is.na(out)]
  if (any(known <= 0 | known >= 180)) {
    cli::cli_abort(
      c(
        "Diffraction angles must give a 2\u03b8 between 0 and 180 degrees.",
        "x" = "Read as {axis} in {unit}, they span {signif(min(known), 5)} to {signif(max(known), 5)} degrees 2\u03b8.",
        "i" = "Check the declared axis and unit."
      ),
      call = call
    )
  }
  # A whole pattern below pi degrees 2-theta is far more likely to be radians.
  if (pattern && unit == "deg" && length(known) && max(known) <= pi) {
    cli::cli_abort(
      c(
        "The pattern is declared in degrees but ends at {signif(max(known), 4)} degrees 2\u03b8.",
        "i" = "Angles in radians look like this. If so, declare the unit as {.val rad}.",
        "i" = "Patterns measured only below 3.14 degrees 2\u03b8 are not supported."
      ),
      call = call
    )
  }
  out
}
