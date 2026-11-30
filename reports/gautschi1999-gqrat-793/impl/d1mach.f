c PORT/SLATEC D1MACH shim for IEEE double precision, written from the documented
c meaning of its four values (smallest positive, largest, relative spacing and
c radix spacing). 793.gz lists SrcLibs:port in Doc/PackingList but ships no
c d1mach.f; the authors' Makefile_dp links d1mach.o explicitly. This shim lives
c outside the authors' tree and changes no number in their code.
      DOUBLE PRECISION FUNCTION D1MACH(I)
      INTEGER I
      DOUBLE PRECISION V(4)
      SAVE V
      DATA V /2.2250738585072014D-308, 1.7976931348623157D+308,
     +        2.220446049250313D-16, 4.440892098500626D-16/
      D1MACH = V(I)
      END
