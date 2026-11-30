c PORT/SLATEC I1MACH shim: standard Fortran input and output unit numbers.
c The authors' driver1.f and src.f use I1MACH(2) for NOUT; the archive does not
c ship i1mach.f. This shim lives outside the authors' tree.
      INTEGER FUNCTION I1MACH(I)
      INTEGER I
      IF (I .EQ. 1) THEN
         I1MACH = 5
      ELSE IF (I .EQ. 2) THEN
         I1MACH = 6
      ELSE
         I1MACH = 0
      END IF
      END
