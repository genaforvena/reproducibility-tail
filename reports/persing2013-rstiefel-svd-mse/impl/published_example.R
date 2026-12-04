# Transcribed from Hoff (2013), arXiv:1304.3673v1, Section 2.2, pp. 5–6.
# The statements below preserve the article's R code; the final VALUE line is
# the report harness for the registered output.
library(rstiefel)
set.seed(1)
m<-60 ; n<-40 ; R0<-4
U0<-rustiefel(m,R0)
V0<-rustiefel(n,R0)
D0<-diag(sort(rexp(R0),decreasing=TRUE))*sqrt(m*n)
M0<-U0%*%D0%*%t(V0)
Y<-M0 + matrix(rnorm(n*m),m,n)
nu0<-1 ; s20<-1
eta0<-1 ; t20<-1
R<-6
tmp<-svd(Y) ; U<-tmp$u[,1:R] ; V<-tmp$v[,1:R] ; D<-diag(tmp$d[1:R])
s2<-var(c(Y-U%*%D%*%t(V)))
t2<-mean(diag(D^2))
MPS<-matrix(0,m,n) ; DPS<-NULL
for(s in 1:2500)
{
  U<-rmf.matrix(Y%*%V%*%D/s2)
  V<-rmf.matrix(t(Y)%*%U%*%D/s2)

  vd<-1/(1/s2+1/t2)
  ed<-vd*(diag(t(U)%*%Y%*%V)/s2 )
  D<-diag(rnorm(R,ed,sqrt(vd)))

  s2<-1/rgamma(1, (nu0+m*n)/2 , (nu0*s20 + sum((Y-U%*%D%*%t(V))^2))/2 )
  t2<-1/rgamma(1, (eta0+R)/2, (eta0*t20 + sum(D^2))/2)

  if(s%%5==0)
  {
    DPS<-rbind(DPS,sort(diag(abs(D)),decreasing=TRUE))
    M<-U%*%D%*%t(V)
    MPS<-MPS+M
  }
}
M.b1<-MPS/dim(DPS)[1]
ours<-mean( (M0-M.b1)^2 )
cat("VALUE posterior_mean_matrix_mse", format(ours, digits=17, scientific=FALSE), "\n")
