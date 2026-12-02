C Minimal no-op CERNLIB HBOOK adapter for the registered cross-section claim.
C The paper's Sample 2 metric is printed by WWGENPV; HBOOK only stores the
C generated event ntuple, which is outside the registered claim.
      SUBROUTINE HLIMIT(LIMIT)
      INTEGER LIMIT
      RETURN
      END

      SUBROUTINE HROPEN(LUN,TOP,FILE,CHOPT,LRECL,ISTAT)
      INTEGER LUN,LRECL,ISTAT
      CHARACTER*(*) TOP,FILE,CHOPT
      ISTAT=0
      RETURN
      END

      SUBROUTINE HBOOKN(ID,TITLE,NVAR,CHBLOCK,NWT,CHTAGS)
      INTEGER ID,NVAR,NWT
      CHARACTER*(*) TITLE,CHBLOCK,CHTAGS(*)
      RETURN
      END

      SUBROUTINE HFN(ID,EVENT)
      INTEGER ID
      REAL EVENT(*)
      RETURN
      END

      SUBROUTINE HROUT(ID,ICYCLE,OPTION)
      INTEGER ID,ICYCLE
      CHARACTER*(*) OPTION
      RETURN
      END

      SUBROUTINE HREND(TOP)
      CHARACTER*(*) TOP
      RETURN
      END
