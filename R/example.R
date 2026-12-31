#' Measured patterns included with the package
#'
#' Both files are certification scans of NIST line-position standards on a
#' Bragg-Brentano diffractometer with a copper tube and a goniometer radius of
#' 217.5 mm. Each file starts with its source, the changes made to it and the
#' measurement conditions.
#'
#' - `srm640f-silicon.csv`: SRM 640f, silicon. A Ge 111 monochromator passed
#'   only Cu K\eqn{\alpha}{alpha}1. Continuous scan, 28,099 points.
#' - `srm660c-lab6.csv`: SRM 660c, lanthanum hexaboride. The beam contained Cu
#'   K\eqn{\alpha}{alpha}1 and K\eqn{\alpha}{alpha}2. One window per line, 5,332
#'   points.
#'
#' @param file File name. Leave it out to list the files.
#' @return The path of the file, or a vector of file names.
#' @source
#' Data by the National Institute of Standards and Technology:
#' \doi{10.18434/M32251} (SRM 640f) and \doi{10.18434/mds2-2315} (SRM 660c).
#' @examples
#' xrd_example()
#' readLines(xrd_example("srm640f-silicon.csv"), n = 18)
#' @export
xrd_example <- function(file = NULL) {
  if (is.null(file)) {
    return(dir(
      system.file("extdata", package = "measure.xrd"),
      pattern = "[.]csv$"
    ))
  }
  system.file("extdata", file, package = "measure.xrd", mustWork = TRUE)
}
