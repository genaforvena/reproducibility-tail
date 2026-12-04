setwd('/work/HLAG/code/Application/FRED')
suppressPackageStartupMessages({
  library(Rcpp)
  library(RcppArmadillo)
  library(RcppEigen)
  library(MASS)
  library(methods)
  library(zoo)
})
source('mainfunctionsinR.R')
source('factorfunctions.R')
Rcpp::sourceCpp('mainfunctionsinC.cpp')
Rcpp::sourceCpp('auxftc.cpp')
load('data_FRED_QD_current_all.RData')
data <- data_FRED_QD_current_all
mediumlargeset <- c(which(colnames(data)=='GDPC1'), which(colnames(data)=='CPIAUCSL'),
  which(colnames(data)=='FEDFUNDS'), which(colnames(data)=='PPIACO'),
  which(colnames(data)=='CMRMTSPLx'), which(colnames(data)=='TABSHNOx'),
  which(colnames(data)=='M2REAL'), which(colnames(data)=='PCECC96'),
  which(colnames(data)=='INDPRO'), which(colnames(data)=='CUMFNS'),
  which(colnames(data)=='UNRATE'), which(colnames(data)=='HOUST'),
  which(colnames(data)=='WPSFD49207'), which(colnames(data)=='PCECTPI'),
  which(colnames(data)=='COMPRNFB'), which(colnames(data)=='M1REAL'),
  which(colnames(data)=='S.P..indust'), which(colnames(data)=='GS10'),
  which(colnames(data)=='EXUSUKx'), which(colnames(data)=='PAYEMS'),
  which(colnames(data)=='GS10TB3Mx'), which(colnames(data)=='TLBSNNCBx'),
  which(colnames(data)=='RSAFSx'), which(colnames(data)=='AMDMNOx'),
  which(colnames(data)=='PPICMM'), which(colnames(data)=='Y033RC1Q027SBEAx'),
  which(colnames(data)=='BUSINVx'), which(colnames(data)=='CES0600000008'),
  which(colnames(data)=='EXPGSC1'), which(colnames(data)=='IMPGSC1'),
  which(colnames(data)=='GCEC1'), which(colnames(data)=='HOANBS'),
  which(colnames(data)=='TLBSHNOx'), which(colnames(data)=='TOTALSLx'),
  which(colnames(data)=='BUSLOANSx'), which(colnames(data)=='IPMANSICS'),
  which(colnames(data)=='HOUST5F'), which(colnames(data)=='GPDIC1'),
  which(colnames(data)=='PCDGx'), which(colnames(data)=='HWIx'))
Y <- data[, mediumlargeset]
p <- 4
h <- 1
standardize <- TRUE
recursive <- TRUE
train_roll <- TRUE
test_roll <- TRUE
T1 <- floor(nrow(Y)/3)+p
T2 <- floor(2*nrow(Y)/3)+p
A <- constructModel(Y,p,'HVARELEM',c(50,10),RVAR=FALSE,h,'Rolling',MN=FALSE,
  verbose=TRUE,T1=T1,T2=T2,recursive=TRUE,standardize=TRUE)
resHELEM <- cv.BigVAR(A)
beta <- resHELEM@betaPred
k <- ncol(Y)
cat('PANEL', nrow(Y), k, paste(colnames(Y)[1:4], collapse=','), '\n')
cat('BETAPRED_DIM', paste(dim(beta), collapse='x'), '\n')
cat('GDP_ROW', rownames(beta)[1], '\n')
cat('FYFF_ALIAS', colnames(Y)[3], '\n')
cat('FYFF_LAG_COEFFICIENTS', paste(format(beta[1, c(3, k+3, 2*k+3, 3*k+3)], digits=17), collapse=','), '\n')
cat('VALUE gdp251_fyff_lag_count', sum(beta[1, c(3, k+3, 2*k+3, 3*k+3)] != 0), '\n')
