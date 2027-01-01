# DIAGNOSTIC ONLY (not the registered verdict): checks the means of the four waiting-time variables
# against Table 1 of the paper, and repeats the mean with T12 ~ geometric(0.8) as the text states.
# Same transcription as impl/warr2012.R; the registered value stays the one from that script.
dweibulldisc<-function(x,q,b){
  temp1=q^((x-1)^b)-q^(x^b); temp2=x-floor(x)
  temp3=temp2<1e-15 ; temp4<-x==0; temp1[temp4]<-0
  return(temp1*temp3)
}
p = 0.95
N = 2^17
support = 0:(N-1)
T21 = dweibulldisc(support,0.3,0.5)
T23 = dweibulldisc(support,0.5,0.7)
w = exp(-2*pi*1i*support/N)
F12_code = p*w/(1-(1-p)*w)
F21 = fft(T21); F23 = fft(T23)
pmf_of <- function(F) Re(fft(F, inverse=T))/N
mean_of <- function(pmf) sum(support*pmf)
var_of <- function(pmf) sum(support^2*pmf) - mean_of(pmf)^2
cat(sprintf("DIAG mean T12 (code, p=0.95) %.6f [Table 1: 1.2500]\n", mean_of(pmf_of(F12_code))))
cat(sprintf("DIAG mean T12 (geometric 0.8 as text) %.6f [Table 1: 1.2500]\n", mean_of(pmf_of(0.8*w/(1-0.2*w)))))
cat(sprintf("DIAG mean T21 %.6f [Table 1: 2.0769]\n", mean_of(T21)))
cat(sprintf("DIAG mean T23 %.6f [Table 1: 2.7300]\n", mean_of(T23)))
cat(sprintf("DIAG var T21 %.4f [Table 1: 9.0765]\n", var_of(T21)))
cat(sprintf("DIAG var T23 %.4f [Table 1: 9.4618]\n", var_of(T23)))
F12_geo = 0.8*w/(1-0.2*w)
pmf13_geo = pmf_of(((1-p)*F12_geo*F23)/(1-p*F12_geo*F21))
cat(sprintf("DIAG sum pmf13 (T12 geometric 0.8, p=0.95 kept) %.10f\n", sum(pmf13_geo)))
cat(sprintf("DIAG mean T13 (T12 geometric 0.8, p=0.95 kept) %.6f [paper 67.191]\n", mean_of(pmf13_geo)))
