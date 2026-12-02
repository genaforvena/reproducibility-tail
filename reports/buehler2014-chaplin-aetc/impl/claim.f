      program claim
      implicit none
      double complex HPL4,res,z
c     Registered Section 5.3 Table 2 value: H(0,1,0,-1; 0.5).
      z=dcmplx(0.5d0,0d0)
      res=HPL4(0,1,0,-1,z)
      write(*,'(A,1PE24.17)') 'VALUE hpl4_real ',dreal(res)
      end
