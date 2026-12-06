C     Portability shim for the authors' explicitly nonportable TIMER.
C     The paper's example does not claim elapsed time; this supplies the
C     UNIX ETIME interface with standard CPU_TIME on this platform.
      REAL FUNCTION ETIME(TARRAY)
      REAL TARRAY(2), TOTAL
      CALL CPU_TIME(TOTAL)
      TARRAY(1) = TOTAL
      TARRAY(2) = 0.0
      ETIME = TOTAL
      RETURN
      END
