# printing counts the lines that need attention

    Code
      print(lab6_lines(), n = 6)
    Output
      <xrd_lines>
        Sample: srm660c-lab6
        Angle axis: two_theta in deg
        Radiation: Cu Ka1, 0.15405929 nm
        Radiation: Cu Ka2, 0.15444079 nm
        Lines: 45 (40 resolved, 2 overlapped, 3 unresolved)
      # A tibble: 45 x 5
         line two_theta_deg component d_spacing_nm status    
        <int>     <num:.3!> <chr>        <num:.5!> <chr>     
      1     1        21.382 Cu Ka1         0.41523 unresolved
      2     2        30.412 Cu Ka1         0.29368 unresolved
      3     3        37.471 Cu Ka1         0.23982 unresolved
      4     4        43.536 Cu Ka1         0.20771 overlapped
      5     5        43.650 Cu Ka2         0.20771 overlapped
      6     6        48.988 Cu Ka1         0.18580 resolved  
      # i 39 more rows
      Use tidy() for every column, including the detection settings.

