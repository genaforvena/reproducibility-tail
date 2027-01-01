# Transcription of the Appendix "R Code" of Warr (2012), arXiv:1212.6546v1, PDF page 13.
# Code kept verbatim from the paper's printed script (pdftotext of the arXiv v1 PDF); no edits
# to the computation. Only addition: the final lines that print the registered claim value.
# Paper: T13* mean 67.191 (Table 1, page 11), registered tolerance 0.001.

##Discrete Weibull PMF
dweibulldisc<-function(x,q,b){
  temp1=q^((x-1)^b)-q^(x^b); temp2=x-floor(x)
  temp3=temp2<1e-15 ; temp4<-x==0; temp1[temp4]<-0
  return(temp1*temp3)
}

##p is the probability of the treatment facility will be fixed
## before the holding tank becomes full
p = 0.95

N = 2^17
support = 0:(N-1)

## The DFT samples of the two of the transition distributions
T21 = dweibulldisc(support,0.3,0.5)
T23 = dweibulldisc(support,0.5,0.7)

## The Fourier transforms of the 3 transition distributions
F12 = p*exp(-2*pi*1i*support/N)/(1-(1-p)*exp(-2*pi*1i*support/N))
F21 = fft(T21); F23 = fft(T23)

## The Fourier transform of the first passage distribution from
## state 1 to state 3
F_1st_Pas_13 = ((1-p)*F12*F23)/(1-p*F12*F21)

## The first passage PMF from state 1 to state 3
T_1st_Pas_13 = 1/N*Re( fft(F_1st_Pas_13,inverse=T) )

## Added for the rerun (not in the paper): the registered quantity and basic sanity checks.
pmf_sum <- sum(T_1st_Pas_13)
mean_T13 <- sum(support * T_1st_Pas_13)
cat(sprintf("CHECK pmf_sum %.10f\n", pmf_sum))
cat(sprintf("CHECK min_pmf %.6e\n", min(T_1st_Pas_13)))
cat(sprintf("VALUE mean of T13* (first passage, state 1 to state 3) %.6f\n", mean_T13))
