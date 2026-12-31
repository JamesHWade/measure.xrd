# Measured patterns included with the package

Both files are certification scans of NIST line-position standards on a
Bragg-Brentano diffractometer with a copper tube and a goniometer radius
of 217.5 mm. Each file starts with its source, the changes made to it
and the measurement conditions.

## Usage

``` r
xrd_example(file = NULL)
```

## Source

Data by the National Institute of Standards and Technology:
[doi:10.18434/M32251](https://doi.org/10.18434/M32251) (SRM 640f) and
[doi:10.18434/mds2-2315](https://doi.org/10.18434/mds2-2315) (SRM 660c).

## Arguments

- file:

  File name. Leave it out to list the files.

## Value

The path of the file, or a vector of file names.

## Details

- `srm640f-silicon.csv`: SRM 640f, silicon. A Ge 111 monochromator
  passed only Cu K\\\alpha\\1. Continuous scan, 28,099 points.

- `srm660c-lab6.csv`: SRM 660c, lanthanum hexaboride. The beam contained
  Cu K\\\alpha\\1 and K\\\alpha\\2. One window per line, 5,332 points.

## Examples

``` r
xrd_example()
#> [1] "srm640f-silicon.csv" "srm660c-lab6.csv"   
readLines(xrd_example("srm640f-silicon.csv"), n = 18)
#>  [1] "# Source: National Institute of Standards and Technology, Diffraction Data for SRM 640f"
#>  [2] "# Dataset: https://doi.org/10.18434/M32251"                                             
#>  [3] "# File: cif_gen_20180612_073551.10.0.tan.cif"                                           
#>  [4] "# File SHA-256: fe9d7fbb914732fdcda8c87e979525142c5d35e31552c17c4c09b700112837d7"       
#>  [5] "# This data was created by employees of the National Institute of Standards and"        
#>  [6] "# Technology (NIST) and is not subject to copyright protection in the United"           
#>  [7] "# States (17 U.S.C. 105). It may be subject to foreign copyright. It is provided"       
#>  [8] "# AS IS without warranty. Terms: https://www.nist.gov/open/license"                     
#>  [9] "# Changed 2026-12-31: the angle and measured intensity columns were copied from"        
#> [10] "# the CIF to this CSV file and renamed. The numbers are unchanged. The"                 
#> [11] "# statistical weights and the NIST calculated profile were left out."                   
#> [12] "# Intensity unit: counts per second. The CIF does not name the unit. It follows"        
#> [13] "# from its weights, which are tau^2 / (counts + 1) for a counting time tau."            
#> [14] "# Specimen: SRM 640f silicon powder, 20.455 degrees C"                                  
#> [15] "# Radiation: Cu K-alpha-1, Ge 111 incident-beam monochromator"                          
#> [16] "# Geometry: Bragg-Brentano, goniometer radius 217.5 mm, PSD"                            
#> [17] "# Fitted specimen displacement: -0.01756 mm (not corrected here)"                       
#> [18] "two_theta_deg,intensity_cps"                                                            
```
