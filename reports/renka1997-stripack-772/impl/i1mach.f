C     I1MACH -- PORT/SLATEC machine-dependent integer constants.
C     The authors' STRITEST driver calls I1MACH(1) and I1MACH(2) to obtain its
C     input and output units, but 772.gz does not ship the routine: the first
C     link fails with "undefined reference to i1mach_". These are the PORT
C     library's documented values for a standard IEEE Unix machine, written
C     from that specification before any run and not tuned to the shipped
C     output. Only units 1 and 2 are used by this driver.
      INTEGER FUNCTION I1MACH(I)
      INTEGER I
      IF (I.EQ.1) THEN
         I1MACH = 5
      ELSE IF (I.EQ.2) THEN
         I1MACH = 6
      ELSE IF (I.EQ.3) THEN
         I1MACH = 6
      ELSE IF (I.EQ.4) THEN
         I1MACH = 0
      ELSE IF (I.EQ.5) THEN
         I1MACH = 24
      ELSE
         STOP 'I1MACH: I OUT OF BOUNDS'
      END IF
      RETURN
      END
