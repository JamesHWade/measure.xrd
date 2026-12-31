.onLoad <- function(libname, pkgname) {
  measure::register_measure_pack(
    pack_name = pkgname,
    technique = "X-ray diffraction",
    description = "Line positions and d-spacings in powder patterns"
  )
}
