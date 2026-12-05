! Rewritten from Netlib vanhuffel/dtls-doc, section 9.1; data layout is section 9.2.
program dtls_example
  implicit none
  integer, parameter :: lc=14, lm=10, ln=10, ll=4
  integer :: ldc, m, n, l, ldx, ierr, nl, rank, iwarn, i, j
  double precision :: c(lc,ln+ll), x(ln,ll), wrk(lm+ln+ll), s(ln+ll)
  double precision :: sdev, tol2
  character(len=1) :: mode
  ldc=lc
  ldx=ln
  read(5,11) m,n,l
  nl=n+l
  do i=1,m
    read(5,4) (c(i,j),j=1,nl)
  end do
  mode='X'
  sdev=1.0d-4
  tol2=1.0d-4
  call dtls(c,ldc,m,n,l,s,x,ldx,wrk,rank,sdev,tol2,mode,ierr,iwarn)
  write(6,7) ierr,iwarn
  write(6,14) rank
  write(6,9) (s(i),i=1,nl)
  write(6,13)
  do i=1,l
    write(6,10) i,(x(j,i),j=1,n)
  end do
4 format(4d15.0)
7 format(/' IERR = ',i3,'   IWARN = ',i3)
9 format(/' SINGULAR VALUES S(I) OF C = '/(' ',4d15.6))
10 format(/' X(*,'i2,') = '/(' ',4d15.6))
11 format(3i3)
13 format(/' TLS SOLUTION :'/1x,12('*'))
14 format(/' COMPUTED RANK =',i3)
end program dtls_example
