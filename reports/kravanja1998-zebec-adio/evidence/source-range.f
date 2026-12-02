      PROGRAM ZEBEC                                                     ADIO0001
************************************************************************ADIO0002
*                                                                      *ADIO0003
*  The package ZEBEC (ZEros of BEssel functions Complex) localizes and *ADIO0004
*  computes zeros of Bessel functions of the first, the second or the  *ADIO0005
*  third kind, or their derivatives. The Bessel functions are of real  *ADIO0006
*  order and complex argument.                                         *ADIO0007
*                                                                      *ADIO0008
*  ZEBEC calculates with certainty the total number of zeros within a  *ADIO0009
*  given box whose edges are parallel to the coordinate axes. It uses  *ADIO0010
*  Cauchy's theorem to isolate each of these zeros, and then computes  *ADIO0011
*  them to a given desired accuracy using a generalized method of      *ADIO0012
*  bisection.                                                          *ADIO0013
*                                                                      *ADIO0014
*                                                                      *ADIO0015
*                                    ZEBEC. Version of June 1998       *ADIO0016
*                                                                      *ADIO0017
*  Written by :                                                        *ADIO0018
*                                                                      *ADIO0019
*    Peter Kravanja                                                    *ADIO0020
*      Department of Computer Science                                  *ADIO0021
*      Katholieke Universiteit Leuven                                  *ADIO0022
*      Celestijnenlaan 200 A                                           *ADIO0023
*      B-3001 Heverlee                                                 *ADIO0024
*      BELGIUM                                                         *ADIO0025
*      E-mail: Peter.Kravanja@na-net.ornl.gov                          *ADIO0026
*                                                                      *ADIO0027
*    Omiros Ragos, Michael N. Vrahatis, and Filareti A. Zafiropoulos   *ADIO0028
*      Department of Mathematics                                       *ADIO0029
*      University of Patras                                            *ADIO0030
*      GR-261.10 Patras                                                *ADIO0031
*      GREECE                                                          *ADIO0032
*      E-mail: ragos|vrahatis|phikapa@math.upatras.gr                  *ADIO0033
*                                                                      *ADIO0034
************************************************************************ADIO0035
      IMPLICIT NONE                                                     ADIO0036
*                                                                       ADIO0037
*     The value of MAXRT determines the maximum number of zeros that    ADIO0038
*     may be requested in a given box.                                  ADIO0039
*                                                                       ADIO0040
      INTEGER MAXRT                                                     ADIO0041
      PARAMETER (MAXRT = 100)                                           ADIO0042
                                                                        ADIO0043
      INTEGER IFLRT(MAXRT), ICASE, ICON, NR, INFO, NRKEEP, IBESS        ADIO0044
      INTEGER J, LFLRT, NRPERT, IMAXRT                                  ADIO0045
                                                                        ADIO0046
      DOUBLE PRECISION XO(2), H(2), XOPERT(2), HPERT(2)                 ADIO0047
      DOUBLE PRECISION ROOTS(2,MAXRT), FROOTS(2,MAXRT)                  ADIO0048
      DOUBLE PRECISION POINTS(2,MAXRT), STEPS(2,MAXRT), NRS(MAXRT)      ADIO0049
      DOUBLE PRECISION XOFIN(2,MAXRT), HFIN(2,MAXRT)                    ADIO0050
      DOUBLE PRECISION RINTS(6,MAXRT), ERRS(6,MAXRT)                    ADIO0051
      DOUBLE PRECISION EPSILO, XNU, EPSABS, EPSREL, ACC                 ADIO0052
                                                                        ADIO0053
      EXTERNAL MANAGE                                                   ADIO0054
                                                                        ADIO0055
      COMMON /BLK1/ ICON, NR                                            ADIO0056
      COMMON /BLK2/ INFO                                                ADIO0057
      COMMON /BLK3/ XNU                                                 ADIO0058
      COMMON /BLK4/ ICASE                                               ADIO0059
      COMMON /BLK5/ IBESS                                               ADIO0060
      COMMON /BLK6/ EPSABS, EPSREL                                      ADIO0061
      COMMON /BLK7/ ACC                                                 ADIO0062
      COMMON /BLK8/ IMAXRT                                              ADIO0063
*                                                                       ADIO0064
*     The value of ICASE specifies which Bessel function is to          ADIO0065
*     be considered.                                                    ADIO0066
*                                                                       ADIO0067
*     ICASE = 1  =>  J, the Bessel function of the first kind           ADIO0068
*             2  =>  the derivative of J                                ADIO0069
*             3  =>  Y, the Bessel function of the second kind          ADIO0070
*             4  =>  the derivative of Y                                ADIO0071
*             5  =>  H+ = J + i Y, the Bessel function of the third kindADIO0072
*             6  =>  the derivative of H+                               ADIO0073
*             7  =>  H- = J - i Y, the Bessel function of the third kindADIO0074
*             8  =>  the derivative of H-                               ADIO0075
*                                                                       ADIO0076
*     The value of XNU specifies the order of the Bessel function.      ADIO0077
*                                                                       ADIO0078
*     ICON =  1  =>  calculation of the total number of zeros, only.    ADIO0079
*             2  =>  calculation of the total number of zeros and       ADIO0080
*                    isolation of each one of them.                     ADIO0081
*             3  =>  calculation of the total number of zeros, isolationADIO0082
*                    and computation of each one of them.               ADIO0083
*             4  =>  calculation of the total number of zeros; isolationADIO0084
*                    and computation of NR zeros.                       ADIO0085
*                                                                       ADIO0086
*     Specify the geometry of the box. The lower left vertex has        ADIO0087
*     coordinates XO(1) and XO(2). The stepsizes along the X- and       ADIO0088
*     Y-direction are H(1) and H(2), respectively.                      ADIO0089
*                                                                       ADIO0090
      DATA   ICASE,    XNU,      ICON,    NR                            ADIO0091
     +     / 1,        -1.4D0,   3,       0 /                           ADIO0092
      DATA   XO(1),    XO(2),    H(1),    H(2)                          ADIO0093
     +     / -1.D0,    0.5D0,    3.D0,    3.5D0 /                       ADIO0094
*                                                                       ADIO0095
*     Other input values used for test runs in the paper.               ADIO0096
*                                                                       ADIO0097
!     DATA   ICASE,    XNU,      ICON,    NR                            ADIO0098
!    +     / 3,        -15.3D0,  4,       5 /                           ADIO0099
!     DATA   XO(1),    XO(2),    H(1),    H(2)                          ADIO0100
!    +     / -22.0D0,   0.5D0,    45.D0,   100.D0 /                     ADIO0101
!     DATA   ICASE,    XNU,      ICON,    NR                            ADIO0102
!    +     / 4,        -0.1D0,   3,       0 /                           ADIO0103
!     DATA   XO(1),    XO(2),    H(1),    H(2)                          ADIO0104
!    +     / -22.D0,   0.5D0,    45.D0,   100.D0 /                      ADIO0105
!     DATA   ICASE,    XNU,      ICON,    NR                            ADIO0106
!    +     / 5,        3.D0,     3,       0 /                           ADIO0107
!     DATA   XO(1),    XO(2),    H(1),    H(2)                          ADIO0108
!    +     / -10.D0,   -10.D0,   20.D0,   9.5D0 /                       ADIO0109
*                                                                       ADIO0110
*     Specify the value of EPSILO if ICON = 3 or 4.                     ADIO0111
*                                                                       ADIO0112
*     This variable is used in the stopping criterion for the           ADIO0113
*     computation of the zeros. Termination occurs if the algorithm     ADIO0114
*     estimates that                                                    ADIO0115
*      - the infinity norm of the function value at an approximate      ADIO0116
*        solution is at most EPSILO                                     ADIO0117
*     or if                                                             ADIO0118
*      - the size of the box containing a zero is at most 4*EPSILO.     ADIO0119
*                                                                       ADIO0120
*     If EPSILO is set to a value that is less than the machine         ADIO0121
*     precision, then EPSILO is set equal to 5 times the machine        ADIO0122
*     precision.                                                        ADIO0123
*                                                                       ADIO0124
      EPSILO = 1.0D-13                                                  ADIO0125
*                                                                       ADIO0126
*     Specify the values of EPSABS and EPSREL. These determine the      ADIO0127
*     absolute and relative accuracy to which the integrals are to be   ADIO0128
*     evaluated.                                                        ADIO0129
*     If EPSREL = 0.D0, then only an absolute criterion will be used.   ADIO0130
*     If EPSABS = 0.D0, then only a relative criterion will be used.    ADIO0131
*                                                                       ADIO0132
*     If EPSABS and EPSREL are both too small, then the numerical       ADIO0133
*     integration may be time consuming. If they are both too large,    ADIO0134
*     then the calculated number of zeros may be wrong. The default     ADIO0135
*     values of EPSABS and EPSREL are 0.07D0 and 0.0D0, respectively.   ADIO0136
*                                                                       ADIO0137
      EPSABS = 0.07D0                                                   ADIO0138
      EPSREL = 0.0D0                                                    ADIO0139
*                                                                       ADIO0140
*     Specify the value of ACC. This value determines a target relative ADIO0141
*     accuracy for the subroutine BESSCC which is used for the          ADIO0142
*     calculation of the Bessel functions. If :                         ADIO0143
*       1. ACC > 0.0001 or                                              ADIO0144
*       2. ACC < the machine accuracy                                   ADIO0145
*     then it is set equal to the default value ACCDEF = 10E-6.         ADIO0146
*                                                                       ADIO0147
      ACC = 1.D-13                                                      ADIO0148
                                                                        ADIO0149
      PRINT 9999, ICASE, XNU, XO, H, ICON, EPSILO                       ADIO0150
                                                                        ADIO0151
      NRKEEP = NR                                                       ADIO0152
                                                                        ADIO0153
      IBESS = 0                                                         ADIO0154
      IMAXRT = 0                                                        ADIO0155
*                                                                       ADIO0156
*     Call the interface subroutine MANAGE.                             ADIO0157
*                                                                       ADIO0158
      CALL MANAGE(MAXRT,XO,H,XOPERT,HPERT,EPSILO,NRPERT,XOFIN,HFIN,     ADIO0159
     +            ROOTS,FROOTS,POINTS,STEPS,RINTS,ERRS,NRS,IFLRT,LFLRT) ADIO0160
                                                                        ADIO0161
      IF ( INFO .EQ. 0 ) THEN                                           ADIO0162
         PRINT 9998                                                     ADIO0163
         GO TO 10                                                       ADIO0164
      END IF                                                            ADIO0165
                                                                        ADIO0166
      IF ( IBESS .EQ. 2 ) PRINT 9997                                    ADIO0167
                                                                        ADIO0168
      IF ( INFO .EQ. 2 ) THEN                                           ADIO0169
         PRINT 9996                                                     ADIO0170
         GO TO 10                                                       ADIO0171
      END IF                                                            ADIO0172
                                                                        ADIO0173
      IF ( IMAXRT .EQ. 1 ) THEN                                         ADIO0174
        PRINT 9995, MAXRT                                               ADIO0175
        STOP                                                            ADIO0176
      END IF                                                            ADIO0177
                                                                        ADIO0178
      PRINT 9994, XOPERT(1), XOPERT(2), HPERT(1), HPERT(2)              ADIO0179
                                                                        ADIO0180
      IF ( ICON .NE. 3 ) THEN                                           ADIO0181
        PRINT 9993, NRPERT                                              ADIO0182
      ELSE                                                              ADIO0183
        PRINT 9993, LFLRT                                               ADIO0184
      END IF                                                            ADIO0185
                                                                        ADIO0186
      IF ( NRPERT .EQ. 0 ) GO TO 10                                     ADIO0187
      IF ( ICON .EQ. 1 ) GO TO 10                                       ADIO0188
                                                                        ADIO0189
      IF ( INFO .EQ. 3 ) THEN                                           ADIO0190
         PRINT 9992                                                     ADIO0191
         GO TO 10                                                       ADIO0192
      ENDIF                                                             ADIO0193
                                                                        ADIO0194
      IF ( ICON .EQ. 4 ) THEN                                           ADIO0195
        PRINT 9991, NRKEEP, NR                                          ADIO0196
      ELSE                                                              ADIO0197
        PRINT 9990, LFLRT                                               ADIO0198
      END IF                                                            ADIO0199
                                                                        ADIO0200
      PRINT 9989                                                        ADIO0201
      DO J = 1,LFLRT                                                    ADIO0202
        PRINT 9988, J, XOFIN(1,J), XOFIN(2,J), HFIN(1,J), HFIN(2,J)     ADIO0203
      ENDDO                                                             ADIO0204
                                                                        ADIO0205
      IF ( ICON .EQ. 2 ) GO TO 10                                       ADIO0206
                                                                        ADIO0207
      IF ( INFO .EQ. 4 ) THEN                                           ADIO0208
         PRINT 9987                                                     ADIO0209
         GO TO 10                                                       ADIO0210
      ENDIF                                                             ADIO0211
                                                                        ADIO0212
      PRINT 9986                                                        ADIO0213
      DO J = 1,LFLRT                                                    ADIO0214
          IF ( IFLRT(J) .EQ. 1 ) THEN                                   ADIO0215
            PRINT 9985, J, ROOTS(1,J), ROOTS(2,J),                      ADIO0216
     +                     FROOTS(1,J), FROOTS(2,J)                     ADIO0217
          ELSE                                                          ADIO0218
            PRINT 9984, J                                               ADIO0219
          END IF                                                        ADIO0220
      ENDDO                                                             ADIO0221
                                                                        ADIO0222
   10 PRINT 9983, INFO                                                  ADIO0223
      STOP                                                              ADIO0224
                                                                        ADIO0225
 9999 FORMAT (/2X, ' STARTING VALUES :' /3X, 17('-'),                   ADIO0226
     +       //2X, ' ICASE  :    ', I1,                                 ADIO0227
     +        /2X, ' ORDER  :   ', F22.15,                              ADIO0228
     +       //2X, ' XO     :   ', F22.15, F23.15,                      ADIO0229
     +        /2X, ' H      :   ', F22.15, F23.15,                      ADIO0230
     +       //2X, ' ICON   :    ', I1,                                 ADIO0231
     +        /2X, ' EPSILO :   ', F22.15,                              ADIO0232
     +       //3X, 67('-'),                                             ADIO0233
     +       //2X, ' RESULTS :' /3X, 9('-'))                            ADIO0234
                                                                        ADIO0235
 9998 FORMAT (/2X, '  * * * IMPROPER INPUT PARAMETERS * * *'//)         ADIO0236
                                                                        ADIO0237
 9997 FORMAT (/2X, ' * THE PROCEDURE FOR THE CALCULATION OF THE',       ADIO0238
     +             ' BESSEL',                                           ADIO0239
     +        /2X, '   FUNCTION FAILED. THE RESULTS MAY BE',            ADIO0240
     +             ' INACCURATE *')                                     ADIO0241
                                                                        ADIO0242
 9996 FORMAT (/2X, '  * * * THE PROCEDURE FOR THE CALCULATION OF',      ADIO0243
     +        /2X, '        THE TOTAL NUMBER OF ZEROS FAILED * * *'//)  ADIO0244
                                                                        ADIO0245
 9995 FORMAT (/2X, ' * * * THE NUMBER OF ZEROS EXCEEDS MAXRT = ',I5,    ADIO0246
     +        /2X, '       INCREASE THE VALUE OF MAXRT * * *'//)        ADIO0247
                                                                        ADIO0248
 9994 FORMAT (/2X, ' THE FOLLOWING BOX WAS CONSIDERED:',                ADIO0249
     +       //5X, 'XO = ', F22.15, F24.15,                             ADIO0250
     +        /5X, 'H  = ', F22.15, F24.15 )                            ADIO0251
                                                                        ADIO0252
 9993 FORMAT (/2X, ' THE TOTAL NUMBER OF ZEROS WITHIN',                 ADIO0253
     +             ' THIS BOX IS : ',I5)                                ADIO0254
                                                                        ADIO0255
 9992 FORMAT (/2X, ' * * * THE PROCEDURE FOR THE ISOLATION OF',         ADIO0256
     +        /2X, '       THE ZEROS FAILED * * *'//)                   ADIO0257
                                                                        ADIO0258
 9991 FORMAT (/2X, ' NUMBER OF ZEROS REQUESTED  : ',I5,/                ADIO0259
     +        /2X, ' NUMBER OF ZEROS ISOLATED   : ',I5)                 ADIO0260
                                                                        ADIO0261
 9990 FORMAT (/2X, ' NUMBER OF ZEROS ISOLATED   : ',I5)                 ADIO0262
                                                                        ADIO0263
 9989 FORMAT (/2X, ' BOXES CONTAINING A SINGLE ZERO :',                 ADIO0264
     +        /3X, 32('-'))                                             ADIO0265
                                                                        ADIO0266
 9988 FORMAT ( /2X, I4,')  XO = ', F22.15, F24.15,                      ADIO0267
     +               /9X, 'H  = ', F22.15, F24.15 )                     ADIO0268
                                                                        ADIO0269
 9987 FORMAT (/2X, ' * * * THE PROCEDURE FOR THE COMPUTATION OF',       ADIO0270
     +        /2X, '       THE ZEROS FAILED * * *'//)                   ADIO0271
                                                                        ADIO0272
 9986 FORMAT (/2X, ' FINAL APPROXIMATE ZEROS AND',                      ADIO0273
     +             ' VERIFICATION :',                                   ADIO0274
     +        /3X, 42('-') )                                            ADIO0275
                                                                        ADIO0276
 9985 FORMAT ( /2X, I4,')  Z    = (', F22.15, ',', F22.15, ' )',        ADIO0277
     +               /9X, 'F(Z) = (', F22.15, ',', F22.15, ' )' )       ADIO0278
                                                                        ADIO0279
 9984 FORMAT ( /2X, I4,')'/)                                            ADIO0280
                                                                        ADIO0281
 9983 FORMAT (/2X, ' EXIT PARAMETER :   INFO = ',I2)                    ADIO0282
*                                                                       ADIO0283
*     Last statement of the main program.                               ADIO0284
*                                                                       ADIO0285
      END                                                               ADIO0286
*----------------------------------------------------------------------*ADIO0287
                                                                        ADIO0288
      SUBROUTINE MANAGE(MAXRT,XO,H,XOPERT,HPERT,EPSILO,NRPERT,          ADIO0289
     +                  XOFIN,HFIN,ROOTS,FROOTS,POINTS,STEPS,           ADIO0290
     +                  RINTS,ERRS,NRS,IFLRT,LFLRT)                     ADIO0291
************************************************************************ADIO0292
*                                                                      *ADIO0293
*  Subroutine MANAGE                                                   *ADIO0294
*  This is an interface subprogram.                                    *ADIO0295
*                                                                      *ADIO0296
*  First, it verifies that the input data values are correct.          *ADIO0297
*  It also verifies that no multiple roots are included in the given   *ADIO0298
*  initial box (in some cases, when the derivative of a Bessel         *ADIO0299
*  function is considered, such multiple zeros do exist).              *ADIO0300
*  Then, it uses :                                                     *ADIO0301
*     DLAMCH  to calculate machine-dependent precision constants,      *ADIO0302
*     INBOX   to calculate the number of zeros existing in a box which *ADIO0303
*             is constructed by a slight perturbation of the given     *ADIO0304
*             initial box,                                             *ADIO0305
*     SPLIT   to split the perturbed box so that each zero is isolated *ADIO0306
*             in a separate box,                                       *ADIO0307
*     RCOMP   to compute these isolated zeros.                         *ADIO0308
*  It also uses :                                                      *ADIO0309
*     FDF     which computes the values of                             *ADIO0310
*             J, J', Y, Y', H1, H1', H2 or H2' and its derivative.     *ADIO0311
*                                                                      *ADIO0312
*                                    ZEBEC. Version of June 1998       *ADIO0313
*                                                                      *ADIO0314
************************************************************************ADIO0315
      IMPLICIT NONE                                                     ADIO0316
      LOGICAL FLAG, INSBOX                                              ADIO0317
      INTEGER MAXRT, IFLRT(MAXRT), ICASE, ICON, NR, J                   ADIO0318
      INTEGER NRPERT, NRF, NRF1, NRF2, INFO, I, IFLR                    ADIO0319
      INTEGER LFLRT, NFLEQ1, NBOXES, IMAXRT                             ADIO0320
      DOUBLE PRECISION FIVE                                             ADIO0321
      PARAMETER (FIVE = 5.0D0)                                          ADIO0322
      DOUBLE PRECISION DLAMCH, EPSMCH, FPMIN, FPMAX, FPLMIN, FPLMAX     ADIO0323
      DOUBLE PRECISION ACCUR, XNU, EPSILO, TOL, EPSABS, EPSREL          ADIO0324
      DOUBLE PRECISION X1, X2, P1, P2, H1, H2                           ADIO0325
      DOUBLE PRECISION XO(2), H(2), XOFIN(2,MAXRT), HFIN(2,MAXRT)       ADIO0326
      DOUBLE PRECISION XOPERT(2), HPERT(2)                              ADIO0327
      DOUBLE PRECISION ROOTS(2,MAXRT), FROOTS(2,MAXRT)                  ADIO0328
      DOUBLE PRECISION POINTS(2,MAXRT), STEPS(2,MAXRT)                  ADIO0329
      DOUBLE PRECISION RINTS(6,MAXRT), ERRS(6,MAXRT), NRS(MAXRT)        ADIO0330
      DOUBLE PRECISION POINT(2), STEP(2), RINT(6), ERR(6)               ADIO0331
      DOUBLE PRECISION POINT1(2), STEP1(2), RINT1(6), ERR1(6)           ADIO0332
      DOUBLE PRECISION POINT2(2), STEP2(2), RINT2(6), ERR2(6)           ADIO0333
      DOUBLE PRECISION AS(2), VAS(2)                                    ADIO0334
      DOUBLE COMPLEX ZNU, F, DF                                         ADIO0335
                                                                        ADIO0336
      INTRINSIC DLOG, DSQRT, DCMPLX, CDABS, DMAX1                       ADIO0337
      EXTERNAL DLAMCH, FDF, INBOX, SPLIT, RCOMP                         ADIO0338
                                                                        ADIO0339
      COMMON /BLK1/ ICON, NR                                            ADIO0340
      COMMON /BLK2/ INFO                                                ADIO0341
      COMMON /BLK3/ XNU                                                 ADIO0342
      COMMON /BLK4/ ICASE                                               ADIO0343
      COMMON /BLK6/ EPSABS, EPSREL                                      ADIO0344
      COMMON /BLK8/ IMAXRT                                              ADIO0345
      COMMON /PREC/ EPSMCH, FPMIN, FPMAX, FPLMIN, FPLMAX, ACCUR         ADIO0346
                                                                        ADIO0347
      INSBOX(X1,X2,P1,P2,H1,H2) =       X1 .GE. P1                      ADIO0348
     +                            .AND. X1 .LE. P1 + H1                 ADIO0349
     +                            .AND. X2 .GE. P2                      ADIO0350
     +                            .AND. X2 .LE. P2 + H2                 ADIO0351
*                                                                       ADIO0352
*     Check the input parameters for errors.                            ADIO0353
*                                                                       ADIO0354
      INFO = 0                                                          ADIO0355
      IF ( ICASE .LT. 1 .OR. ICASE .GT. 8 ) RETURN                      ADIO0356
      IF ( ICON .LT. 1 .OR. ICON .GT. 4) RETURN                         ADIO0357
      IF ( ICON .EQ. 4 .AND. (NR .GT. MAXRT .OR. NR .LE. 0) ) RETURN    ADIO0358
      IF ( H(1) .LE. 0.D0 .OR. H(2) .LE. 0.D0 ) RETURN                  ADIO0359
      IF ( XO(2)*(XO(2)+H(2)) .LE. 0.D0 .AND. XO(1) .LE. 0.D0 ) RETURN  ADIO0360
      IF ( EPSABS .LT. 0.D0 .OR. EPSREL .LT. 0.D0 ) RETURN              ADIO0361
      INFO = 1                                                          ADIO0362
*                                                                       ADIO0363
*     Compute several constants concerning the precision of the machine.ADIO0364
*                                                                       ADIO0365
      EPSMCH = DLAMCH('P')                                              ADIO0366
      FPMIN = DLAMCH('U')/EPSMCH                                        ADIO0367
      FPMAX = DLAMCH('O')*EPSMCH                                        ADIO0368
      FPLMIN = DLOG(FPMIN)                                              ADIO0369
      FPLMAX = DLOG(FPMAX)                                              ADIO0370
*                                                                       ADIO0371
*     Determine if the input value of EPSILO is less than the machine   ADIO0372
*     precision.                                                        ADIO0373
*                                                                       ADIO0374
      IF ( EPSILO .LT. EPSMCH ) EPSILO = FIVE*EPSMCH                    ADIO0375
*                                                                       ADIO0376
*     Determine if the input values of EPSABS and EPSREL are proper.    ADIO0377
*                                                                       ADIO0378
      IF (      DMAX1(EPSABS,EPSREL) .LT. 100.D0*EPSMCH                 ADIO0379
     +     .OR. DMAX1(EPSABS,EPSREL) .GT. 0.1D0         ) THEN          ADIO0380
        EPSABS = 0.07D0                                                 ADIO0381
        EPSREL = 0.D0                                                   ADIO0382
      END IF                                                            ADIO0383
*                                                                       ADIO0384
*     Set the value of TOL and perturb the initial box.                 ADIO0385
*                                                                       ADIO0386
      TOL = 10.D0*DSQRT(EPSMCH)                                         ADIO0387
                                                                        ADIO0388
      POINT(1) = XO(1) - 1.1D0*TOL                                      ADIO0389
      POINT(2) = XO(2) - 1.3D0*TOL                                      ADIO0390
      STEP(1) = H(1) + 2.4D0*TOL                                        ADIO0391
      STEP(2) = H(2) + 2.8D0*TOL                                        ADIO0392
*                                                                       ADIO0393
*     In the case that the derivative of a Bessel function is           ADIO0394
*     considered there is a possibility that a multiple root exists     ADIO0395
*     at Z=XNU. If the box contains such a root then the process must   ADIO0396
*     be stopped.                                                       ADIO0397
*                                                                       ADIO0398
      IF (       (      ICASE .EQ. 2 .OR. ICASE .EQ. 4                  ADIO0399
     +           .OR. ICASE .EQ. 6 .OR. ICASE .EQ. 8 )                  ADIO0400
     +     .AND. INSBOX(XNU,0.D0,POINT(1),POINT(2),STEP(1),STEP(2))     ADIO0401
     +                                                            ) THENADIO0402
        ZNU = DCMPLX(XNU,0.D0)                                          ADIO0403
        CALL FDF(ZNU,F,DF)                                              ADIO0404
        IF ( CDABS(F) .LT. EPSILO .AND. CDABS(DF) .LT. EPSILO ) THEN    ADIO0405
          PRINT 9998                                                    ADIO0406
          INFO = 0                                                      ADIO0407
          RETURN                                                        ADIO0408
        ENDIF                                                           ADIO0409
      ENDIF                                                             ADIO0410
*                                                                       ADIO0411
*     Call INBOX.                                                       ADIO0412
*                                                                       ADIO0413
      CALL INBOX(POINT,STEP,RINT,ERR,NRPERT,FLAG)                       ADIO0414
*                                                                       ADIO0415
*     If the numerical evaluation of the integrals fails, then the      ADIO0416
*     procedure for the calculation of the total number of zeros fails. ADIO0417
*                                                                       ADIO0418
      IF ( INFO .EQ. 2 ) RETURN                                         ADIO0419
                                                                        ADIO0420
      IF ( NRPERT .LT. 0 ) THEN                                         ADIO0421
        INFO = 2                                                        ADIO0422
        RETURN                                                          ADIO0423
      END IF                                                            ADIO0424
*                                                                       ADIO0425
*     Get the new geometry of the box.                                  ADIO0426
*                                                                       ADIO0427
      DO I = 1,2                                                        ADIO0428
        XOPERT(I) = POINT(I)                                            ADIO0429
        HPERT(I) = STEP(I)                                              ADIO0430
      ENDDO                                                             ADIO0431
*                                                                       ADIO0432
*     N.B.: NRPERT is equal to the number of zeros in the previous box. ADIO0433
*           As INBOX may have extended the user's box, NRPERT can be    ADIO0434
*           strictly larger than the number of zeros in the initial box ADIO0435
*           specified by the user.                                      ADIO0436
*                                                                       ADIO0437
*     Print a message if the geometry of the initial box has been       ADIO0438
*     changed by INBOX.                                                 ADIO0439
*                                                                       ADIO0440
      IF ( FLAG ) PRINT 9999                                            ADIO0441
                                                                        ADIO0442
      IF ( ICON .EQ. 1 ) RETURN                                         ADIO0443
                                                                        ADIO0444
      IF ( NRPERT .GT. MAXRT ) THEN                                     ADIO0445
        IMAXRT = 1                                                      ADIO0446
        RETURN                                                          ADIO0447
      END IF                                                            ADIO0448
                                                                        ADIO0449
      IF ( ICON .EQ. 4 .AND. NR .GT. NRPERT ) NR = NRPERT               ADIO0450
                                                                        ADIO0451
      IF ( NRPERT .EQ. 0 ) RETURN                                       ADIO0452
*                                                                       ADIO0453
*     The value of LFLRT is equal to the number of boxes that contain   ADIO0454
*     one zero.                                                         ADIO0455
*                                                                       ADIO0456
      LFLRT = 0                                                         ADIO0457
*                                                                       ADIO0458
*     The value of NFLEQ1 is equal to the number of boxes that contain  ADIO0459
*     one zero which has been succesfully calculated.                   ADIO0460
*                                                                       ADIO0461
      NFLEQ1 = 0                                                        ADIO0462
                                                                        ADIO0463
      IF ( NRPERT .EQ. 1 ) THEN                                         ADIO0464
        XOFIN(1,1) = POINT(1)                                           ADIO0465
        XOFIN(2,1) = POINT(2)                                           ADIO0466
        HFIN(1,1) = STEP(1)                                             ADIO0467
        HFIN(2,1) = STEP(2)                                             ADIO0468
                                                                        ADIO0469
        LFLRT = 1                                                       ADIO0470
                                                                        ADIO0471
        IF ( ICON .GE. 3 ) THEN                                         ADIO0472
          CALL RCOMP(POINT,STEP,RINT,ERR,EPSILO,AS,VAS,IFLR)            ADIO0473
          IF ( INFO .EQ. 4 ) RETURN                                     ADIO0474
          IFLRT(1) = IFLR                                               ADIO0475
          DO I = 1,2                                                    ADIO0476
            ROOTS(I,1) = AS(I)                                          ADIO0477
            FROOTS(I,1) = VAS(I)                                        ADIO0478
          ENDDO                                                         ADIO0479
          IF ( IFLR .EQ. 1 ) NFLEQ1 = NFLEQ1 + 1                        ADIO0480
        END IF                                                          ADIO0481
        RETURN                                                          ADIO0482
      END IF                                                            ADIO0483
*                                                                       ADIO0484
*     The variables POINTS and STEPS specify the stack of boxes used in ADIO0485
*     the isolation procedure.                                          ADIO0486
*                                                                       ADIO0487
      POINTS(1,1) = POINT(1)                                            ADIO0488
      POINTS(2,1) = POINT(2)                                            ADIO0489
      STEPS(1,1) = STEP(1)                                              ADIO0490
      STEPS(2,1) = STEP(2)                                              ADIO0491
      DO I=1,6                                                          ADIO0492
        RINTS(I,1) = RINT(I)                                            ADIO0493
        ERRS(I,1) = ERR(I)                                              ADIO0494
      ENDDO                                                             ADIO0495
      NRS(1) = NRPERT                                                   ADIO0496
*                                                                       ADIO0497
*     The variable J is a pointer to the stack described in the previousADIO0498
*     comment.                                                          ADIO0499
*                                                                       ADIO0500
      J = 0                                                             ADIO0501
*                                                                       ADIO0502
*     NBOXES counts the number of boxes in which precisely one zero is  ADIO0503
*     known to be located. We will stop if NRBOXES = NRPERT.            ADIO0504
*                                                                       ADIO0505
      NBOXES = 0                                                        ADIO0506
*                                                                       ADIO0507
*     NRF is equal to the number of zeros in the box that is to be      ADIO0508
*     split.                                                            ADIO0509
*                                                                       ADIO0510
      NRF = NRPERT                                                      ADIO0511
                                                                        ADIO0512
10    CALL SPLIT(POINT,STEP,RINT,ERR,NRF,                               ADIO0513
     +        POINT1,STEP1,RINT1,ERR1,NRF1,POINT2,STEP2,RINT2,ERR2,NRF2)ADIO0514
*                                                                       ADIO0515
*     If the numerical evaluation of the integrals fails, then the      ADIO0516
*     procedure for the isolation of the zeros fails.                   ADIO0517
*                                                                       ADIO0518
      IF ( INFO .EQ. 3 ) RETURN                                         ADIO0519
                                                                        ADIO0520
      IF ( NRF1 .EQ. 1 ) THEN                                           ADIO0521
        LFLRT = LFLRT + 1                                               ADIO0522
        XOFIN(1,LFLRT) = POINT1(1)                                      ADIO0523
        XOFIN(2,LFLRT) = POINT1(2)                                      ADIO0524
        HFIN(1,LFLRT) = STEP1(1)                                        ADIO0525
        HFIN(2,LFLRT) = STEP1(2)                                        ADIO0526
                                                                        ADIO0527
        NBOXES = NBOXES + 1                                             ADIO0528
                                                                        ADIO0529
          IF ( ICON .GE. 3 ) THEN                                       ADIO0530
            CALL RCOMP(POINT1,STEP1,RINT1,ERR1,EPSILO,AS,VAS,IFLR)      ADIO0531
            IF ( INFO .EQ. 4 ) RETURN                                   ADIO0532
            IFLRT(LFLRT) = IFLR                                         ADIO0533
            DO I = 1,2                                                  ADIO0534
              ROOTS(I,LFLRT) = AS(I)                                    ADIO0535
              FROOTS(I,LFLRT) = VAS(I)                                  ADIO0536
            ENDDO                                                       ADIO0537
            IF ( IFLR .EQ. 1 ) NFLEQ1 = NFLEQ1 + 1                      ADIO0538
            IF ( ICON .EQ. 4 .AND. NFLEQ1 .EQ. NR ) RETURN              ADIO0539
          END IF                                                        ADIO0540
      ELSEIF ( NRF1 .GT. 1 ) THEN                                       ADIO0541
        J = J + 1                                                       ADIO0542
        POINTS(1,J) = POINT1(1)                                         ADIO0543
        POINTS(2,J) = POINT1(2)                                         ADIO0544
        STEPS(1,J) = STEP1(1)                                           ADIO0545
        STEPS(2,J) = STEP1(2)                                           ADIO0546
        DO I=1,6                                                        ADIO0547
          RINTS(I,J) = RINT1(I)                                         ADIO0548
          ERRS(I,J) = ERR1(I)                                           ADIO0549
        ENDDO                                                           ADIO0550
        NRS(J) = NRF1                                                   ADIO0551
      ENDIF                                                             ADIO0552
                                                                        ADIO0553
      IF ( NRF2 .EQ. 1 ) THEN                                           ADIO0554
        LFLRT = LFLRT + 1                                               ADIO0555
        XOFIN(1,LFLRT) = POINT2(1)                                      ADIO0556
        XOFIN(2,LFLRT) = POINT2(2)                                      ADIO0557
        HFIN(1,LFLRT) = STEP2(1)                                        ADIO0558
        HFIN(2,LFLRT) = STEP2(2)                                        ADIO0559
                                                                        ADIO0560
        NBOXES = NBOXES + 1                                             ADIO0561
                                                                        ADIO0562
        IF ( ICON .GE. 3 ) THEN                                         ADIO0563
          CALL RCOMP(POINT2,STEP2,RINT2,ERR2,EPSILO,AS,VAS,IFLR)        ADIO0564
          IF ( INFO .EQ. 4 ) RETURN                                     ADIO0565
          IFLRT(LFLRT) = IFLR                                           ADIO0566
          DO I = 1,2                                                    ADIO0567
            ROOTS(I,LFLRT) = AS(I)                                      ADIO0568
            FROOTS(I,LFLRT) = VAS(I)                                    ADIO0569
          ENDDO                                                         ADIO0570
          IF ( IFLR .EQ. 1 ) NFLEQ1 = NFLEQ1 + 1                        ADIO0571
          IF ( ICON .EQ. 4 .AND. NFLEQ1 .EQ. NR ) RETURN                ADIO0572
        END IF                                                          ADIO0573
      ELSEIF ( NRF2 .GT. 1 ) THEN                                       ADIO0574
        J = J + 1                                                       ADIO0575
        POINTS(1,J) = POINT2(1)                                         ADIO0576
        POINTS(2,J) = POINT2(2)                                         ADIO0577
        STEPS(1,J) = STEP2(1)                                           ADIO0578
        STEPS(2,J) = STEP2(2)                                           ADIO0579
        DO I=1,6                                                        ADIO0580
          RINTS(I,J) = RINT2(I)                                         ADIO0581
          ERRS(I,J) = ERR2(I)                                           ADIO0582
        ENDDO                                                           ADIO0583
        NRS(J) = NRF2                                                   ADIO0584
      ENDIF                                                             ADIO0585
                                                                        ADIO0586
      POINT(1) = POINTS(1,J)                                            ADIO0587
      POINT(2) = POINTS(2,J)                                            ADIO0588
      STEP(1) = STEPS(1,J)                                              ADIO0589
      STEP(2) = STEPS(2,J)                                              ADIO0590
      DO I=1,6                                                          ADIO0591
        RINT(I) = RINTS(I,J)                                            ADIO0592
        ERR(I) = ERRS(I,J)                                              ADIO0593
      END DO                                                            ADIO0594
      NRF = NRS(J)                                                      ADIO0595
      J = J - 1                                                         ADIO0596
      IF ( NBOXES .EQ. NRPERT ) RETURN                                  ADIO0597
      GO TO 10                                                          ADIO0598
                                                                        ADIO0599
9999  FORMAT (/2X, ' THE INITIAL BOX HAS BEEN EXPANDED.',               ADIO0600
     +        /2X, ' ZEROS CLOSE TO THE BOUNDARY OF THE GIVEN BOX',     ADIO0601
     +             ' HAVE BEEN DETECTED.')                              ADIO0602
9998  FORMAT (/2X, '* * * ERROR MESSAGE FROM SUBROUTINE MANAGE:',       ADIO0603
     +        /2X, '* * * A MULTIPLE ZERO HAS BEEN DETECTED AT',        ADIO0604
     +        /2X, '* * * THE POINT Z = XNU.',                          ADIO0605
     +        /2X, '* * * WE ARE UNABLE TO PROCESS THE GIVEN BOX.')     ADIO0606
*                                                                       ADIO0607
*     Last statement of the interface subroutine MANAGE.                ADIO0608
*                                                                       ADIO0609
      END                                                               ADIO0610
*----------------------------------------------------------------------*ADIO0611
                                                                        ADIO0612
      SUBROUTINE INBOX(POINT,STEP,INT,ERR,NR,FLAG)                      ADIO0613
************************************************************************ADIO0614
*                                                                      *ADIO0615
*  Subroutine INBOX                                                    *ADIO0616
*  This subprogram is used to calculate the number of zeros existing   *ADIO0617
*  in a box. The Cauchy's Theorem is used for this purpose.            *ADIO0618
*                                                                      *ADIO0619
*  It uses :                                                           *ADIO0620
*     DQAG    to calculate the integrals involved in the above         *ADIO0621
*             mentioned Theorem.                                       *ADIO0622
*             DQAG is an automatic integrator which is part of the     *ADIO0623
*             package QUADPACK (R. Piessens, E. de Doncker-Kapenga,    *ADIO0624
*             C.W. Uberhuber and D.K. Kahaner. "QUADPACK: A Subroutine *ADIO0625
*             Package for Automatic Integration", Volume 1 of Springer *ADIO0626
*             Series in Computational Mathematics. Springer, 1983).    *ADIO0627
*     F1, F2, F3, F4, which are auxiliary functions, used by DQAG as   *ADIO0628
*             parameters.                                              *ADIO0629
*                                                                      *ADIO0630
*                                    ZEBEC. Version of June 1998       *ADIO0631
*                                                                      *ADIO0632
************************************************************************ADIO0633
      IMPLICIT NONE                                                     ADIO0634
      LOGICAL FLAG                                                      ADIO0635
      INTEGER NR, INFO                                                  ADIO0636
      INTEGER LIMIT, LENW, KEY, IER, NEVAL, LAST                        ADIO0637
      PARAMETER (LIMIT = 1000, LENW = 4*LIMIT)                          ADIO0638
      INTEGER IWORK(LIMIT)                                              ADIO0639
      DOUBLE PRECISION POINT(2), STEP(2), INT(6), ERR(6)                ADIO0640
      DOUBLE PRECISION TOLX, TOLY, DXLIM, DYLIM, DXINIT, DYINIT         ADIO0641
      DOUBLE PRECISION EPSABS, EPSREL, RESULT, ABSERR, WORK(LENW)       ADIO0642
      DOUBLE PRECISION INTTMP(4), ERRTMP(4), DXOLD, DYOLD, DINTAC       ADIO0643
      DOUBLE PRECISION F1, F2, F3, F4                                   ADIO0644
      DOUBLE PRECISION X0, Y0, DX, DY                                   ADIO0645
                                                                        ADIO0646
      INTRINSIC IDNINT                                                  ADIO0647
      EXTERNAL F1, F2, F3, F4, DQAG                                     ADIO0648
                                                                        ADIO0649
      COMMON /COORD/ X0, Y0, DX, DY                                     ADIO0650
      COMMON /BLK2/ INFO                                                ADIO0651
      COMMON /INTAC/ DINTAC                                             ADIO0652
      COMMON /BLK6/ EPSABS, EPSREL                                      ADIO0653
*                                                                       ADIO0654
*     Specify which quadrature formula is to be used.                   ADIO0655
*                                                                       ADIO0656
      KEY = 1                                                           ADIO0657
*                                                                       ADIO0658
*     The value of DINTAC is used in a test concerning the total        ADIO0659
*     estimated quadrature error. The error should be < 0.5 as we       ADIO0660
*     are calculating an integer.                                       ADIO0661
*                                                                       ADIO0662
      DINTAC = 0.45D0                                                   ADIO0663
*                                                                       ADIO0664
*     Specify the amount by which an edge will be shifted in case DQAG  ADIO0665
*     reports that the numerical integration cannot be performed in a   ADIO0666
*     satisfactory way.                                                 ADIO0667
*                                                                       ADIO0668
      TOLX = STEP(1)/100.D0                                             ADIO0669
      TOLY = STEP(2)/100.D0                                             ADIO0670
*                                                                       ADIO0671
*     The numerical integration is along the edges of the box whose     ADIO0672
*     geometry is described by the variables X0, Y0, DX and DY.         ADIO0673
*                                                                       ADIO0674
      X0 = POINT(1)                                                     ADIO0675
      Y0 = POINT(2)                                                     ADIO0676
      DX = STEP(1)                                                      ADIO0677
      DY = STEP(2)                                                      ADIO0678
*                                                                       ADIO0679
*     We store the initial stepsizes of the box and specify the         ADIO0680
*     maximal amount by which the edges are allowed to be shifted.      ADIO0681
*                                                                       ADIO0682
      DXINIT = DX                                                       ADIO0683
      DYINIT = DY                                                       ADIO0684
                                                                        ADIO0685
      DXLIM = DX/16.0D0                                                 ADIO0686
      DYLIM = DY/16.0D0                                                 ADIO0687
                                                                        ADIO0688
      FLAG = .FALSE.                                                    ADIO0689
*                                                                       ADIO0690
*     We start with the lower edge.                                     ADIO0691
*                                                                       ADIO0692
100   CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,           ADIO0693
     +          NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                   ADIO0694
                                                                        ADIO0695
      IF ( IER .GT. 0 ) THEN                                            ADIO0696
        Y0 = Y0 - TOLY                                                  ADIO0697
        DY = DY + TOLY                                                  ADIO0698
        FLAG = .TRUE.                                                   ADIO0699
        POINT(2) = Y0                                                   ADIO0700
        STEP(2) = DY                                                    ADIO0701
        IF ( POINT(2)*(POINT(2)+STEP(2)) .LE. 0.D0 .AND.                ADIO0702
     +       POINT(1) .LE. 0.D0 ) THEN                                  ADIO0703
          INFO = 2                                                      ADIO0704
          RETURN                                                        ADIO0705
        END IF                                                          ADIO0706
        IF ( (DY - DYINIT) .GT. DYLIM ) THEN                            ADIO0707
          INFO = 2                                                      ADIO0708
          RETURN                                                        ADIO0709
        END IF                                                          ADIO0710
        GO TO 100                                                       ADIO0711
      END IF                                                            ADIO0712
                                                                        ADIO0713
      INTTMP(1) = RESULT                                                ADIO0714
      ERRTMP(1) = ABSERR                                                ADIO0715
                                                                        ADIO0716
      DXOLD = DX                                                        ADIO0717
*                                                                       ADIO0718
*     Then the right edge.                                              ADIO0719
*                                                                       ADIO0720
200   CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,           ADIO0721
     +          NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                   ADIO0722
                                                                        ADIO0723
      IF ( IER .GT. 0 ) THEN                                            ADIO0724
        DX = DX + TOLX                                                  ADIO0725
        FLAG = .TRUE.                                                   ADIO0726
        STEP(1) = DX                                                    ADIO0727
        IF ( (DX - DXINIT) .GT. DXLIM ) THEN                            ADIO0728
          INFO = 2                                                      ADIO0729
          RETURN                                                        ADIO0730
        END IF                                                          ADIO0731
        GO TO 200                                                       ADIO0732
      END IF                                                            ADIO0733
                                                                        ADIO0734
      INTTMP(2) = RESULT                                                ADIO0735
      ERRTMP(2) = ABSERR                                                ADIO0736
*                                                                       ADIO0737
*     If the right edge has been moved, then we have to calculate an    ADIO0738
*     additional integral along a short segment of the lower edge.      ADIO0739
*     If this fails, the lower edge has to be moved.                    ADIO0740
*                                                                       ADIO0741
      IF ( DXOLD .NE. DX ) THEN                                         ADIO0742
        X0 = X0 + DXOLD                                                 ADIO0743
        DX = DX - DXOLD                                                 ADIO0744
                                                                        ADIO0745
        CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,         ADIO0746
     +            NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                 ADIO0747
                                                                        ADIO0748
        X0 = POINT(1)                                                   ADIO0749
        DX = STEP(1)                                                    ADIO0750
                                                                        ADIO0751
        IF ( IER .GT. 0 ) THEN                                          ADIO0752
          Y0 = Y0 - TOLY                                                ADIO0753
          DY = DY + TOLY                                                ADIO0754
          POINT(2) = Y0                                                 ADIO0755
          STEP(2) = DY                                                  ADIO0756
          IF ( POINT(2)*(POINT(2)+STEP(2)) .LE. 0.D0 .AND.              ADIO0757
     +         POINT(1) .LE. 0.D0) THEN                                 ADIO0758
            INFO = 2                                                    ADIO0759
            RETURN                                                      ADIO0760
          END IF                                                        ADIO0761
          IF ( (DY - DYINIT) .GT. DYLIM ) THEN                          ADIO0762
            INFO = 2                                                    ADIO0763
            RETURN                                                      ADIO0764
          END IF                                                        ADIO0765
          GO TO 100                                                     ADIO0766
        ELSE                                                            ADIO0767
          INTTMP(1) = INTTMP(1) + RESULT                                ADIO0768
          ERRTMP(1) = ERRTMP(1) + ABSERR                                ADIO0769
        END IF                                                          ADIO0770
      END IF                                                            ADIO0771
                                                                        ADIO0772
      DYOLD = DY                                                        ADIO0773
*                                                                       ADIO0774
*     Then the upper edge.                                              ADIO0775
*                                                                       ADIO0776
300   CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,           ADIO0777
     +          NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                   ADIO0778
                                                                        ADIO0779
      IF ( IER .GT. 0 ) THEN                                            ADIO0780
        DY = DY + TOLY                                                  ADIO0781
        FLAG = .TRUE.                                                   ADIO0782
        STEP(2) = DY                                                    ADIO0783
        IF ( POINT(2)*(POINT(2)+STEP(2)) .LE. 0.D0 .AND.                ADIO0784
     +       POINT(1) .LE. 0.D0) THEN                                   ADIO0785
          INFO = 2                                                      ADIO0786
          RETURN                                                        ADIO0787
        END IF                                                          ADIO0788
        IF ( (DY - DYINIT) .GT. DYLIM ) THEN                            ADIO0789
          INFO = 2                                                      ADIO0790
          RETURN                                                        ADIO0791
        END IF                                                          ADIO0792
        GO TO 300                                                       ADIO0793
      END IF                                                            ADIO0794
                                                                        ADIO0795
      INTTMP(3) = RESULT                                                ADIO0796
      ERRTMP(3) = ABSERR                                                ADIO0797
*                                                                       ADIO0798
*     If the upper edge has been moved, then we have to calculate an    ADIO0799
*     additional integral along a short segment of the right edge.      ADIO0800
*     If this fails, the right edge has to be moved.                    ADIO0801
*                                                                       ADIO0802
      IF ( DYOLD .NE. DY ) THEN                                         ADIO0803
        Y0 = Y0 + DYOLD                                                 ADIO0804
        DY = DY - DYOLD                                                 ADIO0805
                                                                        ADIO0806
        CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,         ADIO0807
     +            NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                 ADIO0808
                                                                        ADIO0809
        Y0 = POINT(2)                                                   ADIO0810
        DY = STEP(2)                                                    ADIO0811
                                                                        ADIO0812
        IF ( IER .GT. 0 ) THEN                                          ADIO0813
          DXOLD = DX                                                    ADIO0814
          DX = DX + TOLX                                                ADIO0815
          STEP(1) = DX                                                  ADIO0816
          IF ( (DX - DXINIT) .GT. DXLIM ) THEN                          ADIO0817
            INFO = 2                                                    ADIO0818
            RETURN                                                      ADIO0819
          END IF                                                        ADIO0820
          GO TO 200                                                     ADIO0821
        ELSE                                                            ADIO0822
          INTTMP(2) = INTTMP(2) + RESULT                                ADIO0823
          ERRTMP(2) = ERRTMP(2) + ABSERR                                ADIO0824
        END IF                                                          ADIO0825
      END IF                                                            ADIO0826
                                                                        ADIO0827
      DXOLD = DX                                                        ADIO0828
*                                                                       ADIO0829
*     Then the left edge.                                               ADIO0830
*                                                                       ADIO0831
400   CALL DQAG(F4,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,           ADIO0832
     +          NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                   ADIO0833
                                                                        ADIO0834
      IF ( IER .GT. 0 ) THEN                                            ADIO0835
        X0 = X0 - TOLX                                                  ADIO0836
        DX = DX + TOLX                                                  ADIO0837
        FLAG = .TRUE.                                                   ADIO0838
        POINT(1) = X0                                                   ADIO0839
        STEP(1) = DX                                                    ADIO0840
        IF ( POINT(2)*(POINT(2)+STEP(2)) .LE. 0.D0 .AND.                ADIO0841
     +       POINT(1) .LE. 0.D0) THEN                                   ADIO0842
          INFO = 2                                                      ADIO0843
          RETURN                                                        ADIO0844
        END IF                                                          ADIO0845
        IF ( (DX - DXINIT) .GT. DXLIM ) THEN                            ADIO0846
          INFO = 2                                                      ADIO0847
          RETURN                                                        ADIO0848
        END IF                                                          ADIO0849
        GO TO 400                                                       ADIO0850
      END IF                                                            ADIO0851
                                                                        ADIO0852
      INTTMP(4) = RESULT                                                ADIO0853
      ERRTMP(4) = ABSERR                                                ADIO0854
*                                                                       ADIO0855
*     If the left edge has been moved, then we have to calculate an     ADIO0856
*     additional integral along a short segment of the upper edge       ADIO0857
*     and also along a short segment of the lower edge. We start with   ADIO0858
*     the upper edge. If this fails, the upper edge has to be moved.    ADIO0859
*     Else, we proceed with the lower edge. If this fails, the lower    ADIO0860
*     edge has to be moved.                                             ADIO0861
*                                                                       ADIO0862
      IF ( DXOLD .NE. DX ) THEN                                         ADIO0863
        DX = DX - DXOLD                                                 ADIO0864
                                                                        ADIO0865
        CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,         ADIO0866
     +            NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                 ADIO0867
                                                                        ADIO0868
        DX = STEP(1)                                                    ADIO0869
                                                                        ADIO0870
        IF ( IER .GT. 0 ) THEN                                          ADIO0871
          DYOLD = DY                                                    ADIO0872
          DY = DY + TOLY                                                ADIO0873
          STEP(2) = DY                                                  ADIO0874
          IF ( POINT(2)*(POINT(2)+STEP(2)) .LE. 0.D0 .AND.              ADIO0875
     +         POINT(1) .LE. 0.D0) THEN                                 ADIO0876
            INFO = 2                                                    ADIO0877
            RETURN                                                      ADIO0878
          END IF                                                        ADIO0879
          IF ( (DY - DYINIT) .GT. DYLIM ) THEN                          ADIO0880
            INFO = 2                                                    ADIO0881
            RETURN                                                      ADIO0882
          END IF                                                        ADIO0883
          GO TO 300                                                     ADIO0884
        ELSE                                                            ADIO0885
          INTTMP(3) = INTTMP(3) + RESULT                                ADIO0886
          ERRTMP(3) = ERRTMP(3) + ABSERR                                ADIO0887
                                                                        ADIO0888
          DX = DX - DXOLD                                               ADIO0889
                                                                        ADIO0890
          CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO0891
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO0892
                                                                        ADIO0893
          DX = STEP(1)                                                  ADIO0894
                                                                        ADIO0895
          IF ( IER .GT. 0 ) THEN                                        ADIO0896
            Y0 = Y0 - TOLY                                              ADIO0897
            DY = DY + TOLY                                              ADIO0898
            POINT(2) = Y0                                               ADIO0899
            STEP(2) = DY                                                ADIO0900
            IF ( POINT(2)*(POINT(2)+STEP(2)) .LE. 0.D0 .AND.            ADIO0901
     +           POINT(1) .LE. 0.D0) THEN                               ADIO0902
              INFO = 2                                                  ADIO0903
              RETURN                                                    ADIO0904
            END IF                                                      ADIO0905
            IF ( (DY - DYINIT) .GT. DYLIM ) THEN                        ADIO0906
              INFO = 2                                                  ADIO0907
              RETURN                                                    ADIO0908
            END IF                                                      ADIO0909
            GO TO 100                                                   ADIO0910
          ELSE                                                          ADIO0911
            INTTMP(1) = INTTMP(1) + RESULT                              ADIO0912
            ERRTMP(1) = ERRTMP(1) + ABSERR                              ADIO0913
          END IF                                                        ADIO0914
        END IF                                                          ADIO0915
      END IF                                                            ADIO0916
*                                                                       ADIO0917
*     We calculate the number of zeros inside the box.                  ADIO0918
*                                                                       ADIO0919
      NR = IDNINT(INTTMP(1) + INTTMP(2) + INTTMP(3) + INTTMP(4))        ADIO0920
*                                                                       ADIO0921
*     We check if the (estimated) error is sufficiently small.          ADIO0922
*                                                                       ADIO0923
      IF ( ERRTMP(1)+ERRTMP(2)+ERRTMP(3)+ERRTMP(4) .GT. DINTAC ) THEN   ADIO0924
        INFO = 2                                                        ADIO0925
        RETURN                                                          ADIO0926
      END IF                                                            ADIO0927
*                                                                       ADIO0928
*     We calculate the integrals along the halves of the longest edges. ADIO0929
*                                                                       ADIO0930
      IF ( NR .GE. 1 ) THEN                                             ADIO0931
        IF ( STEP(2) .GT. STEP(1) ) THEN                                ADIO0932
          INT(1) = INTTMP(1)                                            ADIO0933
          ERR(1) = ERRTMP(1)                                            ADIO0934
          INT(4) = INTTMP(3)                                            ADIO0935
          ERR(4) = ERRTMP(3)                                            ADIO0936
                                                                        ADIO0937
          DY = DY/2.0D0                                                 ADIO0938
          CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO0939
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO0940
          INT(2) = RESULT                                               ADIO0941
          ERR(2) = ABSERR                                               ADIO0942
          INT(3) = INTTMP(2) - RESULT                                   ADIO0943
          ERR(3) = ERRTMP(2) + ABSERR                                   ADIO0944
          CALL DQAG(F4,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO0945
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO0946
          INT(6) = RESULT                                               ADIO0947
          ERR(6) = ABSERR                                               ADIO0948
          INT(5) = INTTMP(4) - RESULT                                   ADIO0949
          ERR(5) = ERRTMP(4) + ABSERR                                   ADIO0950
        ELSE                                                            ADIO0951
          INT(3) = INTTMP(2)                                            ADIO0952
          ERR(3) = ERRTMP(2)                                            ADIO0953
          INT(6) = INTTMP(4)                                            ADIO0954
          ERR(6) = ERRTMP(4)                                            ADIO0955
                                                                        ADIO0956
          DX = DX/2.0D0                                                 ADIO0957
          CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO0958
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO0959
          INT(1) = RESULT                                               ADIO0960
          ERR(1) = ABSERR                                               ADIO0961
          INT(2) = INTTMP(1) - RESULT                                   ADIO0962
          ERR(2) = ERRTMP(1) + ABSERR                                   ADIO0963
          CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO0964
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO0965
          INT(5) = RESULT                                               ADIO0966
          ERR(5) = ABSERR                                               ADIO0967
          INT(4) = INTTMP(3) - RESULT                                   ADIO0968
          ERR(4) = ERRTMP(3) + ABSERR                                   ADIO0969
        END IF                                                          ADIO0970
      END IF                                                            ADIO0971
                                                                        ADIO0972
      RETURN                                                            ADIO0973
*                                                                       ADIO0974
*     Last statement of the subroutine INBOX.                           ADIO0975
*                                                                       ADIO0976
      END                                                               ADIO0977
*----------------------------------------------------------------------*ADIO0978
                                                                        ADIO0979
      SUBROUTINE SPLIT(POINT,STEP,INT,ERR,NR,                           ADIO0980
     +                 POINT1,STEP1,INT1,ERR1,NR1,                      ADIO0981
     +                 POINT2,STEP2,INT2,ERR2,NR2)                      ADIO0982
************************************************************************ADIO0983
*                                                                      *ADIO0984
*  Subroutine SPLIT                                                    *ADIO0985
*  This subprogram is used to split a given box which contains NR      *ADIO0986
*  zeros in two new boxes which contain NR1 and NR2 zeros respectively,*ADIO0987
*  so that NR=NR1+NR2.                                                 *ADIO0988
*  The Cauchy's Theorem is used to calculate the number of zeros       *ADIO0989
*  contained in each of the two new boxes.                             *ADIO0990
*                                                                      *ADIO0991
*  It uses :                                                           *ADIO0992
*     DQAG    to calculate the integrals involved in the above         *ADIO0993
*             mentioned Theorem.                                       *ADIO0994
*             DQAG is an automatic integrator which is part of the     *ADIO0995
*             package QUADPACK (R. Piessens, E. de Doncker-Kapenga,    *ADIO0996
*             C.W. Uberhuber and D.K. Kahaner. "QUADPACK: A Subroutine *ADIO0997
*             Package for Automatic Integration", Volume 1 of Springer *ADIO0998
*             Series in Computational Mathematics. Springer, 1983).    *ADIO0999
*     F1, F2, F3, F4, which are auxiliary functions, used by DQAG.     *ADIO1000
*                                                                      *ADIO1001
*                                    ZEBEC. Version of June 1998       *ADIO1002
*                                                                      *ADIO1003
************************************************************************ADIO1004
      IMPLICIT NONE                                                     ADIO1005
      INTEGER NR, NR1, NR2, INFO                                        ADIO1006
      INTEGER LIMIT, LENW, KEY, IER, NEVAL, LAST                        ADIO1007
      PARAMETER (LIMIT = 1000, LENW = 4*LIMIT)                          ADIO1008
      INTEGER IWORK(LIMIT)                                              ADIO1009
      DOUBLE PRECISION TOLX, TOLY                                       ADIO1010
      DOUBLE PRECISION POINT(2), STEP(2), INT(6), ERR(6)                ADIO1011
      DOUBLE PRECISION POINT1(2), STEP1(2), INT1(6), ERR1(6)            ADIO1012
      DOUBLE PRECISION POINT2(2), STEP2(2), INT2(6), ERR2(6)            ADIO1013
      DOUBLE PRECISION EPSABS, EPSREL, RESULT, ABSERR, WORK(LENW)       ADIO1014
      DOUBLE PRECISION INTTM1(4), ERRTM1(4), INTTM2(4), ERRTM2(4)       ADIO1015
      DOUBLE PRECISION DXOLD, DYOLD, DXINIT, DYINIT, DXLIM, DYLIM       ADIO1016
      DOUBLE PRECISION X0, DX, Y0, DY, DINTAC                           ADIO1017
      DOUBLE PRECISION F1, F2, F3, F4                                   ADIO1018
                                                                        ADIO1019
      INTRINSIC IDNINT                                                  ADIO1020
      EXTERNAL F1, F2, F3, F4, DQAG                                     ADIO1021
                                                                        ADIO1022
      COMMON /COORD/ X0, Y0, DX, DY                                     ADIO1023
      COMMON /BLK2/ INFO                                                ADIO1024
      COMMON /INTAC/ DINTAC                                             ADIO1025
      COMMON /BLK6/ EPSABS, EPSREL                                      ADIO1026
*                                                                       ADIO1027
*     Specify which quadrature formula is to be used.                   ADIO1028
*                                                                       ADIO1029
      KEY = 1                                                           ADIO1030
*                                                                       ADIO1031
*     N.B.: The numerical integration is along the edges of the box     ADIO1032
*           whose geometry is described by the variables                ADIO1033
*           X0, Y0, DX and DY.                                          ADIO1034
*                                                                       ADIO1035
*     Specify the amount by which the inner edge will be shifted        ADIO1036
*     (to the right or up) in case DQAG reports that the numerical      ADIO1037
*     integration cannot be performed in a satisfactory way.            ADIO1038
*                                                                       ADIO1039
      TOLX = STEP(1)/100.D0                                             ADIO1040
      TOLY = STEP(2)/100.D0                                             ADIO1041
                                                                        ADIO1042
      IF ( STEP(2) .GT. STEP(1) ) THEN                                  ADIO1043
        POINT1(1) = POINT(1)                                            ADIO1044
        POINT1(2) = POINT(2)                                            ADIO1045
        STEP1(1) = STEP(1)                                              ADIO1046
        STEP1(2) = STEP(2)/2.0D0                                        ADIO1047
                                                                        ADIO1048
        X0 = POINT1(1)                                                  ADIO1049
        Y0 = POINT1(2)                                                  ADIO1050
        DX = STEP1(1)                                                   ADIO1051
        DY = STEP1(2)                                                   ADIO1052
*                                                                       ADIO1053
*     We store the initial stepsize along the Y-direction and specify   ADIO1054
*     the maximal amount by which the inner edge is allowed to be       ADIO1055
*     shifted up.                                                       ADIO1056
*                                                                       ADIO1057
        DYINIT = DY                                                     ADIO1058
        DYLIM = DY/16.0D0                                               ADIO1059
                                                                        ADIO1060
        INTTM1(1) = INT(1)                                              ADIO1061
        INTTM1(2) = INT(2)                                              ADIO1062
        INTTM1(4) = INT(6)                                              ADIO1063
        ERRTM1(1) = ERR(1)                                              ADIO1064
        ERRTM1(2) = ERR(2)                                              ADIO1065
        ERRTM1(4) = ERR(6)                                              ADIO1066
                                                                        ADIO1067
        INTTM2(2) = INT(3)                                              ADIO1068
        INTTM2(3) = INT(4)                                              ADIO1069
        INTTM2(4) = INT(5)                                              ADIO1070
        ERRTM2(2) = ERR(3)                                              ADIO1071
        ERRTM2(3) = ERR(4)                                              ADIO1072
        ERRTM2(4) = ERR(5)                                              ADIO1073
                                                                        ADIO1074
        DYOLD = DY                                                      ADIO1075
                                                                        ADIO1076
100     CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,         ADIO1077
     +            NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                 ADIO1078
                                                                        ADIO1079
        IF ( IER .GT. 0 ) THEN                                          ADIO1080
          DY = DY + TOLY                                                ADIO1081
          STEP1(2) = DY                                                 ADIO1082
          IF ( (DY - DYINIT) .GT. DYLIM ) THEN                          ADIO1083
            INFO = 3                                                    ADIO1084
            RETURN                                                      ADIO1085
          END IF                                                        ADIO1086
          GO TO 100                                                     ADIO1087
        END IF                                                          ADIO1088
                                                                        ADIO1089
        INTTM1(3) = RESULT                                              ADIO1090
        ERRTM1(3) = ABSERR                                              ADIO1091
                                                                        ADIO1092
        INTTM2(1) = -RESULT                                             ADIO1093
        ERRTM2(1) = ABSERR                                              ADIO1094
                                                                        ADIO1095
        IF ( DYOLD .NE. DY ) THEN                                       ADIO1096
          Y0 = Y0 + DYOLD                                               ADIO1097
          DY = DY - DYOLD                                               ADIO1098
                                                                        ADIO1099
          CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1100
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1101
                                                                        ADIO1102
          INTTM1(2) = INTTM1(2) + RESULT                                ADIO1103
          ERRTM1(2) = ERRTM1(2) + ABSERR                                ADIO1104
                                                                        ADIO1105
          INTTM2(2) = INTTM2(2) - RESULT                                ADIO1106
          ERRTM2(2) = ERRTM2(2) + ABSERR                                ADIO1107
                                                                        ADIO1108
          CALL DQAG(F4,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1109
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1110
                                                                        ADIO1111
          INTTM1(4) = INTTM1(4) + RESULT                                ADIO1112
          ERRTM1(4) = ERRTM1(4) + ABSERR                                ADIO1113
                                                                        ADIO1114
          INTTM2(4) = INTTM2(4) - RESULT                                ADIO1115
          ERRTM2(4) = ERRTM2(4) + ABSERR                                ADIO1116
                                                                        ADIO1117
          Y0 = POINT1(2)                                                ADIO1118
          DY = STEP1(2)                                                 ADIO1119
        END IF                                                          ADIO1120
                                                                        ADIO1121
        POINT2(1) = POINT(1)                                            ADIO1122
        POINT2(2) = POINT(2) + STEP1(2)                                 ADIO1123
        STEP2(1) = STEP(1)                                              ADIO1124
        STEP2(2) = STEP(2) - STEP1(2)                                   ADIO1125
*                                                                       ADIO1126
*     We calculate the number of zeros inside the upper and lower box.  ADIO1127
*                                                                       ADIO1128
        NR1 = IDNINT(INTTM1(1) + INTTM1(2) + INTTM1(3) + INTTM1(4))     ADIO1129
        NR2 = IDNINT(INTTM2(1) + INTTM2(2) + INTTM2(3) + INTTM2(4))     ADIO1130
*                                                                       ADIO1131
*     We check if the (estimated) error is sufficiently small.          ADIO1132
*                                                                       ADIO1133
        IF ( ERRTM1(1)+ERRTM1(2)+ERRTM1(3)+ERRTM1(4) .GT. DINTAC ) THEN ADIO1134
          INFO = 3                                                      ADIO1135
          RETURN                                                        ADIO1136
        END IF                                                          ADIO1137
                                                                        ADIO1138
        IF ( ERRTM2(1)+ERRTM2(2)+ERRTM2(3)+ERRTM2(4) .GT. DINTAC ) THEN ADIO1139
          INFO = 3                                                      ADIO1140
          RETURN                                                        ADIO1141
        END IF                                                          ADIO1142
*                                                                       ADIO1143
*     We check if the boxes add up.                                     ADIO1144
*                                                                       ADIO1145
        IF ( NR .NE. NR1 + NR2 ) THEN                                   ADIO1146
          INFO = 3                                                      ADIO1147
          RETURN                                                        ADIO1148
        END IF                                                          ADIO1149
      ELSE                                                              ADIO1150
        POINT1(1) = POINT(1)                                            ADIO1151
        POINT1(2) = POINT(2)                                            ADIO1152
        STEP1(1) = STEP(1)/2.0D0                                        ADIO1153
        STEP1(2) = STEP(2)                                              ADIO1154
                                                                        ADIO1155
        X0 = POINT1(1)                                                  ADIO1156
        Y0 = POINT1(2)                                                  ADIO1157
        DX = STEP1(1)                                                   ADIO1158
        DY = STEP1(2)                                                   ADIO1159
*                                                                       ADIO1160
*     We store the initial stepsize along the X-direction and specify   ADIO1161
*     the maximal amount by which the inner edge is allowed to be       ADIO1162
*     shifted to the right.                                             ADIO1163
*                                                                       ADIO1164
        DXINIT = DX                                                     ADIO1165
        DXLIM = DX/16.0D0                                               ADIO1166
                                                                        ADIO1167
        INTTM1(1) = INT(1)                                              ADIO1168
        INTTM1(3) = INT(5)                                              ADIO1169
        INTTM1(4) = INT(6)                                              ADIO1170
        ERRTM1(1) = ERR(1)                                              ADIO1171
        ERRTM1(3) = ERR(5)                                              ADIO1172
        ERRTM1(4) = ERR(6)                                              ADIO1173
                                                                        ADIO1174
        INTTM2(1) = INT(2)                                              ADIO1175
        INTTM2(2) = INT(3)                                              ADIO1176
        INTTM2(3) = INT(4)                                              ADIO1177
        ERRTM2(1) = ERR(2)                                              ADIO1178
        ERRTM2(2) = ERR(3)                                              ADIO1179
        ERRTM2(3) = ERR(4)                                              ADIO1180
                                                                        ADIO1181
        DXOLD = DX                                                      ADIO1182
                                                                        ADIO1183
200     CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,         ADIO1184
     +    NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)                         ADIO1185
                                                                        ADIO1186
        IF ( IER .GT. 0 ) THEN                                          ADIO1187
          DX = DX + TOLX                                                ADIO1188
          STEP1(1) = DX                                                 ADIO1189
          IF ( (DX - DXINIT) .GT. DXLIM ) THEN                          ADIO1190
            INFO = 3                                                    ADIO1191
            RETURN                                                      ADIO1192
          END IF                                                        ADIO1193
          GO TO 200                                                     ADIO1194
        END IF                                                          ADIO1195
                                                                        ADIO1196
        INTTM1(2) = RESULT                                              ADIO1197
        ERRTM1(2) = ABSERR                                              ADIO1198
                                                                        ADIO1199
        INTTM2(4) = -RESULT                                             ADIO1200
        ERRTM2(4) = ABSERR                                              ADIO1201
                                                                        ADIO1202
        IF ( DXOLD .NE. DX ) THEN                                       ADIO1203
          X0 = X0 + DXOLD                                               ADIO1204
          DX = DX - DXOLD                                               ADIO1205
                                                                        ADIO1206
          CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1207
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1208
                                                                        ADIO1209
          INTTM1(1) = INTTM1(1) + RESULT                                ADIO1210
          ERRTM1(1) = ERRTM1(1) + ABSERR                                ADIO1211
                                                                        ADIO1212
          INTTM2(1) = INTTM2(1) - RESULT                                ADIO1213
          ERRTM2(1) = ERRTM2(1) + ABSERR                                ADIO1214
                                                                        ADIO1215
          CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1216
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1217
                                                                        ADIO1218
          INTTM1(3) = INTTM1(3) + RESULT                                ADIO1219
          ERRTM1(3) = ERRTM1(3) + ABSERR                                ADIO1220
                                                                        ADIO1221
          INTTM2(3) = INTTM2(3) - RESULT                                ADIO1222
          ERRTM2(3) = ERRTM2(3) + ABSERR                                ADIO1223
                                                                        ADIO1224
          X0 = POINT1(1)                                                ADIO1225
          DX = STEP1(1)                                                 ADIO1226
        END IF                                                          ADIO1227
                                                                        ADIO1228
        POINT2(1) = POINT(1) + STEP1(1)                                 ADIO1229
        POINT2(2) = POINT(2)                                            ADIO1230
        STEP2(1) = STEP(1) - STEP1(1)                                   ADIO1231
        STEP2(2) = STEP(2)                                              ADIO1232
*                                                                       ADIO1233
*     We calculate the number of zeros inside the left and right box.   ADIO1234
*                                                                       ADIO1235
        NR1 = IDNINT(INTTM1(1) + INTTM1(2) + INTTM1(3) + INTTM1(4))     ADIO1236
        NR2 = IDNINT(INTTM2(1) + INTTM2(2) + INTTM2(3) + INTTM2(4))     ADIO1237
*                                                                       ADIO1238
*     We check if the (estimated) error is sufficiently small.          ADIO1239
*                                                                       ADIO1240
        IF ( ERRTM1(1)+ERRTM1(2)+ERRTM1(3)+ERRTM1(4) .GT. DINTAC ) THEN ADIO1241
          INFO = 3                                                      ADIO1242
          RETURN                                                        ADIO1243
        END IF                                                          ADIO1244
                                                                        ADIO1245
        IF ( ERRTM2(1)+ERRTM2(2)+ERRTM2(3)+ERRTM2(4) .GT. DINTAC ) THEN ADIO1246
          INFO = 3                                                      ADIO1247
          RETURN                                                        ADIO1248
        END IF                                                          ADIO1249
*                                                                       ADIO1250
*     We check if the boxes add up.                                     ADIO1251
*                                                                       ADIO1252
        IF ( NR .NE. NR1 + NR2 ) THEN                                   ADIO1253
          INFO = 3                                                      ADIO1254
          RETURN                                                        ADIO1255
        END IF                                                          ADIO1256
      END IF                                                            ADIO1257
*                                                                       ADIO1258
*     We calculate the integrals along the halves of the longest edges. ADIO1259
*                                                                       ADIO1260
      IF ( NR1 .GE. 1 ) THEN                                            ADIO1261
        DX = STEP1(1)                                                   ADIO1262
        DY = STEP1(2)                                                   ADIO1263
        IF ( STEP1(2) .GT. STEP1(1) ) THEN                              ADIO1264
          INT1(1) = INTTM1(1)                                           ADIO1265
          ERR1(1) = ERRTM1(1)                                           ADIO1266
          INT1(4) = INTTM1(3)                                           ADIO1267
          ERR1(4) = ERRTM1(3)                                           ADIO1268
                                                                        ADIO1269
          DY = DY/2.0D0                                                 ADIO1270
          CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1271
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1272
          INT1(2) = RESULT                                              ADIO1273
          ERR1(2) = ABSERR                                              ADIO1274
          INT1(3) = INTTM1(2) - RESULT                                  ADIO1275
          ERR1(3) = ERRTM1(2) + ABSERR                                  ADIO1276
          CALL DQAG(F4,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1277
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1278
          INT1(6) = RESULT                                              ADIO1279
          ERR1(6) = ABSERR                                              ADIO1280
          INT1(5) = INTTM1(4) - RESULT                                  ADIO1281
          ERR1(5) = ERRTM1(4) + ABSERR                                  ADIO1282
        ELSE                                                            ADIO1283
          INT1(3) = INTTM1(2)                                           ADIO1284
          ERR1(3) = ERRTM1(2)                                           ADIO1285
          INT1(6) = INTTM1(4)                                           ADIO1286
          ERR1(6) = ERRTM1(4)                                           ADIO1287
                                                                        ADIO1288
          DX = DX/2.0D0                                                 ADIO1289
9         CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1290
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1291
                                                                        ADIO1292
          INT1(1) = RESULT                                              ADIO1293
          ERR1(1) = ABSERR                                              ADIO1294
          INT1(2) = INTTM1(1) - RESULT                                  ADIO1295
          ERR1(2) = ERRTM1(1) + ABSERR                                  ADIO1296
          CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1297
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1298
          INT1(5) = RESULT                                              ADIO1299
          ERR1(5) = ABSERR                                              ADIO1300
          INT1(4) = INTTM1(3) - RESULT                                  ADIO1301
          ERR1(4) = ERRTM1(3) + ABSERR                                  ADIO1302
        END IF                                                          ADIO1303
      END IF                                                            ADIO1304
                                                                        ADIO1305
      IF ( NR2 .GE. 1) THEN                                             ADIO1306
        X0 = POINT2(1)                                                  ADIO1307
        Y0 = POINT2(2)                                                  ADIO1308
        DX = STEP2(1)                                                   ADIO1309
        DY = STEP2(2)                                                   ADIO1310
        IF ( STEP2(2) .GT. STEP2(1) ) THEN                              ADIO1311
          INT2(1) = INTTM2(1)                                           ADIO1312
          ERR2(1) = ERRTM2(1)                                           ADIO1313
          INT2(4) = INTTM2(3)                                           ADIO1314
          ERR2(4) = ERRTM2(3)                                           ADIO1315
                                                                        ADIO1316
          DY = DY/2.0D0                                                 ADIO1317
          CALL DQAG(F2,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1318
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1319
          INT2(2) = RESULT                                              ADIO1320
          ERR2(2) = ABSERR                                              ADIO1321
          INT2(3) = INTTM2(2) - RESULT                                  ADIO1322
          ERR2(3) = ERRTM2(2) + ABSERR                                  ADIO1323
          CALL DQAG(F4,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1324
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1325
          INT2(6) = RESULT                                              ADIO1326
          ERR2(6) = ABSERR                                              ADIO1327
          INT2(5) = INTTM2(4) - RESULT                                  ADIO1328
          ERR2(5) = ERRTM2(4) + ABSERR                                  ADIO1329
        ELSE                                                            ADIO1330
          INT2(3) = INTTM2(2)                                           ADIO1331
          ERR2(3) = ERRTM2(2)                                           ADIO1332
          INT2(6) = INTTM2(4)                                           ADIO1333
          ERR2(6) = ERRTM2(4)                                           ADIO1334
                                                                        ADIO1335
          DX = DX/2.0D0                                                 ADIO1336
          CALL DQAG(F1,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1337
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1338
          INT2(1) = RESULT                                              ADIO1339
          ERR2(1) = ABSERR                                              ADIO1340
          INT2(2) = INTTM2(1) - RESULT                                  ADIO1341
          ERR2(2) = ERRTM2(1) + ABSERR                                  ADIO1342
          CALL DQAG(F3,0.D0,1.D0,EPSABS,EPSREL,KEY,RESULT,ABSERR,       ADIO1343
     +              NEVAL,IER,LIMIT,LENW,LAST,IWORK,WORK)               ADIO1344
          INT2(5) = RESULT                                              ADIO1345
          ERR2(5) = ABSERR                                              ADIO1346
          INT2(4) = INTTM2(3) - RESULT                                  ADIO1347
          ERR2(4) = ERRTM2(3) + ABSERR                                  ADIO1348
        END IF                                                          ADIO1349
      END IF                                                            ADIO1350
                                                                        ADIO1351
      RETURN                                                            ADIO1352
*                                                                       ADIO1353
*     Last statement of the subroutine SPLIT.                           ADIO1354
*                                                                       ADIO1355
      END                                                               ADIO1356
*----------------------------------------------------------------------*ADIO1357
                                                                        ADIO1358
      SUBROUTINE RCOMP(POINT,STEP,RINT,ERR,EPSILO,AS,VAS,IFLRT)         ADIO1359
************************************************************************ADIO1360
*                                                                      *ADIO1361
*  Subroutine INBOX                                                    *ADIO1362
*  This subprogram is used to compute a zero which is isolated in a    *ADIO1363
*  given box.                                                          *ADIO1364
*                                                                      *ADIO1365
*  It uses :                                                           *ADIO1366
*     CHABIS  for this computation (M.N. Vrahatis. "Algorithm 666.     *ADIO1367
*             CHABIS: a mathematical software package for locating     *ADIO1368
*             and evaluating roots of systems of nonlinear equations". *ADIO1369
*             ACM Trans. Math. Softw., 14(4):330--336, December 1988). *ADIO1370
*     FNC     which is a function used by CHABIS. It computes the      *ADIO1371
*             value of J, J', Y, Y', H1, H1', H2 or H2'.               *ADIO1372
*     SPLIT   is needed occasionally to accelerate the procedure.      *ADIO1373
*                                                                      *ADIO1374
*                                    ZEBEC. Version of June 1998       *ADIO1375
*                                                                      *ADIO1376
************************************************************************ADIO1377
      IMPLICIT NONE                                                     ADIO1378
      LOGICAL OUTBOX                                                    ADIO1379
      INTEGER LWA, ISPMAX, ISPCTR, I, I1, J1, II, JJ, NRF1, NRF2        ADIO1380
      PARAMETER (LWA = 56)                                              ADIO1381
      INTEGER INF1, INF2, IGRID, IFLRT, INFO                            ADIO1382
      DOUBLE PRECISION EPSMCH, FPMIN, FPMAX, FPLMIN, FPLMAX, ACCUR      ADIO1383
      DOUBLE PRECISION FNC, EPSILO, DELTA                               ADIO1384
      DOUBLE PRECISION X1, X2, P1, P2, H1, H2                           ADIO1385
      DOUBLE PRECISION WA(LWA), WA1(2), WA2(2)                          ADIO1386
      DOUBLE PRECISION AS(2), VAS(2), HH(2), XXO(2)                     ADIO1387
      DOUBLE PRECISION POINTI(2), STEPI(2)                              ADIO1388
      DOUBLE PRECISION POINT(2), STEP(2), RINT(6), ERR(6)               ADIO1389
      DOUBLE PRECISION POINT1(2), STEP1(2), RINT1(6), ERR1(6)           ADIO1390
      DOUBLE PRECISION POINT2(2), STEP2(2), RINT2(6), ERR2(6)           ADIO1391
                                                                        ADIO1392
      INTRINSIC DBLE, DSQRT, DMIN1                                      ADIO1393
      EXTERNAL FNC, CHABIS, SPLIT                                       ADIO1394
                                                                        ADIO1395
      COMMON /BLK2/ INFO                                                ADIO1396
      COMMON /BDELTA/ DELTA                                             ADIO1397
      COMMON /PREC/ EPSMCH, FPMIN, FPMAX, FPLMIN, FPLMAX, ACCUR         ADIO1398
                                                                        ADIO1399
      OUTBOX(X1,X2,P1,P2,H1,H2) = .NOT. (       X1 .GE. P1              ADIO1400
     +                                    .AND. X1 .LE. P1 + H1         ADIO1401
     +                                    .AND. X2 .GE. P2              ADIO1402
     +                                    .AND. X2 .LE. P2 + H2 )       ADIO1403
*                                                                       ADIO1404
*     We specify the value of DELTA, which is a parameter used          ADIO1405
*     by the subroutine CHABIS.                                         ADIO1406
*                                                                       ADIO1407
      DELTA = DMIN1(DMIN1(STEP(1),STEP(2))/40.D0,DSQRT(EPSMCH))         ADIO1408
*                                                                       ADIO1409
*     We specify the maximum number of splits that are allowed          ADIO1410
*     before we proceed with a grid.                                    ADIO1411
*                                                                       ADIO1412
      ISPMAX = 2                                                        ADIO1413
                                                                        ADIO1414
      ISPCTR = 0                                                        ADIO1415
                                                                        ADIO1416
      POINTI(1) = POINT(1)                                              ADIO1417
      POINTI(2) = POINT(2)                                              ADIO1418
      STEPI(1) = STEP(1)                                                ADIO1419
      STEPI(2) = STEP(2)                                                ADIO1420
                                                                        ADIO1421
100   CALL CHABIS(FNC,2,POINT,STEP,EPSILO,INF1,                         ADIO1422
     +            AS,VAS,INF2,WA,LWA,WA1,WA2)                           ADIO1423
*                                                                       ADIO1424
*     IFLRT is an integer flag.                                         ADIO1425
*     If everything went perfect, we set IFLRT equal to 1.              ADIO1426
*                                                                       ADIO1427
      IFLRT = 1                                                         ADIO1428
*                                                                       ADIO1429
*     If CHABIS fails to converge or converges to an approximate        ADIO1430
*     solution that lies outside the given box, we split the box.       ADIO1431
*     If we have already done this ISPMAX times, we proceed with        ADIO1432
*     a grid.                                                           ADIO1433
*                                                                       ADIO1434
      IF ( INF2 .EQ. 0 .OR. INF2 .EQ. 2 .OR.                            ADIO1435
     +     OUTBOX(AS(1),AS(2),POINT(1),POINT(2),STEP(1),STEP(2)) ) THEN ADIO1436
200     CONTINUE                                                        ADIO1437
        IF ( ISPCTR .LT. ISPMAX ) THEN                                  ADIO1438
          ISPCTR = ISPCTR + 1                                           ADIO1439
                                                                        ADIO1440
          CALL SPLIT(POINT,STEP,RINT,ERR,1,                             ADIO1441
     +               POINT1,STEP1,RINT1,ERR1,NRF1,                      ADIO1442
     +               POINT2,STEP2,RINT2,ERR2,NRF2)                      ADIO1443
*                                                                       ADIO1444
*     If the numerical integration in SPLIT fails, we proceed           ADIO1445
*     with a grid.                                                      ADIO1446
*                                                                       ADIO1447
          IF ( INFO .EQ. 3 ) THEN                                       ADIO1448
            ISPCTR = ISPMAX                                             ADIO1449
            GO TO 200                                                   ADIO1450
          ELSE                                                          ADIO1451
            IF ( NRF1 .EQ. 1 ) THEN                                     ADIO1452
              DO I = 1,2                                                ADIO1453
                POINT(I) = POINT1(I)                                    ADIO1454
                STEP(I) = STEP1(I)                                      ADIO1455
              ENDDO                                                     ADIO1456
              DO I = 1,6                                                ADIO1457
                RINT(I) = RINT1(I)                                      ADIO1458
                ERR(I) = ERR1(I)                                        ADIO1459
              ENDDO                                                     ADIO1460
              GO TO 100                                                 ADIO1461
            ELSE                                                        ADIO1462
              DO I = 1,2                                                ADIO1463
                POINT(I) = POINT2(I)                                    ADIO1464
                STEP(I) = STEP2(I)                                      ADIO1465
              ENDDO                                                     ADIO1466
              DO I = 1,6                                                ADIO1467
                RINT(I) = RINT2(I)                                      ADIO1468
                ERR(I) = ERR2(I)                                        ADIO1469
              ENDDO                                                     ADIO1470
              GO TO 100                                                 ADIO1471
            END IF                                                      ADIO1472
          END IF                                                        ADIO1473
        ELSE                                                            ADIO1474
*                                                                       ADIO1475
*     We start with an IGRID x IGRID grid.                              ADIO1476
*                                                                       ADIO1477
          IGRID = 2                                                     ADIO1478
                                                                        ADIO1479
300       HH(1) = STEP(1)/DBLE(IGRID)                                   ADIO1480
          HH(2) = STEP(2)/DBLE(IGRID)                                   ADIO1481
*                                                                       ADIO1482
*     If the grid is too refined, we give up and set IFLRT equal to 3.  ADIO1483
*     We are unable to calculate the zero inside the given box.         ADIO1484
*                                                                       ADIO1485
          IF ( HH(1) .LT. 4.0D0*DSQRT(EPSMCH) .OR.                      ADIO1486
     +         HH(2) .LT. 4.0D0*DSQRT(EPSMCH) .OR.                      ADIO1487
     +         DELTA .LT. 100.D0*EPSMCH            ) THEN               ADIO1488
            PRINT 9999, POINTI(1), POINTI(2), STEPI(1), STEPI(2)        ADIO1489
            IFLRT = 3                                                   ADIO1490
            RETURN                                                      ADIO1491
          END IF                                                        ADIO1492
          DO J1 = 1,IGRID                                               ADIO1493
            DO I1 = 1,IGRID                                             ADIO1494
              II = I1 - 1                                               ADIO1495
              JJ = J1 - 1                                               ADIO1496
              XXO(1) = POINT(1) + DBLE(II)*HH(1)                        ADIO1497
              XXO(2) = POINT(2) + DBLE(JJ)*HH(2)                        ADIO1498
              CALL CHABIS(FNC,2,XXO,HH,EPSILO,INF1,                     ADIO1499
     +                    AS,VAS,INF2,WA,LWA,WA1,WA2)                   ADIO1500
              IF ( .NOT. OUTBOX(AS(1),AS(2),POINT(1),POINT(2),          ADIO1501
     +                          STEP(1),STEP(2)               ) ) THEN  ADIO1502
                IF ( INF2 .EQ. 1 .OR. INF2 .EQ. 3 ) RETURN              ADIO1503
              ENDIF                                                     ADIO1504
            ENDDO                                                       ADIO1505
          ENDDO                                                         ADIO1506
          IGRID = 2*IGRID                                               ADIO1507
          DELTA = DMIN1(DELTA/2.D0,DSQRT(EPSMCH))                       ADIO1508
          GO TO 300                                                     ADIO1509
        END IF                                                          ADIO1510
      END IF                                                            ADIO1511
                                                                        ADIO1512
9999  FORMAT (/2X, '* * * ERROR MESSAGE FROM SUBROUTINE RCOMP:',        ADIO1513
     +        /2X, '* * * THE ROOTFINDING PORTION FAILED FOR BOX',      ADIO1514
     +        /2X, ' XO = ', G22.15, G24.15,                            ADIO1515
     +        /2X, ' H  = ', G22.15, G24.15 )                           ADIO1516
*                                                                       ADIO1517
*     Last statement of the subroutine RCOMP.                           ADIO1518
*                                                                       ADIO1519
      END                                                               ADIO1520
*----------------------------------------------------------------------*ADIO1521
                                                                        ADIO1522
************************************************************************ADIO1523
*                                                                      *ADIO1524
* Functions FI(XNU,Z), FK(XNU,Z), FIP(XNU,Z), FKP(XNU,Z)               *ADIO1525
* These functions are used as interface subprograms for the evaluation *ADIO1526
* of the modified Bessel functions I, K and their derivatives,         *ADIO1527
* respectively.                                                        *ADIO1528
*                                                                      *ADIO1529
*    XNU is the order of the function and is considered to be          *ADIO1530
*        non-negative.                                                 *ADIO1531
*    Z   is the argument of the function. Z is complex.                *ADIO1532
*                                                                      *ADIO1533
* They use :                                                           *ADIO1534
*    BESSCC  a package for the evaluation of I, K, I' and K'           *ADIO1535
*            (I.J. Thompson and A.R. Barnett. "Modified Bessel         *ADIO1536
*            functions $I_{\nu}(z)$ and $K_{\nu}(z)$ of real order and *ADIO1537
*            complex argument, to selected selected accuracy". Comput. *ADIO1538
*            Phys. Commun., 47:245--257, 1987).                        *ADIO1539
*                                                                      *ADIO1540
*                                    ZEBEC. Version of June 1998       *ADIO1541
*                                                                      *ADIO1542
************************************************************************ADIO1543
      DOUBLE COMPLEX FUNCTION FI(XNU, Z)                                ADIO1544
*     Calculation of I of non-negative order and complex argument.      ADIO1545
      IMPLICIT NONE                                                     ADIO1546
      INTEGER NL, MODE1, IFAIL, IBESS                                   ADIO1547
      DOUBLE PRECISION XNU, PI, ACC                                     ADIO1548
      DOUBLE COMPLEX Z, I, FFI(1), FFK(1), FFIP(1), FFKP(1)             ADIO1549
      PARAMETER (NL = 1, I = (0.D0,1.D0))                               ADIO1550
                                                                        ADIO1551
      COMMON /BLK5/ IBESS                                               ADIO1552
      COMMON /BLK7/ ACC                                                 ADIO1553
                                                                        ADIO1554
      INTRINSIC DATAN, CDEXP                                            ADIO1555
      EXTERNAL BESSCC                                                   ADIO1556
                                                                        ADIO1557
      PI = 4.D0*DATAN(1.D0)                                             ADIO1558
      MODE1 = 4                                                         ADIO1559
      IFAIL = 0                                                         ADIO1560
                                                                        ADIO1561
      IF ( DREAL(Z) .GE. 0.D0 ) THEN                                    ADIO1562
        CALL BESSCC(Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)         ADIO1563
        FI = FFI(1)                                                     ADIO1564
      ELSE                                                              ADIO1565
        CALL BESSCC(-Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)        ADIO1566
        FI = CDEXP(I*PI*XNU)*FFI(1)                                     ADIO1567
      ENDIF                                                             ADIO1568
                                                                        ADIO1569
      IF ( IFAIL .NE. 0 ) IBESS = 2                                     ADIO1570
                                                                        ADIO1571
      RETURN                                                            ADIO1572
      END                                                               ADIO1573
*----------------------------------------------------------------------*ADIO1574
      DOUBLE COMPLEX FUNCTION FK(XNU, Z)                                ADIO1575
*     Calculation of K of non-negative order and complex argument.      ADIO1576
      IMPLICIT NONE                                                     ADIO1577
      INTEGER NL, MODE1, IFAIL, IBESS                                   ADIO1578
      DOUBLE PRECISION XNU, PI, ACC                                     ADIO1579
      DOUBLE COMPLEX Z, I, FFI(1), FFK(1), FFIP(1), FFKP(1)             ADIO1580
      PARAMETER (NL = 1, I = (0.D0,1.D0))                               ADIO1581
                                                                        ADIO1582
      COMMON /BLK5/ IBESS                                               ADIO1583
      COMMON /BLK7/ ACC                                                 ADIO1584
                                                                        ADIO1585
      INTRINSIC DATAN, CDEXP                                            ADIO1586
      EXTERNAL BESSCC                                                   ADIO1587
                                                                        ADIO1588
      PI = 4.D0*DATAN(1.D0)                                             ADIO1589
      MODE1 = 2                                                         ADIO1590
      IFAIL = 0                                                         ADIO1591
                                                                        ADIO1592
      IF ( DREAL(Z) .GE. 0.D0 ) THEN                                    ADIO1593
        CALL BESSCC(Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)         ADIO1594
        FK = FFK(1)                                                     ADIO1595
      ELSE                                                              ADIO1596
        CALL BESSCC(-Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)        ADIO1597
        FK = CDEXP(-I*PI*XNU)*FFK(1)-I*PI*FFI(1)                        ADIO1598
      ENDIF                                                             ADIO1599
                                                                        ADIO1600
      IF ( IFAIL .NE. 0 ) IBESS = 2                                     ADIO1601
                                                                        ADIO1602
      RETURN                                                            ADIO1603
      END                                                               ADIO1604
*----------------------------------------------------------------------*ADIO1605
      DOUBLE COMPLEX FUNCTION FIP(XNU, Z)                               ADIO1606
*     Calculation of I' of non-negative order and complex argument.     ADIO1607
      IMPLICIT NONE                                                     ADIO1608
      INTEGER NL, MODE1, IFAIL, IBESS                                   ADIO1609
      DOUBLE PRECISION XNU, PI, ACC                                     ADIO1610
      DOUBLE COMPLEX Z, I, FFI(1), FFK(1), FFIP(1), FFKP(1)             ADIO1611
      PARAMETER (NL = 1, I = (0.D0,1.D0))                               ADIO1612
                                                                        ADIO1613
      COMMON /BLK5/ IBESS                                               ADIO1614
      COMMON /BLK7/ ACC                                                 ADIO1615
                                                                        ADIO1616
      INTRINSIC DATAN, CDEXP                                            ADIO1617
      EXTERNAL BESSCC                                                   ADIO1618
                                                                        ADIO1619
      PI = 4.D0*DATAN(1.D0)                                             ADIO1620
      MODE1 = 3                                                         ADIO1621
      IFAIL = 0                                                         ADIO1622
                                                                        ADIO1623
      IF ( DREAL(Z) .GE. 0.D0 ) THEN                                    ADIO1624
        CALL BESSCC(Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)         ADIO1625
        FIP = FFIP(1)                                                   ADIO1626
      ELSE                                                              ADIO1627
        CALL BESSCC(-Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)        ADIO1628
        FIP = -CDEXP(I*PI*XNU)*FFIP(1)                                  ADIO1629
      ENDIF                                                             ADIO1630
                                                                        ADIO1631
      IF ( IFAIL .NE. 0 ) IBESS = 2                                     ADIO1632
                                                                        ADIO1633
      RETURN                                                            ADIO1634
      END                                                               ADIO1635
*----------------------------------------------------------------------*ADIO1636
      DOUBLE COMPLEX FUNCTION FKP(XNU, Z)                               ADIO1637
*     Calculation of K' of non-negative order and complex argument.     ADIO1638
      IMPLICIT NONE                                                     ADIO1639
      INTEGER NL, MODE1, IFAIL, IBESS                                   ADIO1640
      DOUBLE PRECISION XNU, PI, ACC                                     ADIO1641
      DOUBLE COMPLEX Z, I, FFI(1), FFK(1), FFIP(1), FFKP(1)             ADIO1642
      PARAMETER (NL = 1, I = (0.D0,1.D0))                               ADIO1643
                                                                        ADIO1644
      COMMON /BLK5/ IBESS                                               ADIO1645
      COMMON /BLK7/ ACC                                                 ADIO1646
                                                                        ADIO1647
      INTRINSIC DATAN, CDEXP                                            ADIO1648
      EXTERNAL BESSCC                                                   ADIO1649
                                                                        ADIO1650
      PI = 4.D0*DATAN(1.D0)                                             ADIO1651
      MODE1 = 1                                                         ADIO1652
      IFAIL = 0                                                         ADIO1653
                                                                        ADIO1654
      IF ( DREAL(Z) .GE. 0.D0 ) THEN                                    ADIO1655
        CALL BESSCC(Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)         ADIO1656
        FKP = FFKP(1)                                                   ADIO1657
      ELSE                                                              ADIO1658
        CALL BESSCC(-Z,XNU,NL,FFI,FFK,FFIP,FFKP,MODE1,ACC,IFAIL)        ADIO1659
        FKP = I*PI*FFIP(1)-FFKP(1)/CDEXP(I*PI*XNU)                      ADIO1660
      ENDIF                                                             ADIO1661
                                                                        ADIO1662
      IF ( IFAIL .NE. 0 ) IBESS = 2                                     ADIO1663
                                                                        ADIO1664
      RETURN                                                            ADIO1665
      END                                                               ADIO1666
*----------------------------------------------------------------------*ADIO1667
************************************************************************ADIO1668
*                                                                      *ADIO1669
* Functions FJ(XNU,Z),  FY(XNU,Z),  FH1(XNU,Z),  FH2(XNU,Z),           *ADIO1670
*           FJP(XNU,Z), FYP(XNU,Z), FH1P(XNU,Z), FH2P(XNU,Z)           *ADIO1671
* These functions are used to calculate the Bessel functions of the    *ADIO1672
* first, second and third kind and their derivatives. These functions  *ADIO1673
* are evaluated through their relationship with the modified Bessel    *ADIO1674
* functions and their derivatives.                                     *ADIO1675
*                                                                      *ADIO1676
*    XNU is the order of the function and is considered to be real.    *ADIO1677
*    Z   is the argument of the function. Z is complex.                *ADIO1678
*                                                                      *ADIO1679
* They use :                                                           *ADIO1680
*    FI(XNU,Z), FK(XNU,Z), FIP(XNU,Z), FKP(XNU,Z)                      *ADIO1681
*    for the computation of the modified Bessel functions.             *ADIO1682
*                                                                      *ADIO1683
*                                    ZEBEC. Version of June 1998       *ADIO1684
*                                                                      *ADIO1685
************************************************************************ADIO1686
      DOUBLE COMPLEX FUNCTION FJ(XNU, Z)                                ADIO1687
*     Calculation of J of real order and complex argument.              ADIO1688
      IMPLICIT NONE                                                     ADIO1689
      DOUBLE PRECISION XNU, XN, PI                                      ADIO1690
      DOUBLE COMPLEX Z, I, ZIM, FJR, FYR, F, FI, FK                     ADIO1691
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1692
                                                                        ADIO1693
      INTRINSIC DCOS, DSIN, DCONJG                                      ADIO1694
      EXTERNAL FI, FK                                                   ADIO1695
                                                                        ADIO1696
      PI = 4.D0*DATAN(1.D0)                                             ADIO1697
      ZIM = -I*Z                                                        ADIO1698
                                                                        ADIO1699
      IF ( XNU .GE. 0.D0 ) THEN                                         ADIO1700
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1701
          FJ = I**XNU*FI(XNU,ZIM)                                       ADIO1702
        ELSE                                                            ADIO1703
          FJ = FI(XNU,-ZIM)/I**XNU                                      ADIO1704
        ENDIF                                                           ADIO1705
      ELSE                                                              ADIO1706
        XN = -XNU                                                       ADIO1707
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1708
          F = FI(XN,ZIM)                                                ADIO1709
          FJR = I**XN*F                                                 ADIO1710
          FYR = I**(XN+1.D0)*F-2.D0*FK(XN,ZIM)/(PI*I**XN)               ADIO1711
        ELSE                                                            ADIO1712
          FJR = FI(XN,-ZIM)/I**XN                                       ADIO1713
          ZIM = -I*DCONJG(Z)                                            ADIO1714
          FYR = DCONJG(I**(XN+1.D0)*FI(XN,ZIM)-                         ADIO1715
     +                2.D0*FK(XN,ZIM)/(PI*I**XN))                       ADIO1716
        ENDIF                                                           ADIO1717
        FJ = FJR*DCOS(PI*XNU)+FYR*DSIN(PI*XNU)                          ADIO1718
      ENDIF                                                             ADIO1719
                                                                        ADIO1720
      RETURN                                                            ADIO1721
      END                                                               ADIO1722
*----------------------------------------------------------------------*ADIO1723
      DOUBLE COMPLEX FUNCTION FY(XNU, Z)                                ADIO1724
*     Calculation of Y real order and complex argument.                 ADIO1725
      IMPLICIT NONE                                                     ADIO1726
      DOUBLE PRECISION XNU, XN, PI                                      ADIO1727
      DOUBLE COMPLEX Z, I, ZIM, F, FJR, FYR, FI, FK                     ADIO1728
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1729
                                                                        ADIO1730
      EXTERNAL FI, FK                                                   ADIO1731
                                                                        ADIO1732
      PI = 4.D0*DATAN(1.D0)                                             ADIO1733
                                                                        ADIO1734
      IF ( XNU .GE. 0.D0 ) THEN                                         ADIO1735
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1736
          ZIM = -I*Z                                                    ADIO1737
          FY = I**(XNU+1.D0)*FI(XNU,ZIM)-2.D0*FK(XNU,ZIM)/(PI*I**XNU)   ADIO1738
        ELSE                                                            ADIO1739
          ZIM = -I*DCONJG(Z)                                            ADIO1740
          FY = DCONJG(I**(XNU+1.D0)*FI(XNU,ZIM)-                        ADIO1741
     +               2.D0*FK(XNU,ZIM)/(PI*I**XNU))                      ADIO1742
        ENDIF                                                           ADIO1743
      ELSE                                                              ADIO1744
        XN = -XNU                                                       ADIO1745
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1746
          ZIM = -I*Z                                                    ADIO1747
          F = FI(XN,ZIM)                                                ADIO1748
          FJR = I**XN*F                                                 ADIO1749
          FYR = I**(XN+1.D0)*F-2.D0*FK(XN,ZIM)/(PI*I**XN)               ADIO1750
        ELSE                                                            ADIO1751
          FJR = FI(XN,I*Z)/I**XN                                        ADIO1752
          ZIM = -I*DCONJG(Z)                                            ADIO1753
          FYR = DCONJG(I**(XN+1.D0)*FI(XN,ZIM)-                         ADIO1754
     +                2.D0*FK(XN,ZIM)/(PI*I**XN))                       ADIO1755
        ENDIF                                                           ADIO1756
        FY = FYR*DCOS(PI*XNU)-FJR*DSIN(PI*XNU)                          ADIO1757
      ENDIF                                                             ADIO1758
                                                                        ADIO1759
      RETURN                                                            ADIO1760
      END                                                               ADIO1761
*----------------------------------------------------------------------*ADIO1762
      DOUBLE COMPLEX FUNCTION FH1(XNU, Z)                               ADIO1763
*     Calculation of H1 of real order and complex argument.             ADIO1764
      IMPLICIT NONE                                                     ADIO1765
      DOUBLE PRECISION XNU                                              ADIO1766
      DOUBLE COMPLEX Z, I, FJ, FY                                       ADIO1767
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1768
                                                                        ADIO1769
      EXTERNAL FJ, FY                                                   ADIO1770
                                                                        ADIO1771
      FH1 = FJ(XNU,Z)+I*FY(XNU,Z)                                       ADIO1772
                                                                        ADIO1773
      RETURN                                                            ADIO1774
      END                                                               ADIO1775
*----------------------------------------------------------------------*ADIO1776
      DOUBLE COMPLEX FUNCTION FH2(XNU, Z)                               ADIO1777
*     Calculation of H2 of real order and complex argument.             ADIO1778
      IMPLICIT NONE                                                     ADIO1779
      DOUBLE PRECISION XNU                                              ADIO1780
      DOUBLE COMPLEX Z, I, FJ, FY                                       ADIO1781
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1782
                                                                        ADIO1783
      EXTERNAL FJ, FY                                                   ADIO1784
                                                                        ADIO1785
      FH2 = FJ(XNU,Z)-I*FY(XNU,Z)                                       ADIO1786
                                                                        ADIO1787
      RETURN                                                            ADIO1788
      END                                                               ADIO1789
*----------------------------------------------------------------------*ADIO1790
      DOUBLE COMPLEX FUNCTION FJP(XNU, Z)                               ADIO1791
*     Calculation of J' of real order and complex argument.             ADIO1792
      IMPLICIT NONE                                                     ADIO1793
      DOUBLE PRECISION XNU, XN, PI                                      ADIO1794
      DOUBLE COMPLEX Z, I, ZIM, F, FJPR, FYPR, FIP, FKP                 ADIO1795
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1796
                                                                        ADIO1797
      EXTERNAL FIP, FKP                                                 ADIO1798
                                                                        ADIO1799
      PI = 4.D0*DATAN(1.D0)                                             ADIO1800
      ZIM = -I*Z                                                        ADIO1801
                                                                        ADIO1802
      IF ( XNU .GE. 0.D0 ) THEN                                         ADIO1803
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1804
          FJP = -I**(XNU+1.D0)*FIP(XNU,ZIM)                             ADIO1805
        ELSE                                                            ADIO1806
          FJP = FIP(XNU,-ZIM)/I**(XNU-1.D0)                             ADIO1807
        ENDIF                                                           ADIO1808
      ELSE                                                              ADIO1809
        XN = -XNU                                                       ADIO1810
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1811
          F = FIP(XN,ZIM)                                               ADIO1812
          FJPR = -I**(XN+1.D0)*F                                        ADIO1813
          FYPR = I**XN*F-2.D0*FKP(XN,ZIM)/(PI*I**(XN+1.D0))             ADIO1814
        ELSE                                                            ADIO1815
          FJPR = FIP(XN,-ZIM)/I**(XN-1.D0)                              ADIO1816
          ZIM = -I*DCONJG(Z)                                            ADIO1817
          FYPR = DCONJG(I**XN*FIP(XN,ZIM)-                              ADIO1818
     +                 2.D0*FKP(XN,ZIM)/(PI*I**(XN+1.D0)))              ADIO1819
        ENDIF                                                           ADIO1820
        FJP = FJPR*DCOS(PI*XNU)+FYPR*DSIN(PI*XNU)                       ADIO1821
      ENDIF                                                             ADIO1822
                                                                        ADIO1823
      RETURN                                                            ADIO1824
      END                                                               ADIO1825
*----------------------------------------------------------------------*ADIO1826
      DOUBLE COMPLEX FUNCTION FYP(XNU, Z)                               ADIO1827
*     Calculation of Y' of real order and complex argument.             ADIO1828
      IMPLICIT NONE                                                     ADIO1829
      DOUBLE PRECISION XNU, XN, PI                                      ADIO1830
      DOUBLE COMPLEX Z, I, ZIM, F, FJPR, FYPR, FIP, FKP                 ADIO1831
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1832
                                                                        ADIO1833
      EXTERNAL FIP, FKP                                                 ADIO1834
                                                                        ADIO1835
      PI = 4.D0*DATAN(1.D0)                                             ADIO1836
                                                                        ADIO1837
      IF ( XNU .GE. 0.D0 ) THEN                                         ADIO1838
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1839
          ZIM = -I*Z                                                    ADIO1840
          FYP = I**XNU*FIP(XNU,ZIM)-2.D0*FKP(XNU,ZIM)/(PI*I**(XNU+1.D0))ADIO1841
        ELSE                                                            ADIO1842
          ZIM = -I*DCONJG(Z)                                            ADIO1843
          FYP = DCONJG(I**XNU*FIP(XNU,ZIM)-                             ADIO1844
     +                2.D0*FKP(XNU,ZIM)/(PI*I**(XNU+1.D0)))             ADIO1845
        ENDIF                                                           ADIO1846
      ELSE                                                              ADIO1847
        XN = -XNU                                                       ADIO1848
        IF ( DIMAG(Z) .GE. 0.D0 ) THEN                                  ADIO1849
          ZIM = -I*Z                                                    ADIO1850
          F = FIP(XN,ZIM)                                               ADIO1851
          FJPR = -I**(XN+1.D0)*F                                        ADIO1852
          FYPR = I**XN*F-2.D0*FKP(XN,ZIM)/(PI*I**(XN+1.D0))             ADIO1853
        ELSE                                                            ADIO1854
          FJPR = FIP(XN,I*Z)/I**(XN-1.D0)                               ADIO1855
          ZIM = -I*DCONJG(Z)                                            ADIO1856
          FYPR = DCONJG(I**XN*FIP(XN,ZIM)-                              ADIO1857
     +                 2.D0*FKP(XN,ZIM)/(PI*I**(XN+1.D0)))              ADIO1858
        ENDIF                                                           ADIO1859
        FYP = FYPR*DCOS(PI*XNU)-FJPR*DSIN(PI*XNU)                       ADIO1860
      ENDIF                                                             ADIO1861
                                                                        ADIO1862
      RETURN                                                            ADIO1863
      END                                                               ADIO1864
*----------------------------------------------------------------------*ADIO1865
      DOUBLE COMPLEX FUNCTION FH1P(XNU, Z)                              ADIO1866
*     Calculation of H1' of real order and complex argument.            ADIO1867
      IMPLICIT NONE                                                     ADIO1868
      DOUBLE PRECISION XNU                                              ADIO1869
      DOUBLE COMPLEX Z, I, FJP, FYP                                     ADIO1870
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1871
                                                                        ADIO1872
      EXTERNAL FJP, FYP                                                 ADIO1873
                                                                        ADIO1874
      FH1P = FJP(XNU,Z)+I*FYP(XNU,Z)                                    ADIO1875
                                                                        ADIO1876
      RETURN                                                            ADIO1877
      END                                                               ADIO1878
*----------------------------------------------------------------------*ADIO1879
      DOUBLE COMPLEX FUNCTION FH2P(XNU, Z)                              ADIO1880
*     Calculation of H2' of real order and complex argument.            ADIO1881
      IMPLICIT NONE                                                     ADIO1882
      DOUBLE PRECISION XNU                                              ADIO1883
      DOUBLE COMPLEX Z, I, FJP, FYP                                     ADIO1884
      PARAMETER (I = (0.D0,1.D0))                                       ADIO1885
                                                                        ADIO1886
      EXTERNAL FJP, FYP                                                 ADIO1887
                                                                        ADIO1888
      FH2P = FJP(XNU,Z)-I*FYP(XNU,Z)                                    ADIO1889
                                                                        ADIO1890
      RETURN                                                            ADIO1891
      END                                                               ADIO1892
*----------------------------------------------------------------------*ADIO1893
      SUBROUTINE FDF(Z,F,DF)                                            ADIO1894
************************************************************************ADIO1895
*                                                                      *ADIO1896
*  Subroutine FDF                                                      *ADIO1897
*  This subprogram is used to calculate the values of a Bessel         *ADIO1898
*  function F of the first, the second or the third kind and its       *ADIO1899
*  derivative DF.                                                      *ADIO1900
*  The argument Z of the Bessel function is complex while the order    *ADIO1901
*  should be real.                                                     *ADIO1902
*                                                                      *ADIO1903
*  It uses :                                                           *ADIO1904
*    FJ(XNU,Z),  FY(XNU,Z),  FH1(XNU,Z),  FH2(XNU,Z),                  *ADIO1905
*    FJP(XNU,Z), FYP(XNU,Z), FH1P(XNU,Z), FH2P(XNU,Z)                  *ADIO1906
*            and the Bessel differential equation                      *ADIO1907
*            for these calculations.                                   *ADIO1908
*                                                                      *ADIO1909
*                                    ZEBEC. Version of June 1998       *ADIO1910
*                                                                      *ADIO1911
************************************************************************ADIO1912
      IMPLICIT NONE                                                     ADIO1913
      INTEGER ICASE                                                     ADIO1914
      DOUBLE PRECISION XNU                                              ADIO1915
      DOUBLE COMPLEX Z, F, DF, FF                                       ADIO1916
      DOUBLE COMPLEX FJ, FJP, FY, FYP, FH1, FH1P, FH2, FH2P             ADIO1917
                                                                        ADIO1918
      COMMON /BLK3/ XNU                                                 ADIO1919
      COMMON /BLK4/ ICASE                                               ADIO1920
                                                                        ADIO1921
      EXTERNAL FJ, FJP, FY, FYP, FH1, FH1P, FH2, FH2P                   ADIO1922
                                                                        ADIO1923
      IF ( ICASE .EQ. 1 ) THEN                                          ADIO1924
        F = FJ(XNU,Z)                                                   ADIO1925
        DF = FJP(XNU,Z)                                                 ADIO1926
      ELSE IF ( ICASE .EQ. 2 ) THEN                                     ADIO1927
        FF = FJ(XNU,Z)                                                  ADIO1928
        F = FJP(XNU,Z)                                                  ADIO1929
        DF = -F/Z-(1.D0-(XNU/Z)**2)*FF                                  ADIO1930
      ELSE IF ( ICASE .EQ. 3 ) THEN                                     ADIO1931
        F = FY(XNU,Z)                                                   ADIO1932
        DF = FYP(XNU,Z)                                                 ADIO1933
      ELSE IF ( ICASE .EQ. 4 ) THEN                                     ADIO1934
        FF = FY(XNU,Z)                                                  ADIO1935
        F = FYP(XNU,Z)                                                  ADIO1936
        DF = -F/Z-(1.D0-(XNU/Z)**2)*FF                                  ADIO1937
      ELSE IF ( ICASE .EQ. 5 ) THEN                                     ADIO1938
        F = FH1(XNU,Z)                                                  ADIO1939
        DF = FH1P(XNU,Z)                                                ADIO1940
      ELSE IF ( ICASE .EQ. 6 ) THEN                                     ADIO1941
        FF = FH1(XNU,Z)                                                 ADIO1942
        F = FH1P(XNU,Z)                                                 ADIO1943
        DF = -F/Z-(1.D0-(XNU/Z)**2)*FF                                  ADIO1944
      ELSE IF ( ICASE .EQ. 7 ) THEN                                     ADIO1945
        F = FH2(XNU,Z)                                                  ADIO1946
        DF = FH2P(XNU,Z)                                                ADIO1947
      ELSE IF ( ICASE .EQ. 8 ) THEN                                     ADIO1948
        FF = FH2(XNU,Z)                                                 ADIO1949
        F = FH2P(XNU,Z)                                                 ADIO1950
        DF = -F/Z-(1.D0-(XNU/Z)**2)*FF                                  ADIO1951
      ENDIF                                                             ADIO1952
*                                                                       ADIO1953
*     Last statement of the subroutine FDF.                             ADIO1954
*                                                                       ADIO1955
      RETURN                                                            ADIO1956
      END                                                               ADIO1957
*----------------------------------------------------------------------*ADIO1958
      DOUBLE PRECISION FUNCTION FNC(X,IFLAG)                            ADIO1959
************************************************************************ADIO1960
*                                                                      *ADIO1961
*  Function FNC                                                        *ADIO1962
*  This subprogram is used to calculate the real or the imaginary      *ADIO1963
*  part of the value of a Bessel function of the first, the second     *ADIO1964
*  or the third kind or its derivative.                                *ADIO1965
*  The argument Z of the Bessel function is complex while the order    *ADIO1966
*  should be real.                                                     *ADIO1967
*                                                                      *ADIO1968
*    IFLAG = 1 if the real part of the function should be computed,    *ADIO1969
*            2 if the imag. part of the function should be computed.   *ADIO1970
*    X      = (X(1),X(2)) = (re(Z),im(Z)).                             *ADIO1971
*                                                                      *ADIO1972
*  It uses :                                                           *ADIO1973
*    FJ(XNU,Z),  FY(XNU,Z),  FH1(XNU,Z),  FH2(XNU,Z),                  *ADIO1974
*    FJP(XNU,Z), FYP(XNU,Z), FH1P(XNU,Z), FH2P(XNU,Z)                  *ADIO1975
*            and the Bessel differential equation for these            *ADIO1976
*            calculations.                                             *ADIO1977
*                                                                      *ADIO1978
*                                    ZEBEC. Version of June 1998       *ADIO1979
*                                                                      *ADIO1980
************************************************************************ADIO1981
      IMPLICIT NONE                                                     ADIO1982
      INTEGER ICASE, IFLAG                                              ADIO1983
      DOUBLE PRECISION X(2), XNU                                        ADIO1984
      DOUBLE COMPLEX Z, F                                               ADIO1985
      DOUBLE COMPLEX FJ, FJP, FY, FYP, FH1, FH1P, FH2, FH2P             ADIO1986
                                                                        ADIO1987
      COMMON /BLK3/ XNU                                                 ADIO1988
      COMMON /BLK4/ ICASE                                               ADIO1989
                                                                        ADIO1990
      INTRINSIC DREAL, DIMAG                                            ADIO1991
      EXTERNAL FJ, FJP, FY, FYP, FH1, FH1P, FH2, FH2P                   ADIO1992
                                                                        ADIO1993
      Z = DCMPLX(X(1),X(2))                                             ADIO1994
                                                                        ADIO1995
      IF ( ICASE .EQ. 1 ) THEN                                          ADIO1996
        F = FJ(XNU,Z)                                                   ADIO1997
      ELSE IF ( ICASE .EQ. 2 ) THEN                                     ADIO1998
        F = FJP(XNU,Z)                                                  ADIO1999
      ELSE IF ( ICASE .EQ. 3 ) THEN                                     ADIO2000
        F = FY(XNU,Z)                                                   ADIO2001
      ELSE IF ( ICASE .EQ. 4 ) THEN                                     ADIO2002
        F = FYP(XNU,Z)                                                  ADIO2003
      ELSE IF ( ICASE .EQ. 5 ) THEN                                     ADIO2004
        F = FH1(XNU,Z)                                                  ADIO2005
      ELSE IF ( ICASE .EQ. 6 ) THEN                                     ADIO2006
        F = FH1P(XNU,Z)                                                 ADIO2007
      ELSE IF ( ICASE .EQ. 7 ) THEN                                     ADIO2008
        F = FH2(XNU,Z)                                                  ADIO2009
      ELSE IF ( ICASE .EQ. 8 ) THEN                                     ADIO2010
        F = FH2P(XNU,Z)                                                 ADIO2011
      ENDIF                                                             ADIO2012
                                                                        ADIO2013
      IF ( IFLAG .EQ. 1 ) THEN                                          ADIO2014
        FNC = DREAL(F)                                                  ADIO2015
      ELSE                                                              ADIO2016
        FNC = DIMAG(F)                                                  ADIO2017
      ENDIF                                                             ADIO2018
*                                                                       ADIO2019
*     Last statement of the function FNC.                               ADIO2020
*                                                                       ADIO2021
      END                                                               ADIO2022
*---------------------------------------------------------------------* ADIO2023
                                                                        ADIO2024
************************************************************************ADIO2025
*                                                                      *ADIO2026
* Functions U, V, UX, UY, PSIX, PSIY, F1, F2, F3, F4                   *ADIO2027
* These subprograms are auxiliary functions which are implicitly or    *ADIO2028
* explicitly used by the integrator DQAG.                              *ADIO2029
*                                                                      *ADIO2030
*                                    ZEBEC. Version of June 1998       *ADIO2031
*                                                                      *ADIO2032
************************************************************************ADIO2033
                                                                        ADIO2034
      DOUBLE PRECISION FUNCTION U(X,Y)                                  ADIO2035
      IMPLICIT NONE                                                     ADIO2036
      DOUBLE PRECISION X, Y                                             ADIO2037
      DOUBLE COMPLEX F, DF                                              ADIO2038
      INTRINSIC DCMPLX, DREAL                                           ADIO2039
      EXTERNAL FDF                                                      ADIO2040
*                                                                       ADIO2041
      CALL FDF(DCMPLX(X,Y),F,DF)                                        ADIO2042
      U = DREAL(F)                                                      ADIO2043
*                                                                       ADIO2044
      RETURN                                                            ADIO2045
      END                                                               ADIO2046
*---------------------------------------------------------------------* ADIO2047
      DOUBLE PRECISION FUNCTION V(X,Y)                                  ADIO2048
      IMPLICIT NONE                                                     ADIO2049
      DOUBLE PRECISION X, Y                                             ADIO2050
      DOUBLE COMPLEX F, DF                                              ADIO2051
      INTRINSIC DCMPLX, DIMAG                                           ADIO2052
      EXTERNAL FDF                                                      ADIO2053
*                                                                       ADIO2054
      CALL FDF(DCMPLX(X,Y),F,DF)                                        ADIO2055
      V = DIMAG(F)                                                      ADIO2056
*                                                                       ADIO2057
      RETURN                                                            ADIO2058
      END                                                               ADIO2059
*---------------------------------------------------------------------* ADIO2060
      DOUBLE PRECISION FUNCTION UX(X,Y)                                 ADIO2061
      IMPLICIT NONE                                                     ADIO2062
      DOUBLE PRECISION X, Y                                             ADIO2063
      DOUBLE COMPLEX F, DF                                              ADIO2064
      INTRINSIC DCMPLX, DREAL                                           ADIO2065
      EXTERNAL FDF                                                      ADIO2066
*                                                                       ADIO2067
      CALL FDF(DCMPLX(X,Y),F,DF)                                        ADIO2068
      UX = DREAL(DF)                                                    ADIO2069
*                                                                       ADIO2070
      RETURN                                                            ADIO2071
      END                                                               ADIO2072
*---------------------------------------------------------------------* ADIO2073
      DOUBLE PRECISION FUNCTION UY(X,Y)                                 ADIO2074
      IMPLICIT NONE                                                     ADIO2075
      DOUBLE PRECISION X, Y                                             ADIO2076
      DOUBLE COMPLEX F, DF                                              ADIO2077
      INTRINSIC DCMPLX, DIMAG                                           ADIO2078
      EXTERNAL FDF                                                      ADIO2079
*                                                                       ADIO2080
      CALL FDF(DCMPLX(X,Y),F,DF)                                        ADIO2081
      UY = -DIMAG(DF)                                                   ADIO2082
*                                                                       ADIO2083
      RETURN                                                            ADIO2084
      END                                                               ADIO2085
*---------------------------------------------------------------------* ADIO2086
      DOUBLE PRECISION FUNCTION PSIX (X,Y)                              ADIO2087
      IMPLICIT NONE                                                     ADIO2088
      DOUBLE PRECISION X, Y, UU, VV, U, V, UX, UY                       ADIO2089
      EXTERNAL U,V,UX,UY                                                ADIO2090
*                                                                       ADIO2091
      UU = U(X,Y)                                                       ADIO2092
      VV = V(X,Y)                                                       ADIO2093
      PSIX = (UU*(-UY(X,Y)) - VV*UX(X,Y))/(UU**2 + VV**2)               ADIO2094
*                                                                       ADIO2095
      RETURN                                                            ADIO2096
      END                                                               ADIO2097
*---------------------------------------------------------------------* ADIO2098
      DOUBLE PRECISION FUNCTION PSIY (X,Y)                              ADIO2099
      IMPLICIT NONE                                                     ADIO2100
      DOUBLE PRECISION X, Y, UU, VV, U, V, UX, UY                       ADIO2101
      EXTERNAL U,V,UX,UY                                                ADIO2102
*                                                                       ADIO2103
      UU = U(X,Y)                                                       ADIO2104
      VV = V(X,Y)                                                       ADIO2105
      PSIY = (UU*UX(X,Y) - VV*UY(X,Y))/(UU**2 + VV**2)                  ADIO2106
*                                                                       ADIO2107
      RETURN                                                            ADIO2108
      END                                                               ADIO2109
*---------------------------------------------------------------------* ADIO2110
      DOUBLE PRECISION FUNCTION F1 (T)                                  ADIO2111
      IMPLICIT NONE                                                     ADIO2112
      DOUBLE PRECISION T, X0, Y0, DX, DY, TWOPI, PSIX                   ADIO2113
      EXTERNAL PSIX                                                     ADIO2114
      COMMON /COORD/ X0, Y0, DX, DY                                     ADIO2115
*                                                                       ADIO2116
      TWOPI = 8.0D0*DATAN(1.0D0)                                        ADIO2117
      F1 = DX*PSIX(X0+T*DX,Y0)/TWOPI                                    ADIO2118
*                                                                       ADIO2119
      RETURN                                                            ADIO2120
      END                                                               ADIO2121
*---------------------------------------------------------------------* ADIO2122
      DOUBLE PRECISION FUNCTION F2 (T)                                  ADIO2123
      IMPLICIT NONE                                                     ADIO2124
      DOUBLE PRECISION T, X0, Y0, DX, DY, TWOPI, PSIY                   ADIO2125
      EXTERNAL PSIY                                                     ADIO2126
      COMMON /COORD/ X0, Y0, DX, DY                                     ADIO2127
*                                                                       ADIO2128
      TWOPI = 8.0D0*DATAN(1.0D0)                                        ADIO2129
      F2 = DY*PSIY(X0+DX,Y0+T*DY)/TWOPI                                 ADIO2130
*                                                                       ADIO2131
      RETURN                                                            ADIO2132
      END                                                               ADIO2133
*---------------------------------------------------------------------* ADIO2134
      DOUBLE PRECISION FUNCTION F3 (T)                                  ADIO2135
      IMPLICIT NONE                                                     ADIO2136
      DOUBLE PRECISION T, X0, Y0, DX, DY, TWOPI, PSIX                   ADIO2137
      INTRINSIC DCMPLX, DATAN                                           ADIO2138
      EXTERNAL PSIX                                                     ADIO2139
      COMMON /COORD/ X0, Y0, DX, DY                                     ADIO2140
*                                                                       ADIO2141
      TWOPI = 8.0D0*DATAN(1.0D0)                                        ADIO2142
      F3 = -DX*PSIX(X0+T*DX,Y0+DY)/TWOPI                                ADIO2143
*                                                                       ADIO2144
      RETURN                                                            ADIO2145
      END                                                               ADIO2146
*---------------------------------------------------------------------* ADIO2147
      DOUBLE PRECISION FUNCTION F4 (T)                                  ADIO2148
      IMPLICIT NONE                                                     ADIO2149
      DOUBLE PRECISION T, X0, Y0, DX, DY, TWOPI, PSIY                   ADIO2150
      INTRINSIC DCMPLX, DATAN                                           ADIO2151
      EXTERNAL PSIY                                                     ADIO2152
      COMMON /COORD/ X0, Y0, DX, DY                                     ADIO2153
*                                                                       ADIO2154
      TWOPI = 8.0D0*DATAN(1.0D0)                                        ADIO2155
      F4 = -DY*PSIY(X0,Y0+T*DY)/TWOPI                                   ADIO2156
*                                                                       ADIO2157
      RETURN                                                            ADIO2158
      END                                                               ADIO2159
*---------------------------------------------------------------------* ADIO2160
                                                                        ADIO2161
      SUBROUTINE BESSCC(ZZ,XNU,NL, FI,FK,FIP,FKP, MODE1,ACC,IFAIL)      ADIO2162
C BESSCC44                                                              ADIO2163
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCADIO2164
C                                                                      CADIO2165
C  COMPLEX I,K BESSEL FUNCTIONS PROGRAM USING STEED'S METHOD           CADIO2166
C                                                                      CADIO2167
C  I. J. Thompson          Bristol     JULY    1986                    CADIO2168
C                                                                      CADIO2169
C  original program  RCWFN       in    CPC  8 (1974) 377-395           CADIO2170
C                 +  RCWFF       in    CPC 11 (1976) 141-142           CADIO2171
C                 +  COULFG      in    CPC 27 (1982) 147-166           CADIO2172
C                 +  COULCC      in    CPC 36 (1985) 363-372           CADIO2173
C  description of real algorithm in    CPC 21 (1981) 297-314           CADIO2174
C  description of complex algorithm    JCP 64 (1986) 490-509           CADIO2175
C  this version written up       in    CPC 47 (1987) 245-257           CADIO2176
C                                                                      CADIO2177
C  BESSCC returns I,K,I',K' for complex Z, real XNU, & integer NL > 0  CADIO2178
C   for integer-spaced orders  XNU  to  XMU = XNU + NL - 1             CADIO2179
C  The first order XNU must be > -0.5, and > 2/ln(|Z|) if |Z| << 1     CADIO2180
C              (i.e. not too negative if |Z| << 1)                     CADIO2181
C                                                                      CADIO2182
C  if |MODE1|= 1  get I,K,I',K'   for integer-spaced lambda values     CADIO2183
C            = 2      I,K      unused arrays must be dimensioned in    CADIO2184
C            = 3      I,  I'          call to at least length (1)      CADIO2185
C            = 4      I                                                CADIO2186
C                                                                      CADIO2187
C     if MODE1<0 then the values returned are scaled by an exponential CADIO2188
C                factor (dependent only on Z) to bring nearer unity    CADIO2189
C                the functions for large |Z|, small |XN| < |Z|         CADIO2190
C     So define SCALE = (  0        if MODE1 > 0                       CADIO2191
C                       (  REAL(Z)  if MODE1 < 0                       CADIO2192
C        then FI = EXP(-ABS(SCALE)) * I                                CADIO2193
C             FIP= EXP(-ABS(SCALE)) * I'                               CADIO2194
C         and FK = EXP(SCALE)       * K                                CADIO2195
C             FKP= EXP(SCALE)       * K'                               CADIO2196
C                                                                      CADIO2197
C  Precision:  results to within 1-2 decimals of 'machine accuracy',   CADIO2198
C              depending on the value of ACC in the calling sequence.  CADIO2199
C   If ACC is too small or too large, a default ACCDEF is used.        CADIO2200
C       The accuracy target actually used is returned in COMMON block  CADIO2201
C         COMMON   /BSTEED/ ACCUR,NFP,NPQ(2),KASE                      CADIO2202
C                                                                      CADIO2203
C   BESSCC is coded for REAL*8 on IBM or equivalent  ACC > 2D-16       CADIO2204
C                                                                      CADIO2205
C   Use IMPLICIT COMPLEX*32 & REAL*16 on VS compiler   ACC > 1Q-24     CADIO2206
C     (More GAM & CSC coefficients can be provided for ACC = 1Q-31)    CADIO2207
C   For single precision CDC, CRAY etc reassign REAL*8=REAL etc.       CADIO2208
C                                                                      CADIO2209
C   IFAIL  in output:  -2 = argument out of range                      CADIO2210
C                      -1 = one of the continued fractions failed,     CADIO2211
C                           or arithmetic check before final recursion CADIO2212
C                       0 = All Calculations satisfactory              CADIO2213
C                      ge 0 : results available for orders up to & at  CADIO2214
C                             position NL-IFAIL in the output arrays.  CADIO2215
C                                                                      CADIO2216
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCADIO2217
C                                                                      CADIO2218
C     Machine dependent parameters :                                   CADIO2219
C                                                                      CADIO2220
C     ACC      convergence criterion for continued fractions.          CADIO2221
C              Except near zero-crossings of the functions,            CADIO2222
C              the relative errors of the returned functions should be CADIO2223
C              less than max(ACC, (100 + imag(Z))*unit-roundoff )      CADIO2224
C                                                                      CADIO2225
C     FPMAX    magnitude of largest floating point number * ACC        CADIO2226
C     FPMIN    magnitude of smallest floating point number / ACC       CADIO2227
C     FPLMIN   log(FPMIN)                                              CADIO2228
C     FPHMIN   sqrt(FPMIN)                                             CADIO2229
C     LIMIT    max. no. iterations for CF1, CF2 continued fractions    CADIO2230
C              (If XMU > 0.35*|Z|,  then |Z| is limited to LIMIT).     CADIO2231
C                                                                      CADIO2232
C     GAM, CSC are the coefficients of the continued fraction form     CADIO2233
C              of the diagonal Pade approximants for                   CADIO2234
C              ln(Gamma(1+nu))/nu and  1/sin(pi.nu) - 1/(pi.nu) resp.  CADIO2235
C              The number of terms required is a linear function of    CADIO2236
C                  the number of digits accuracy, i.e. of log(ACC)  .  CADIO2237
C      The given GAM & CSC parameters are sufficient for ACC > 1D-24   CADIO2238
C      For fixed accuracy worse than this, expressions in the code     CADIO2239
C      involving ACC may be pre-evaluated, and NGAM & NCSC reduced.    CADIO2240
C                                                                      CADIO2241
C     Associated routine  :   CF2E (appended)                          CADIO2242
C                                                                      CADIO2243
C     Intrinsic functions :   MIN, MAX, SQRT, REAL, IMAG, LOG, EXP,    CADIO2244
C      (Generic names)        ABS, MOD, SIN, COS, INT                  CADIO2245
C               Complex   :   LOG, EXP, SIN, SQRT, DCMPLX              CADIO2246
C                                                                      CADIO2247
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCADIO2248
************************************************************************ADIO2249
***** Modified to be used by the package ZEBEC                     *****ADIO2250
***** ZEBEC (ZEros of BEssel functions Complex).                   *****ADIO2251
*****                                                              *****ADIO2252
***** P. Kravanja, O. Ragos, M.N. Vrahatis, and F.A. Zafiropoulos  *****ADIO2253
*****                                                              *****ADIO2254
*****                                 ZEBEC. Version of June 1998  *****ADIO2255
************************************************************************ADIO2256
C                                                                       ADIO2257
      IMPLICIT COMPLEX*16 (A-H,O-Z)                                     ADIO2258
      PARAMETER(NGAM=33, NCSC=12)                                       ADIO2259
      DIMENSION FI(NL),FK(NL),FIP(NL),FKP(NL)                           ADIO2260
      LOGICAL IFIP                                                      ADIO2261
      REAL*8 ABSC,ACCUR,ACC,ACCDEF,ACCLOG,GAM(NGAM),CSC(NCSC),AIMAG,    ADIO2262
     X       ZERO,ONE,TWO,HALF,PI,PI1,PI2,FPMAX,FPMIN,FPLMIN,FPHMIN,    ADIO2263
     X       SCALE,ABSZ,XNU,XMU,XN0,XLL,YL0,C1,C2,G,G1,XM1,X2M,XX,K,EK  ADIO2264
      COMPLEX*16 TIMESI,CSINH,CTR,ZZ,Z,X,ZI,ALPHA,PQ1,PQ2,F2,           ADIO2265
     X           FK0,FKP0,RAT,FIL,FIPL,SL,SL1,F1,D0,G2,SUM(2)           ADIO2266
      PARAMETER(PI1 = 3217D+0/1024D+0)                                  ADIO2267
                                                                        ADIO2268
*----------------------------------------------------------------------*ADIO2269
***** We transfer the values of the magnitudes of (the machine related) ADIO2270
***** largest and smallest floating point numbers from DLAMCH and, then,ADIO2271
***** calculate the values of the above described quantities            ADIO2272
*****    FPMAX, FPMIN, FPLMIN, FPHMIN                                   ADIO2273
***** instead of using the values given in the following DATA statement ADIO2274
***** for all machines.                                                 ADIO2275
      real*8 epsmch, fpmi, fpma, fplmi, fplma, accu                     ADIO2276
      common /prec/ epsmch, fpmi, fpma, fplmi, fplma, accu              ADIO2277
*----------------------------------------------------------------------*ADIO2278
C                                                                       ADIO2279
      COMMON       /BSTEED/ ACCUR,NFP,NPQ(2),KASE                       ADIO2280
C***  common block is for information & storage only.                   ADIO2281
C     (it is not essential to working of the code)                      ADIO2282
C                                                                       ADIO2283
*----------------------------------------------------------------------*ADIO2284
***** Some of the values given below are not neccessary now.            ADIO2285
*     DATA ZERO,HALF,ONE,TWO,LIMIT /0.D+0, 0.5D+0, 1.D+0, 2.D+0, 20000/,ADIO2286
*    X     FPMAX,FPMIN / 1D+60, 1D-60  /, FPHMIN,FPLMIN /1D-30,-140./,  ADIO2287
*    X     ACCDEF / 1D-6 /                                              ADIO2288
      DATA ZERO,HALF,ONE,TWO,LIMIT /0.D+0, 0.5D+0, 1.D+0, 2.D+0, 20000/,ADIO2289
     X     ACCDEF / 1D-6 /                                              ADIO2290
*----------------------------------------------------------------------*ADIO2291
                                                                        ADIO2292
      DATA GAM /                                                        ADIO2293
     X -5.772156649015328606065121D-01, 1.424886889659201737396080D+00, ADIO2294
     X -9.377115767249094049120554D-01,-9.773477272948880533901762D-02, ADIO2295
     X  6.130615858357687237828236D-01, 1.035548353597846452535594D-01, ADIO2296
     X  3.833453676357374951071144D-01, 1.676098533180169272436803D-01, ADIO2297
     X  3.423153070879739741315024D-01, 1.872096384664854899310796D-01, ADIO2298
     X  3.044176452057531884181363D-01, 2.038057743675276230967228D-01, ADIO2299
     X  3.036922239952957869745095D-01, 2.111473436553448271828676D-01, ADIO2300
     X  2.815492532986102124308247D-01, 2.186620399336151796598028D-01, ADIO2301
     X  2.887599926903399843284945D-01, 2.211365686356764978140098D-01, ADIO2302
     X  2.711931229606902430385447D-01, 2.278516401771275692711102D-01, ADIO2303
     X  2.798289016836091400090250D-01, 2.257719734937412432938853D-01, ADIO2304
     X  2.670653349467782427924255D-01, 2.338192475772592332514537D-01, ADIO2305
     X  2.720797129387430981577150D-01, 2.297304315464212589631377D-01, ADIO2306
     X  2.662328902179656243145202D-01, 2.355772901124245270936971D-01, ADIO2307
     X  2.665129963814811071666658D-01, 2.352423215988759927243035D-01, ADIO2308
     X  2.639101271705042366932099D-01, 2.349813957292258269500878D-01, ADIO2309
     X  2.659470304082729651745135D-01  /                               ADIO2310
      DATA CSC, PI2 /                                                   ADIO2311
     X  1.666666666666666666666667D-01,-1.166666666666666666666667D-01, ADIO2312
     X  1.122448979591836734693878D-02,-2.839620696763553906411049D-02, ADIO2313
     X  3.881831014317402702157693D-03,-1.256690168285914562406590D-02, ADIO2314
     X  1.959015840039126317490664D-03,-7.058674448331350123193777D-03, ADIO2315
     X  1.179797436463512584131754D-03,-4.514563690718488905367012D-03, ADIO2316
     X  7.880008568042515532566820D-04,-3.133992819253743972358894D-03, ADIO2317
     X -8.908910206761537356616720D-06 /                                ADIO2318
                                                                        ADIO2319
      CMPLX(C1,C2) = DCMPLX(C1,C2)                                      ADIO2320
      REAL(X) = DREAL(X)                                                ADIO2321
      AIMAG(X) = DIMAG(X)                                               ADIO2322
      TIMESI(X) = DCMPLX(-AIMAG(X),DREAL(X))                            ADIO2323
      CTR(X,G) = DCMPLX(DREAL(X)*G,AIMAG(X)*G)                          ADIO2324
      ABSC(X) = ABS(REAL(X)) + ABS(AIMAG(X))                            ADIO2325
      CSINH(X) = - TIMESI(SIN(TIMESI(X)))                               ADIO2326
C                                                                       ADIO2327
*----------------------------------------------------------------------*ADIO2328
***** We calculate here FPMAX, FPMIN, FPLMIN, FPHMIN                    ADIO2329
      fpmax = fpma*acc                                                  ADIO2330
      fpmin = fpmi/acc                                                  ADIO2331
      fplmin = log(fpmin)                                               ADIO2332
      fphmin = sqrt(fpmin)                                              ADIO2333
*----------------------------------------------------------------------*ADIO2334
                                                                        ADIO2335
      MODE = ABS(MODE1)                                                 ADIO2336
      IFIP = MOD(MODE,2).EQ.1                                           ADIO2337
      IFAIL = -2                                                        ADIO2338
      NFP   = 0                                                         ADIO2339
      KASE     = 0                                                      ADIO2340
      NPQ(1)   = 0                                                      ADIO2341
      NPQ(2)   = 0                                                      ADIO2342
      PI = PI1 + PI2                                                    ADIO2343
      ACCUR = ACC                                                       ADIO2344
      IF(ACC.GT.1D-4 .OR. ONE+ACC.EQ.ONE) ACCUR = ACCDEF                ADIO2345
      ACCLOG = LOG(ACCUR)                                               ADIO2346
C                                                                       ADIO2347
      K = ZERO                                                          ADIO2348
      EK= ONE                                                           ADIO2349
      IF(DREAL(ZZ).LT.ZERO) THEN                                        ADIO2350
         EK = - ONE                                                     ADIO2351
         K  = SIGN(ONE,AIMAG(ZZ))                                       ADIO2352
      ENDIF                                                             ADIO2353
      Z = CTR(ZZ,EK)                                                    ADIO2354
      X = TIMESI(Z)                                                     ADIO2355
      SCALE = ZERO                                                      ADIO2356
      IF(MODE1.LT.0) SCALE = DREAL(Z)                                   ADIO2357
C                                                                       ADIO2358
      ABSZ = ABS(Z)                                                     ADIO2359
      IF(XNU.LE.-HALF .OR. ABSZ.GT.ONE/FPHMIN)  GO TO 180               ADIO2360
      ZI  = ONE/Z                                                       ADIO2361
      IFAIL = -1                                                        ADIO2362
C                                                                       ADIO2363
C ***       XNU  is initial nu value,                                   ADIO2364
C ***       XMU  is final nu value,                                     ADIO2365
C ***       XN0  is nu value near zero, and                             ADIO2366
C ***       XLL  is >> XMU, such that XLL-XN0 = 2m is even & > 0.       ADIO2367
C          (The Y.. values are the X.. values + HALF, ie Coulomb Ls)    ADIO2368
C                                                                       ADIO2369
         XMU = XNU + NL - 1                                             ADIO2370
         IST = - MAX(INT(XNU+0.4999),0)                                 ADIO2371
           IF(ABSZ.LT.1D-3.AND. (XNU+IST)*LOG(ABSZ).GT.2.) IST = IST + 1ADIO2372
           IF(IST.GT.0) GO TO 180                                       ADIO2373
         XN0 = XNU + IST                                                ADIO2374
         YL0 = XN0 - HALF                                               ADIO2375
         L0 = 1 + IST                                                   ADIO2376
C                                                                       ADIO2377
C     Choose KASE of solution required :                                ADIO2378
C                                                                       ADIO2379
      IF(ABSZ .LT. 3.0 .OR.                                             ADIO2380
     X   ABS(DREAL(Z)).LT.2.0 .AND. ABS(AIMAG(Z)).LT.20.) THEN          ADIO2381
            KASE = 3                                                    ADIO2382
      ELSE IF(ABSZ .GT. 1.5*XMU  .AND. ABSZ.GT.25.) THEN                ADIO2383
            KASE = 1                                                    ADIO2384
         ELSE                                                           ADIO2385
            KASE = 2                                                    ADIO2386
      ENDIF                                                             ADIO2387
C                                                                       ADIO2388
C                                                                       ADIO2389
C *** Normalisations for modified cylindrical Bessel functions          ADIO2390
C                                                                       ADIO2391
          ALPHA = CTR(ZI,HALF)                                          ADIO2392
          FIL  = SQRT(CTR(ALPHA,PI))                                    ADIO2393
          IF(DREAL(FIL).LT.ZERO) FIL  = - FIL                           ADIO2394
C-----------------------------------------------------------------------ADIO2395
C                                                                       ADIO2396
C  ***  Start Calculation with K(xn0)  (for xn0 near zero) :            ADIO2397
C                                                                       ADIO2398
      IF(KASE.LE.2) THEN                                                ADIO2399
C                                                                       ADIO2400
      PQ1 = CF2E(X,YL0,ONE,ACCUR,LIMIT,.TRUE.,F1,NPQ(1))                ADIO2401
            C1 = SCALE - DREAL(Z)                                       ADIO2402
            G  = TWO * AINT( AIMAG(Z) / (PI+PI) )                       ADIO2403
            C2 = (AIMAG(Z) - G * PI1) - G *  PI2                        ADIO2404
         IF(C1 .LT. FPLMIN) GO TO 180                                   ADIO2405
            G2 =  CTR(FIL * CMPLX(COS(C2),-SIN(C2)) , EXP(C1))          ADIO2406
         FK0 = G2 * F1                                                  ADIO2407
         FKP0= (TIMESI(PQ1) - ALPHA) * FK0                              ADIO2408
C                                                                       ADIO2409
         IF(KASE.EQ.1) THEN                                             ADIO2410
C                           Find I(xn0) if OK to recur it upwards to XMUADIO2411
C                                                                       ADIO2412
           PQ2 = CF2E(X,YL0,-ONE,ACCUR,LIMIT,.FALSE.,F2,NPQ(2))         ADIO2413
           F2 = CMPLX(ZERO,TWO) / (F1 * (PQ1-PQ2))                      ADIO2414
            SL = CMPLX(-TWO*DREAL(Z),+YL0*PI-C2-C2)                     ADIO2415
              RAT = ZERO                                                ADIO2416
            IF(DREAL(SL).GT.ACCLOG-TWO) RAT = EXP(SL) * F1/F2           ADIO2417
            D0  = ALPHA * F2 / G2                                       ADIO2418
            SL1 = ONE - RAT                                             ADIO2419
            FIL = D0 * SL1                                              ADIO2420
            FIPL= (TIMESI(PQ2 - RAT*PQ1) - SL1*ALPHA) * D0              ADIO2421
            GO TO 140                                                   ADIO2422
         ENDIF                                                          ADIO2423
      ENDIF                                                             ADIO2424
C                                                                       ADIO2425
C     For KASE = 2 or 3, XMU too large to recur I up to it,             ADIO2426
C                        so find XLL >> XMU, and recur downwards -stableADIO2427
C                        NB. in these KASES until stmt 140, FIPL = I'/I ADIO2428
C                                                                       ADIO2429
  10     I = MAX(NL+1,3+IST,INT(ABSZ))                                  ADIO2430
         FIL = ZERO                                                     ADIO2431
         FIPL = ONE                                                     ADIO2432
            SL = CTR(ZI,TWO)                                            ADIO2433
            G2  = CTR(SL,XNU+I-1)                                       ADIO2434
            G = 10./ACCUR                                               ADIO2435
            IF(KASE.EQ.2) G = SQRT(G)                                   ADIO2436
         DO 15 NL1=I,LIMIT                                              ADIO2437
            F1 = FIL - FIPL * G2                                        ADIO2438
            IF(ABSC(F1) .GT. G) GO TO 16                                ADIO2439
               FIL = FIPL                                               ADIO2440
               FIPL = F1                                                ADIO2441
  15           G2 = G2 + SL                                             ADIO2442
               GO TO 180                                                ADIO2443
  16     NFP = NL1 - NL                                                 ADIO2444
         M = (NL1 - IST)/2                                              ADIO2445
         IF(NL1-IST .EQ. M*2) NL1 = NL1 + 1                             ADIO2446
         XLL = XNU + NL1-1                                              ADIO2447
      FIL = ONE                                                         ADIO2448
      FIPL = CTR(ZI,XLL) + CTR(Z,HALF/(XLL+ONE))                        ADIO2449
C                                                                       ADIO2450
      SUM(1) = ONE                                                      ADIO2451
      SUM(2) = ONE                                                      ADIO2452
      C1 = ONE                                                          ADIO2453
      C2 = ONE                                                          ADIO2454
      YL0 = FPMAX*MIN(ONE,ABSZ**(XN0+ONE))                              ADIO2455
C                                                                       ADIO2456
C *** downward recurrence  of I and I'/I to nu = XN0                    ADIO2457
C                                                                       ADIO2458
      DO 25  L  = NL1-1,L0,-1                                           ADIO2459
         SL = CTR(ZI,XNU+L)                                             ADIO2460
         SL1 = SL - ZI                                                  ADIO2461
            IF(ABSC(FIL).GT.YL0) THEN                                   ADIO2462
C                                       renormalise here & previously   ADIO2463
               FIL = FIL * FPHMIN                                       ADIO2464
               IF(KASE.EQ.3) THEN                                       ADIO2465
                  SUM(1)= SUM(1)* FPHMIN                                ADIO2466
                  SUM(2)= SUM(2)* FPHMIN                                ADIO2467
                ENDIF                                                   ADIO2468
               DO 20 I=MAX(L+1,1),NL                                    ADIO2469
               IF(ABSC(FI(I)).LT.FPHMIN) FI(I) = ZERO                   ADIO2470
  20            FI(I) = CTR(FI(I), FPHMIN)                              ADIO2471
            ENDIF                                                       ADIO2472
         D0 = SL + FIPL                                                 ADIO2473
         FIL = FIL * D0                                                 ADIO2474
         FIPL = SL1 + ONE/D0                                            ADIO2475
           IF(L.GE.1.AND.L.LE.NL) THEN                                  ADIO2476
            FI(L) =  FIL                                                ADIO2477
            IF(IFIP) FIP(L)  = FIPL                                     ADIO2478
           ENDIF                                                        ADIO2479
         IF(KASE.EQ.3 .AND. MOD(L-L0,2).EQ.0) THEN                      ADIO2480
                 XM1 = XN0 + (M-1)                                      ADIO2481
                 X2M = XN0 + (M+M)                                      ADIO2482
                 XX  = X2M                                              ADIO2483
                 IF(M.GT.1) XX = XM1 * X2M / (M * (X2M-TWO))            ADIO2484
                 C1 = - C1 / XX                                         ADIO2485
             SUM(1) = SUM(1) + CTR(FIL,C1)                              ADIO2486
          IF(L.GE.L0+2 .AND. MODE.LE.2) THEN                            ADIO2487
                 C2 = C2 * (M-XN0) / (XX * (XN0+XM1))                   ADIO2488
             SUM(2) = SUM(2) + CTR(FIL,C2)                              ADIO2489
             ENDIF                                                      ADIO2490
          M = M - 1                                                     ADIO2491
          ENDIF                                                         ADIO2492
   25 CONTINUE                                                          ADIO2493
      IF(FIL .EQ. ZERO) FIL = + ACCUR                                   ADIO2494
C                                                                       ADIO2495
      IF(KASE.EQ.2) THEN                                                ADIO2496
C                       Normalise I(nu=XN0) by Wronskian with K(nu)     ADIO2497
C                       by determining RAT = I(XN0) / FIL               ADIO2498
         RAT = ZI / ((FIPL*FK0 - FKP0) * FIL)                           ADIO2499
C                                                                       ADIO2500
       ELSE                                                             ADIO2501
C                      Normalise I and K by I sums & Von Neumann series:ADIO2502
C          Begin by calculating G(xnu) = log(Gamma(1+xnu))/xnu  at XN0  ADIO2503
      XM1 = -ACCLOG * .4343                                             ADIO2504
      L   =  MIN(NGAM, INT(1.1+1.3*XM1)+1)                              ADIO2505
      G = GAM(L)                                                        ADIO2506
      DO 50 I=L-1,1,-1                                                  ADIO2507
  50  G = GAM(I) / (ONE + XN0*G)                                        ADIO2508
C                                                                       ADIO2509
C          Next calculate the first coefficient for the I sum :         ADIO2510
      G2 = G + LOG(ZI+ZI)                                               ADIO2511
      F2 = G2 * XN0                                                     ADIO2512
          IF(DREAL(F2) .LT. FPLMIN) GO TO 180                           ADIO2513
      SL = EXP(F2)                                                      ADIO2514
      RAT = (C1 * EXP(-ABS(SCALE))) / (SL * SUM(1))                     ADIO2515
C                                                                       ADIO2516
      IF(MODE.LE.2) THEN                                                ADIO2517
C                             second coefficient for the K sum :        ADIO2518
         SL1 = SL*SL * ((XN0+TWO)/(ONE-XN0))                            ADIO2519
C                             first coefficient for K sum               ADIO2520
C                        G1 = - pi*half * (1/sin(pi*xn0) - 1/(pi*xn0))  ADIO2521
            XX = PI * XN0                                               ADIO2522
            L  = MIN(NCSC, INT(2+0.45*XM1)+1)                           ADIO2523
            G1 = CSC(L)                                                 ADIO2524
            DO 60 I=L-1,1,-1                                            ADIO2525
  60        G1 = CSC(I) / (ONE + (XX*XX)*G1)                            ADIO2526
            G1 = - PI*HALF * XX * G1                                    ADIO2527
C                                                                       ADIO2528
            D0 = G2                                                     ADIO2529
            IF(XN0.NE.ZERO) D0 = G1 + SL * CSINH(F2)/XN0                ADIO2530
         FK0 = (D0*(RAT*FIL) + (RAT*SL1)*SUM(2)*(ONE/C2))               ADIO2531
                                                                        ADIO2532
     X             * EXP(SCALE+ABS(SCALE))                              ADIO2533
          IF(ABSC(FIPL).LT.30. .OR. ABSZ.LT.HALF) THEN                  ADIO2534
            FKP0 = FIPL * FK0 - ZI/(RAT*FIL)                            ADIO2535
          ELSE                                                          ADIO2536
C             Calculate K' independently of Wronskian I'K - K'I=1/z,    ADIO2537
C                       as I(xn0) is near a zero.   Use CF2 to give K'/KADIO2538
            PQ1 = CF2E(X,XN0-HALF,ONE,ACCUR,LIMIT,.FALSE.,F1,NPQ(1))    ADIO2539
            FKP0 = (TIMESI(PQ1) - ALPHA) * FK0                          ADIO2540
            KASE = 4                                                    ADIO2541
          ENDIF                                                         ADIO2542
C                                                                       ADIO2543
         ENDIF                                                          ADIO2544
      ENDIF                                                             ADIO2545
         YL0 = ABSC(RAT)                                                ADIO2546
         RAT = RAT/YL0                                                  ADIO2547
C                                                                       ADIO2548
C *** Upward recurrence of K from FK0,FKP0                              ADIO2549
C *** Upward recurrence of I from FIL,FIPL  if KASE=1                   ADIO2550
C ***   or   Renormalise FI,FIP at each nu  if KASE=2,3                 ADIO2551
C                                                                       ADIO2552
  140 IFAIL = NL                                                        ADIO2553
         G1 = XN0 * K * PI                                              ADIO2554
         F2= CMPLX(COS(G1),SIN(G1))                                     ADIO2555
         G2 = CMPLX(ZERO,K*PI)                                          ADIO2556
            G = EXP(MAX(-SCALE,FPLMIN))                                 ADIO2557
            C2 = FPMIN / G                                              ADIO2558
         C1 = ABSC(FIL) * 0.2                                           ADIO2559
         J = 0                                                          ADIO2560
      SL = (XN0-ONE) * ZI                                               ADIO2561
      DO 170 L = L0,NL                                                  ADIO2562
         SL1 = SL + ZI                                                  ADIO2563
         IF(KASE.GE.2) THEN                                             ADIO2564
            IF(L.LT.1) GO TO 150                                        ADIO2565
                     FIL = CTR( RAT* FI(L) ,YL0)                        ADIO2566
            IF(IFIP) FIPL= FIL*FIP(L)                                   ADIO2567
C                    KASE=1 : I & I' at XN0 given, so recur upwards:    ADIO2568
           ELSE IF(L.GT.L0) THEN                                        ADIO2569
               F1 = FIPL - SL * FIL                                     ADIO2570
               FIPL = FIL  - SL1*F1                                     ADIO2571
               FIL  = F1                                                ADIO2572
                  IF(ABSC(FIL) .LT. C1) THEN                            ADIO2573
                      J = J + 1                                         ADIO2574
                  ELSE                                                  ADIO2575
                      J = 0                                             ADIO2576
                  ENDIF                                                 ADIO2577
                  IF(J.GT.3) THEN                                       ADIO2578
C                                LOSING ACCURACY in KASE = 1 !!!!!1     ADIO2579
C                                Redo KASE=2 from large nu=XMU !        ADIO2580
                      L0 = L-1                                          ADIO2581
                      IST= L0-1                                         ADIO2582
                      XN0 = XNU + IST                                   ADIO2583
                      KASE = 2                                          ADIO2584
                      GO TO 10                                          ADIO2585
                   ENDIF                                                ADIO2586
          ENDIF                                                         ADIO2587
                      IF(ABSC(FIL).LT.FPMIN) GO TO 180                  ADIO2588
          IF(L.GE.1) THEN                                               ADIO2589
                     FI(L)  =     FIL  * F2                             ADIO2590
            IF(IFIP) FIP(L) = CTR(FIPL * F2,EK)                         ADIO2591
           ENDIF                                                        ADIO2592
  150  IF(MODE .GE. 3) GO TO 160                                        ADIO2593
       IF(L.GT.L0) THEN                                                 ADIO2594
           F1 = SL * FK0 - FKP0                                         ADIO2595
                         IF(ABSC(F1).GT.FPMAX*MIN(ABSZ,ONE)) GO TO 180  ADIO2596
           FKP0 = - ( FK0 + SL1 * F1)                                   ADIO2597
           FK0      = F1                                                ADIO2598
        ENDIF                                                           ADIO2599
       IF(L.GE.1.AND.EK.GT.ZERO) THEN                                   ADIO2600
                       FK(L)  = FK0                                     ADIO2601
         IF(MODE.EQ.1) FKP(L) = FKP0                                    ADIO2602
       ELSE IF(L.GE.1.AND.EK.LT.ZERO) THEN                              ADIO2603
         D0 = ZERO                                                      ADIO2604
         IF(G*ABSC(FK0).GT.C2) D0 = CMPLX(G*DREAL(F2),-G*AIMAG(F2))     ADIO2605
                       FK(L)  =    D0 * (G * FK0)  - G2 * FIL           ADIO2606
         IF(MODE.EQ.1) FKP(L) = - (D0 * (G * FKP0) - G2 * FIPL)         ADIO2607
       ENDIF                                                            ADIO2608
  160  IFAIL = MIN(IFAIL, NL - L)                                       ADIO2609
      F2 = CTR(F2,EK)                                                   ADIO2610
  170  SL = SL1                                                         ADIO2611
C                                                                       ADIO2612
  180 IF(IFAIL.GE.NL) IFAIL = -1                                        ADIO2613
      RETURN                                                            ADIO2614
      END                                                               ADIO2615
                                                                        ADIO2616
      COMPLEX*16 FUNCTION CF2E(X,XL,OMEGA,EPS,LIMIT,NORM,F20,N)         ADIO2617
      IMPLICIT COMPLEX*16(A-H,O-Z)                                      ADIO2618
      LOGICAL NORM                                                      ADIO2619
      REAL*8 XL,AA,EPS,ERR,ASN,OMEGA,AIMAG,ABSC,ZERO,ONE,TWO            ADIO2620
      DATA ZERO,ONE,TWO / 0D+0, 1D+0, 2D+0 /                            ADIO2621
                                                                        ADIO2622
      REAL(X)=DREAL(X)                                                  ADIO2623
      CMPLX(AA,ASN) = DCMPLX(AA,ASN)                                    ADIO2624
      AIMAG(W) = DIMAG(W)                                               ADIO2625
      ABSC(W) = ABS(DREAL(W)) + ABS(AIMAG(W))                           ADIO2626
C                                                                       ADIO2627
C                                    (omega)        (omega)             ADIO2628
C *** Evaluate  CF2  = p + PM.q  =  H   (0.0,X)' / H   (0.0,X)          ADIO2629
C                                    XL             XL                  ADIO2630
C         where PM = omega.i                                            ADIO2631
C                                                                       ADIO2632
C     and evaluate H  (0.0,X) itself using the Steed version of Temme's ADIO2633
C                   XL                     algorithm.                   ADIO2634
C                                                                       ADIO2635
C                                                                       ADIO2636
      PQ = X                                                            ADIO2637
      AA = - XL * (XL + ONE)                                            ADIO2638
      PM = CMPLX(ZERO,OMEGA)                                            ADIO2639
      BB = TWO*(PQ + PM)                                                ADIO2640
      DD = ONE/BB                                                       ADIO2641
      DL = AA * DD                                                      ADIO2642
           EM1 = ZERO                                                   ADIO2643
           EN  = PM                                                     ADIO2644
           N   = 1                                                      ADIO2645
           QQ = EN                                                      ADIO2646
           SN = ONE + QQ * DL                                           ADIO2647
C          ASM = ABSC(SN)                                               ADIO2648
   10 PQ    = PQ + DL                                                   ADIO2649
         N = N + 1                                                      ADIO2650
              EM2 = EM1                                                 ADIO2651
              EM1 = EN                                                  ADIO2652
            EN = CMPLX(ZERO,-AIMAG(PM)/N) * BB * EM1                    ADIO2653
     X                    - EM2 * (AA/((N-1)*N))                        ADIO2654
         AA = AA + (N+N-2)                                              ADIO2655
         BB = BB + (PM+PM)                                              ADIO2656
         DD = ONE/(AA * DD + BB)                                        ADIO2657
         DL = DL * (BB * DD - ONE)                                      ADIO2658
            ERR = ABSC(DL)/ABSC(PQ)                                     ADIO2659
         IF(NORM) THEN                                                  ADIO2660
            QQ = QQ + EN                                                ADIO2661
            DS = QQ * DL                                                ADIO2662
            SN = SN + DS                                                ADIO2663
               ASN = ABSC(SN)                                           ADIO2664
               ERR = MAX(ERR,ABSC(DS)/ASN)                              ADIO2665
C              ASM = MAX(ASM,ASN)                                       ADIO2666
          ENDIF                                                         ADIO2667
         IF(ERR.GE.EPS .AND. N.LE.LIMIT) GO TO 10                       ADIO2668
C                                                                       ADIO2669
         CF2E  = (PQ + DL) * PM / X                                     ADIO2670
       IF(.NOT.NORM) RETURN                                             ADIO2671
         F20   = ONE / SN                                               ADIO2672
C        ERR = ACCUR* ASM / ASN                                         ADIO2673
      RETURN                                                            ADIO2674
      END                                                               ADIO2675
*----------------------------------------------------------------------*ADIO2676
                                                                        ADIO2677
      subroutine dqag(f,a,b,epsabs,epsrel,key,result,abserr,neval,ier,  ADIO2678
     *    limit,lenw,last,iwork,work)                                   ADIO2679
c***begin prologue  dqag                                                ADIO2680
c***date written   800101   (yymmdd)                                    ADIO2681
c***revision date  830518   (yymmdd)                                    ADIO2682
c***category no.  h2a1a1                                                ADIO2683
c***keywords  automatic integrator, general-purpose,                    ADIO2684
c             integrand examinator, globally adaptive,                  ADIO2685
c             gauss-kronrod                                             ADIO2686
c***author  piessens,robert,appl. math. & progr. div - k.u.leuven       ADIO2687
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO2688
c***purpose  the routine calculates an approximation result to a given  ADIO2689
c            definite integral i = integral of f over (a,b),            ADIO2690
c            hopefully satisfying following claim for accuracy          ADIO2691
c            abs(i-result)le.max(epsabs,epsrel*abs(i)).                 ADIO2692
c***description                                                         ADIO2693
c                                                                       ADIO2694
c        computation of a definite integral                             ADIO2695
c        standard fortran subroutine                                    ADIO2696
c        double precision version                                       ADIO2697
c                                                                       ADIO2698
c            f      - double precision                                  ADIO2699
c                     function subprogam defining the integrand         ADIO2700
c                     function f(x). the actual name for f needs to be  ADIO2701
c                     declared e x t e r n a l in the driver program.   ADIO2702
c                                                                       ADIO2703
c            a      - double precision                                  ADIO2704
c                     lower limit of integration                        ADIO2705
c                                                                       ADIO2706
c            b      - double precision                                  ADIO2707
c                     upper limit of integration                        ADIO2708
c                                                                       ADIO2709
c            epsabs - double precision                                  ADIO2710
c                     absolute accuracy requested                       ADIO2711
c            epsrel - double precision                                  ADIO2712
c                     relative accuracy requested                       ADIO2713
c                     if  epsabs.le.0                                   ADIO2714
c                     and epsrel.lt.max(50*rel.mach.acc.,0.5d-28),      ADIO2715
c                     the routine will end with ier = 6.                ADIO2716
c                                                                       ADIO2717
c            key    - integer                                           ADIO2718
c                     key for choice of local integration rule          ADIO2719
c                     a gauss-kronrod pair is used with                 ADIO2720
c                       7 - 15 points if key.lt.2,                      ADIO2721
c                      10 - 21 points if key = 2,                       ADIO2722
c                      15 - 31 points if key = 3,                       ADIO2723
c                      20 - 41 points if key = 4,                       ADIO2724
c                      25 - 51 points if key = 5,                       ADIO2725
c                      30 - 61 points if key.gt.5.                      ADIO2726
c                                                                       ADIO2727
c         on return                                                     ADIO2728
c            result - double precision                                  ADIO2729
c                     approximation to the integral                     ADIO2730
c                                                                       ADIO2731
c            abserr - double precision                                  ADIO2732
c                     estimate of the modulus of the absolute error,    ADIO2733
c                     which should equal or exceed abs(i-result)        ADIO2734
c                                                                       ADIO2735
c            neval  - integer                                           ADIO2736
c                     number of integrand evaluations                   ADIO2737
c                                                                       ADIO2738
c            ier    - integer                                           ADIO2739
c                     ier = 0 normal and reliable termination of the    ADIO2740
c                             routine. it is assumed that the requested ADIO2741
c                             accuracy has been achieved.               ADIO2742
c                     ier.gt.0 abnormal termination of the routine      ADIO2743
c                             the estimates for result and error are    ADIO2744
c                             less reliable. it is assumed that the     ADIO2745
c                             requested accuracy has not been achieved. ADIO2746
c                      error messages                                   ADIO2747
c                     ier = 1 maximum number of subdivisions allowed    ADIO2748
c                             has been achieved. one can allow more     ADIO2749
c                             subdivisions by increasing the value of   ADIO2750
c                             limit (and taking the according dimension ADIO2751
c                             adjustments into account). however, if    ADIO2752
                                                                        ADIO2753
c                             this yield no improvement it is advised   ADIO2754
c                             to analyze the integrand in order to      ADIO2755
c                             determine the integration difficulaties.  ADIO2756
c                             if the position of a local difficulty can ADIO2757
c                             be determined (i.e.singularity,           ADIO2758
c                             discontinuity within the interval) one    ADIO2759
c                             will probably gain from splitting up the  ADIO2760
c                             interval at this point and calling the    ADIO2761
c                             integrator on the subranges. if possible, ADIO2762
c                             an appropriate special-purpose integrator ADIO2763
c                             should be used which is designed for      ADIO2764
c                             handling the type of difficulty involved. ADIO2765
c                         = 2 the occurrence of roundoff error is       ADIO2766
c                             detected, which prevents the requested    ADIO2767
c                             tolerance from being achieved.            ADIO2768
c                         = 3 extremely bad integrand behaviour occurs  ADIO2769
c                             at some points of the integration         ADIO2770
c                             interval.                                 ADIO2771
c                         = 6 the input is invalid, because             ADIO2772
c                             (epsabs.le.0 and                          ADIO2773
c                              epsrel.lt.max(50*rel.mach.acc.,0.5d-28)) ADIO2774
c                             or limit.lt.1 or lenw.lt.limit*4.         ADIO2775
c                             result, abserr, neval, last are set       ADIO2776
c                             to zero.                                  ADIO2777
c                             except when lenw is invalid, iwork(1),    ADIO2778
c                             work(limit*2+1) and work(limit*3+1) are   ADIO2779
c                             set to zero, work(1) is set to a and      ADIO2780
c                             work(limit+1) to b.                       ADIO2781
c                                                                       ADIO2782
c         dimensioning parameters                                       ADIO2783
c            limit - integer                                            ADIO2784
c                    dimensioning parameter for iwork                   ADIO2785
c                    limit determines the maximum number of subintervalsADIO2786
c                    in the partition of the given integration interval ADIO2787
c                    (a,b), limit.ge.1.                                 ADIO2788
c                    if limit.lt.1, the routine will end with ier = 6.  ADIO2789
c                                                                       ADIO2790
c            lenw  - integer                                            ADIO2791
c                    dimensioning parameter for work                    ADIO2792
c                    lenw must be at least limit*4.                     ADIO2793
c                    if lenw.lt.limit*4, the routine will end with      ADIO2794
c                    ier = 6.                                           ADIO2795
c                                                                       ADIO2796
c            last  - integer                                            ADIO2797
c                    on return, last equals the number of subintervals  ADIO2798
c                    produced in the subdiviosion process, which        ADIO2799
c                    determines the number of significant elements      ADIO2800
c                    actually in the work arrays.                       ADIO2801
c                                                                       ADIO2802
c         work arrays                                                   ADIO2803
c            iwork - integer                                            ADIO2804
c                    vector of dimension at least limit, the first k    ADIO2805
c                    elements of which contain pointers to the error    ADIO2806
c                    estimates over the subintervals, such that         ADIO2807
c                    work(limit*3+iwork(1)),... , work(limit*3+iwork(k))ADIO2808
c                    form a decreasing sequence with k = last if        ADIO2809
c                    last.le.(limit/2+2), and k = limit+1-last otherwiseADIO2810
c                                                                       ADIO2811
c            work  - double precision                                   ADIO2812
c                    vector of dimension at least lenw                  ADIO2813
c                    on return                                          ADIO2814
c                    work(1), ..., work(last) contain the left end      ADIO2815
c                    points of the subintervals in the partition of     ADIO2816
c                     (a,b),                                            ADIO2817
c                    work(limit+1), ..., work(limit+last) contain the   ADIO2818
c                     right end points,                                 ADIO2819
c                    work(limit*2+1), ..., work(limit*2+last) contain   ADIO2820
c                     the integral approximations over the subintervals,ADIO2821
c                    work(limit*3+1), ..., work(limit*3+last) contain   ADIO2822
c                     the error estimates.                              ADIO2823
c                                                                       ADIO2824
c***references  (none)                                                  ADIO2825
c***routines called  dqage,xerror                                       ADIO2826
c***end prologue  dqag                                                  ADIO2827
      double precision a,abserr,b,epsabs,epsrel,f,result,work           ADIO2828
      integer ier,iwork,key,last,lenw,limit,lvl,l1,l2,l3,neval          ADIO2829
c                                                                       ADIO2830
      dimension iwork(limit),work(lenw)                                 ADIO2831
c                                                                       ADIO2832
      external f                                                        ADIO2833
c                                                                       ADIO2834
c         check validity of lenw.                                       ADIO2835
c                                                                       ADIO2836
c***first executable statement  dqag                                    ADIO2837
      ier = 6                                                           ADIO2838
      neval = 0                                                         ADIO2839
      last = 0                                                          ADIO2840
      result = 0.0d+00                                                  ADIO2841
      abserr = 0.0d+00                                                  ADIO2842
      if(limit.lt.1.or.lenw.lt.limit*4) go to 10                        ADIO2843
c                                                                       ADIO2844
c         prepare call for dqage.                                       ADIO2845
c                                                                       ADIO2846
      l1 = limit+1                                                      ADIO2847
      l2 = limit+l1                                                     ADIO2848
      l3 = limit+l2                                                     ADIO2849
c                                                                       ADIO2850
      call dqage(f,a,b,epsabs,epsrel,key,limit,result,abserr,neval,     ADIO2851
     *  ier,work(1),work(l1),work(l2),work(l3),iwork,last)              ADIO2852
c                                                                       ADIO2853
c         call error handler if necessary.                              ADIO2854
c                                                                       ADIO2855
      lvl = 0                                                           ADIO2856
10    if(ier.eq.6) lvl = 1                                              ADIO2857
c     if(ier.ne.0) call xerror(26habnormal return from dqag ,26,ier,lvl)ADIO2858
      return                                                            ADIO2859
      end                                                               ADIO2860
      subroutine dqage(f,a,b,epsabs,epsrel,key,limit,result,abserr,     ADIO2861
     *   neval,ier,alist,blist,rlist,elist,iord,last)                   ADIO2862
c***begin prologue  dqage                                               ADIO2863
c***date written   800101   (yymmdd)                                    ADIO2864
c***revision date  830518   (yymmdd)                                    ADIO2865
c***category no.  h2a1a1                                                ADIO2866
c***keywords  automatic integrator, general-purpose,                    ADIO2867
c             integrand examinator, globally adaptive,                  ADIO2868
c             gauss-kronrod                                             ADIO2869
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO2870
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO2871
c***purpose  the routine calculates an approximation result to a given  ADIO2872
c            definite integral   i = integral of f over (a,b),          ADIO2873
c            hopefully satisfying following claim for accuracy          ADIO2874
c            abs(i-reslt).le.max(epsabs,epsrel*abs(i)).                 ADIO2875
c***description                                                         ADIO2876
c                                                                       ADIO2877
c        computation of a definite integral                             ADIO2878
c        standard fortran subroutine                                    ADIO2879
c        double precision version                                       ADIO2880
c                                                                       ADIO2881
c        parameters                                                     ADIO2882
c         on entry                                                      ADIO2883
c            f      - double precision                                  ADIO2884
c                     function subprogram defining the integrand        ADIO2885
c                     function f(x). the actual name for f needs to be  ADIO2886
c                     declared e x t e r n a l in the driver program.   ADIO2887
c                                                                       ADIO2888
c            a      - double precision                                  ADIO2889
c                     lower limit of integration                        ADIO2890
c                                                                       ADIO2891
c            b      - double precision                                  ADIO2892
c                     upper limit of integration                        ADIO2893
c                                                                       ADIO2894
c            epsabs - double precision                                  ADIO2895
c                     absolute accuracy requested                       ADIO2896
c            epsrel - double precision                                  ADIO2897
c                     relative accuracy requested                       ADIO2898
c                     if  epsabs.le.0                                   ADIO2899
c                     and epsrel.lt.max(50*rel.mach.acc.,0.5d-28),      ADIO2900
c                     the routine will end with ier = 6.                ADIO2901
c                                                                       ADIO2902
c            key    - integer                                           ADIO2903
c                     key for choice of local integration rule          ADIO2904
c                     a gauss-kronrod pair is used with                 ADIO2905
c                          7 - 15 points if key.lt.2,                   ADIO2906
c                         10 - 21 points if key = 2,                    ADIO2907
c                         15 - 31 points if key = 3,                    ADIO2908
c                         20 - 41 points if key = 4,                    ADIO2909
c                         25 - 51 points if key = 5,                    ADIO2910
c                         30 - 61 points if key.gt.5.                   ADIO2911
c                                                                       ADIO2912
c            limit  - integer                                           ADIO2913
c                     gives an upperbound on the number of subintervals ADIO2914
c                     in the partition of (a,b), limit.ge.1.            ADIO2915
c                                                                       ADIO2916
c         on return                                                     ADIO2917
c            result - double precision                                  ADIO2918
c                     approximation to the integral                     ADIO2919
c                                                                       ADIO2920
c            abserr - double precision                                  ADIO2921
c                     estimate of the modulus of the absolute error,    ADIO2922
c                     which should equal or exceed abs(i-result)        ADIO2923
c                                                                       ADIO2924
c            neval  - integer                                           ADIO2925
c                     number of integrand evaluations                   ADIO2926
c                                                                       ADIO2927
c            ier    - integer                                           ADIO2928
c                     ier = 0 normal and reliable termination of the    ADIO2929
c                             routine. it is assumed that the requested ADIO2930
c                             accuracy has been achieved.               ADIO2931
c                     ier.gt.0 abnormal termination of the routine      ADIO2932
c                             the estimates for result and error are    ADIO2933
c                             less reliable. it is assumed that the     ADIO2934
c                             requested accuracy has not been achieved. ADIO2935
c            error messages                                             ADIO2936
c                     ier = 1 maximum number of subdivisions allowed    ADIO2937
c                             has been achieved. one can allow more     ADIO2938
c                             subdivisions by increasing the value      ADIO2939
c                             of limit.                                 ADIO2940
c                             however, if this yields no improvement it ADIO2941
c                             is rather advised to analyze the integrandADIO2942
c                             in order to determine the integration     ADIO2943
c                             difficulties. if the position of a local  ADIO2944
c                             difficulty can be determined(e.g.         ADIO2945
c                             singularity, discontinuity within the     ADIO2946
c                             interval) one will probably gain from     ADIO2947
c                             splitting up the interval at this point   ADIO2948
c                             and calling the integrator on the         ADIO2949
c                             subranges. if possible, an appropriate    ADIO2950
c                             special-purpose integrator should be used ADIO2951
c                             which is designed for handling the type ofADIO2952
c                             difficulty involved.                      ADIO2953
c                         = 2 the occurrence of roundoff error is       ADIO2954
c                             detected, which prevents the requested    ADIO2955
c                             tolerance from being achieved.            ADIO2956
c                         = 3 extremely bad integrand behaviour occurs  ADIO2957
c                             at some points of the integration         ADIO2958
c                             interval.                                 ADIO2959
c                         = 6 the input is invalid, because             ADIO2960
c                             (epsabs.le.0 and                          ADIO2961
c                              epsrel.lt.max(50*rel.mach.acc.,0.5d-28), ADIO2962
c                             result, abserr, neval, last, rlist(1) ,   ADIO2963
c                             elist(1) and iord(1) are set to zero.     ADIO2964
c                             alist(1) and blist(1) are set to a and b  ADIO2965
c                             respectively.                             ADIO2966
c                                                                       ADIO2967
c            alist   - double precision                                 ADIO2968
c                      vector of dimension at least limit, the first    ADIO2969
c                       last  elements of which are the left            ADIO2970
c                      end points of the subintervals in the partition  ADIO2971
c                      of the given integration range (a,b)             ADIO2972
c                                                                       ADIO2973
c            blist   - double precision                                 ADIO2974
c                      vector of dimension at least limit, the first    ADIO2975
c                       last  elements of which are the right           ADIO2976
c                      end points of the subintervals in the partition  ADIO2977
c                      of the given integration range (a,b)             ADIO2978
c                                                                       ADIO2979
c            rlist   - double precision                                 ADIO2980
c                      vector of dimension at least limit, the first    ADIO2981
c                       last  elements of which are the                 ADIO2982
c                      integral approximations on the subintervals      ADIO2983
c                                                                       ADIO2984
c            elist   - double precision                                 ADIO2985
c                      vector of dimension at least limit, the first    ADIO2986
c                       last  elements of which are the moduli of the   ADIO2987
c                      absolute error estimates on the subintervals     ADIO2988
c                                                                       ADIO2989
c            iord    - integer                                          ADIO2990
c                      vector of dimension at least limit, the first k  ADIO2991
c                      elements of which are pointers to the            ADIO2992
c                      error estimates over the subintervals,           ADIO2993
c                      such that elist(iord(1)), ...,                   ADIO2994
c                      elist(iord(k)) form a decreasing sequence,       ADIO2995
c                      with k = last if last.le.(limit/2+2), and        ADIO2996
c                      k = limit+1-last otherwise                       ADIO2997
c                                                                       ADIO2998
c            last    - integer                                          ADIO2999
c                      number of subintervals actually produced in the  ADIO3000
c                      subdivision process                              ADIO3001
c                                                                       ADIO3002
c***references  (none)                                                  ADIO3003
c***routines called  dlamch,dqk15,dqk21,dqk31,                          ADIO3004
c                    dqk41,dqk51,dqk61,dqpsrt                           ADIO3005
c***end prologue  dqage                                                 ADIO3006
c                                                                       ADIO3007
      double precision a,abserr,alist,area,area1,area12,area2,a1,a2,b,  ADIO3008
     *  blist,b1,b2,dabs,defabs,defab1,defab2,dmax1,dlamch,elist,epmach,ADIO3009
     *  epsabs,epsrel,errbnd,errmax,error1,error2,erro12,errsum,f,      ADIO3010
     *  resabs,result,rlist,uflow                                       ADIO3011
      integer ier,iord,iroff1,iroff2,k,key,keyf,last,limit,maxerr,neval,ADIO3012
     *  nrmax                                                           ADIO3013
c                                                                       ADIO3014
      dimension alist(limit),blist(limit),elist(limit),iord(limit),     ADIO3015
     *  rlist(limit)                                                    ADIO3016
c                                                                       ADIO3017
      external f                                                        ADIO3018
c                                                                       ADIO3019
c            list of major variables                                    ADIO3020
c            -----------------------                                    ADIO3021
c                                                                       ADIO3022
c           alist     - list of left end points of all subintervals     ADIO3023
c                       considered up to now                            ADIO3024
c           blist     - list of right end points of all subintervals    ADIO3025
c                       considered up to now                            ADIO3026
c           rlist(i)  - approximation to the integral over              ADIO3027
c                      (alist(i),blist(i))                              ADIO3028
c           elist(i)  - error estimate applying to rlist(i)             ADIO3029
c           maxerr    - pointer to the interval with largest            ADIO3030
c                       error estimate                                  ADIO3031
c           errmax    - elist(maxerr)                                   ADIO3032
c           area      - sum of the integrals over the subintervals      ADIO3033
c           errsum    - sum of the errors over the subintervals         ADIO3034
c           errbnd    - requested accuracy max(epsabs,epsrel*           ADIO3035
c                       abs(result))                                    ADIO3036
c           *****1    - variable for the left subinterval               ADIO3037
c           *****2    - variable for the right subinterval              ADIO3038
c           last      - index for subdivision                           ADIO3039
c                                                                       ADIO3040
c                                                                       ADIO3041
c           machine dependent constants                                 ADIO3042
c           ---------------------------                                 ADIO3043
c                                                                       ADIO3044
c           epmach  is the largest relative spacing.                    ADIO3045
c           uflow  is the smallest positive magnitude.                  ADIO3046
c                                                                       ADIO3047
c***first executable statement  dqage                                   ADIO3048
      epmach = dlamch('P')                                              ADIO3049
      uflow = dlamch('U')                                               ADIO3050
c                                                                       ADIO3051
c           test on validity of parameters                              ADIO3052
c           ------------------------------                              ADIO3053
c                                                                       ADIO3054
      ier = 0                                                           ADIO3055
      neval = 0                                                         ADIO3056
      last = 0                                                          ADIO3057
      result = 0.0d+00                                                  ADIO3058
      abserr = 0.0d+00                                                  ADIO3059
      alist(1) = a                                                      ADIO3060
      blist(1) = b                                                      ADIO3061
      rlist(1) = 0.0d+00                                                ADIO3062
      elist(1) = 0.0d+00                                                ADIO3063
      iord(1) = 0                                                       ADIO3064
      if(epsabs.le.0.0d+00.and.                                         ADIO3065
     *  epsrel.lt.dmax1(0.5d+02*epmach,0.5d-28)) ier = 6                ADIO3066
      if(ier.eq.6) go to 999                                            ADIO3067
c                                                                       ADIO3068
c           first approximation to the integral                         ADIO3069
c           -----------------------------------                         ADIO3070
c                                                                       ADIO3071
      keyf = key                                                        ADIO3072
      if(key.le.0) keyf = 1                                             ADIO3073
      if(key.ge.7) keyf = 6                                             ADIO3074
      neval = 0                                                         ADIO3075
      if(keyf.eq.1) call dqk15(f,a,b,result,abserr,defabs,resabs)       ADIO3076
      if(keyf.eq.2) call dqk21(f,a,b,result,abserr,defabs,resabs)       ADIO3077
      if(keyf.eq.3) call dqk31(f,a,b,result,abserr,defabs,resabs)       ADIO3078
      if(keyf.eq.4) call dqk41(f,a,b,result,abserr,defabs,resabs)       ADIO3079
      if(keyf.eq.5) call dqk51(f,a,b,result,abserr,defabs,resabs)       ADIO3080
      if(keyf.eq.6) call dqk61(f,a,b,result,abserr,defabs,resabs)       ADIO3081
      last = 1                                                          ADIO3082
      rlist(1) = result                                                 ADIO3083
      elist(1) = abserr                                                 ADIO3084
      iord(1) = 1                                                       ADIO3085
c                                                                       ADIO3086
c           test on accuracy.                                           ADIO3087
c                                                                       ADIO3088
      errbnd = dmax1(epsabs,epsrel*dabs(result))                        ADIO3089
      if(abserr.le.0.5d+02*epmach*defabs.and.abserr.gt.errbnd) ier = 2  ADIO3090
      if(limit.eq.1) ier = 1                                            ADIO3091
      if(ier.ne.0.or.(abserr.le.errbnd.and.abserr.ne.resabs)            ADIO3092
     *  .or.abserr.eq.0.0d+00) go to 60                                 ADIO3093
c                                                                       ADIO3094
c           initialization                                              ADIO3095
c           --------------                                              ADIO3096
c                                                                       ADIO3097
c                                                                       ADIO3098
      errmax = abserr                                                   ADIO3099
      maxerr = 1                                                        ADIO3100
      area = result                                                     ADIO3101
      errsum = abserr                                                   ADIO3102
      nrmax = 1                                                         ADIO3103
      iroff1 = 0                                                        ADIO3104
      iroff2 = 0                                                        ADIO3105
c                                                                       ADIO3106
c           main do-loop                                                ADIO3107
c           ------------                                                ADIO3108
c                                                                       ADIO3109
      do 30 last = 2,limit                                              ADIO3110
c                                                                       ADIO3111
c           bisect the subinterval with the largest error estimate.     ADIO3112
c                                                                       ADIO3113
        a1 = alist(maxerr)                                              ADIO3114
        b1 = 0.5d+00*(alist(maxerr)+blist(maxerr))                      ADIO3115
        a2 = b1                                                         ADIO3116
        b2 = blist(maxerr)                                              ADIO3117
        if(keyf.eq.1) call dqk15(f,a1,b1,area1,error1,resabs,defab1)    ADIO3118
        if(keyf.eq.2) call dqk21(f,a1,b1,area1,error1,resabs,defab1)    ADIO3119
        if(keyf.eq.3) call dqk31(f,a1,b1,area1,error1,resabs,defab1)    ADIO3120
        if(keyf.eq.4) call dqk41(f,a1,b1,area1,error1,resabs,defab1)    ADIO3121
        if(keyf.eq.5) call dqk51(f,a1,b1,area1,error1,resabs,defab1)    ADIO3122
        if(keyf.eq.6) call dqk61(f,a1,b1,area1,error1,resabs,defab1)    ADIO3123
        if(keyf.eq.1) call dqk15(f,a2,b2,area2,error2,resabs,defab2)    ADIO3124
        if(keyf.eq.2) call dqk21(f,a2,b2,area2,error2,resabs,defab2)    ADIO3125
        if(keyf.eq.3) call dqk31(f,a2,b2,area2,error2,resabs,defab2)    ADIO3126
        if(keyf.eq.4) call dqk41(f,a2,b2,area2,error2,resabs,defab2)    ADIO3127
        if(keyf.eq.5) call dqk51(f,a2,b2,area2,error2,resabs,defab2)    ADIO3128
        if(keyf.eq.6) call dqk61(f,a2,b2,area2,error2,resabs,defab2)    ADIO3129
c                                                                       ADIO3130
c           improve previous approximations to integral                 ADIO3131
c           and error and test for accuracy.                            ADIO3132
c                                                                       ADIO3133
        neval = neval+1                                                 ADIO3134
        area12 = area1+area2                                            ADIO3135
        erro12 = error1+error2                                          ADIO3136
        errsum = errsum+erro12-errmax                                   ADIO3137
        area = area+area12-rlist(maxerr)                                ADIO3138
        if(defab1.eq.error1.or.defab2.eq.error2) go to 5                ADIO3139
        if(dabs(rlist(maxerr)-area12).le.0.1d-04*dabs(area12)           ADIO3140
     *  .and.erro12.ge.0.99d+00*errmax) iroff1 = iroff1+1               ADIO3141
        if(last.gt.10.and.erro12.gt.errmax) iroff2 = iroff2+1           ADIO3142
    5   rlist(maxerr) = area1                                           ADIO3143
        rlist(last) = area2                                             ADIO3144
        errbnd = dmax1(epsabs,epsrel*dabs(area))                        ADIO3145
        if(errsum.le.errbnd) go to 8                                    ADIO3146
c                                                                       ADIO3147
c           test for roundoff error and eventually set error flag.      ADIO3148
c                                                                       ADIO3149
        if(iroff1.ge.6.or.iroff2.ge.20) ier = 2                         ADIO3150
c                                                                       ADIO3151
c           set error flag in the case that the number of subintervals  ADIO3152
c           equals limit.                                               ADIO3153
c                                                                       ADIO3154
        if(last.eq.limit) ier = 1                                       ADIO3155
c                                                                       ADIO3156
c           set error flag in the case of bad integrand behaviour       ADIO3157
c           at a point of the integration range.                        ADIO3158
c                                                                       ADIO3159
        if(dmax1(dabs(a1),dabs(b2)).le.(0.1d+01+0.1d+03*                ADIO3160
     *  epmach)*(dabs(a2)+0.1d+04*uflow)) ier = 3                       ADIO3161
c                                                                       ADIO3162
c           append the newly-created intervals to the list.             ADIO3163
c                                                                       ADIO3164
    8   if(error2.gt.error1) go to 10                                   ADIO3165
        alist(last) = a2                                                ADIO3166
        blist(maxerr) = b1                                              ADIO3167
        blist(last) = b2                                                ADIO3168
        elist(maxerr) = error1                                          ADIO3169
        elist(last) = error2                                            ADIO3170
        go to 20                                                        ADIO3171
   10   alist(maxerr) = a2                                              ADIO3172
        alist(last) = a1                                                ADIO3173
        blist(last) = b1                                                ADIO3174
        rlist(maxerr) = area2                                           ADIO3175
        rlist(last) = area1                                             ADIO3176
        elist(maxerr) = error2                                          ADIO3177
        elist(last) = error1                                            ADIO3178
c                                                                       ADIO3179
c           call subroutine dqpsrt to maintain the descending ordering  ADIO3180
c           in the list of error estimates and select the subinterval   ADIO3181
c           with the largest error estimate (to be bisected next).      ADIO3182
c                                                                       ADIO3183
   20   call dqpsrt(limit,last,maxerr,errmax,elist,iord,nrmax)          ADIO3184
c ***jump out of do-loop                                                ADIO3185
        if(ier.ne.0.or.errsum.le.errbnd) go to 40                       ADIO3186
   30 continue                                                          ADIO3187
c                                                                       ADIO3188
c           compute final result.                                       ADIO3189
c           ---------------------                                       ADIO3190
c                                                                       ADIO3191
   40 result = 0.0d+00                                                  ADIO3192
      do 50 k=1,last                                                    ADIO3193
        result = result+rlist(k)                                        ADIO3194
   50 continue                                                          ADIO3195
      abserr = errsum                                                   ADIO3196
   60 if(keyf.ne.1) neval = (10*keyf+1)*(2*neval+1)                     ADIO3197
      if(keyf.eq.1) neval = 30*neval+15                                 ADIO3198
  999 return                                                            ADIO3199
      end                                                               ADIO3200
      subroutine dqk15(f,a,b,result,abserr,resabs,resasc)               ADIO3201
c***begin prologue  dqk15                                               ADIO3202
c***date written   800101   (yymmdd)                                    ADIO3203
c***revision date  830518   (yymmdd)                                    ADIO3204
c***category no.  h2a1a2                                                ADIO3205
c***keywords  15-point gauss-kronrod rules                              ADIO3206
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO3207
c           de doncker,elise,appl. math. & progr. div - k.u.leuven      ADIO3208
c***purpose  to compute i = integral of f over (a,b), with error        ADIO3209
c                           estimate                                    ADIO3210
c                       j = integral of abs(f) over (a,b)               ADIO3211
c***description                                                         ADIO3212
c                                                                       ADIO3213
c           integration rules                                           ADIO3214
c           standard fortran subroutine                                 ADIO3215
c           double precision version                                    ADIO3216
c                                                                       ADIO3217
c           parameters                                                  ADIO3218
c            on entry                                                   ADIO3219
c              f      - double precision                                ADIO3220
c                       function subprogram defining the integrand      ADIO3221
c                       function f(x). the actual name for f needs to beADIO3222
c                       declared e x t e r n a l in the calling program.ADIO3223
c                                                                       ADIO3224
c              a      - double precision                                ADIO3225
c                       lower limit of integration                      ADIO3226
c                                                                       ADIO3227
c              b      - double precision                                ADIO3228
c                       upper limit of integration                      ADIO3229
c                                                                       ADIO3230
c            on return                                                  ADIO3231
c              result - double precision                                ADIO3232
c                       approximation to the integral i                 ADIO3233
c                       result is computed by applying the 15-point     ADIO3234
c                       kronrod rule (resk) obtained by optimal additionADIO3235
c                       of abscissae to the7-point gauss rule(resg).    ADIO3236
c                                                                       ADIO3237
c              abserr - double precision                                ADIO3238
c                       estimate of the modulus of the absolute error,  ADIO3239
c                       which should not exceed abs(i-result)           ADIO3240
c                                                                       ADIO3241
c              resabs - double precision                                ADIO3242
c                       approximation to the integral j                 ADIO3243
c                                                                       ADIO3244
c              resasc - double precision                                ADIO3245
c                       approximation to the integral of abs(f-i/(b-a)) ADIO3246
c                       over (a,b)                                      ADIO3247
c                                                                       ADIO3248
c***references  (none)                                                  ADIO3249
c***routines called  dlamch                                             ADIO3250
c***end prologue  dqk15                                                 ADIO3251
c                                                                       ADIO3252
      double precision a,absc,abserr,b,centr,dabs,dhlgth,dmax1,dmin1,   ADIO3253
     *  dlamch,epmach,f,fc,fsum,fval1,fval2,fv1,fv2,hlgth,resabs,resasc,ADIO3254
     *  resg,resk,reskh,result,uflow,wg,wgk,xgk                         ADIO3255
      integer j,jtw,jtwm1                                               ADIO3256
      external f                                                        ADIO3257
c                                                                       ADIO3258
      dimension fv1(7),fv2(7),wg(4),wgk(8),xgk(8)                       ADIO3259
c                                                                       ADIO3260
c           the abscissae and weights are given for the interval (-1,1).ADIO3261
c           because of symmetry only the positive abscissae and their   ADIO3262
c           corresponding weights are given.                            ADIO3263
c                                                                       ADIO3264
c           xgk    - abscissae of the 15-point kronrod rule             ADIO3265
c                    xgk(2), xgk(4), ...  abscissae of the 7-point      ADIO3266
c                    gauss rule                                         ADIO3267
c                    xgk(1), xgk(3), ...  abscissae which are optimally ADIO3268
c                    added to the 7-point gauss rule                    ADIO3269
c                                                                       ADIO3270
c           wgk    - weights of the 15-point kronrod rule               ADIO3271
c                                                                       ADIO3272
c           wg     - weights of the 7-point gauss rule                  ADIO3273
c                                                                       ADIO3274
c                                                                       ADIO3275
c gauss quadrature weights and kronron quadrature abscissae and weights ADIO3276
c as evaluated with 80 decimal digit arithmetic by l. w. fullerton,     ADIO3277
c bell labs, nov. 1981.                                                 ADIO3278
c                                                                       ADIO3279
      data wg  (  1) / 0.1294849661 6886969327 0611432679 082 d0 /      ADIO3280
      data wg  (  2) / 0.2797053914 8927666790 1467771423 780 d0 /      ADIO3281
      data wg  (  3) / 0.3818300505 0511894495 0369775488 975 d0 /      ADIO3282
      data wg  (  4) / 0.4179591836 7346938775 5102040816 327 d0 /      ADIO3283
c                                                                       ADIO3284
      data xgk (  1) / 0.9914553711 2081263920 6854697526 329 d0 /      ADIO3285
      data xgk (  2) / 0.9491079123 4275852452 6189684047 851 d0 /      ADIO3286
      data xgk (  3) / 0.8648644233 5976907278 9712788640 926 d0 /      ADIO3287
      data xgk (  4) / 0.7415311855 9939443986 3864773280 788 d0 /      ADIO3288
      data xgk (  5) / 0.5860872354 6769113029 4144838258 730 d0 /      ADIO3289
      data xgk (  6) / 0.4058451513 7739716690 6606412076 961 d0 /      ADIO3290
      data xgk (  7) / 0.2077849550 0789846760 0689403773 245 d0 /      ADIO3291
      data xgk (  8) / 0.0000000000 0000000000 0000000000 000 d0 /      ADIO3292
c                                                                       ADIO3293
      data wgk (  1) / 0.0229353220 1052922496 3732008058 970 d0 /      ADIO3294
      data wgk (  2) / 0.0630920926 2997855329 0700663189 204 d0 /      ADIO3295
      data wgk (  3) / 0.1047900103 2225018383 9876322541 518 d0 /      ADIO3296
      data wgk (  4) / 0.1406532597 1552591874 5189590510 238 d0 /      ADIO3297
      data wgk (  5) / 0.1690047266 3926790282 6583426598 550 d0 /      ADIO3298
      data wgk (  6) / 0.1903505780 6478540991 3256402421 014 d0 /      ADIO3299
      data wgk (  7) / 0.2044329400 7529889241 4161999234 649 d0 /      ADIO3300
      data wgk (  8) / 0.2094821410 8472782801 2999174891 714 d0 /      ADIO3301
c                                                                       ADIO3302
c                                                                       ADIO3303
c           list of major variables                                     ADIO3304
c           -----------------------                                     ADIO3305
c                                                                       ADIO3306
c           centr  - mid point of the interval                          ADIO3307
c           hlgth  - half-length of the interval                        ADIO3308
c           absc   - abscissa                                           ADIO3309
c           fval*  - function value                                     ADIO3310
c           resg   - result of the 7-point gauss formula                ADIO3311
c           resk   - result of the 15-point kronrod formula             ADIO3312
c           reskh  - approximation to the mean value of f over (a,b),   ADIO3313
c                    i.e. to i/(b-a)                                    ADIO3314
c                                                                       ADIO3315
c           machine dependent constants                                 ADIO3316
c           ---------------------------                                 ADIO3317
c                                                                       ADIO3318
c           epmach is the largest relative spacing.                     ADIO3319
c           uflow is the smallest positive magnitude.                   ADIO3320
c                                                                       ADIO3321
c***first executable statement  dqk15                                   ADIO3322
      epmach = dlamch('P')                                              ADIO3323
      uflow = dlamch('U')                                               ADIO3324
c                                                                       ADIO3325
      centr = 0.5d+00*(a+b)                                             ADIO3326
      hlgth = 0.5d+00*(b-a)                                             ADIO3327
      dhlgth = dabs(hlgth)                                              ADIO3328
c                                                                       ADIO3329
c           compute the 15-point kronrod approximation to               ADIO3330
c           the integral, and estimate the absolute error.              ADIO3331
c                                                                       ADIO3332
      fc = f(centr)                                                     ADIO3333
      resg = fc*wg(4)                                                   ADIO3334
      resk = fc*wgk(8)                                                  ADIO3335
      resabs = dabs(resk)                                               ADIO3336
      do 10 j=1,3                                                       ADIO3337
        jtw = j*2                                                       ADIO3338
        absc = hlgth*xgk(jtw)                                           ADIO3339
        fval1 = f(centr-absc)                                           ADIO3340
        fval2 = f(centr+absc)                                           ADIO3341
        fv1(jtw) = fval1                                                ADIO3342
        fv2(jtw) = fval2                                                ADIO3343
        fsum = fval1+fval2                                              ADIO3344
        resg = resg+wg(j)*fsum                                          ADIO3345
        resk = resk+wgk(jtw)*fsum                                       ADIO3346
        resabs = resabs+wgk(jtw)*(dabs(fval1)+dabs(fval2))              ADIO3347
   10 continue                                                          ADIO3348
      do 15 j = 1,4                                                     ADIO3349
        jtwm1 = j*2-1                                                   ADIO3350
        absc = hlgth*xgk(jtwm1)                                         ADIO3351
        fval1 = f(centr-absc)                                           ADIO3352
        fval2 = f(centr+absc)                                           ADIO3353
        fv1(jtwm1) = fval1                                              ADIO3354
        fv2(jtwm1) = fval2                                              ADIO3355
        fsum = fval1+fval2                                              ADIO3356
        resk = resk+wgk(jtwm1)*fsum                                     ADIO3357
        resabs = resabs+wgk(jtwm1)*(dabs(fval1)+dabs(fval2))            ADIO3358
   15 continue                                                          ADIO3359
      reskh = resk*0.5d+00                                              ADIO3360
      resasc = wgk(8)*dabs(fc-reskh)                                    ADIO3361
      do 20 j=1,7                                                       ADIO3362
        resasc = resasc+wgk(j)*(dabs(fv1(j)-reskh)+dabs(fv2(j)-reskh))  ADIO3363
   20 continue                                                          ADIO3364
      result = resk*hlgth                                               ADIO3365
      resabs = resabs*dhlgth                                            ADIO3366
      resasc = resasc*dhlgth                                            ADIO3367
      abserr = dabs((resk-resg)*hlgth)                                  ADIO3368
      if(resasc.ne.0.0d+00.and.abserr.ne.0.0d+00)                       ADIO3369
     *  abserr = resasc*dmin1(0.1d+01,(0.2d+03*abserr/resasc)**1.5d+00) ADIO3370
      if(resabs.gt.uflow/(0.5d+02*epmach)) abserr = dmax1               ADIO3371
     *  ((epmach*0.5d+02)*resabs,abserr)                                ADIO3372
      return                                                            ADIO3373
      end                                                               ADIO3374
      subroutine dqk21(f,a,b,result,abserr,resabs,resasc)               ADIO3375
c***begin prologue  dqk21                                               ADIO3376
c***date written   800101   (yymmdd)                                    ADIO3377
c***revision date  830518   (yymmdd)                                    ADIO3378
c***category no.  h2a1a2                                                ADIO3379
c***keywords  21-point gauss-kronrod rules                              ADIO3380
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO3381
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO3382
c***purpose  to compute i = integral of f over (a,b), with error        ADIO3383
c                           estimate                                    ADIO3384
c                       j = integral of abs(f) over (a,b)               ADIO3385
c***description                                                         ADIO3386
c                                                                       ADIO3387
c           integration rules                                           ADIO3388
c           standard fortran subroutine                                 ADIO3389
c           double precision version                                    ADIO3390
c                                                                       ADIO3391
c           parameters                                                  ADIO3392
c            on entry                                                   ADIO3393
c              f      - double precision                                ADIO3394
c                       function subprogram defining the integrand      ADIO3395
c                       function f(x). the actual name for f needs to beADIO3396
c                       declared e x t e r n a l in the driver program. ADIO3397
c                                                                       ADIO3398
c              a      - double precision                                ADIO3399
c                       lower limit of integration                      ADIO3400
c                                                                       ADIO3401
c              b      - double precision                                ADIO3402
c                       upper limit of integration                      ADIO3403
c                                                                       ADIO3404
c            on return                                                  ADIO3405
c              result - double precision                                ADIO3406
c                       approximation to the integral i                 ADIO3407
c                       result is computed by applying the 21-point     ADIO3408
c                       kronrod rule (resk) obtained by optimal additionADIO3409
c                       of abscissae to the 10-point gauss rule (resg). ADIO3410
c                                                                       ADIO3411
c              abserr - double precision                                ADIO3412
c                       estimate of the modulus of the absolute error,  ADIO3413
c                       which should not exceed abs(i-result)           ADIO3414
c                                                                       ADIO3415
c              resabs - double precision                                ADIO3416
c                       approximation to the integral j                 ADIO3417
c                                                                       ADIO3418
c              resasc - double precision                                ADIO3419
c                       approximation to the integral of abs(f-i/(b-a)) ADIO3420
c                       over (a,b)                                      ADIO3421
c                                                                       ADIO3422
c***references  (none)                                                  ADIO3423
c***routines called  dlamch                                             ADIO3424
c***end prologue  dqk21                                                 ADIO3425
c                                                                       ADIO3426
      double precision a,absc,abserr,b,centr,dabs,dhlgth,dmax1,dmin1,   ADIO3427
     *  dlamch,epmach,f,fc,fsum,fval1,fval2,fv1,fv2,hlgth,resabs,resasc,ADIO3428
     *  resg,resk,reskh,result,uflow,wg,wgk,xgk                         ADIO3429
      integer j,jtw,jtwm1                                               ADIO3430
      external f                                                        ADIO3431
c                                                                       ADIO3432
      dimension fv1(10),fv2(10),wg(5),wgk(11),xgk(11)                   ADIO3433
c                                                                       ADIO3434
c           the abscissae and weights are given for the interval (-1,1).ADIO3435
c           because of symmetry only the positive abscissae and their   ADIO3436
c           corresponding weights are given.                            ADIO3437
c                                                                       ADIO3438
c           xgk    - abscissae of the 21-point kronrod rule             ADIO3439
c                    xgk(2), xgk(4), ...  abscissae of the 10-point     ADIO3440
c                    gauss rule                                         ADIO3441
c                    xgk(1), xgk(3), ...  abscissae which are optimally ADIO3442
c                    added to the 10-point gauss rule                   ADIO3443
c                                                                       ADIO3444
c           wgk    - weights of the 21-point kronrod rule               ADIO3445
c                                                                       ADIO3446
c           wg     - weights of the 10-point gauss rule                 ADIO3447
c                                                                       ADIO3448
c                                                                       ADIO3449
c gauss quadrature weights and kronron quadrature abscissae and weights ADIO3450
c as evaluated with 80 decimal digit arithmetic by l. w. fullerton,     ADIO3451
c bell labs, nov. 1981.                                                 ADIO3452
c                                                                       ADIO3453
      data wg  (  1) / 0.0666713443 0868813759 3568809893 332 d0 /      ADIO3454
      data wg  (  2) / 0.1494513491 5058059314 5776339657 697 d0 /      ADIO3455
      data wg  (  3) / 0.2190863625 1598204399 5534934228 163 d0 /      ADIO3456
      data wg  (  4) / 0.2692667193 0999635509 1226921569 469 d0 /      ADIO3457
      data wg  (  5) / 0.2955242247 1475287017 3892994651 338 d0 /      ADIO3458
c                                                                       ADIO3459
      data xgk (  1) / 0.9956571630 2580808073 5527280689 003 d0 /      ADIO3460
      data xgk (  2) / 0.9739065285 1717172007 7964012084 452 d0 /      ADIO3461
      data xgk (  3) / 0.9301574913 5570822600 1207180059 508 d0 /      ADIO3462
      data xgk (  4) / 0.8650633666 8898451073 2096688423 493 d0 /      ADIO3463
      data xgk (  5) / 0.7808177265 8641689706 3717578345 042 d0 /      ADIO3464
      data xgk (  6) / 0.6794095682 9902440623 4327365114 874 d0 /      ADIO3465
      data xgk (  7) / 0.5627571346 6860468333 9000099272 694 d0 /      ADIO3466
      data xgk (  8) / 0.4333953941 2924719079 9265943165 784 d0 /      ADIO3467
      data xgk (  9) / 0.2943928627 0146019813 1126603103 866 d0 /      ADIO3468
      data xgk ( 10) / 0.1488743389 8163121088 4826001129 720 d0 /      ADIO3469
      data xgk ( 11) / 0.0000000000 0000000000 0000000000 000 d0 /      ADIO3470
c                                                                       ADIO3471
      data wgk (  1) / 0.0116946388 6737187427 8064396062 192 d0 /      ADIO3472
      data wgk (  2) / 0.0325581623 0796472747 8818972459 390 d0 /      ADIO3473
      data wgk (  3) / 0.0547558965 7435199603 1381300244 580 d0 /      ADIO3474
      data wgk (  4) / 0.0750396748 1091995276 7043140916 190 d0 /      ADIO3475
      data wgk (  5) / 0.0931254545 8369760553 5065465083 366 d0 /      ADIO3476
      data wgk (  6) / 0.1093871588 0229764189 9210590325 805 d0 /      ADIO3477
      data wgk (  7) / 0.1234919762 6206585107 7958109831 074 d0 /      ADIO3478
      data wgk (  8) / 0.1347092173 1147332592 8054001771 707 d0 /      ADIO3479
      data wgk (  9) / 0.1427759385 7706008079 7094273138 717 d0 /      ADIO3480
      data wgk ( 10) / 0.1477391049 0133849137 4841515972 068 d0 /      ADIO3481
      data wgk ( 11) / 0.1494455540 0291690566 4936468389 821 d0 /      ADIO3482
c                                                                       ADIO3483
c                                                                       ADIO3484
c           list of major variables                                     ADIO3485
c           -----------------------                                     ADIO3486
c                                                                       ADIO3487
c           centr  - mid point of the interval                          ADIO3488
c           hlgth  - half-length of the interval                        ADIO3489
c           absc   - abscissa                                           ADIO3490
c           fval*  - function value                                     ADIO3491
c           resg   - result of the 10-point gauss formula               ADIO3492
c           resk   - result of the 21-point kronrod formula             ADIO3493
c           reskh  - approximation to the mean value of f over (a,b),   ADIO3494
c                    i.e. to i/(b-a)                                    ADIO3495
c                                                                       ADIO3496
c                                                                       ADIO3497
c           machine dependent constants                                 ADIO3498
c           ---------------------------                                 ADIO3499
c                                                                       ADIO3500
c           epmach is the largest relative spacing.                     ADIO3501
c           uflow is the smallest positive magnitude.                   ADIO3502
c                                                                       ADIO3503
c***first executable statement  dqk21                                   ADIO3504
      epmach = dlamch('P')                                              ADIO3505
      uflow = dlamch('U')                                               ADIO3506
c                                                                       ADIO3507
      centr = 0.5d+00*(a+b)                                             ADIO3508
      hlgth = 0.5d+00*(b-a)                                             ADIO3509
      dhlgth = dabs(hlgth)                                              ADIO3510
c                                                                       ADIO3511
c           compute the 21-point kronrod approximation to               ADIO3512
c           the integral, and estimate the absolute error.              ADIO3513
c                                                                       ADIO3514
      resg = 0.0d+00                                                    ADIO3515
      fc = f(centr)                                                     ADIO3516
      resk = wgk(11)*fc                                                 ADIO3517
      resabs = dabs(resk)                                               ADIO3518
      do 10 j=1,5                                                       ADIO3519
        jtw = 2*j                                                       ADIO3520
        absc = hlgth*xgk(jtw)                                           ADIO3521
        fval1 = f(centr-absc)                                           ADIO3522
        fval2 = f(centr+absc)                                           ADIO3523
        fv1(jtw) = fval1                                                ADIO3524
        fv2(jtw) = fval2                                                ADIO3525
        fsum = fval1+fval2                                              ADIO3526
        resg = resg+wg(j)*fsum                                          ADIO3527
        resk = resk+wgk(jtw)*fsum                                       ADIO3528
        resabs = resabs+wgk(jtw)*(dabs(fval1)+dabs(fval2))              ADIO3529
   10 continue                                                          ADIO3530
      do 15 j = 1,5                                                     ADIO3531
        jtwm1 = 2*j-1                                                   ADIO3532
        absc = hlgth*xgk(jtwm1)                                         ADIO3533
        fval1 = f(centr-absc)                                           ADIO3534
        fval2 = f(centr+absc)                                           ADIO3535
        fv1(jtwm1) = fval1                                              ADIO3536
        fv2(jtwm1) = fval2                                              ADIO3537
        fsum = fval1+fval2                                              ADIO3538
        resk = resk+wgk(jtwm1)*fsum                                     ADIO3539
        resabs = resabs+wgk(jtwm1)*(dabs(fval1)+dabs(fval2))            ADIO3540
   15 continue                                                          ADIO3541
      reskh = resk*0.5d+00                                              ADIO3542
      resasc = wgk(11)*dabs(fc-reskh)                                   ADIO3543
      do 20 j=1,10                                                      ADIO3544
        resasc = resasc+wgk(j)*(dabs(fv1(j)-reskh)+dabs(fv2(j)-reskh))  ADIO3545
   20 continue                                                          ADIO3546
      result = resk*hlgth                                               ADIO3547
      resabs = resabs*dhlgth                                            ADIO3548
      resasc = resasc*dhlgth                                            ADIO3549
      abserr = dabs((resk-resg)*hlgth)                                  ADIO3550
      if(resasc.ne.0.0d+00.and.abserr.ne.0.0d+00)                       ADIO3551
     *  abserr = resasc*dmin1(0.1d+01,(0.2d+03*abserr/resasc)**1.5d+00) ADIO3552
      if(resabs.gt.uflow/(0.5d+02*epmach)) abserr = dmax1               ADIO3553
     *  ((epmach*0.5d+02)*resabs,abserr)                                ADIO3554
      return                                                            ADIO3555
      end                                                               ADIO3556
      subroutine dqk31(f,a,b,result,abserr,resabs,resasc)               ADIO3557
c***begin prologue  dqk31                                               ADIO3558
c***date written   800101   (yymmdd)                                    ADIO3559
c***revision date  830518   (yymmdd)                                    ADIO3560
c***category no.  h2a1a2                                                ADIO3561
c***keywords  31-point gauss-kronrod rules                              ADIO3562
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO3563
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO3564
c***purpose  to compute i = integral of f over (a,b) with error         ADIO3565
c                           estimate                                    ADIO3566
c                       j = integral of abs(f) over (a,b)               ADIO3567
c***description                                                         ADIO3568
c                                                                       ADIO3569
c           integration rules                                           ADIO3570
c           standard fortran subroutine                                 ADIO3571
c           double precision version                                    ADIO3572
c                                                                       ADIO3573
c           parameters                                                  ADIO3574
c            on entry                                                   ADIO3575
c              f      - double precision                                ADIO3576
c                       function subprogram defining the integrand      ADIO3577
c                       function f(x). the actual name for f needs to beADIO3578
c                       declared e x t e r n a l in the calling program.ADIO3579
c                                                                       ADIO3580
c              a      - double precision                                ADIO3581
c                       lower limit of integration                      ADIO3582
c                                                                       ADIO3583
c              b      - double precision                                ADIO3584
c                       upper limit of integration                      ADIO3585
c                                                                       ADIO3586
c            on return                                                  ADIO3587
c              result - double precision                                ADIO3588
c                       approximation to the integral i                 ADIO3589
c                       result is computed by applying the 31-point     ADIO3590
c                       gauss-kronrod rule (resk), obtained by optimal  ADIO3591
c                       addition of abscissae to the 15-point gauss     ADIO3592
c                       rule (resg).                                    ADIO3593
c                                                                       ADIO3594
c              abserr - double precison                                 ADIO3595
c                       estimate of the modulus of the modulus,         ADIO3596
c                       which should not exceed abs(i-result)           ADIO3597
c                                                                       ADIO3598
c              resabs - double precision                                ADIO3599
c                       approximation to the integral j                 ADIO3600
c                                                                       ADIO3601
c              resasc - double precision                                ADIO3602
c                       approximation to the integral of abs(f-i/(b-a)) ADIO3603
c                       over (a,b)                                      ADIO3604
c                                                                       ADIO3605
c***references  (none)                                                  ADIO3606
c***routines called  dlamch                                             ADIO3607
c***end prologue  dqk31                                                 ADIO3608
      double precision a,absc,abserr,b,centr,dabs,dhlgth,dmax1,dmin1,   ADIO3609
     *  dlamch,epmach,f,fc,fsum,fval1,fval2,fv1,fv2,hlgth,resabs,resasc,ADIO3610
     *  resg,resk,reskh,result,uflow,wg,wgk,xgk                         ADIO3611
      integer j,jtw,jtwm1                                               ADIO3612
      external f                                                        ADIO3613
c                                                                       ADIO3614
      dimension fv1(15),fv2(15),xgk(16),wgk(16),wg(8)                   ADIO3615
c                                                                       ADIO3616
c           the abscissae and weights are given for the interval (-1,1).ADIO3617
c           because of symmetry only the positive abscissae and their   ADIO3618
c           corresponding weights are given.                            ADIO3619
c                                                                       ADIO3620
c           xgk    - abscissae of the 31-point kronrod rule             ADIO3621
c                    xgk(2), xgk(4), ...  abscissae of the 15-point     ADIO3622
c                    gauss rule                                         ADIO3623
c                    xgk(1), xgk(3), ...  abscissae which are optimally ADIO3624
c                    added to the 15-point gauss rule                   ADIO3625
c                                                                       ADIO3626
c           wgk    - weights of the 31-point kronrod rule               ADIO3627
c                                                                       ADIO3628
c           wg     - weights of the 15-point gauss rule                 ADIO3629
c                                                                       ADIO3630
c                                                                       ADIO3631
c gauss quadrature weights and kronron quadrature abscissae and weights ADIO3632
c as evaluated with 80 decimal digit arithmetic by l. w. fullerton,     ADIO3633
c bell labs, nov. 1981.                                                 ADIO3634
c                                                                       ADIO3635
      data wg  (  1) / 0.0307532419 9611726835 4628393577 204 d0 /      ADIO3636
      data wg  (  2) / 0.0703660474 8810812470 9267416450 667 d0 /      ADIO3637
      data wg  (  3) / 0.1071592204 6717193501 1869546685 869 d0 /      ADIO3638
      data wg  (  4) / 0.1395706779 2615431444 7804794511 028 d0 /      ADIO3639
      data wg  (  5) / 0.1662692058 1699393355 3200860481 209 d0 /      ADIO3640
      data wg  (  6) / 0.1861610000 1556221102 6800561866 423 d0 /      ADIO3641
      data wg  (  7) / 0.1984314853 2711157645 6118326443 839 d0 /      ADIO3642
      data wg  (  8) / 0.2025782419 2556127288 0620199967 519 d0 /      ADIO3643
c                                                                       ADIO3644
      data xgk (  1) / 0.9980022986 9339706028 5172840152 271 d0 /      ADIO3645
      data xgk (  2) / 0.9879925180 2048542848 9565718586 613 d0 /      ADIO3646
      data xgk (  3) / 0.9677390756 7913913425 7347978784 337 d0 /      ADIO3647
      data xgk (  4) / 0.9372733924 0070590430 7758947710 209 d0 /      ADIO3648
      data xgk (  5) / 0.8972645323 4408190088 2509656454 496 d0 /      ADIO3649
      data xgk (  6) / 0.8482065834 1042721620 0648320774 217 d0 /      ADIO3650
      data xgk (  7) / 0.7904185014 4246593296 7649294817 947 d0 /      ADIO3651
      data xgk (  8) / 0.7244177313 6017004741 6186054613 938 d0 /      ADIO3652
      data xgk (  9) / 0.6509967412 9741697053 3735895313 275 d0 /      ADIO3653
      data xgk ( 10) / 0.5709721726 0853884753 7226737253 911 d0 /      ADIO3654
      data xgk ( 11) / 0.4850818636 4023968069 3655740232 351 d0 /      ADIO3655
      data xgk ( 12) / 0.3941513470 7756336989 7207370981 045 d0 /      ADIO3656
      data xgk ( 13) / 0.2991800071 5316881216 6780024266 389 d0 /      ADIO3657
      data xgk ( 14) / 0.2011940939 9743452230 0628303394 596 d0 /      ADIO3658
      data xgk ( 15) / 0.1011420669 1871749902 7074231447 392 d0 /      ADIO3659
      data xgk ( 16) / 0.0000000000 0000000000 0000000000 000 d0 /      ADIO3660
c                                                                       ADIO3661
      data wgk (  1) / 0.0053774798 7292334898 7792051430 128 d0 /      ADIO3662
      data wgk (  2) / 0.0150079473 2931612253 8374763075 807 d0 /      ADIO3663
      data wgk (  3) / 0.0254608473 2671532018 6874001019 653 d0 /      ADIO3664
      data wgk (  4) / 0.0353463607 9137584622 2037948478 360 d0 /      ADIO3665
      data wgk (  5) / 0.0445897513 2476487660 8227299373 280 d0 /      ADIO3666
      data wgk (  6) / 0.0534815246 9092808726 5343147239 430 d0 /      ADIO3667
      data wgk (  7) / 0.0620095678 0067064028 5139230960 803 d0 /      ADIO3668
      data wgk (  8) / 0.0698541213 1872825870 9520077099 147 d0 /      ADIO3669
      data wgk (  9) / 0.0768496807 5772037889 4432777482 659 d0 /      ADIO3670
      data wgk ( 10) / 0.0830805028 2313302103 8289247286 104 d0 /      ADIO3671
      data wgk ( 11) / 0.0885644430 5621177064 7275443693 774 d0 /      ADIO3672
      data wgk ( 12) / 0.0931265981 7082532122 5486872747 346 d0 /      ADIO3673
      data wgk ( 13) / 0.0966427269 8362367850 5179907627 589 d0 /      ADIO3674
      data wgk ( 14) / 0.0991735987 2179195933 2393173484 603 d0 /      ADIO3675
      data wgk ( 15) / 0.1007698455 2387559504 4946662617 570 d0 /      ADIO3676
      data wgk ( 16) / 0.1013300070 1479154901 7374792767 493 d0 /      ADIO3677
c                                                                       ADIO3678
c                                                                       ADIO3679
c           list of major variables                                     ADIO3680
c           -----------------------                                     ADIO3681
c           centr  - mid point of the interval                          ADIO3682
c           hlgth  - half-length of the interval                        ADIO3683
c           absc   - abscissa                                           ADIO3684
c           fval*  - function value                                     ADIO3685
c           resg   - result of the 15-point gauss formula               ADIO3686
c           resk   - result of the 31-point kronrod formula             ADIO3687
c           reskh  - approximation to the mean value of f over (a,b),   ADIO3688
c                    i.e. to i/(b-a)                                    ADIO3689
c                                                                       ADIO3690
c           machine dependent constants                                 ADIO3691
c           ---------------------------                                 ADIO3692
c           epmach is the largest relative spacing.                     ADIO3693
c           uflow is the smallest positive magnitude.                   ADIO3694
c***first executable statement  dqk31                                   ADIO3695
      epmach = dlamch('P')                                              ADIO3696
      uflow = dlamch('U')                                               ADIO3697
c                                                                       ADIO3698
      centr = 0.5d+00*(a+b)                                             ADIO3699
      hlgth = 0.5d+00*(b-a)                                             ADIO3700
      dhlgth = dabs(hlgth)                                              ADIO3701
c                                                                       ADIO3702
c           compute the 31-point kronrod approximation to               ADIO3703
c           the integral, and estimate the absolute error.              ADIO3704
c                                                                       ADIO3705
      fc = f(centr)                                                     ADIO3706
      resg = wg(8)*fc                                                   ADIO3707
      resk = wgk(16)*fc                                                 ADIO3708
      resabs = dabs(resk)                                               ADIO3709
      do 10 j=1,7                                                       ADIO3710
        jtw = j*2                                                       ADIO3711
        absc = hlgth*xgk(jtw)                                           ADIO3712
        fval1 = f(centr-absc)                                           ADIO3713
        fval2 = f(centr+absc)                                           ADIO3714
        fv1(jtw) = fval1                                                ADIO3715
        fv2(jtw) = fval2                                                ADIO3716
        fsum = fval1+fval2                                              ADIO3717
        resg = resg+wg(j)*fsum                                          ADIO3718
        resk = resk+wgk(jtw)*fsum                                       ADIO3719
        resabs = resabs+wgk(jtw)*(dabs(fval1)+dabs(fval2))              ADIO3720
   10 continue                                                          ADIO3721
      do 15 j = 1,8                                                     ADIO3722
        jtwm1 = j*2-1                                                   ADIO3723
        absc = hlgth*xgk(jtwm1)                                         ADIO3724
        fval1 = f(centr-absc)                                           ADIO3725
        fval2 = f(centr+absc)                                           ADIO3726
        fv1(jtwm1) = fval1                                              ADIO3727
        fv2(jtwm1) = fval2                                              ADIO3728
        fsum = fval1+fval2                                              ADIO3729
        resk = resk+wgk(jtwm1)*fsum                                     ADIO3730
        resabs = resabs+wgk(jtwm1)*(dabs(fval1)+dabs(fval2))            ADIO3731
   15 continue                                                          ADIO3732
      reskh = resk*0.5d+00                                              ADIO3733
      resasc = wgk(16)*dabs(fc-reskh)                                   ADIO3734
      do 20 j=1,15                                                      ADIO3735
        resasc = resasc+wgk(j)*(dabs(fv1(j)-reskh)+dabs(fv2(j)-reskh))  ADIO3736
   20 continue                                                          ADIO3737
      result = resk*hlgth                                               ADIO3738
      resabs = resabs*dhlgth                                            ADIO3739
      resasc = resasc*dhlgth                                            ADIO3740
      abserr = dabs((resk-resg)*hlgth)                                  ADIO3741
      if(resasc.ne.0.0d+00.and.abserr.ne.0.0d+00)                       ADIO3742
     *  abserr = resasc*dmin1(0.1d+01,(0.2d+03*abserr/resasc)**1.5d+00) ADIO3743
      if(resabs.gt.uflow/(0.5d+02*epmach)) abserr = dmax1               ADIO3744
     *  ((epmach*0.5d+02)*resabs,abserr)                                ADIO3745
      return                                                            ADIO3746
      end                                                               ADIO3747
      subroutine dqk41(f,a,b,result,abserr,resabs,resasc)               ADIO3748
c***begin prologue  dqk41                                               ADIO3749
c***date written   800101   (yymmdd)                                    ADIO3750
c***revision date  830518   (yymmdd)                                    ADIO3751
c***category no.  h2a1a2                                                ADIO3752
c***keywords  41-point gauss-kronrod rules                              ADIO3753
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO3754
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO3755
c***purpose  to compute i = integral of f over (a,b), with error        ADIO3756
c                           estimate                                    ADIO3757
c                       j = integral of abs(f) over (a,b)               ADIO3758
c***description                                                         ADIO3759
c                                                                       ADIO3760
c           integration rules                                           ADIO3761
c           standard fortran subroutine                                 ADIO3762
c           double precision version                                    ADIO3763
c                                                                       ADIO3764
c           parameters                                                  ADIO3765
c            on entry                                                   ADIO3766
c              f      - double precision                                ADIO3767
c                       function subprogram defining the integrand      ADIO3768
c                       function f(x). the actual name for f needs to beADIO3769
c                       declared e x t e r n a l in the calling program.ADIO3770
c                                                                       ADIO3771
c              a      - double precision                                ADIO3772
c                       lower limit of integration                      ADIO3773
c                                                                       ADIO3774
c              b      - double precision                                ADIO3775
c                       upper limit of integration                      ADIO3776
c                                                                       ADIO3777
c            on return                                                  ADIO3778
c              result - double precision                                ADIO3779
c                       approximation to the integral i                 ADIO3780
c                       result is computed by applying the 41-point     ADIO3781
c                       gauss-kronrod rule (resk) obtained by optimal   ADIO3782
c                       addition of abscissae to the 20-point gauss     ADIO3783
c                       rule (resg).                                    ADIO3784
c                                                                       ADIO3785
c              abserr - double precision                                ADIO3786
c                       estimate of the modulus of the absolute error,  ADIO3787
c                       which should not exceed abs(i-result)           ADIO3788
c                                                                       ADIO3789
c              resabs - double precision                                ADIO3790
c                       approximation to the integral j                 ADIO3791
c                                                                       ADIO3792
c              resasc - double precision                                ADIO3793
c                       approximation to the integal of abs(f-i/(b-a))  ADIO3794
c                       over (a,b)                                      ADIO3795
c                                                                       ADIO3796
c***references  (none)                                                  ADIO3797
c***routines called  dlamch                                             ADIO3798
c***end prologue  dqk41                                                 ADIO3799
c                                                                       ADIO3800
      double precision a,absc,abserr,b,centr,dabs,dhlgth,dmax1,dmin1,   ADIO3801
     *  dlamch,epmach,f,fc,fsum,fval1,fval2,fv1,fv2,hlgth,resabs,resasc,ADIO3802
     *  resg,resk,reskh,result,uflow,wg,wgk,xgk                         ADIO3803
      integer j,jtw,jtwm1                                               ADIO3804
      external f                                                        ADIO3805
c                                                                       ADIO3806
      dimension fv1(20),fv2(20),xgk(21),wgk(21),wg(10)                  ADIO3807
c                                                                       ADIO3808
c           the abscissae and weights are given for the interval (-1,1).ADIO3809
c           because of symmetry only the positive abscissae and their   ADIO3810
c           corresponding weights are given.                            ADIO3811
c                                                                       ADIO3812
c           xgk    - abscissae of the 41-point gauss-kronrod rule       ADIO3813
c                    xgk(2), xgk(4), ...  abscissae of the 20-point     ADIO3814
c                    gauss rule                                         ADIO3815
c                    xgk(1), xgk(3), ...  abscissae which are optimally ADIO3816
c                    added to the 20-point gauss rule                   ADIO3817
c                                                                       ADIO3818
c           wgk    - weights of the 41-point gauss-kronrod rule         ADIO3819
c                                                                       ADIO3820
c           wg     - weights of the 20-point gauss rule                 ADIO3821
c                                                                       ADIO3822
c                                                                       ADIO3823
c gauss quadrature weights and kronron quadrature abscissae and weights ADIO3824
c as evaluated with 80 decimal digit arithmetic by l. w. fullerton,     ADIO3825
c bell labs, nov. 1981.                                                 ADIO3826
c                                                                       ADIO3827
      data wg  (  1) / 0.0176140071 3915211831 1861962351 853 d0 /      ADIO3828
      data wg  (  2) / 0.0406014298 0038694133 1039952274 932 d0 /      ADIO3829
      data wg  (  3) / 0.0626720483 3410906356 9506535187 042 d0 /      ADIO3830
      data wg  (  4) / 0.0832767415 7670474872 4758143222 046 d0 /      ADIO3831
      data wg  (  5) / 0.1019301198 1724043503 6750135480 350 d0 /      ADIO3832
      data wg  (  6) / 0.1181945319 6151841731 2377377711 382 d0 /      ADIO3833
      data wg  (  7) / 0.1316886384 4917662689 8494499748 163 d0 /      ADIO3834
      data wg  (  8) / 0.1420961093 1838205132 9298325067 165 d0 /      ADIO3835
      data wg  (  9) / 0.1491729864 7260374678 7828737001 969 d0 /      ADIO3836
      data wg  ( 10) / 0.1527533871 3072585069 8084331955 098 d0 /      ADIO3837
c                                                                       ADIO3838
      data xgk (  1) / 0.9988590315 8827766383 8315576545 863 d0 /      ADIO3839
      data xgk (  2) / 0.9931285991 8509492478 6122388471 320 d0 /      ADIO3840
      data xgk (  3) / 0.9815078774 5025025919 3342994720 217 d0 /      ADIO3841
      data xgk (  4) / 0.9639719272 7791379126 7666131197 277 d0 /      ADIO3842
      data xgk (  5) / 0.9408226338 3175475351 9982722212 443 d0 /      ADIO3843
      data xgk (  6) / 0.9122344282 5132590586 7752441203 298 d0 /      ADIO3844
      data xgk (  7) / 0.8782768112 5228197607 7442995113 078 d0 /      ADIO3845
      data xgk (  8) / 0.8391169718 2221882339 4529061701 521 d0 /      ADIO3846
      data xgk (  9) / 0.7950414288 3755119835 0638833272 788 d0 /      ADIO3847
      data xgk ( 10) / 0.7463319064 6015079261 4305070355 642 d0 /      ADIO3848
      data xgk ( 11) / 0.6932376563 3475138480 5490711845 932 d0 /      ADIO3849
      data xgk ( 12) / 0.6360536807 2651502545 2836696226 286 d0 /      ADIO3850
      data xgk ( 13) / 0.5751404468 1971031534 2946036586 425 d0 /      ADIO3851
      data xgk ( 14) / 0.5108670019 5082709800 4364050955 251 d0 /      ADIO3852
      data xgk ( 15) / 0.4435931752 3872510319 9992213492 640 d0 /      ADIO3853
      data xgk ( 16) / 0.3737060887 1541956067 2548177024 927 d0 /      ADIO3854
      data xgk ( 17) / 0.3016278681 1491300432 0555356858 592 d0 /      ADIO3855
      data xgk ( 18) / 0.2277858511 4164507808 0496195368 575 d0 /      ADIO3856
      data xgk ( 19) / 0.1526054652 4092267550 5220241022 678 d0 /      ADIO3857
      data xgk ( 20) / 0.0765265211 3349733375 4640409398 838 d0 /      ADIO3858
      data xgk ( 21) / 0.0000000000 0000000000 0000000000 000 d0 /      ADIO3859
c                                                                       ADIO3860
      data wgk (  1) / 0.0030735837 1852053150 1218293246 031 d0 /      ADIO3861
      data wgk (  2) / 0.0086002698 5564294219 8661787950 102 d0 /      ADIO3862
      data wgk (  3) / 0.0146261692 5697125298 3787960308 868 d0 /      ADIO3863
      data wgk (  4) / 0.0203883734 6126652359 8010231432 755 d0 /      ADIO3864
      data wgk (  5) / 0.0258821336 0495115883 4505067096 153 d0 /      ADIO3865
      data wgk (  6) / 0.0312873067 7703279895 8543119323 801 d0 /      ADIO3866
      data wgk (  7) / 0.0366001697 5820079803 0557240707 211 d0 /      ADIO3867
      data wgk (  8) / 0.0416688733 2797368626 3788305936 895 d0 /      ADIO3868
      data wgk (  9) / 0.0464348218 6749767472 0231880926 108 d0 /      ADIO3869
      data wgk ( 10) / 0.0509445739 2372869193 2707670050 345 d0 /      ADIO3870
      data wgk ( 11) / 0.0551951053 4828599474 4832372419 777 d0 /      ADIO3871
      data wgk ( 12) / 0.0591114008 8063957237 4967220648 594 d0 /      ADIO3872
      data wgk ( 13) / 0.0626532375 5478116802 5870122174 255 d0 /      ADIO3873
      data wgk ( 14) / 0.0658345971 3361842211 1563556969 398 d0 /      ADIO3874
      data wgk ( 15) / 0.0686486729 2852161934 5623411885 368 d0 /      ADIO3875
      data wgk ( 16) / 0.0710544235 5344406830 5790361723 210 d0 /      ADIO3876
      data wgk ( 17) / 0.0730306903 3278666749 5189417658 913 d0 /      ADIO3877
      data wgk ( 18) / 0.0745828754 0049918898 6581418362 488 d0 /      ADIO3878
      data wgk ( 19) / 0.0757044976 8455667465 9542775376 617 d0 /      ADIO3879
      data wgk ( 20) / 0.0763778676 7208073670 5502835038 061 d0 /      ADIO3880
      data wgk ( 21) / 0.0766007119 1799965644 5049901530 102 d0 /      ADIO3881
c                                                                       ADIO3882
c                                                                       ADIO3883
c           list of major variables                                     ADIO3884
c           -----------------------                                     ADIO3885
c                                                                       ADIO3886
c           centr  - mid point of the interval                          ADIO3887
c           hlgth  - half-length of the interval                        ADIO3888
c           absc   - abscissa                                           ADIO3889
c           fval*  - function value                                     ADIO3890
c           resg   - result of the 20-point gauss formula               ADIO3891
c           resk   - result of the 41-point kronrod formula             ADIO3892
c           reskh  - approximation to mean value of f over (a,b), i.e.  ADIO3893
c                    to i/(b-a)                                         ADIO3894
c                                                                       ADIO3895
c           machine dependent constants                                 ADIO3896
c           ---------------------------                                 ADIO3897
c                                                                       ADIO3898
c           epmach is the largest relative spacing.                     ADIO3899
c           uflow is the smallest positive magnitude.                   ADIO3900
c                                                                       ADIO3901
c***first executable statement  dqk41                                   ADIO3902
      epmach = dlamch('P')                                              ADIO3903
      uflow = dlamch('U')                                               ADIO3904
c                                                                       ADIO3905
      centr = 0.5d+00*(a+b)                                             ADIO3906
      hlgth = 0.5d+00*(b-a)                                             ADIO3907
      dhlgth = dabs(hlgth)                                              ADIO3908
c                                                                       ADIO3909
c           compute the 41-point gauss-kronrod approximation to         ADIO3910
c           the integral, and estimate the absolute error.              ADIO3911
c                                                                       ADIO3912
      resg = 0.0d+00                                                    ADIO3913
      fc = f(centr)                                                     ADIO3914
      resk = wgk(21)*fc                                                 ADIO3915
      resabs = dabs(resk)                                               ADIO3916
      do 10 j=1,10                                                      ADIO3917
        jtw = j*2                                                       ADIO3918
        absc = hlgth*xgk(jtw)                                           ADIO3919
        fval1 = f(centr-absc)                                           ADIO3920
        fval2 = f(centr+absc)                                           ADIO3921
        fv1(jtw) = fval1                                                ADIO3922
        fv2(jtw) = fval2                                                ADIO3923
        fsum = fval1+fval2                                              ADIO3924
        resg = resg+wg(j)*fsum                                          ADIO3925
        resk = resk+wgk(jtw)*fsum                                       ADIO3926
        resabs = resabs+wgk(jtw)*(dabs(fval1)+dabs(fval2))              ADIO3927
   10 continue                                                          ADIO3928
      do 15 j = 1,10                                                    ADIO3929
        jtwm1 = j*2-1                                                   ADIO3930
        absc = hlgth*xgk(jtwm1)                                         ADIO3931
        fval1 = f(centr-absc)                                           ADIO3932
        fval2 = f(centr+absc)                                           ADIO3933
        fv1(jtwm1) = fval1                                              ADIO3934
        fv2(jtwm1) = fval2                                              ADIO3935
        fsum = fval1+fval2                                              ADIO3936
        resk = resk+wgk(jtwm1)*fsum                                     ADIO3937
        resabs = resabs+wgk(jtwm1)*(dabs(fval1)+dabs(fval2))            ADIO3938
   15 continue                                                          ADIO3939
      reskh = resk*0.5d+00                                              ADIO3940
      resasc = wgk(21)*dabs(fc-reskh)                                   ADIO3941
      do 20 j=1,20                                                      ADIO3942
        resasc = resasc+wgk(j)*(dabs(fv1(j)-reskh)+dabs(fv2(j)-reskh))  ADIO3943
   20 continue                                                          ADIO3944
      result = resk*hlgth                                               ADIO3945
      resabs = resabs*dhlgth                                            ADIO3946
      resasc = resasc*dhlgth                                            ADIO3947
      abserr = dabs((resk-resg)*hlgth)                                  ADIO3948
      if(resasc.ne.0.0d+00.and.abserr.ne.0.d+00)                        ADIO3949
     *  abserr = resasc*dmin1(0.1d+01,(0.2d+03*abserr/resasc)**1.5d+00) ADIO3950
      if(resabs.gt.uflow/(0.5d+02*epmach)) abserr = dmax1               ADIO3951
     *  ((epmach*0.5d+02)*resabs,abserr)                                ADIO3952
      return                                                            ADIO3953
      end                                                               ADIO3954
      subroutine dqk51(f,a,b,result,abserr,resabs,resasc)               ADIO3955
c***begin prologue  dqk51                                               ADIO3956
c***date written   800101   (yymmdd)                                    ADIO3957
c***revision date  830518   (yymmdd)                                    ADIO3958
c***category no.  h2a1a2                                                ADIO3959
c***keywords  51-point gauss-kronrod rules                              ADIO3960
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO3961
c           de doncker,elise,appl. math & progr. div. - k.u.leuven      ADIO3962
c***purpose  to compute i = integral of f over (a,b) with error         ADIO3963
c                           estimate                                    ADIO3964
c                       j = integral of abs(f) over (a,b)               ADIO3965
c***description                                                         ADIO3966
c                                                                       ADIO3967
c           integration rules                                           ADIO3968
c           standard fortran subroutine                                 ADIO3969
c           double precision version                                    ADIO3970
c                                                                       ADIO3971
c           parameters                                                  ADIO3972
c            on entry                                                   ADIO3973
c              f      - double precision                                ADIO3974
c                       function subroutine defining the integrand      ADIO3975
c                       function f(x). the actual name for f needs to beADIO3976
c                       declared e x t e r n a l in the calling program.ADIO3977
c                                                                       ADIO3978
c              a      - double precision                                ADIO3979
c                       lower limit of integration                      ADIO3980
c                                                                       ADIO3981
c              b      - double precision                                ADIO3982
c                       upper limit of integration                      ADIO3983
c                                                                       ADIO3984
c            on return                                                  ADIO3985
c              result - double precision                                ADIO3986
c                       approximation to the integral i                 ADIO3987
c                       result is computed by applying the 51-point     ADIO3988
c                       kronrod rule (resk) obtained by optimal additionADIO3989
c                       of abscissae to the 25-point gauss rule (resg). ADIO3990
c                                                                       ADIO3991
c              abserr - double precision                                ADIO3992
c                       estimate of the modulus of the absolute error,  ADIO3993
c                       which should not exceed abs(i-result)           ADIO3994
c                                                                       ADIO3995
c              resabs - double precision                                ADIO3996
c                       approximation to the integral j                 ADIO3997
c                                                                       ADIO3998
c              resasc - double precision                                ADIO3999
c                       approximation to the integral of abs(f-i/(b-a)) ADIO4000
c                       over (a,b)                                      ADIO4001
c                                                                       ADIO4002
c***references  (none)                                                  ADIO4003
c***routines called  dlamch                                             ADIO4004
c***end prologue  dqk51                                                 ADIO4005
c                                                                       ADIO4006
      double precision a,absc,abserr,b,centr,dabs,dhlgth,dmax1,dmin1,   ADIO4007
     *  dlamch,epmach,f,fc,fsum,fval1,fval2,fv1,fv2,hlgth,resabs,resasc,ADIO4008
     *  resg,resk,reskh,result,uflow,wg,wgk,xgk                         ADIO4009
      integer j,jtw,jtwm1                                               ADIO4010
      external f                                                        ADIO4011
c                                                                       ADIO4012
      dimension fv1(25),fv2(25),xgk(26),wgk(26),wg(13)                  ADIO4013
c                                                                       ADIO4014
c           the abscissae and weights are given for the interval (-1,1).ADIO4015
c           because of symmetry only the positive abscissae and their   ADIO4016
c           corresponding weights are given.                            ADIO4017
c                                                                       ADIO4018
c           xgk    - abscissae of the 51-point kronrod rule             ADIO4019
c                    xgk(2), xgk(4), ...  abscissae of the 25-point     ADIO4020
c                    gauss rule                                         ADIO4021
c                    xgk(1), xgk(3), ...  abscissae which are optimally ADIO4022
c                    added to the 25-point gauss rule                   ADIO4023
c                                                                       ADIO4024
c           wgk    - weights of the 51-point kronrod rule               ADIO4025
c                                                                       ADIO4026
c           wg     - weights of the 25-point gauss rule                 ADIO4027
c                                                                       ADIO4028
c                                                                       ADIO4029
c gauss quadrature weights and kronron quadrature abscissae and weights ADIO4030
c as evaluated with 80 decimal digit arithmetic by l. w. fullerton,     ADIO4031
c bell labs, nov. 1981.                                                 ADIO4032
c                                                                       ADIO4033
      data wg  (  1) / 0.0113937985 0102628794 7902964113 235 d0 /      ADIO4034
      data wg  (  2) / 0.0263549866 1503213726 1901815295 299 d0 /      ADIO4035
      data wg  (  3) / 0.0409391567 0130631265 5623487711 646 d0 /      ADIO4036
      data wg  (  4) / 0.0549046959 7583519192 5936891540 473 d0 /      ADIO4037
      data wg  (  5) / 0.0680383338 1235691720 7187185656 708 d0 /      ADIO4038
      data wg  (  6) / 0.0801407003 3500101801 3234959669 111 d0 /      ADIO4039
      data wg  (  7) / 0.0910282619 8296364981 1497220702 892 d0 /      ADIO4040
      data wg  (  8) / 0.1005359490 6705064420 2206890392 686 d0 /      ADIO4041
      data wg  (  9) / 0.1085196244 7426365311 6093957050 117 d0 /      ADIO4042
      data wg  ( 10) / 0.1148582591 4571164833 9325545869 556 d0 /      ADIO4043
      data wg  ( 11) / 0.1194557635 3578477222 8178126512 901 d0 /      ADIO4044
      data wg  ( 12) / 0.1222424429 9031004168 8959518945 852 d0 /      ADIO4045
      data wg  ( 13) / 0.1231760537 2671545120 3902873079 050 d0 /      ADIO4046
c                                                                       ADIO4047
      data xgk (  1) / 0.9992621049 9260983419 3457486540 341 d0 /      ADIO4048
      data xgk (  2) / 0.9955569697 9049809790 8784946893 902 d0 /      ADIO4049
      data xgk (  3) / 0.9880357945 3407724763 7331014577 406 d0 /      ADIO4050
      data xgk (  4) / 0.9766639214 5951751149 8315386479 594 d0 /      ADIO4051
      data xgk (  5) / 0.9616149864 2584251241 8130033660 167 d0 /      ADIO4052
      data xgk (  6) / 0.9429745712 2897433941 4011169658 471 d0 /      ADIO4053
      data xgk (  7) / 0.9207471152 8170156174 6346084546 331 d0 /      ADIO4054
      data xgk (  8) / 0.8949919978 7827536885 1042006782 805 d0 /      ADIO4055
      data xgk (  9) / 0.8658470652 9327559544 8996969588 340 d0 /      ADIO4056
      data xgk ( 10) / 0.8334426287 6083400142 1021108693 570 d0 /      ADIO4057
      data xgk ( 11) / 0.7978737979 9850005941 0410904994 307 d0 /      ADIO4058
      data xgk ( 12) / 0.7592592630 3735763057 7282865204 361 d0 /      ADIO4059
      data xgk ( 13) / 0.7177664068 1308438818 6654079773 298 d0 /      ADIO4060
      data xgk ( 14) / 0.6735663684 7346836448 5120633247 622 d0 /      ADIO4061
      data xgk ( 15) / 0.6268100990 1031741278 8122681624 518 d0 /      ADIO4062
      data xgk ( 16) / 0.5776629302 4122296772 3689841612 654 d0 /      ADIO4063
      data xgk ( 17) / 0.5263252843 3471918259 9623778158 010 d0 /      ADIO4064
      data xgk ( 18) / 0.4730027314 4571496052 2182115009 192 d0 /      ADIO4065
      data xgk ( 19) / 0.4178853821 9303774885 1814394594 572 d0 /      ADIO4066
      data xgk ( 20) / 0.3611723058 0938783773 5821730127 641 d0 /      ADIO4067
      data xgk ( 21) / 0.3030895389 3110783016 7478909980 339 d0 /      ADIO4068
      data xgk ( 22) / 0.2438668837 2098843204 5190362797 452 d0 /      ADIO4069
      data xgk ( 23) / 0.1837189394 2104889201 5969888759 528 d0 /      ADIO4070
      data xgk ( 24) / 0.1228646926 1071039638 7359818808 037 d0 /      ADIO4071
      data xgk ( 25) / 0.0615444830 0568507888 6546392366 797 d0 /      ADIO4072
      data xgk ( 26) / 0.0000000000 0000000000 0000000000 000 d0 /      ADIO4073
c                                                                       ADIO4074
      data wgk (  1) / 0.0019873838 9233031592 6507851882 843 d0 /      ADIO4075
      data wgk (  2) / 0.0055619321 3535671375 8040236901 066 d0 /      ADIO4076
      data wgk (  3) / 0.0094739733 8617415160 7207710523 655 d0 /      ADIO4077
      data wgk (  4) / 0.0132362291 9557167481 3656405846 976 d0 /      ADIO4078
      data wgk (  5) / 0.0168478177 0912829823 1516667536 336 d0 /      ADIO4079
      data wgk (  6) / 0.0204353711 4588283545 6568292235 939 d0 /      ADIO4080
      data wgk (  7) / 0.0240099456 0695321622 0092489164 881 d0 /      ADIO4081
      data wgk (  8) / 0.0274753175 8785173780 2948455517 811 d0 /      ADIO4082
      data wgk (  9) / 0.0307923001 6738748889 1109020215 229 d0 /      ADIO4083
      data wgk ( 10) / 0.0340021302 7432933783 6748795229 551 d0 /      ADIO4084
      data wgk ( 11) / 0.0371162714 8341554356 0330625367 620 d0 /      ADIO4085
      data wgk ( 12) / 0.0400838255 0403238207 4839284467 076 d0 /      ADIO4086
      data wgk ( 13) / 0.0428728450 2017004947 6895792439 495 d0 /      ADIO4087
      data wgk ( 14) / 0.0455029130 4992178890 9870584752 660 d0 /      ADIO4088
      data wgk ( 15) / 0.0479825371 3883671390 6392255756 915 d0 /      ADIO4089
      data wgk ( 16) / 0.0502776790 8071567196 3325259433 440 d0 /      ADIO4090
      data wgk ( 17) / 0.0523628858 0640747586 4366712137 873 d0 /      ADIO4091
      data wgk ( 18) / 0.0542511298 8854549014 4543370459 876 d0 /      ADIO4092
      data wgk ( 19) / 0.0559508112 2041231730 8240686382 747 d0 /      ADIO4093
      data wgk ( 20) / 0.0574371163 6156783285 3582693939 506 d0 /      ADIO4094
      data wgk ( 21) / 0.0586896800 2239420796 1974175856 788 d0 /      ADIO4095
      data wgk ( 22) / 0.0597203403 2417405997 9099291932 562 d0 /      ADIO4096
      data wgk ( 23) / 0.0605394553 7604586294 5360267517 565 d0 /      ADIO4097
      data wgk ( 24) / 0.0611285097 1705304830 5859030416 293 d0 /      ADIO4098
      data wgk ( 25) / 0.0614711898 7142531666 1544131965 264 d0 /      ADIO4099
c       note: wgk (26) was calculated from the values of wgk(1..25)     ADIO4100
      data wgk ( 26) / 0.0615808180 6783293507 8759824240 066 d0 /      ADIO4101
c                                                                       ADIO4102
c                                                                       ADIO4103
c           list of major variables                                     ADIO4104
c           -----------------------                                     ADIO4105
c                                                                       ADIO4106
c           centr  - mid point of the interval                          ADIO4107
c           hlgth  - half-length of the interval                        ADIO4108
c           absc   - abscissa                                           ADIO4109
c           fval*  - function value                                     ADIO4110
c           resg   - result of the 25-point gauss formula               ADIO4111
c           resk   - result of the 51-point kronrod formula             ADIO4112
c           reskh  - approximation to the mean value of f over (a,b),   ADIO4113
c                    i.e. to i/(b-a)                                    ADIO4114
c                                                                       ADIO4115
c           machine dependent constants                                 ADIO4116
c           ---------------------------                                 ADIO4117
c                                                                       ADIO4118
c           epmach is the largest relative spacing.                     ADIO4119
c           uflow is the smallest positive magnitude.                   ADIO4120
c                                                                       ADIO4121
c***first executable statement  dqk51                                   ADIO4122
      epmach = dlamch('P')                                              ADIO4123
      uflow = dlamch('U')                                               ADIO4124
c                                                                       ADIO4125
      centr = 0.5d+00*(a+b)                                             ADIO4126
      hlgth = 0.5d+00*(b-a)                                             ADIO4127
      dhlgth = dabs(hlgth)                                              ADIO4128
c                                                                       ADIO4129
c           compute the 51-point kronrod approximation to               ADIO4130
c           the integral, and estimate the absolute error.              ADIO4131
c                                                                       ADIO4132
      fc = f(centr)                                                     ADIO4133
      resg = wg(13)*fc                                                  ADIO4134
      resk = wgk(26)*fc                                                 ADIO4135
      resabs = dabs(resk)                                               ADIO4136
      do 10 j=1,12                                                      ADIO4137
        jtw = j*2                                                       ADIO4138
        absc = hlgth*xgk(jtw)                                           ADIO4139
        fval1 = f(centr-absc)                                           ADIO4140
        fval2 = f(centr+absc)                                           ADIO4141
        fv1(jtw) = fval1                                                ADIO4142
        fv2(jtw) = fval2                                                ADIO4143
        fsum = fval1+fval2                                              ADIO4144
        resg = resg+wg(j)*fsum                                          ADIO4145
        resk = resk+wgk(jtw)*fsum                                       ADIO4146
        resabs = resabs+wgk(jtw)*(dabs(fval1)+dabs(fval2))              ADIO4147
   10 continue                                                          ADIO4148
      do 15 j = 1,13                                                    ADIO4149
        jtwm1 = j*2-1                                                   ADIO4150
        absc = hlgth*xgk(jtwm1)                                         ADIO4151
        fval1 = f(centr-absc)                                           ADIO4152
        fval2 = f(centr+absc)                                           ADIO4153
        fv1(jtwm1) = fval1                                              ADIO4154
        fv2(jtwm1) = fval2                                              ADIO4155
        fsum = fval1+fval2                                              ADIO4156
        resk = resk+wgk(jtwm1)*fsum                                     ADIO4157
        resabs = resabs+wgk(jtwm1)*(dabs(fval1)+dabs(fval2))            ADIO4158
   15 continue                                                          ADIO4159
      reskh = resk*0.5d+00                                              ADIO4160
      resasc = wgk(26)*dabs(fc-reskh)                                   ADIO4161
      do 20 j=1,25                                                      ADIO4162
        resasc = resasc+wgk(j)*(dabs(fv1(j)-reskh)+dabs(fv2(j)-reskh))  ADIO4163
   20 continue                                                          ADIO4164
      result = resk*hlgth                                               ADIO4165
      resabs = resabs*dhlgth                                            ADIO4166
      resasc = resasc*dhlgth                                            ADIO4167
      abserr = dabs((resk-resg)*hlgth)                                  ADIO4168
      if(resasc.ne.0.0d+00.and.abserr.ne.0.0d+00)                       ADIO4169
     *  abserr = resasc*dmin1(0.1d+01,(0.2d+03*abserr/resasc)**1.5d+00) ADIO4170
      if(resabs.gt.uflow/(0.5d+02*epmach)) abserr = dmax1               ADIO4171
     *  ((epmach*0.5d+02)*resabs,abserr)                                ADIO4172
      return                                                            ADIO4173
      end                                                               ADIO4174
      subroutine dqk61(f,a,b,result,abserr,resabs,resasc)               ADIO4175
c***begin prologue  dqk61                                               ADIO4176
c***date written   800101   (yymmdd)                                    ADIO4177
c***revision date  830518   (yymmdd)                                    ADIO4178
c***category no.  h2a1a2                                                ADIO4179
c***keywords  61-point gauss-kronrod rules                              ADIO4180
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO4181
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO4182
c***purpose  to compute i = integral of f over (a,b) with error         ADIO4183
c                           estimate                                    ADIO4184
c                       j = integral of dabs(f) over (a,b)              ADIO4185
c***description                                                         ADIO4186
c                                                                       ADIO4187
c        integration rule                                               ADIO4188
c        standard fortran subroutine                                    ADIO4189
c        double precision version                                       ADIO4190
c                                                                       ADIO4191
c                                                                       ADIO4192
c        parameters                                                     ADIO4193
c         on entry                                                      ADIO4194
c           f      - double precision                                   ADIO4195
c                    function subprogram defining the integrand         ADIO4196
c                    function f(x). the actual name for f needs to be   ADIO4197
c                    declared e x t e r n a l in the calling program.   ADIO4198
c                                                                       ADIO4199
c           a      - double precision                                   ADIO4200
c                    lower limit of integration                         ADIO4201
c                                                                       ADIO4202
c           b      - double precision                                   ADIO4203
c                    upper limit of integration                         ADIO4204
c                                                                       ADIO4205
c         on return                                                     ADIO4206
c           result - double precision                                   ADIO4207
c                    approximation to the integral i                    ADIO4208
c                    result is computed by applying the 61-point        ADIO4209
c                    kronrod rule (resk) obtained by optimal addition ofADIO4210
c                    abscissae to the 30-point gauss rule (resg).       ADIO4211
c                                                                       ADIO4212
c           abserr - double precision                                   ADIO4213
c                    estimate of the modulus of the absolute error,     ADIO4214
c                    which should equal or exceed dabs(i-result)        ADIO4215
c                                                                       ADIO4216
c           resabs - double precision                                   ADIO4217
c                    approximation to the integral j                    ADIO4218
c                                                                       ADIO4219
c           resasc - double precision                                   ADIO4220
c                    approximation to the integral of dabs(f-i/(b-a))   ADIO4221
c                                                                       ADIO4222
c                                                                       ADIO4223
c***references  (none)                                                  ADIO4224
c***routines called  dlamch                                             ADIO4225
c***end prologue  dqk61                                                 ADIO4226
c                                                                       ADIO4227
      double precision a,dabsc,abserr,b,centr,dabs,dhlgth,dmax1,dmin1,  ADIO4228
     *  dlamch,epmach,f,fc,fsum,fval1,fval2,fv1,fv2,hlgth,resabs,resasc,ADIO4229
     *  resg,resk,reskh,result,uflow,wg,wgk,xgk                         ADIO4230
      integer j,jtw,jtwm1                                               ADIO4231
      external f                                                        ADIO4232
c                                                                       ADIO4233
      dimension fv1(30),fv2(30),xgk(31),wgk(31),wg(15)                  ADIO4234
c                                                                       ADIO4235
c           the abscissae and weights are given for the                 ADIO4236
c           interval (-1,1). because of symmetry only the positive      ADIO4237
c           abscissae and their corresponding weights are given.        ADIO4238
c                                                                       ADIO4239
c           xgk   - abscissae of the 61-point kronrod rule              ADIO4240
c                   xgk(2), xgk(4)  ... abscissae of the 30-point       ADIO4241
c                   gauss rule                                          ADIO4242
c                   xgk(1), xgk(3)  ... optimally added abscissae       ADIO4243
c                   to the 30-point gauss rule                          ADIO4244
c                                                                       ADIO4245
c           wgk   - weights of the 61-point kronrod rule                ADIO4246
c                                                                       ADIO4247
c           wg    - weigths of the 30-point gauss rule                  ADIO4248
c                                                                       ADIO4249
c                                                                       ADIO4250
c gauss quadrature weights and kronron quadrature abscissae and weights ADIO4251
c as evaluated with 80 decimal digit arithmetic by l. w. fullerton,     ADIO4252
c bell labs, nov. 1981.                                                 ADIO4253
c                                                                       ADIO4254
      data wg  (  1) / 0.0079681924 9616660561 5465883474 674 d0 /      ADIO4255
      data wg  (  2) / 0.0184664683 1109095914 2302131912 047 d0 /      ADIO4256
      data wg  (  3) / 0.0287847078 8332336934 9719179611 292 d0 /      ADIO4257
      data wg  (  4) / 0.0387991925 6962704959 6801936446 348 d0 /      ADIO4258
      data wg  (  5) / 0.0484026728 3059405290 2938140422 808 d0 /      ADIO4259
      data wg  (  6) / 0.0574931562 1761906648 1721689402 056 d0 /      ADIO4260
      data wg  (  7) / 0.0659742298 8218049512 8128515115 962 d0 /      ADIO4261
      data wg  (  8) / 0.0737559747 3770520626 8243850022 191 d0 /      ADIO4262
      data wg  (  9) / 0.0807558952 2942021535 4694938460 530 d0 /      ADIO4263
      data wg  ( 10) / 0.0868997872 0108297980 2387530715 126 d0 /      ADIO4264
      data wg  ( 11) / 0.0921225222 3778612871 7632707087 619 d0 /      ADIO4265
      data wg  ( 12) / 0.0963687371 7464425963 9468626351 810 d0 /      ADIO4266
      data wg  ( 13) / 0.0995934205 8679526706 2780282103 569 d0 /      ADIO4267
      data wg  ( 14) / 0.1017623897 4840550459 6428952168 554 d0 /      ADIO4268
      data wg  ( 15) / 0.1028526528 9355884034 1285636705 415 d0 /      ADIO4269
c                                                                       ADIO4270
      data xgk (  1) / 0.9994844100 5049063757 1325895705 811 d0 /      ADIO4271
      data xgk (  2) / 0.9968934840 7464954027 1630050918 695 d0 /      ADIO4272
      data xgk (  3) / 0.9916309968 7040459485 8628366109 486 d0 /      ADIO4273
      data xgk (  4) / 0.9836681232 7974720997 0032581605 663 d0 /      ADIO4274
      data xgk (  5) / 0.9731163225 0112626837 4693868423 707 d0 /      ADIO4275
      data xgk (  6) / 0.9600218649 6830751221 6871025581 798 d0 /      ADIO4276
      data xgk (  7) / 0.9443744447 4855997941 5831324037 439 d0 /      ADIO4277
      data xgk (  8) / 0.9262000474 2927432587 9324277080 474 d0 /      ADIO4278
      data xgk (  9) / 0.9055733076 9990779854 6522558925 958 d0 /      ADIO4279
      data xgk ( 10) / 0.8825605357 9205268154 3116462530 226 d0 /      ADIO4280
      data xgk ( 11) / 0.8572052335 4606109895 8658510658 944 d0 /      ADIO4281
      data xgk ( 12) / 0.8295657623 8276839744 2898119732 502 d0 /      ADIO4282
      data xgk ( 13) / 0.7997278358 2183908301 3668942322 683 d0 /      ADIO4283
      data xgk ( 14) / 0.7677774321 0482619491 7977340974 503 d0 /      ADIO4284
      data xgk ( 15) / 0.7337900624 5322680472 6171131369 528 d0 /      ADIO4285
      data xgk ( 16) / 0.6978504947 9331579693 2292388026 640 d0 /      ADIO4286
      data xgk ( 17) / 0.6600610641 2662696137 0053668149 271 d0 /      ADIO4287
      data xgk ( 18) / 0.6205261829 8924286114 0477556431 189 d0 /      ADIO4288
      data xgk ( 19) / 0.5793452358 2636169175 6024932172 540 d0 /      ADIO4289
      data xgk ( 20) / 0.5366241481 4201989926 4169793311 073 d0 /      ADIO4290
      data xgk ( 21) / 0.4924804678 6177857499 3693061207 709 d0 /      ADIO4291
      data xgk ( 22) / 0.4470337695 3808917678 0609900322 854 d0 /      ADIO4292
      data xgk ( 23) / 0.4004012548 3039439253 5476211542 661 d0 /      ADIO4293
      data xgk ( 24) / 0.3527047255 3087811347 1037207089 374 d0 /      ADIO4294
      data xgk ( 25) / 0.3040732022 7362507737 2677107199 257 d0 /      ADIO4295
      data xgk ( 26) / 0.2546369261 6788984643 9805129817 805 d0 /      ADIO4296
      data xgk ( 27) / 0.2045251166 8230989143 8957671002 025 d0 /      ADIO4297
      data xgk ( 28) / 0.1538699136 0858354696 3794672743 256 d0 /      ADIO4298
      data xgk ( 29) / 0.1028069379 6673703014 7096751318 001 d0 /      ADIO4299
      data xgk ( 30) / 0.0514718425 5531769583 3025213166 723 d0 /      ADIO4300
      data xgk ( 31) / 0.0000000000 0000000000 0000000000 000 d0 /      ADIO4301
c                                                                       ADIO4302
      data wgk (  1) / 0.0013890136 9867700762 4551591226 760 d0 /      ADIO4303
      data wgk (  2) / 0.0038904611 2709988405 1267201844 516 d0 /      ADIO4304
      data wgk (  3) / 0.0066307039 1593129217 3319826369 750 d0 /      ADIO4305
      data wgk (  4) / 0.0092732796 5951776342 8441146892 024 d0 /      ADIO4306
      data wgk (  5) / 0.0118230152 5349634174 2232898853 251 d0 /      ADIO4307
      data wgk (  6) / 0.0143697295 0704580481 2451432443 580 d0 /      ADIO4308
      data wgk (  7) / 0.0169208891 8905327262 7572289420 322 d0 /      ADIO4309
      data wgk (  8) / 0.0194141411 9394238117 3408951050 128 d0 /      ADIO4310
      data wgk (  9) / 0.0218280358 2160919229 7167485738 339 d0 /      ADIO4311
      data wgk ( 10) / 0.0241911620 7808060136 5686370725 232 d0 /      ADIO4312
      data wgk ( 11) / 0.0265099548 8233310161 0601709335 075 d0 /      ADIO4313
      data wgk ( 12) / 0.0287540487 6504129284 3978785354 334 d0 /      ADIO4314
      data wgk ( 13) / 0.0309072575 6238776247 2884252943 092 d0 /      ADIO4315
      data wgk ( 14) / 0.0329814470 5748372603 1814191016 854 d0 /      ADIO4316
      data wgk ( 15) / 0.0349793380 2806002413 7499670731 468 d0 /      ADIO4317
      data wgk ( 16) / 0.0368823646 5182122922 3911065617 136 d0 /      ADIO4318
      data wgk ( 17) / 0.0386789456 2472759295 0348651532 281 d0 /      ADIO4319
      data wgk ( 18) / 0.0403745389 5153595911 1995279752 468 d0 /      ADIO4320
      data wgk ( 19) / 0.0419698102 1516424614 7147541285 970 d0 /      ADIO4321
      data wgk ( 20) / 0.0434525397 0135606931 6831728117 073 d0 /      ADIO4322
      data wgk ( 21) / 0.0448148001 3316266319 2355551616 723 d0 /      ADIO4323
      data wgk ( 22) / 0.0460592382 7100698811 6271735559 374 d0 /      ADIO4324
      data wgk ( 23) / 0.0471855465 6929915394 5261478181 099 d0 /      ADIO4325
      data wgk ( 24) / 0.0481858617 5708712914 0779492298 305 d0 /      ADIO4326
      data wgk ( 25) / 0.0490554345 5502977888 7528165367 238 d0 /      ADIO4327
      data wgk ( 26) / 0.0497956834 2707420635 7811569379 942 d0 /      ADIO4328
      data wgk ( 27) / 0.0504059214 0278234684 0893085653 585 d0 /      ADIO4329
      data wgk ( 28) / 0.0508817958 9874960649 2297473049 805 d0 /      ADIO4330
      data wgk ( 29) / 0.0512215478 4925877217 0656282604 944 d0 /      ADIO4331
      data wgk ( 30) / 0.0514261285 3745902593 3862879215 781 d0 /      ADIO4332
      data wgk ( 31) / 0.0514947294 2945156755 8340433647 099 d0 /      ADIO4333
c                                                                       ADIO4334
c           list of major variables                                     ADIO4335
c           -----------------------                                     ADIO4336
c                                                                       ADIO4337
c           centr  - mid point of the interval                          ADIO4338
c           hlgth  - half-length of the interval                        ADIO4339
c           dabsc  - abscissa                                           ADIO4340
c           fval*  - function value                                     ADIO4341
c           resg   - result of the 30-point gauss rule                  ADIO4342
c           resk   - result of the 61-point kronrod rule                ADIO4343
c           reskh  - approximation to the mean value of f               ADIO4344
c                    over (a,b), i.e. to i/(b-a)                        ADIO4345
c                                                                       ADIO4346
c           machine dependent constants                                 ADIO4347
c           ---------------------------                                 ADIO4348
c                                                                       ADIO4349
c           epmach is the largest relative spacing.                     ADIO4350
c           uflow is the smallest positive magnitude.                   ADIO4351
c                                                                       ADIO4352
      epmach = dlamch('P')                                              ADIO4353
      uflow = dlamch('U')                                               ADIO4354
c                                                                       ADIO4355
      centr = 0.5d+00*(b+a)                                             ADIO4356
      hlgth = 0.5d+00*(b-a)                                             ADIO4357
      dhlgth = dabs(hlgth)                                              ADIO4358
c                                                                       ADIO4359
c           compute the 61-point kronrod approximation to the           ADIO4360
c           integral, and estimate the absolute error.                  ADIO4361
c                                                                       ADIO4362
c***first executable statement  dqk61                                   ADIO4363
      resg = 0.0d+00                                                    ADIO4364
      fc = f(centr)                                                     ADIO4365
      resk = wgk(31)*fc                                                 ADIO4366
      resabs = dabs(resk)                                               ADIO4367
      do 10 j=1,15                                                      ADIO4368
        jtw = j*2                                                       ADIO4369
        dabsc = hlgth*xgk(jtw)                                          ADIO4370
        fval1 = f(centr-dabsc)                                          ADIO4371
        fval2 = f(centr+dabsc)                                          ADIO4372
        fv1(jtw) = fval1                                                ADIO4373
        fv2(jtw) = fval2                                                ADIO4374
        fsum = fval1+fval2                                              ADIO4375
        resg = resg+wg(j)*fsum                                          ADIO4376
        resk = resk+wgk(jtw)*fsum                                       ADIO4377
        resabs = resabs+wgk(jtw)*(dabs(fval1)+dabs(fval2))              ADIO4378
   10 continue                                                          ADIO4379
      do 15 j=1,15                                                      ADIO4380
        jtwm1 = j*2-1                                                   ADIO4381
        dabsc = hlgth*xgk(jtwm1)                                        ADIO4382
        fval1 = f(centr-dabsc)                                          ADIO4383
        fval2 = f(centr+dabsc)                                          ADIO4384
        fv1(jtwm1) = fval1                                              ADIO4385
        fv2(jtwm1) = fval2                                              ADIO4386
        fsum = fval1+fval2                                              ADIO4387
        resk = resk+wgk(jtwm1)*fsum                                     ADIO4388
        resabs = resabs+wgk(jtwm1)*(dabs(fval1)+dabs(fval2))            ADIO4389
  15    continue                                                        ADIO4390
      reskh = resk*0.5d+00                                              ADIO4391
      resasc = wgk(31)*dabs(fc-reskh)                                   ADIO4392
      do 20 j=1,30                                                      ADIO4393
        resasc = resasc+wgk(j)*(dabs(fv1(j)-reskh)+dabs(fv2(j)-reskh))  ADIO4394
   20 continue                                                          ADIO4395
      result = resk*hlgth                                               ADIO4396
      resabs = resabs*dhlgth                                            ADIO4397
      resasc = resasc*dhlgth                                            ADIO4398
      abserr = dabs((resk-resg)*hlgth)                                  ADIO4399
      if(resasc.ne.0.0d+00.and.abserr.ne.0.0d+00)                       ADIO4400
     *  abserr = resasc*dmin1(0.1d+01,(0.2d+03*abserr/resasc)**1.5d+00) ADIO4401
      if(resabs.gt.uflow/(0.5d+02*epmach)) abserr = dmax1               ADIO4402
     *  ((epmach*0.5d+02)*resabs,abserr)                                ADIO4403
      return                                                            ADIO4404
      end                                                               ADIO4405
      subroutine dqpsrt(limit,last,maxerr,ermax,elist,iord,nrmax)       ADIO4406
c***begin prologue  dqpsrt                                              ADIO4407
c***refer to  dqage,dqagie,dqagpe,dqawse                                ADIO4408
c***routines called  (none)                                             ADIO4409
c***revision date  810101   (yymmdd)                                    ADIO4410
c***keywords  sequential sorting                                        ADIO4411
c***author  piessens,robert,appl. math. & progr. div. - k.u.leuven      ADIO4412
c           de doncker,elise,appl. math. & progr. div. - k.u.leuven     ADIO4413
c***purpose  this routine maintains the descending ordering in the      ADIO4414
c            list of the local error estimated resulting from the       ADIO4415
c            interval subdivision process. at each call two error       ADIO4416
c            estimates are inserted using the sequential search         ADIO4417
c            method, top-down for the largest error estimate and        ADIO4418
c            bottom-up for the smallest error estimate.                 ADIO4419
c***description                                                         ADIO4420
c                                                                       ADIO4421
c           ordering routine                                            ADIO4422
c           standard fortran subroutine                                 ADIO4423
c           double precision version                                    ADIO4424
c                                                                       ADIO4425
c           parameters (meaning at output)                              ADIO4426
c              limit  - integer                                         ADIO4427
c                       maximum number of error estimates the list      ADIO4428
c                       can contain                                     ADIO4429
c                                                                       ADIO4430
c              last   - integer                                         ADIO4431
c                       number of error estimates currently in the list ADIO4432
c                                                                       ADIO4433
c              maxerr - integer                                         ADIO4434
c                       maxerr points to the nrmax-th largest error     ADIO4435
c                       estimate currently in the list                  ADIO4436
c                                                                       ADIO4437
c              ermax  - double precision                                ADIO4438
c                       nrmax-th largest error estimate                 ADIO4439
c                       ermax = elist(maxerr)                           ADIO4440
c                                                                       ADIO4441
c              elist  - double precision                                ADIO4442
c                       vector of dimension last containing             ADIO4443
c                       the error estimates                             ADIO4444
c                                                                       ADIO4445
c              iord   - integer                                         ADIO4446
c                       vector of dimension last, the first k elements  ADIO4447
c                       of which contain pointers to the error          ADIO4448
c                       estimates, such that                            ADIO4449
c                       elist(iord(1)),...,  elist(iord(k))             ADIO4450
c                       form a decreasing sequence, with                ADIO4451
c                       k = last if last.le.(limit/2+2), and            ADIO4452
c                       k = limit+1-last otherwise                      ADIO4453
c                                                                       ADIO4454
c              nrmax  - integer                                         ADIO4455
c                       maxerr = iord(nrmax)                            ADIO4456
c                                                                       ADIO4457
c***end prologue  dqpsrt                                                ADIO4458
c                                                                       ADIO4459
      double precision elist,ermax,errmax,errmin                        ADIO4460
      integer i,ibeg,ido,iord,isucc,j,jbnd,jupbn,k,last,limit,maxerr,   ADIO4461
     *  nrmax                                                           ADIO4462
      dimension elist(last),iord(last)                                  ADIO4463
c                                                                       ADIO4464
c           check whether the list contains more than                   ADIO4465
c           two error estimates.                                        ADIO4466
c                                                                       ADIO4467
c***first executable statement  dqpsrt                                  ADIO4468
      if(last.gt.2) go to 10                                            ADIO4469
      iord(1) = 1                                                       ADIO4470
      iord(2) = 2                                                       ADIO4471
      go to 90                                                          ADIO4472
c                                                                       ADIO4473
c           this part of the routine is only executed if, due to a      ADIO4474
c           difficult integrand, subdivision increased the error        ADIO4475
c           estimate. in the normal case the insert procedure should    ADIO4476
c           start after the nrmax-th largest error estimate.            ADIO4477
c                                                                       ADIO4478
   10 errmax = elist(maxerr)                                            ADIO4479
      if(nrmax.eq.1) go to 30                                           ADIO4480
      ido = nrmax-1                                                     ADIO4481
      do 20 i = 1,ido                                                   ADIO4482
        isucc = iord(nrmax-1)                                           ADIO4483
c ***jump out of do-loop                                                ADIO4484
        if(errmax.le.elist(isucc)) go to 30                             ADIO4485
        iord(nrmax) = isucc                                             ADIO4486
        nrmax = nrmax-1                                                 ADIO4487
   20    continue                                                       ADIO4488
c                                                                       ADIO4489
c           compute the number of elements in the list to be maintained ADIO4490
c           in descending order. this number depends on the number of   ADIO4491
c           subdivisions still allowed.                                 ADIO4492
c                                                                       ADIO4493
   30 jupbn = last                                                      ADIO4494
      if(last.gt.(limit/2+2)) jupbn = limit+3-last                      ADIO4495
      errmin = elist(last)                                              ADIO4496
c                                                                       ADIO4497
c           insert errmax by traversing the list top-down,              ADIO4498
c           starting comparison from the element elist(iord(nrmax+1)).  ADIO4499
c                                                                       ADIO4500
      jbnd = jupbn-1                                                    ADIO4501
      ibeg = nrmax+1                                                    ADIO4502
      if(ibeg.gt.jbnd) go to 50                                         ADIO4503
      do 40 i=ibeg,jbnd                                                 ADIO4504
        isucc = iord(i)                                                 ADIO4505
c ***jump out of do-loop                                                ADIO4506
        if(errmax.ge.elist(isucc)) go to 60                             ADIO4507
        iord(i-1) = isucc                                               ADIO4508
   40 continue                                                          ADIO4509
   50 iord(jbnd) = maxerr                                               ADIO4510
      iord(jupbn) = last                                                ADIO4511
      go to 90                                                          ADIO4512
c                                                                       ADIO4513
c           insert errmin by traversing the list bottom-up.             ADIO4514
c                                                                       ADIO4515
   60 iord(i-1) = maxerr                                                ADIO4516
      k = jbnd                                                          ADIO4517
      do 70 j=i,jbnd                                                    ADIO4518
        isucc = iord(k)                                                 ADIO4519
c ***jump out of do-loop                                                ADIO4520
        if(errmin.lt.elist(isucc)) go to 80                             ADIO4521
        iord(k+1) = isucc                                               ADIO4522
        k = k-1                                                         ADIO4523
   70 continue                                                          ADIO4524
      iord(i) = last                                                    ADIO4525
      go to 90                                                          ADIO4526
   80 iord(k+1) = last                                                  ADIO4527
c                                                                       ADIO4528
c           set maxerr and ermax.                                       ADIO4529
c                                                                       ADIO4530
   90 maxerr = iord(nrmax)                                              ADIO4531
      ermax = elist(maxerr)                                             ADIO4532
      return                                                            ADIO4533
      end                                                               ADIO4534
*----------------------------------------------------------------------*ADIO4535
                                                                        ADIO4536
C      ALGORITHM 666, COLLECTED ALGORITHMS FROM ACM.                    ADIO4537
C      THIS WORK PUBLISHED IN TRANSACTIONS ON MATHEMATICAL SOFTWARE,    ADIO4538
C      VOL. 14, NO. 4, PP. 330-336.                                     ADIO4539
C                                                                       ADIO4540
      SUBROUTINE CHABIS( FNC, N, XO, H, EPSILO, INF1,                   ADIO4541
     +                   AS, VAS, INF2, WA, LWA, WA1, WA2 )             ADIO4542
      IMPLICIT NONE                                                     ADIO4543
      INTEGER N, ICON, INF1, INF2, LWA                                  ADIO4544
      DOUBLE PRECISION XO(N), H(N), DELTA, EPSILO                       ADIO4545
      DOUBLE PRECISION AS(N), VAS(N), WA(LWA), WA1(N), WA2(N)           ADIO4546
      DOUBLE PRECISION FNC, DLAMCH                                      ADIO4547
      INTRINSIC DSQRT                                                   ADIO4548
      EXTERNAL FNC, DLAMCH                                              ADIO4549
*********************************************************************** ADIO4550
*                                                                     * ADIO4551
*     SUBROUTINE CHABIS                                               * ADIO4552
*                                                                     * ADIO4553
*       This is an interface subroutine between the  main program and * ADIO4554
*       the subroutines  CHAPOL  and  GENBIS,  through which a single * ADIO4555
*       workspace array WA is passed. CHABIS evokes CHAPOL and GENBIS * ADIO4556
*       in such a way that the addresses of  the corresponding arrays * ADIO4557
*       within the subroutines are computed in WA. In this way, their * ADIO4558
*       arrays can appear with variable dimensions.                   * ADIO4559
*                                                                     * ADIO4560
*                                                                     * ADIO4561
*     The subroutine statement is :                                   * ADIO4562
*                                                                     * ADIO4563
*     SUBROUTINE CHABIS( FNC, N, XO, H, DELTA, EPSILO, ICON, INF1,    * ADIO4564
*    +                   AS, VAS, INF2, WA, LWA, WA1, WA2 )           * ADIO4565
*                                                                     * ADIO4566
*     where                                                           * ADIO4567
*                                                                     * ADIO4568
*       FNC is the name of the user-supplied function which evaluates * ADIO4569
*         components of the given function. FNC should be declared in * ADIO4570
*         an external  statement in  the user - calling  program, and * ADIO4571
*         should be written as follows :                              * ADIO4572
*                                                                     * ADIO4573
*         DOUBLE PRECISION FUNCTION FNC( X, IFLAG )                   * ADIO4574
*         INTEGER IFLAG                                               * ADIO4575
*         DOUBLE PRECISION X(N)                                       * ADIO4576
*         ------------------------------------------------------      * ADIO4577
*         Calculate the IFLAG-th component of the function at X.      * ADIO4578
*         ------------------------------------------------------      * ADIO4579
*         RETURN                                                      * ADIO4580
*         END                                                         * ADIO4581
*                                                                     * ADIO4582
*       N is a positive integer input variable which defines the num- * ADIO4583
*         ber of equations and variables.                             * ADIO4584
*                                                                     * ADIO4585
*       XO is an input array of length  N  which defines  the initial * ADIO4586
*         guess of the solution.                                      * ADIO4587
*                                                                     * ADIO4588
*       H is an input array of length N, with positive entries, which * ADIO4589
*         determines the stepsizes in each coordinate direction.      * ADIO4590
*                                                                     * ADIO4591
*       DELTA is a positive input variable which determines the accu- * ADIO4592
*         racy of  the computation of the roots, of the components of * ADIO4593
*         the  given function, which are located on  the edges of the * ADIO4594
*         Initial N-Polyhedron and are used for the construction of a * ADIO4595
*         Characteristic  N-Polyhedron.  If  DELTA  is less  than the * ADIO4596
*         machine precision  EPSMCH,  DELTA takes the value  0.0625 . * ADIO4597
*         The value of EPSMCH is computed within CHABIS.              * ADIO4598
*                                                                     * ADIO4599
*       EPSILO  is a nonnegative  input  variable. Termination occurs * ADIO4600
*         when the algorithm estimates that the Infinity Norm, of the * ADIO4601
*         function  values  at an  approximate  solution, is at  most * ADIO4602
*         EPSILO. If EPSILO is less than the machine precision EPSMCH,* ADIO4603
*         EPSILO becomes equal to  EPSMCH.                            * ADIO4604
*                                                                     * ADIO4605
*       ICON  is an integer input variable. If  ICON  is equal to  1, * ADIO4606
*         then GENBIS is evoked even if a Characteristic N-Polyhedron * ADIO4607
*         has not been constructed.                                   * ADIO4608
*                                                                     * ADIO4609
*       INF1 is an integer output variable set as follows :           * ADIO4610
*                                                                     * ADIO4611
*         INF1 = 0   Improper input parameters.                       * ADIO4612
*                    CHAPOL and GENBIS have not been evoked.          * ADIO4613
*                                                                     * ADIO4614
*         INF1 = 1   A  Characteristic  N-Polyhedron  has  been  con- * ADIO4615
*                    structed.                                        * ADIO4616
*                                                                     * ADIO4617
*         INF1 = 2   A Characteristic N-Polyhedron has not  been con- * ADIO4618
*                    structed.                                        * ADIO4619
*                                                                     * ADIO4620
*         INF1 = 3   More than two vertices of the constructed  Char- * ADIO4621
*                    acteristic  N-Polyhedron are located on the same * ADIO4622
*                    edge of the Initial N-Polyhedron.                * ADIO4623
*                                                                     * ADIO4624
*         INF1 = 4   An approximate solution according to the  preci- * ADIO4625
*                    sion  EPSILO has been found during the construc- * ADIO4626
*                    tion of the Characteristic N-Polyhedron.         * ADIO4627
*                    GENBIS has not been evoked.                      * ADIO4628
*                                                                     * ADIO4629
*       AS is an output array of length N  which determines the final * ADIO4630
*         approximate solution.                                       * ADIO4631
*                                                                     * ADIO4632
*       VAS is an output array of length N  which specifies the func- * ADIO4633
*          tion values at  AS.                                        * ADIO4634
*                                                                     * ADIO4635
*       INF2 is an integer output variable set as follows :           * ADIO4636
*                                                                     * ADIO4637
*         INF2 = 0   GENBIS has not been evoked.                      * ADIO4638
*                                                                     * ADIO4639
*         INF2 = 1   The solution has been found  within the required * ADIO4640
*                    accuracy of  EPSILO.                             * ADIO4641
*                                                                     * ADIO4642
*         INF2 = 2   Iterations have reached their upper limit.       * ADIO4643
*                    The answer may not be accurate.                  * ADIO4644
*                                                                     * ADIO4645
*         INF2 = 3   The  length  of  the longest  diagonal  has been * ADIO4646
*                    found to be less than  2.0 * N * EPSILO.         * ADIO4647
*                                                                     * ADIO4648
*       WA is a workspace array of length LWA.                        * ADIO4649
*                                                                     * ADIO4650
*       LWA is a positive integer input variable  not less  than  the * ADIO4651
*         value of ( 2*N + (6*N+1) * 2**N ).                          * ADIO4652
*                                                                     * ADIO4653
*       WA1 and WA2 are workspace arrays of length N.                 * ADIO4654
*                                                                     * ADIO4655
*                                                                     * ADIO4656
*     Subprograms required :                                          * ADIO4657
*                                                                     * ADIO4658
*       USER-Supplied ..... FNC                                       * ADIO4659
*                                                                     * ADIO4660
*       CHABIS-Supplied ... CHAPOL, GENBIS                            * ADIO4661
*                                                                     * ADIO4662
*                                                                     * ADIO4663
*                                        CHABIS. Version of June 1997 * ADIO4664
*                                        Michael N. Vrahatis          * ADIO4665
*                                                                     * ADIO4666
*********************************************************************** ADIO4667
      INTEGER NV, J, NDG, NN, LD1, LD2, LD3, LD4, LD5, LD6, LD7, LD8    ADIO4668
      INTEGER NS, LD9, LD10, LD11                                       ADIO4669
      DOUBLE PRECISION ZERO, ONE, TWO, DEF, EPSMCH                      ADIO4670
                                                                        ADIO4671
      COMMON /BDELTA/ DELTA                                             ADIO4672
                                                                        ADIO4673
      PARAMETER ( ZERO = 0.0D0,   ONE = 1.0D0,                          ADIO4674
     +            TWO = 2.0D0,    DEF = 0.0625D0 )                      ADIO4675
*                                                                       ADIO4676
*        Set the condition variable  ICON. Note that if ICON is equal * ADIO4677
*        to 1, then  CHABIS  attempts to find an approximate solution * ADIO4678
*        even if the default Characteristic N-Polyhedron construction * ADIO4679
*        fails. Otherwise, set  ICON  equal to another integer value. * ADIO4680
*                                                                       ADIO4681
         ICON = 0                                                       ADIO4682
*                                                                       ADIO4683
*     Check the input parameters for errors.                          * ADIO4684
*                                                                       ADIO4685
      INF1 = 0                                                          ADIO4686
      INF2 = 0                                                          ADIO4687
      NV = 2 ** N                                                       ADIO4688
      IF ( N .LE. 1 .OR. LWA .LT. (2*N+(6*N+1)*NV) ) GO TO 30           ADIO4689
      DO 10 J = 1, N                                                    ADIO4690
         IF ( H(J) .LE. ZERO ) GO TO 30                                 ADIO4691
   10 CONTINUE                                                          ADIO4692
*                                                                       ADIO4693
*     Compute the machine precision.                                  * ADIO4694
*                                                                       ADIO4695
      EPSMCH = DLAMCH('P')                                              ADIO4696
*                                                                       ADIO4697
*        Set the value of DELTA.   DELTA is a positive variable which * ADIO4698
*        determines  the accuracy of the computation of the roots, of * ADIO4699
*        the  components of  the given function, which are located on * ADIO4700
*        the edges of the Initial  N-Polyhedron, and are used for the * ADIO4701
*        construction of a  Characteristic N-Polyhedron. Note that if * ADIO4702
*        DELTA is less than the machine precision EPSMCH, or if DELTA * ADIO4703
*        is not defined, the default value of  DELTA becomes equal to * ADIO4704
*        0.0625 . The EPSMCH is computed within CHABIS.               * ADIO4705
*                                                                       ADIO4706
*     DELTA = DSQRT(EPSMCH)                                             ADIO4707
*                                                                       ADIO4708
*     Determine if the input values of EPSILO and DELTA are less than * ADIO4709
*     the machine precision.                                          * ADIO4710
*                                                                       ADIO4711
      IF ( EPSILO .LT. EPSMCH ) EPSILO = EPSMCH                         ADIO4712
      IF ( DELTA .LT. EPSMCH ) DELTA = DEF                              ADIO4713
*                                                                       ADIO4714
*     Call CHAPOL.                                                    * ADIO4715
*                                                                       ADIO4716
      NDG = NV / 2                                                      ADIO4717
      NN = N * NV                                                       ADIO4718
      LD1 = 1 + NN                                                      ADIO4719
      LD2 = LD1 + NN                                                    ADIO4720
      LD3 = LD2 + NN                                                    ADIO4721
      LD4 = LD3 + NN                                                    ADIO4722
      LD5 = LD4 + NN                                                    ADIO4723
      LD6 = LD5 + NV                                                    ADIO4724
      LD7 = LD6 + NN                                                    ADIO4725
      LD8 = LD7 + N                                                     ADIO4726
      CALL CHAPOL( FNC, N, NV, NDG, XO, H, EPSMCH, DELTA, EPSILO,       ADIO4727
     +             ICON, WA(1), WA(LD1), WA(LD3), WA(LD4), WA(LD2),     ADIO4728
     +             WA(LD5),INF1, AS, VAS, WA(LD6), WA(LD7), WA(LD8))    ADIO4729
      IF ( INF1 .EQ. 4 ) GO TO 30                                       ADIO4730
      IF ( INF1 .EQ. 2 .AND. ICON .NE. 1 ) GO TO 30                     ADIO4731
*                                                                       ADIO4732
*     Call GENBIS.                                                    * ADIO4733
*                                                                       ADIO4734
      NS = N * NDG                                                      ADIO4735
      LD9 = LD6 + NS                                                    ADIO4736
      LD10 = LD9 + NDG                                                  ADIO4737
      LD11 = LD10 + N                                                   ADIO4738
      CALL GENBIS( FNC, N, NV, NS, NDG, WA(1), WA(LD1), WA(LD2), EPSMCH,ADIO4739
     +             EPSILO, WA(LD3), WA(LD6), WA(LD9), AS, VAS, INF2,    ADIO4740
     +             WA(LD5), WA(LD10), WA(LD4), WA(LD11), WA1, WA2 )     ADIO4741
   30 RETURN                                                            ADIO4742
*                                                                       ADIO4743
*     Last statement of the interface subroutine CHABIS.              * ADIO4744
*                                                                       ADIO4745
      END                                                               ADIO4746
*---------------------------------------------------------------------* ADIO4747
*                                                                       ADIO4748
      SUBROUTINE CHAPOL( FNC, N, NV, NDG, XO, H, EPSMCH, DELTA, EPSILO, ADIO4749
     +                   ICON, B, C, PO, SPO, CP,                       ADIO4750
     +                   A, INF1, X, FX, WM, WA1, WA2 )                 ADIO4751
      IMPLICIT NONE                                                     ADIO4752
      INTEGER N, NV, NDG, ICON, INF1                                    ADIO4753
      DOUBLE PRECISION XO(N), H(N), EPSMCH, DELTA, EPSILO               ADIO4754
      DOUBLE PRECISION B(NV,N), C(NV,N), PO(NV,N), SPO(NV,N), CP(NV,N)  ADIO4755
      DOUBLE PRECISION A(NV), X(N), FX(N), WM(NV,N), WA1(N), WA2(N)     ADIO4756
*********************************************************************** ADIO4757
*                                                                     * ADIO4758
*     SUBROUTINE CHAPOL                                               * ADIO4759
*                                                                     * ADIO4760
*       The purpose  of this subroutine is to construct a  Character- * ADIO4761
*       istic N-Polyhedron for the localization of at least one solu- * ADIO4762
*       tion of a system of  N  non-linear equations in  N variables. * ADIO4763
*                                                                     * ADIO4764
*                                                                     * ADIO4765
*     The subroutine statement is :                                   * ADIO4766
*                                                                     * ADIO4767
*     SUBROUTINE CHAPOL( FNC, N, NV, NDG, XO, H, EPSMCH, DELTA,EPSILO,* ADIO4768
*    +                   ICON, B, C, PO, SPO, CP,                     * ADIO4769
*    +                   A, INF1, X, FX, WM, WA1, WA2 )               * ADIO4770
*                                                                     * ADIO4771
*     where                                                           * ADIO4772
*                                                                     * ADIO4773
*       FNC is the name of the user-supplied function which evaluates * ADIO4774
*         components of the given function. FNC should be declared in * ADIO4775
*         an external  statement in  the user - calling  program, and * ADIO4776
*         should be written as follows :                              * ADIO4777
*                                                                     * ADIO4778
*         DOUBLE PRECISION FUNCTION FNC( X, IFLAG )                   * ADIO4779
*         INTEGER IFLAG                                               * ADIO4780
*         DOUBLE PRECISION X(N)                                       * ADIO4781
*         ------------------------------------------------------      * ADIO4782
*         Calculate the IFLAG-th component of the function at X.      * ADIO4783
*         ------------------------------------------------------      * ADIO4784
*         RETURN                                                      * ADIO4785
*         END                                                         * ADIO4786
*                                                                     * ADIO4787
*       N is a positive integer input variable which defines the num- * ADIO4788
*         ber of equations and variables.                             * ADIO4789
*                                                                     * ADIO4790
*       NV is a positive integer  input variable  equal to  2**N.  NV * ADIO4791
*         specifies the number of vertices of the  Initial and  Char- * ADIO4792
*         acteristic N-Polyhedra.                                     * ADIO4793
*                                                                     * ADIO4794
*       NDG is a positive  integer input variable equal to  NV/2. NDG * ADIO4795
*         specifies the number of diagonals of the  Characteristic N- * ADIO4796
*         Polyhedron.                                                 * ADIO4797
*                                                                     * ADIO4798
*       XO is an input array of length  N  which defines  the initial * ADIO4799
*         guess of the solution.                                      * ADIO4800
*                                                                     * ADIO4801
*       H is an input array of length N, with positive entries, which * ADIO4802
*         determines the stepsizes in each coordinate direction.      * ADIO4803
*                                                                     * ADIO4804
*       EPSMCH  is a positive input variable which determines the ma- * ADIO4805
*         chine precision.                                            * ADIO4806
*                                                                     * ADIO4807
*       DELTA is a positive input variable which determines the accu- * ADIO4808
*         racy of  the computation of the roots, of the components of * ADIO4809
*         the  given function, which are located on  the edges of the * ADIO4810
*         Initial N-Polyhedron and are used for the construction of a * ADIO4811
*         Characteristic  N-Polyhedron.  If  DELTA  is less  than the * ADIO4812
*         machine precision  EPSMCH,  DELTA takes the value  0.0625 . * ADIO4813
*                                                                     * ADIO4814
*       EPSILO  is a nonnegative  input  variable. Termination occurs * ADIO4815
*         when the algorithm estimates that the Infinity Norm, of the * ADIO4816
*         function  values  at an  approximate  solution, is at  most * ADIO4817
*         EPSILO. If EPSILO is less than the machine precision EPSMCH,* ADIO4818
*         EPSILO  becomes equal to  EPSMCH.                           * ADIO4819
*                                                                     * ADIO4820
*       ICON is an integer input variable. If  ICON is equal to 1 and * ADIO4821
*         the  Characteristic  N-Polyhedron construction fails,  then * ADIO4822
*         CHAPOL  will complete  the unconstructed  Characteristic N- * ADIO4823
*         Polyhedron vertices, using the  Initial N-Polyhedron verti- * ADIO4824
*         ces. Note that this action is taken when the Characteristic * ADIO4825
*         N-Polyhedron  is incomplete and  the subroutine  GENBIS  is * ADIO4826
*         utilized.                                                   * ADIO4827
*                                                                     * ADIO4828
*       B is an output  NV by N  matrix  which defines  the  N-binary * ADIO4829
*         matrix.                                                     * ADIO4830
*                                                                     * ADIO4831
*       C is an output  NV by N  matrix which defines the  N-complete * ADIO4832
*         matrix.                                                     * ADIO4833
*                                                                     * ADIO4834
*       PO is an output NV by N matrix,with entries in each row which * ADIO4835
*         are  the corresponding  components  of the vertices  of the * ADIO4836
*         Initial N-Polyhedron.                                       * ADIO4837
*                                                                     * ADIO4838
*       SPO is an output  NV  by  N  matrix, with entries in each row * ADIO4839
*         which are the  corresponding  components  of the vectors of * ADIO4840
*         signs of the function relative to the vertices of  PO.      * ADIO4841
*                                                                     * ADIO4842
*       CP is an output NV by N matrix,with entries in each row which * ADIO4843
*         are  the corresponding  components  of the vertices of  the * ADIO4844
*         Characteristic N-Polyhedron.                                * ADIO4845
*                                                                     * ADIO4846
*       A is an output array of length NV and determines which verti- * ADIO4847
*         ces of the  Characteristic N-Polyhedron have not been  con- * ADIO4848
*         structed. When all its entries are equal to zero, the Char- * ADIO4849
*         acteristic N-Polyhedron has been constructed.               * ADIO4850
*                                                                     * ADIO4851
*       INF1 is an integer output variable set as follows :           * ADIO4852
*                                                                     * ADIO4853
*         INF1 = 0   Improper input parameters.                       * ADIO4854
*                    CHAPOL and GENBIS have not been evoked.          * ADIO4855
*                                                                     * ADIO4856
*         INF1 = 1   A  Characteristic  N-Polyhedron  has  been  con- * ADIO4857
*                    structed.                                        * ADIO4858
*                                                                     * ADIO4859
*         INF1 = 2   A Characteristic N-Polyhedron has not  been con- * ADIO4860
*                    structed.                                        * ADIO4861
*                                                                     * ADIO4862
*         INF1 = 3   More than two vertices of the constructed  Char- * ADIO4863
*                    acteristic  N-Polyhedron are located on the same * ADIO4864
*                    edge of the Initial N-Polyhedron.                * ADIO4865
*                                                                     * ADIO4866
*         INF1 = 4   An approximate solution, according to the preci- * ADIO4867
*                    sion EPSILO, has been found during the construc- * ADIO4868
*                    tion of the Characteristic N-Polyhedron.         * ADIO4869
*                    GENBIS has not been evoked.                      * ADIO4870
*                                                                     * ADIO4871
*       X is an output array of length  N  which  determines  a point * ADIO4872
*         which will be a vertex of the  Characteristic N-Polyhedron. * ADIO4873
*         In the case of INF1 = 4,  X contains the coordinates of the * ADIO4874
*         approximate solution.                                       * ADIO4875
*                                                                     * ADIO4876
*       FX is an output array of length  N which determines the func- * ADIO4877
*         tion values at  X .                                         * ADIO4878
*                                                                     * ADIO4879
*       WM  is an  NV by N  work matrix.                              * ADIO4880
*                                                                     * ADIO4881
*       WA1, WA2 are work arrays of length N.                         * ADIO4882
*                                                                     * ADIO4883
*                                                                     * ADIO4884
*     Subprograms required :                                          * ADIO4885
*                                                                     * ADIO4886
*       USER-Supplied ...... FNC                                      * ADIO4887
*                                                                     * ADIO4888
*       BLAS-Supplied ...... DCOPY                                    * ADIO4889
*                                                                     * ADIO4890
*       CHABIS-Supplied .... DSGN, IDINNC, IDCOMC, DAVERC, DSCALC,  *   ADIO4891
*                            DMNLGC                                   * ADIO4892
*                                                                     * ADIO4893
*       FORTRAN-Supplied ... DFLOAT, DLOG, IDINT, DABS, DSIGN         * ADIO4894
*                                                                     * ADIO4895
*                                                                     * ADIO4896
*                                        CHABIS. Version of June 1997 * ADIO4897
*                                        Michael N. Vrahatis          * ADIO4898
*                                                                     * ADIO4899
*********************************************************************** ADIO4900
      INTRINSIC DFLOAT, DLOG, IDINT, DABS, DSIGN                        ADIO4901
      INTEGER J, K, L, I, I1, J1, J2, J3, J4, J5, I2, ITR, I3, NNV, I4  ADIO4902
      DOUBLE PRECISION ZERO, ONE, TWO, DSTAR, T, EL, ER, RLEN           ADIO4903
      DOUBLE PRECISION RITR, RO, SRO, S, RN, RT, FE, SRN, SC1, SC2      ADIO4904
      LOGICAL TEST, IDINNC                                              ADIO4905
                                                                        ADIO4906
      DOUBLE PRECISION FNC, DSGN                                        ADIO4907
      INTEGER IDCOMC                                                    ADIO4908
      EXTERNAL FNC, DSGN, IDCOMC                                        ADIO4909
                                                                        ADIO4910
      PARAMETER ( ZERO = 0.0D0,   ONE = 1.0D0,   TWO = 2.0D0 )          ADIO4911
*                                                                       ADIO4912
*     Set  DSTAR, a small positive number, which determines a  toler- * ADIO4913
*     ance  of the roots  of  the components  of the given  function, * ADIO4914
*     which are  located on  the edges of the  Initial  N-Polyhedron. * ADIO4915
*     DSTAR must be greater than, or equal to, DELTA.                 * ADIO4916
*                                                                       ADIO4917
      DSTAR = DELTA + TWO * EPSMCH                                      ADIO4918
*                                                                       ADIO4919
*     Construct the  N-Complete  Matrix and the matrix  PO. Also, set * ADIO4920
*     all the entries of CP equal to the corresponding entries of PO. * ADIO4921
*                                                                       ADIO4922
      DO 20 J = 1, N                                                    ADIO4923
         K = 2 ** ( N - J )                                             ADIO4924
         L = 2 * K                                                      ADIO4925
         DO 10 I = 1, NV                                                ADIO4926
            I1 = I - 1                                                  ADIO4927
            T = DFLOAT( I1 / K - 2 * ( I1 / L ) )                       ADIO4928
            B(I,J) = T                                                  ADIO4929
            C(I,J) = TWO * T - ONE                                      ADIO4930
            PO(I,J) = XO(J) + T * H(J)                                  ADIO4931
            CP(I,J) = PO(I,J)                                           ADIO4932
   10    CONTINUE                                                       ADIO4933
   20 CONTINUE                                                          ADIO4934
*                                                                       ADIO4935
*     Construct the indexing array, A.                                * ADIO4936
*                                                                       ADIO4937
      DO 30 I = 1, NV                                                   ADIO4938
         A(I) = DFLOAT( I )                                             ADIO4939
   30 CONTINUE                                                          ADIO4940
*                                                                       ADIO4941
*     Construct  the matrix of signs  of the given function, relative * ADIO4942
*     to vertices of the Initial N-Polyhedron.                        * ADIO4943
*                                                                       ADIO4944
      DO 50 I = 1, NV                                                   ADIO4945
         CALL DCOPY( N, PO(I,1), NV, X, 1 )                             ADIO4946
         DO 40 J = 1, N                                                 ADIO4947
            FX(J) = FNC( X, J )                                         ADIO4948
            SPO(I,J) = DSGN( FX(J) )                                    ADIO4949
   40    CONTINUE                                                       ADIO4950
         TEST = IDINNC( N, FX, EPSILO )                                 ADIO4951
         IF ( TEST ) GO TO 270                                          ADIO4952
*                                                                       ADIO4953
*        Start the construction of a Characteristic  N-Polyhedron.    * ADIO4954
*                                                                       ADIO4955
         CALL DCOPY( N, SPO(I,1), NV, WA1, 1 )                          ADIO4956
         K = IDCOMC( N, WA1, C, NV )                                    ADIO4957
         IF ( K .GT. 0 ) THEN                                           ADIO4958
            IF ( A(K) .GT. ZERO ) THEN                                  ADIO4959
               CALL DCOPY( N, X, 1, CP(K,1), NV )                       ADIO4960
               A(K) = ZERO                                              ADIO4961
            ENDIF                                                       ADIO4962
         ENDIF                                                          ADIO4963
   50 CONTINUE                                                          ADIO4964
*                                                                       ADIO4965
*     Determine if a  Characteristic N-Polyhedron has been completed. * ADIO4966
*                                                                       ADIO4967
      TEST = IDINNC( NV, A, EPSMCH )                                    ADIO4968
      IF ( TEST ) GO TO 250                                             ADIO4969
*                                                                       ADIO4970
*     Compute  the roots of the components of the function, which are * ADIO4971
*     located on the edges of the  Initial N-Polyhedron, and use them * ADIO4972
*     to construct a  Characteristic N-Polyhedron.                    * ADIO4973
*                                                                       ADIO4974
      DO 130 J1 = 1, N                                                  ADIO4975
         J2 = 2 ** J1 - 2                                               ADIO4976
         J3 = 2 ** ( N - J1 )                                           ADIO4977
         DO 120 J4 = 0, J2, 2                                           ADIO4978
            DO 110 J5 = 1, J3                                           ADIO4979
               I1 = J4 * J3 + J5                                        ADIO4980
               I2 = I1 + J3                                             ADIO4981
               CALL DCOPY( N, PO(I1,1), NV, X, 1 )                      ADIO4982
               EL = PO(I1,J1)                                           ADIO4983
               ER = PO(I2,J1)                                           ADIO4984
               RLEN = ER - EL                                           ADIO4985
*                                                                       ADIO4986
*              Compute  the number  of iterations which are  required * ADIO4987
*              to obtain a root to the predetermined accuracy, DELTA. * ADIO4988
*                                                                       ADIO4989
               RITR = DLOG( RLEN / DELTA ) / DLOG( TWO )                ADIO4990
               K = IDINT( RITR )                                        ADIO4991
               ITR = K + 1                                              ADIO4992
               IF ( RITR .EQ. DFLOAT( K ) ) ITR = ITR - 1               ADIO4993
*                                                                       ADIO4994
               DO 100 J = 1, N                                          ADIO4995
                  IF ( SPO(I1,J) * SPO(I2,J) .GT. ZERO ) GO TO 100      ADIO4996
                  RO = EL                                               ADIO4997
                  SRO = SPO(I1,J)                                       ADIO4998
                  S = RLEN / TWO                                        ADIO4999
                  RN = RO + S                                           ADIO5000
                  RT = ER                                               ADIO5001
*                                                                       ADIO5002
*                 Begin the iterations.                               * ADIO5003
*                                                                       ADIO5004
                  DO 60 I3 = 1, ITR                                     ADIO5005
                     X(J1) = RN                                         ADIO5006
                     FE = FNC( X, J )                                   ADIO5007
                     SRN = DSGN( FE )                                   ADIO5008
                     RO = RN                                            ADIO5009
                     S = S / TWO                                        ADIO5010
*                                                                       ADIO5011
*                    Compute the new approximate root.                * ADIO5012
*                                                                       ADIO5013
                     RN = RO + SRO * SRN * S                            ADIO5014
*                                                                       ADIO5015
*                    Specify another stopping test  using the differ- * ADIO5016
*                    ence between two successive iterations.          * ADIO5017
*                                                                       ADIO5018
                     IF ( DABS( RN - RO ) .LE. DELTA ) GO TO 70         ADIO5019
   60             CONTINUE                                              ADIO5020
   70             RT = RN                                               ADIO5021
                  IF ( ( ER - RT ) .LE. DELTA ) GO TO 100               ADIO5022
*                                                                       ADIO5023
*                 Construct a  Characteristic  N-Polyhedron using the * ADIO5024
*                 computed roots.                                     * ADIO5025
*                                                                       ADIO5026
                  DO 90 K = -1, 1, 2                                    ADIO5027
                     X(J1) = RT - DFLOAT( K ) * DSTAR                   ADIO5028
                     DO 80 L = 1, N                                     ADIO5029
                        FX(L) = FNC( X, L )                             ADIO5030
                        WA1(L) = DSGN( FX(L) )                          ADIO5031
   80                CONTINUE                                           ADIO5032
                     TEST = IDINNC( N, FX, EPSILO )                     ADIO5033
                     IF ( TEST ) GO TO 270                              ADIO5034
                     I = IDCOMC( N, WA1, C, NV )                        ADIO5035
                     IF ( I .NE. 0 ) THEN                               ADIO5036
                        CALL DCOPY( N, X, 1, CP(I,1), NV )              ADIO5037
                        A(I) = ZERO                                     ADIO5038
*                                                                       ADIO5039
*                       Determine if  a  Characteristic  N-Polyhedron * ADIO5040
*                       has been completed.                           * ADIO5041
*                                                                       ADIO5042
                        TEST = IDINNC( NV, A, EPSMCH )                  ADIO5043
                        IF ( TEST ) GO TO 150                           ADIO5044
                     ENDIF                                              ADIO5045
   90             CONTINUE                                              ADIO5046
  100          CONTINUE                                                 ADIO5047
  110       CONTINUE                                                    ADIO5048
  120    CONTINUE                                                       ADIO5049
  130 CONTINUE                                                          ADIO5050
*                                                                       ADIO5051
*     Complete the  Characteristic  N-Polyhedron vertices, using  the * ADIO5052
*     Initial  N-Polyhedron vertices.  Note that this action is taken * ADIO5053
*     when  the  Characteristic  N-Polyhedron is incomplete,  and the * ADIO5054
*     the subroutine  GENBIS  is utilized.                            * ADIO5055
*                                                                       ADIO5056
      IF ( ICON .NE. 1 ) GO TO 260                                      ADIO5057
      CALL DAVERC( N, PO, NV, X )                                       ADIO5058
      DO 140 I = 1, NV                                                  ADIO5059
         L = 1 - I + NV                                                 ADIO5060
         IF ( A(I) .GT. ZERO ) THEN                                     ADIO5061
            IF ( A(L) .EQ. ZERO ) THEN                                  ADIO5062
               SC1 = TWO                                                ADIO5063
               SC2 = - ONE                                              ADIO5064
               CALL DSCALC( N, SC1, X, 1, 1, SC2, CP, L, NV,            ADIO5065
     +                      CP, I, NV )                                 ADIO5066
            ENDIF                                                       ADIO5067
         ENDIF                                                          ADIO5068
  140 CONTINUE                                                          ADIO5069
      GO TO 260                                                         ADIO5070
*                                                                       ADIO5071
*     Reconstruct the  Characteristic N-Polyhedron in such a way that * ADIO5072
*     its vertices are the  vertices of  a scaled translation  of the * ADIO5073
*     unit N-cube.                                                    * ADIO5074
*                                                                       ADIO5075
  150 INF1 = 1                                                          ADIO5076
      NNV = N * NV                                                      ADIO5077
      CALL DCOPY( NNV, CP(1,1), 1, WM(1,1), 1 )                         ADIO5078
      CALL DMNLGC( N, CP, NV, WA1, WA2 )                                ADIO5079
      DO 190 I1 = 1, NV                                                 ADIO5080
         DO 160 J = 1, N                                                ADIO5081
            X(J) = WA1(J) + B(I1,J) * WA2(J)                            ADIO5082
  160    CONTINUE                                                       ADIO5083
         K = IDCOMC( N, X, WM, NV )                                     ADIO5084
         IF ( K .NE. 0 ) GO TO 190                                      ADIO5085
         K = IDCOMC( N, X, PO, NV )                                     ADIO5086
         IF ( K .NE. 0 ) GO TO 190                                      ADIO5087
         DO 170 J = 1, N                                                ADIO5088
            FX(J) = FNC( X, J )                                         ADIO5089
  170    CONTINUE                                                       ADIO5090
         TEST = IDINNC( N, FX, EPSILO )                                 ADIO5091
         IF ( TEST ) GO TO 270                                          ADIO5092
*                                                                       ADIO5093
*        Change vertices.                                             * ADIO5094
*                                                                       ADIO5095
         DO 180 J = 1, N                                                ADIO5096
            FX(J) = DSIGN( ONE, FX(J) )                                 ADIO5097
  180    CONTINUE                                                       ADIO5098
         I = IDCOMC( N, FX, C, NV )                                     ADIO5099
         IF ( I .EQ. 0 ) GO TO 190                                      ADIO5100
         CALL DCOPY( N, X, 1, CP(I,1), NV )                             ADIO5101
  190 CONTINUE                                                          ADIO5102
*                                                                       ADIO5103
*     Reconstruct the Characteristic  N-Polyhedron in such a way that * ADIO5104
*     not more  than two of its vertices are located on the same edge * ADIO5105
*     of the  Initial  N-Polyhedron.                                  * ADIO5106
*                                                                       ADIO5107
      DO 240 I1 = 1, NDG                                                ADIO5108
         I2 = 1 - I1 + NV                                               ADIO5109
         DO 200 K = 1, N                                                ADIO5110
            IF ( DABS( CP(I1,K) - CP(I2,K) ) .LT. EPSMCH ) GO TO 210    ADIO5111
  200    CONTINUE                                                       ADIO5112
         GO TO 240                                                      ADIO5113
  210    INF1 = 3                                                       ADIO5114
         DO 230 I3 = 1, 2                                               ADIO5115
            I4 = I1                                                     ADIO5116
            IF ( I3 .EQ. 2 ) I4 = I2                                    ADIO5117
            CALL DCOPY( N, CP(I4,1), NV, X, 1 )                         ADIO5118
            IF ( DABS( X(K) - XO(K) ) .LT. EPSMCH ) THEN                ADIO5119
               X(K) = XO(K) + H(K)                                      ADIO5120
            ELSE                                                        ADIO5121
               X(K) = X(K) - H(K)                                       ADIO5122
            ENDIF                                                       ADIO5123
            DO 220 J = 1, N                                             ADIO5124
               FX(J) = FNC( X, J )                                      ADIO5125
               WA1(J) = DSIGN( ONE, FX(J) )                             ADIO5126
  220       CONTINUE                                                    ADIO5127
            TEST = IDINNC( N, FX, EPSILO )                              ADIO5128
            IF ( TEST ) GO TO 270                                       ADIO5129
*                                                                       ADIO5130
*           Change vertices.                                          * ADIO5131
*                                                                       ADIO5132
            I = IDCOMC( N, WA1, C, NV )                                 ADIO5133
            IF ( I .EQ. 0 ) GO TO 240                                   ADIO5134
            IF ( I4 .EQ. I ) THEN                                       ADIO5135
               INF1 = 1                                                 ADIO5136
               CALL DCOPY( N, X, 1, CP(I,1), NV )                       ADIO5137
               GO TO 240                                                ADIO5138
            ENDIF                                                       ADIO5139
  230    CONTINUE                                                       ADIO5140
                                                                        ADIO5141
  240 CONTINUE                                                          ADIO5142
*                                                                       ADIO5143
      RETURN                                                            ADIO5144
  250 INF1 = 1                                                          ADIO5145
      RETURN                                                            ADIO5146
  260 INF1 = 2                                                          ADIO5147
      RETURN                                                            ADIO5148
  270 INF1 = 4                                                          ADIO5149
      RETURN                                                            ADIO5150
*                                                                       ADIO5151
*     Last statement of the subroutine CHAPOL.                        * ADIO5152
*                                                                       ADIO5153
      END                                                               ADIO5154
*---------------------------------------------------------------------* ADIO5155
*                                                                       ADIO5156
      SUBROUTINE GENBIS( FNC, N, NV, NS, NDG, B, C, CP, EPSMCH,         ADIO5157
     +                   EPSILO, CPR, DM, DG, BP, FVB, INF2,            ADIO5158
     +                   A, ARP, WM, WA1, WA2, WA3 )                    ADIO5159
      IMPLICIT NONE                                                     ADIO5160
      INTEGER N, NV, NS, NDG, INF2                                      ADIO5161
      DOUBLE PRECISION B(NV,N), C(NV,N), CP(NV,N), EPSMCH, EPSILO       ADIO5162
      DOUBLE PRECISION CPR(NV,N), DM(NS), DG(NDG), BP(N), FVB(N)        ADIO5163
      DOUBLE PRECISION A(NV), ARP(N), WM(NV,N), WA1(N), WA2(N), WA3(N)  ADIO5164
*********************************************************************** ADIO5165
*                                                                     * ADIO5166
*     SUBROUTINE GENBIS                                               * ADIO5167
*                                                                     * ADIO5168
*       The  purpose  of this subroutine is to bisect  the Character- * ADIO5169
*       istic  N-Polyhedron in order to find an approximate solution, * ADIO5170
*       according to the predetermined accuracy of  EPSILO.           * ADIO5171
*                                                                     * ADIO5172
*                                                                     * ADIO5173
*     The subroutine statement is :                                   * ADIO5174
*                                                                     * ADIO5175
*     SUBROUTINE GENBIS( FNC, N, NV, NS, NDG, B, C, CP, EPSMCH,       * ADIO5176
*    +                   EPSILO, CPR, DM, DG, BP, FVB, INF2,          * ADIO5177
*    +                   A, ARP, WM, WA1, WA2, WA3 )                  * ADIO5178
*                                                                     * ADIO5179
*     where                                                           * ADIO5180
*                                                                     * ADIO5181
*       FNC is the name of the user-supplied function which evaluates * ADIO5182
*         components of the given function. FNC should be declared in * ADIO5183
*         an external  statement in  the user - calling  program, and * ADIO5184
*         should be written as follows :                              * ADIO5185
*                                                                     * ADIO5186
*         DOUBLE PRECISION FUNCTION FNC( X, IFLAG )                   * ADIO5187
*         INTEGER IFLAG                                               * ADIO5188
*         DOUBLE PRECISION X(N)                                       * ADIO5189
*         ------------------------------------------------------      * ADIO5190
*         Calculate the IFLAG-th component of the function at X.      * ADIO5191
*         ------------------------------------------------------      * ADIO5192
*         RETURN                                                      * ADIO5193
*         END                                                         * ADIO5194
*                                                                     * ADIO5195
*       N is a positive integer input variable which defines the num- * ADIO5196
*         ber of equations and variables.                             * ADIO5197
*                                                                     * ADIO5198
*       NV is a positive integer  input variable  equal to  2**N.  NV * ADIO5199
*         specifies the number of vertices of the  Initial and  Char- * ADIO5200
*         acteristic N-Polyhedra.                                     * ADIO5201
*                                                                     * ADIO5202
*       NS is a  positive  integer  input variable  equal to  N*NV/2. * ADIO5203
*         NS  specifies the number of proper 1-simplexes of the Char- * ADIO5204
*         acteristic N-Polyhedron.                                    * ADIO5205
*                                                                     * ADIO5206
*       NDG is a  positive integer input variable equal to  NV/2. NDG * ADIO5207
*         specifies the number of diagonals of the Characteristic  N- * ADIO5208
*         Polyhedron.                                                 * ADIO5209
*                                                                     * ADIO5210
*       B is an  input  NV by N  matrix  which defines  the  N-binary * ADIO5211
*         matrix.                                                     * ADIO5212
*                                                                     * ADIO5213
*       C is an input  NV by N  matrix  which defines the  N-complete * ADIO5214
*         matrix.                                                     * ADIO5215
*                                                                     * ADIO5216
*       CP is an input NV by N matrix, with entries in each row which * ADIO5217
*         are  the corresponding  components  of the vertices of  the * ADIO5218
*         Characteristic N-Polyhedron. In the output, CP  remains un- * ADIO5219
*         changed.                                                    * ADIO5220
*                                                                     * ADIO5221
*       EPSMCH  is a positive input variable which determines the ma- * ADIO5222
*         chine precision.                                            * ADIO5223
*                                                                     * ADIO5224
*       EPSILO  is a nonnegative  input  variable. Termination occurs * ADIO5225
*         when the algorithm estimates that the Infinity Norm, of the * ADIO5226
*         function  values  at an  approximate  solution, is at  most * ADIO5227
*         EPSILO. If EPSILO is less than the machine precision EPSMCH,* ADIO5228
*         EPSILO  becomes equal to  EPSMCH.                           * ADIO5229
*                                                                     * ADIO5230
*       CPR is an  output  NV by N  matrix, with entries  in each row * ADIO5231
*         which are the corresponding elements of  CP, and determines * ADIO5232
*         the Characteristic  N-Polyhedron used for the iterative re- * ADIO5233
*         finement.                                                   * ADIO5234
*                                                                     * ADIO5235
*       DM is an output array of length NS which contains the lengths * ADIO5236
*         of all the proper 1-simplexes of the Characteristic N-Poly- * ADIO5237
*         hedron.                                                     * ADIO5238
*                                                                     * ADIO5239
*       DG is an output array of length NDG which contains the lengths* ADIO5240
*         of all the diagonals of the Characteristic N-Polyhedron.    * ADIO5241
*                                                                     * ADIO5242
*       BP is an output array of length N which determines an approxi-* ADIO5243
*         mate solution.                                              * ADIO5244
*                                                                     * ADIO5245
*       FVB is an output array of length N which determines the func- * ADIO5246
*         tion values at  BP.                                         * ADIO5247
*                                                                     * ADIO5248
*       INF2 is an integer output variable set as follows :           * ADIO5249
*                                                                     * ADIO5250
*         INF2 = 0   GENBIS has not been evoked.                      * ADIO5251
*                                                                     * ADIO5252
*         INF2 = 1   The solution has been found  within the required * ADIO5253
*                    accuracy of  EPSILO.                             * ADIO5254
*                                                                     * ADIO5255
*         INF2 = 2   Iterations have reached their upper limit.       * ADIO5256
*                    The answer may not be accurate.                  * ADIO5257
*                                                                     * ADIO5258
*         INF2 = 3   The  length  of  the longest  diagonal  has been * ADIO5259
*                    found to be less than   2.0 * N * EPSILO.        * ADIO5260
*                                                                     * ADIO5261
*       A is an  output  array of length  NV  which  determines which * ADIO5262
*         vertices of the Characteristic N-Polyhedron are substituted * ADIO5263
*         during the bisection of its proper 1-simplexes.             * ADIO5264
*                                                                     * ADIO5265
*       ARP is an output array of length  N  which is used during the * ADIO5266
*         relaxation procedure.                                       * ADIO5267
*                                                                     * ADIO5268
*       WM  is an  NV by N  work matrix.                              * ADIO5269
*                                                                     * ADIO5270
*       WA1, WA2, WA3  are work arrays of length N.                   * ADIO5271
*                                                                     * ADIO5272
*                                                                     * ADIO5273
*     Subprograms required :                                          * ADIO5274
*                                                                     * ADIO5275
*       USER-Supplied ...... FNC                                      * ADIO5276
*                                                                     * ADIO5277
*       BLAS-Supplied ...... DCOPY, DNRM2, IDAMAX                     * ADIO5278
*                                                                     * ADIO5279
*       CHABIS-Supplied .... DSCALC, IDINNC, IDCOMC, DMNLGC           * ADIO5280
*                                                                     * ADIO5281
*       FORTRAN-Supplied ... DFLOAT, DLOG, IDINT, DSIGN               * ADIO5282
*                                                                     * ADIO5283
*                                                                     * ADIO5284
*                                        CHABIS. Version of June 1997 * ADIO5285
*                                        Michael N. Vrahatis          * ADIO5286
*                                                                     * ADIO5287
*********************************************************************** ADIO5288
      INTRINSIC DFLOAT, DLOG, IDINT, DSIGN                              ADIO5289
      INTEGER NIRP, NNV, I3, J1, J2, J3, J4, J5, I1, I2, I, K, ITR      ADIO5290
      INTEGER IRP1, J, IRP2, M                                          ADIO5291
      DOUBLE PRECISION ZERO, ONE, TWO, HALF, ZETA, SC1, SC2, GDM, RITR  ADIO5292
      DOUBLE PRECISION GDG                                              ADIO5293
      LOGICAL TEST, IDINNC                                              ADIO5294
                                                                        ADIO5295
      DOUBLE PRECISION FNC, DNRM2                                       ADIO5296
      INTEGER  IDAMAX, IDCOMC                                           ADIO5297
      EXTERNAL FNC, IDAMAX, IDCOMC, DNRM2                               ADIO5298
                                                                        ADIO5299
      PARAMETER ( ZERO = 0.0D0,   ONE = 1.0D0,                          ADIO5300
     +            TWO = 2.0D0,    HALF = 0.5D0 )                        ADIO5301
*                                                                       ADIO5302
*     Set  ZETA, a small positive real variable, which determines the * ADIO5303
*     accuracy of a stopping criterion during  the bisection process. * ADIO5304
*     The algorithm terminates  if it is determined  that the longest * ADIO5305
*     diagonal  of a  refined  Characteristic  N-Polyhehedron  has  a * ADIO5306
*     length less than  ZETA.                                         * ADIO5307
*                                                                       ADIO5308
      ZETA = TWO * DFLOAT( N ) * EPSILO                                 ADIO5309
*                                                                       ADIO5310
*     Set the maximum number of iterations of the relaxation process. * ADIO5311
*                                                                       ADIO5312
      NIRP = 2                                                          ADIO5313
*                                                                       ADIO5314
*     Set all the entries of the matrix  CPR equal to the correspond- * ADIO5315
*     ing entries of  CP.                                             * ADIO5316
*                                                                       ADIO5317
      NNV = N * NV                                                      ADIO5318
      CALL DCOPY( NNV, CP(1,1), 1, CPR(1,1), 1 )                        ADIO5319
*                                                                       ADIO5320
*     Compute the lengths of all  the proper 1-simplexes of the Char- * ADIO5321
*     acteristic N-Polyhedron and store them in the array, DM.        * ADIO5322
*                                                                       ADIO5323
      I3 = 0                                                            ADIO5324
      DO 30 J1 = 1, N                                                   ADIO5325
         J2 = 2 ** J1 - 2                                               ADIO5326
         J3 = 2 ** ( N - J1 )                                           ADIO5327
         DO 20 J4 = 0, J2, 2                                            ADIO5328
            DO 10 J5 = 1, J3                                            ADIO5329
               I3 = I3 + 1                                              ADIO5330
               I1 = J4 * J3 + J5                                        ADIO5331
               I2 = I1 + J3                                             ADIO5332
               SC1 = ONE                                                ADIO5333
               SC2 = - ONE                                              ADIO5334
               CALL DSCALC( N, SC1, CPR, I1, NV, SC2, CPR, I2, NV,      ADIO5335
     +                      WA1, 1, 1 )                                 ADIO5336
               DM(I3) = DNRM2( N, WA1, 1 )                              ADIO5337
   10       CONTINUE                                                    ADIO5338
   20    CONTINUE                                                       ADIO5339
   30 CONTINUE                                                          ADIO5340
*                                                                       ADIO5341
*     Compute the length of the longest proper 1-simplexes.           * ADIO5342
*                                                                       ADIO5343
      I = IDAMAX( NS, DM, 1 )                                           ADIO5344
      GDM = DM( I )                                                     ADIO5345
*                                                                       ADIO5346
*     Compute the maximum number of iterations.                       * ADIO5347
*                                                                       ADIO5348
      RITR = DLOG( GDM * TWO / (DFLOAT(N)*EPSILO) ) / DLOG( TWO )       ADIO5349
      K = IDINT( RITR )                                                 ADIO5350
      ITR = K + 1                                                       ADIO5351
      IF ( RITR .EQ. DFLOAT( K ) ) ITR = ITR - 1                        ADIO5352
*                                                                       ADIO5353
*     Begin the iterations.                                           * ADIO5354
*                                                                       ADIO5355
      IRP1 = 0                                                          ADIO5356
      DO 230 I3 = 1, ITR                                                ADIO5357
*                                                                       ADIO5358
*        Bisect the diagonals.                                        * ADIO5359
*                                                                       ADIO5360
         IF ( IRP1 .NE. 0 ) GO TO  80                                   ADIO5361
         DO 60 I1 = 1, NDG                                              ADIO5362
            I2 = 1 - I1 + NV                                            ADIO5363
   40       SC1 = HALF                                                  ADIO5364
            CALL DSCALC( N, SC1, CPR, I1, NV, SC1, CPR, I2, NV,         ADIO5365
     +                   BP, 1, 1 )                                     ADIO5366
            DO 50 J = 1, N                                              ADIO5367
               FVB(J) = FNC( BP, J )                                    ADIO5368
               WA1(J) = DSIGN( ONE, FVB(J) )                            ADIO5369
   50       CONTINUE                                                    ADIO5370
*                                                                       ADIO5371
*           Stopping test.                                            * ADIO5372
*           The solution has been found within the required accuracy. * ADIO5373
*                                                                       ADIO5374
            TEST = IDINNC( N, FVB, EPSILO )                             ADIO5375
            IF ( TEST ) GO TO 270                                       ADIO5376
*                                                                       ADIO5377
*           Change vertices.                                          * ADIO5378
*                                                                       ADIO5379
            I = IDCOMC( N, WA1, C, NV )                                 ADIO5380
            IF ( I .EQ. 0 ) GO TO 60                                    ADIO5381
            CALL DCOPY( N, BP, 1, CPR(I,1), NV )                        ADIO5382
*           IF (I .EQ. I1 .OR. I .EQ. I2) GO TO 40                      ADIO5383
   60    CONTINUE                                                       ADIO5384
*                                                                       ADIO5385
*        Compute the length of the longest diagonal, GDG.             * ADIO5386
*                                                                       ADIO5387
         DO 70 I1 = 1, NDG                                              ADIO5388
            I2 = 1 - I1 + NV                                            ADIO5389
            SC1 = ONE                                                   ADIO5390
            SC2 = - ONE                                                 ADIO5391
            CALL DSCALC( N, SC1, CPR, I1, NV, SC2, CPR, I2, NV,         ADIO5392
     +                   WA1, 1, 1 )                                    ADIO5393
            DG(I1) = DNRM2( N, WA1, 1 )                                 ADIO5394
   70    CONTINUE                                                       ADIO5395
         I = IDAMAX( NDG, DG, 1 )                                       ADIO5396
         GDG = DG( I )                                                  ADIO5397
*                                                                       ADIO5398
*        Determine if  GDG  is less than  ZETA.                       * ADIO5399
*                                                                       ADIO5400
         IF ( GDG .LT. ZETA ) THEN                                      ADIO5401
            INF2 = 3                                                    ADIO5402
            GO TO 250                                                   ADIO5403
         ENDIF                                                          ADIO5404
*                                                                       ADIO5405
   80    IRP1 = 0                                                       ADIO5406
*                                                                       ADIO5407
*        Construct the indexing array, A.                             * ADIO5408
*                                                                       ADIO5409
         DO 90 I = 1, NV                                                ADIO5410
            A(I) = DFLOAT( I )                                          ADIO5411
   90    CONTINUE                                                       ADIO5412
*                                                                       ADIO5413
*        Bisect the proper 1-simplexes.                               * ADIO5414
*                                                                       ADIO5415
         DO 170 J1 = 1, N                                               ADIO5416
            J2 = 2 ** J1 - 2                                            ADIO5417
            J3 = 2 ** ( N - J1 )                                        ADIO5418
            DO 160 J4 = 0, J2, 2                                        ADIO5419
               DO 150 J5 = 1, J3                                        ADIO5420
                  I1 = J4 * J3 + J5                                     ADIO5421
                  I2 = I1 + J3                                          ADIO5422
                  IRP2 = 0                                              ADIO5423
                  SC1 = HALF                                            ADIO5424
                  CALL DSCALC( N, SC1, CPR, I1, NV, SC1, CPR, I2, NV,   ADIO5425
     +                         BP, 1, 1 )                               ADIO5426
                  GO TO 110                                             ADIO5427
*                                                                       ADIO5428
*                 Execute the relaxation procedure.                   * ADIO5429
*                                                                       ADIO5430
  100             IRP2 = IRP2 + 1                                       ADIO5431
                  IRP1 = 1                                              ADIO5432
                  SC1 = TWO                                             ADIO5433
                  SC2 = - ONE                                           ADIO5434
                  CALL DSCALC( N, SC1, CPR, I, NV, SC2, ARP, 1, 1,      ADIO5435
     +                         BP, 1, 1 )                               ADIO5436
  110             DO 120 J = 1, N                                       ADIO5437
                     WA3(J) = ZERO                                      ADIO5438
                     FVB(J) = FNC( BP, J )                              ADIO5439
                     IF ( FVB(J) .EQ. ZERO ) WA3(J) = DFLOAT( J )       ADIO5440
                     WA1(J) = DSIGN( ONE, FVB(J) )                      ADIO5441
  120             CONTINUE                                              ADIO5442
*                                                                       ADIO5443
*                 Stopping test.                                      * ADIO5444
*                 The  solution has been  found within  the  required * ADIO5445
*                 accuracy.                                           * ADIO5446
*                                                                       ADIO5447
                  TEST =  IDINNC( N, FVB, EPSILO )                      ADIO5448
                  IF ( TEST ) GO TO 270                                 ADIO5449
*                                                                       ADIO5450
*                 Change vertices.                                    * ADIO5451
*                                                                       ADIO5452
                  I = IDCOMC ( N, WA1, C, NV )                          ADIO5453
                  IF ( I .EQ. 0 ) GO TO 150                             ADIO5454
                  DO 130 K = 1, N                                       ADIO5455
                     J = IDINT( WA3(K) )                                ADIO5456
                     IF ( WA3(K) .EQ. ZERO ) GO TO 130                  ADIO5457
                     M = I - IDINT( C(I,J) * TWO ** ( N - J ) )         ADIO5458
                     SC1 = ONE                                          ADIO5459
                     SC2 = - ONE                                        ADIO5460
                     CALL DSCALC( N, SC1, CPR, I, NV,                   ADIO5461
     +                            SC2, CPR, M, NV, WA2, 1, 1 )          ADIO5462
                     TEST =  IDINNC( N, WA2, EPSMCH )                   ADIO5463
                     IF ( TEST ) GO TO 140                              ADIO5464
  130             CONTINUE                                              ADIO5465
                  CALL DCOPY( N, CPR(I,1), NV, ARP, 1 )                 ADIO5466
                  CALL DCOPY( N, BP, 1, CPR(I,1), NV )                  ADIO5467
                  A(I) = ZERO                                           ADIO5468
  140             IF ( I .NE. I1 .AND. I .NE. I2                        ADIO5469
     +                           .AND. IRP2 .LT. NIRP ) GO TO 100       ADIO5470
  150          CONTINUE                                                 ADIO5471
  160       CONTINUE                                                    ADIO5472
  170    CONTINUE                                                       ADIO5473
*                                                                       ADIO5474
*        Compute the length of the longest diagonal, GDG.             * ADIO5475
*                                                                       ADIO5476
         DO 180 I1 = 1, NDG                                             ADIO5477
            I2 = 1 - I1 + NV                                            ADIO5478
            SC1 = ONE                                                   ADIO5479
            SC2 = - ONE                                                 ADIO5480
            CALL DSCALC( N, SC1, CPR, I1, NV, SC2, CPR, I2, NV,         ADIO5481
     +                   WA1, 1, 1 )                                    ADIO5482
            DG(I1) = DNRM2( N, WA1, 1 )                                 ADIO5483
  180    CONTINUE                                                       ADIO5484
         I = IDAMAX( NDG, DG, 1 )                                       ADIO5485
         GDG = DG( I )                                                  ADIO5486
*                                                                       ADIO5487
*        Determine if  GDG  is less than  ZETA.                       * ADIO5488
*                                                                       ADIO5489
         IF ( GDG .LT. ZETA ) THEN                                      ADIO5490
            INF2 = 3                                                    ADIO5491
            GO TO 250                                                   ADIO5492
         ENDIF                                                          ADIO5493
*                                                                       ADIO5494
         K = 0                                                          ADIO5495
         DO 190 I = 1, NV                                               ADIO5496
            IF ( A(I) .NE. ZERO ) K = K + 1                             ADIO5497
  190    CONTINUE                                                       ADIO5498
         IF ( K .EQ. 0 .OR. IRP1 .EQ. 0 ) THEN                          ADIO5499
            IRP1 = 0                                                    ADIO5500
            GO TO 230                                                   ADIO5501
         ENDIF                                                          ADIO5502
*                                                                       ADIO5503
*        Reconstruct the refined Characteristic  N-Polyhedron in such * ADIO5504
*        a way that its vertices are  the vertices of a scaled trans- * ADIO5505
*        lation of the unit N-cube.                                   * ADIO5506
*                                                                       ADIO5507
         CALL DCOPY( NNV, CPR(1,1), 1, WM(1,1), 1 )                     ADIO5508
         CALL DMNLGC( N, CPR, NV, WA1, WA2 )                            ADIO5509
         DO 220 I1 = 1, NV                                              ADIO5510
            DO 200 J = 1, N                                             ADIO5511
               BP(J) = WA1(J) + B(I1,J) * WA2(J)                        ADIO5512
  200       CONTINUE                                                    ADIO5513
            I = IDCOMC( N, BP, WM, NV )                                 ADIO5514
            IF ( I .NE. 0 ) GO TO 220                                   ADIO5515
            DO 210 J = 1, N                                             ADIO5516
               FVB(J) = FNC( BP, J )                                    ADIO5517
               WA3(J) = DSIGN( ONE, FVB(J) )                            ADIO5518
  210       CONTINUE                                                    ADIO5519
*                                                                       ADIO5520
*           Stopping test.                                            * ADIO5521
*           The solution has been found within the required accuracy. * ADIO5522
*                                                                       ADIO5523
            TEST = IDINNC( N, FVB, EPSILO )                             ADIO5524
            IF ( TEST ) GO TO 270                                       ADIO5525
*                                                                       ADIO5526
*           Change vertices.                                          * ADIO5527
*                                                                       ADIO5528
            I = IDCOMC( N, WA3, C, NV )                                 ADIO5529
            IF ( I .EQ. 0 ) GO TO 220                                   ADIO5530
            CALL DCOPY( N, BP, 1, CPR(I,1), NV )                        ADIO5531
  220    CONTINUE                                                       ADIO5532
  230 CONTINUE                                                          ADIO5533
*                                                                       ADIO5534
      INF2 = 2                                                          ADIO5535
*                                                                       ADIO5536
*     Find the longest diagonal of the refined Characteristic N-Poly- * ADIO5537
*     hedron and take its midpoint as the final approximate solution. * ADIO5538
*                                                                       ADIO5539
      DO 240 I1 = 1, NDG                                                ADIO5540
         I2 = 1 - I1 + NV                                               ADIO5541
         SC1 = ONE                                                      ADIO5542
         SC2 = - ONE                                                    ADIO5543
         CALL DSCALC( N, SC1, CPR, I1, NV, SC2, CPR, I2, NV, WA1, 1, 1) ADIO5544
         DG(I1) = DNRM2( N, WA1, 1 )                                    ADIO5545
  240 CONTINUE                                                          ADIO5546
      I = IDAMAX( NDG, DG, 1 )                                          ADIO5547
  250 I1 = 1 - I + NV                                                   ADIO5548
      SC1 = HALF                                                        ADIO5549
      CALL DSCALC( N, SC1, CPR, I, NV, SC1, CPR, I1, NV, BP, 1, 1 )     ADIO5550
      DO 260 J = 1, N                                                   ADIO5551
         FVB(J) = FNC( BP, J )                                          ADIO5552
  260 CONTINUE                                                          ADIO5553
*                                                                       ADIO5554
*     Stopping test.                                                  * ADIO5555
*     The solution has been found within the required accuracy.       * ADIO5556
*                                                                       ADIO5557
      TEST =  IDINNC( N, FVB, EPSILO )                                  ADIO5558
      IF ( TEST ) GO TO 270                                             ADIO5559
*                                                                       ADIO5560
      RETURN                                                            ADIO5561
  270 INF2 = 1                                                          ADIO5562
      RETURN                                                            ADIO5563
*                                                                       ADIO5564
*     Last statement of the subroutine GENBIS.                        * ADIO5565
*                                                                       ADIO5566
      END                                                               ADIO5567
*---------------------------------------------------------------------* ADIO5568
*---------------------------------------------------------------------* ADIO5569
*                                                                     * ADIO5570
*             B L A S  -  L I K E     U T I L I T I E S               * ADIO5571
*                                                                     * ADIO5572
*                   CHABIS.  Version of June 1997                     * ADIO5573
*                                                                     * ADIO5574
*                        Michael N. Vrahatis                          * ADIO5575
*                                                                     * ADIO5576
*---------------------------------------------------------------------* ADIO5577
*---------------------------------------------------------------------* ADIO5578
*                                                                       ADIO5579
      LOGICAL FUNCTION IDINNC( N, DX, EPSILO )                          ADIO5580
*                                                                       ADIO5581
*     Determine if  the Infinity Norm of a double precision  N-vector * ADIO5582
*     stored in DX( ) is less than, or equal to, the double precision * ADIO5583
*     positive constant EPSILO; if so, set  IDINNC  equal to " TRUE ";* ADIO5584
*     otherwise, set  IDINNC equal to " FALSE ".                      * ADIO5585
*                                                                       ADIO5586
      IMPLICIT NONE                                                     ADIO5587
      INTRINSIC DABS                                                    ADIO5588
      INTEGER N, I                                                      ADIO5589
      DOUBLE PRECISION DX(1), EPSILO                                    ADIO5590
*                                                                       ADIO5591
      IDINNC = .FALSE.                                                  ADIO5592
      DO 10 I = 1, N                                                    ADIO5593
         IF ( DABS( DX(I) ) .GT. EPSILO ) RETURN                        ADIO5594
   10 CONTINUE                                                          ADIO5595
      IDINNC = .TRUE.                                                   ADIO5596
*                                                                       ADIO5597
      RETURN                                                            ADIO5598
      END                                                               ADIO5599
*---------------------------------------------------------------------* ADIO5600
*                                                                       ADIO5601
      INTEGER FUNCTION IDCOMC( N, DX, DY, INCY )                        ADIO5602
*                                                                       ADIO5603
*     Find the value of I, where I can be I = 1,2,...,INCY, such that * ADIO5604
*     the entries of a double precision N-vector, stored in  DX( J ), * ADIO5605
*     J = 1,2,...,N, coincide with the corresponding double precision * ADIO5606
*     entries  DY( I+(J-1)*INCY )  for all J = 1,2,...,N. If there is * ADIO5607
*     no such value, then return the value of zero.                   * ADIO5608
*                                                                       ADIO5609
      IMPLICIT NONE                                                     ADIO5610
      INTEGER N, INCY, I, K, J                                          ADIO5611
      DOUBLE PRECISION DX(1), DY(1)                                     ADIO5612
*                                                                       ADIO5613
      DO 20 I = 1, INCY                                                 ADIO5614
         K = I                                                          ADIO5615
         DO 10 J = 1, N                                                 ADIO5616
            IF ( DX(J) .NE. DY(K) ) GO TO 20                            ADIO5617
            K = K + INCY                                                ADIO5618
   10    CONTINUE                                                       ADIO5619
         IDCOMC = I                                                     ADIO5620
         RETURN                                                         ADIO5621
   20 CONTINUE                                                          ADIO5622
      IDCOMC = 0                                                        ADIO5623
*                                                                       ADIO5624
      RETURN                                                            ADIO5625
      END                                                               ADIO5626
*---------------------------------------------------------------------* ADIO5627
*                                                                       ADIO5628
      DOUBLE PRECISION FUNCTION DSGN( DV )                              ADIO5629
*                                                                       ADIO5630
*     Transfer the sign of the double precision variable DV in such a * ADIO5631
*     way that if  DV is equal to zero, the sign of  DV will be equal * ADIO5632
*     to zero.                                                        * ADIO5633
*                                                                       ADIO5634
      IMPLICIT NONE                                                     ADIO5635
      INTRINSIC DSIGN                                                   ADIO5636
      DOUBLE PRECISION DV, ZERO, ONE                                    ADIO5637
      PARAMETER ( ZERO = 0.0D0, ONE = 1.0D0 )                           ADIO5638
*                                                                       ADIO5639
      DSGN = DSIGN( ONE, DV )                                           ADIO5640
      IF ( DV .EQ. ZERO ) DSGN = ZERO                                   ADIO5641
*                                                                       ADIO5642
      RETURN                                                            ADIO5643
      END                                                               ADIO5644
*---------------------------------------------------------------------* ADIO5645
*                                                                       ADIO5646
      SUBROUTINE DAVERC( N, DX, INCX, DY )                              ADIO5647
*                                                                       ADIO5648
*     Find the average value for each of the  N vector segments (each * ADIO5649
*     of which contains  INCX  elements)  of the double precision  N- * ADIO5650
*     vector stored in DX( ). Store these values in the double preci- * ADIO5651
*     sion  N-vector  DY( ).                                          * ADIO5652
*                                                                       ADIO5653
      IMPLICIT NONE                                                     ADIO5654
      INTRINSIC MOD, DFLOAT                                             ADIO5655
      INTEGER  N, INCX, M, K, J, K1, K2, I                              ADIO5656
      DOUBLE PRECISION DX(1), DY(1), ZERO, SUM                          ADIO5657
      PARAMETER ( ZERO = 0.0D0 )                                        ADIO5658
*                                                                       ADIO5659
      M = MOD( INCX, 4 )                                                ADIO5660
      K = - INCX                                                        ADIO5661
      DO 50 J = 1, N                                                    ADIO5662
         K = K + INCX                                                   ADIO5663
         SUM = ZERO                                                     ADIO5664
         IF ( M .EQ. 0 ) GO TO 20                                       ADIO5665
         K1 = K + 1                                                     ADIO5666
         K2 = K + M                                                     ADIO5667
         DO 10 I = K1, K2                                               ADIO5668
            SUM = SUM + DX( I )                                         ADIO5669
   10    CONTINUE                                                       ADIO5670
         IF ( INCX .LT. 4 ) GO TO 40                                    ADIO5671
   20    K1 = K + M + 1                                                 ADIO5672
         K2 = K + INCX                                                  ADIO5673
         DO 30 I = K1, K2, 4                                            ADIO5674
            SUM = SUM + DX( I ) + DX( I+1 ) + DX( I+2 ) + DX( I+3 )     ADIO5675
   30    CONTINUE                                                       ADIO5676
   40    DY(J) = SUM / DFLOAT( INCX )                                   ADIO5677
   50 CONTINUE                                                          ADIO5678
*                                                                       ADIO5679
      RETURN                                                            ADIO5680
      END                                                               ADIO5681
*---------------------------------------------------------------------* ADIO5682
*                                                                       ADIO5683
      SUBROUTINE DSCALC( N, V1, DX, LX, INCX, V2, DY, LY, INCY,         ADIO5684
     +                   DZ, LZ, INCZ )                                 ADIO5685
*                                                                       ADIO5686
*     Multiply the double precision variable  V1 by the double preci- * ADIO5687
*     sion N-vector stored in  DX( ), with leading dimension  LX  and * ADIO5688
*     storage increment  INCX ; to the product, add the double preci- * ADIO5689
*     sion variable  V2 multiplied by  the double precision  N-vector * ADIO5690
*     stored in DY( ),with leading dimension LY and storage increment * ADIO5691
*     INCY. Store the result in the double precision N-vector  DZ( ), * ADIO5692
*     with leading dimension  LZ  and storage increment  INCZ.        * ADIO5693
*                                                                       ADIO5694
      IMPLICIT NONE                                                     ADIO5695
      INTRINSIC MOD                                                     ADIO5696
      INTEGER N, LX, INCX, LY, INCY, LZ, INCZ, K, IX, IY, IZ, I         ADIO5697
      DOUBLE PRECISION V1, DX(1), V2, DY(1), DZ(1)                      ADIO5698
*                                                                       ADIO5699
      K = MOD( N, 4 )                                                   ADIO5700
      IX = LX                                                           ADIO5701
      IY = LY                                                           ADIO5702
      IZ = LZ                                                           ADIO5703
      IF ( K .EQ. 0 ) GO TO 20                                          ADIO5704
      DO 10 I = 1, K                                                    ADIO5705
         DZ( IZ ) = V1 * DX( IX ) + V2 * DY( IY )                       ADIO5706
         IX = IX + INCX                                                 ADIO5707
         IY = IY + INCY                                                 ADIO5708
         IZ = IZ + INCZ                                                 ADIO5709
   10 CONTINUE                                                          ADIO5710
      IF ( N .LT. 4 ) RETURN                                            ADIO5711
   20 DO 30 I = K, N-1, 4                                               ADIO5712
         DZ( IZ ) = V1 * DX( IX ) + V2 * DY( IY )                       ADIO5713
         IX = IX + INCX                                                 ADIO5714
         IY = IY + INCY                                                 ADIO5715
         IZ = IZ + INCZ                                                 ADIO5716
         DZ( IZ ) = V1 * DX( IX ) + V2 * DY( IY )                       ADIO5717
         IX = IX + INCX                                                 ADIO5718
         IY = IY + INCY                                                 ADIO5719
         IZ = IZ + INCZ                                                 ADIO5720
         DZ( IZ ) = V1 * DX( IX ) + V2 * DY( IY )                       ADIO5721
         IX = IX + INCX                                                 ADIO5722
         IY = IY + INCY                                                 ADIO5723
         IZ = IZ + INCZ                                                 ADIO5724
         DZ( IZ ) = V1 * DX( IX ) + V2 * DY( IY )                       ADIO5725
         IX = IX + INCX                                                 ADIO5726
         IY = IY + INCY                                                 ADIO5727
         IZ = IZ + INCZ                                                 ADIO5728
   30 CONTINUE                                                          ADIO5729
*                                                                       ADIO5730
      RETURN                                                            ADIO5731
      END                                                               ADIO5732
*---------------------------------------------------------------------* ADIO5733
*                                                                       ADIO5734
      SUBROUTINE DMNLGC( N, DX, INCX, DMN, DLG )                        ADIO5735
*                                                                     * ADIO5736
*     Find the maximum value, and the difference between  the maximum * ADIO5737
*     and minimum values, within each of the  N vector segments (each * ADIO5738
*     of which contains  INCX  elements) of  the double precision  N- * ADIO5739
*     vector stored in  DX( ). Store  these values in the double pre- * ADIO5740
*     cision  N-vectors  DMN( ) and  DLG( ),  respectively.           * ADIO5741
*                                                                       ADIO5742
      IMPLICIT NONE                                                     ADIO5743
      INTRINSIC DMIN1, DMAX1                                            ADIO5744
      INTEGER N, INCX, K, J, I                                          ADIO5745
      DOUBLE PRECISION DX(1), DMN(1), DLG(1), DMIN, DMAX, X             ADIO5746
*                                                                       ADIO5747
      K = - INCX                                                        ADIO5748
      DO 20 J = 1, N                                                    ADIO5749
         K = K + INCX                                                   ADIO5750
         DMIN = DX( K + 1 )                                             ADIO5751
         DMAX = DMIN                                                    ADIO5752
         DO 10 I = K+2, K+INCX                                          ADIO5753
            X = DX( I )                                                 ADIO5754
            DMIN = DMIN1( DMIN, X )                                     ADIO5755
            DMAX = DMAX1( DMAX, X )                                     ADIO5756
   10    CONTINUE                                                       ADIO5757
         DMN(J) = DMIN                                                  ADIO5758
         DLG(J) = DMAX - DMIN                                           ADIO5759
   20 CONTINUE                                                          ADIO5760
*                                                                       ADIO5761
      RETURN                                                            ADIO5762
      END                                                               ADIO5763
                                                                        ADIO5764
*---------------------------------------------------------------------* ADIO5765
*---------------------------------------------------------------------* ADIO5766
*                                                                     * ADIO5767
*                     B L A S      U T I L I T I E S                  * ADIO5768
*                                                                     * ADIO5769
*---------------------------------------------------------------------* ADIO5770
*---------------------------------------------------------------------* ADIO5771
*                                                                       ADIO5772
      subroutine  dcopy(n,dx,incx,dy,incy)                              ADIO5773
c                                                                       ADIO5774
c     copies a vector, x, to a vector, y.                               ADIO5775
c     uses unrolled loops for increments equal to one.                  ADIO5776
c     jack dongarra, linpack, 3/11/78.                                  ADIO5777
c                                                                       ADIO5778
      IMPLICIT NONE                                                     ADIO5779
      double precision dx(1),dy(1)                                      ADIO5780
      integer i,incx,incy,ix,iy,m,mp1,n                                 ADIO5781
c                                                                       ADIO5782
      if(n.le.0)return                                                  ADIO5783
      if(incx.eq.1.and.incy.eq.1)go to 20                               ADIO5784
c                                                                       ADIO5785
c        code for unequal increments or equal increments                ADIO5786
c          not equal to 1                                               ADIO5787
c                                                                       ADIO5788
      ix = 1                                                            ADIO5789
      iy = 1                                                            ADIO5790
      if(incx.lt.0)ix = (-n+1)*incx + 1                                 ADIO5791
      if(incy.lt.0)iy = (-n+1)*incy + 1                                 ADIO5792
      do 10 i = 1,n                                                     ADIO5793
        dy(iy) = dx(ix)                                                 ADIO5794
        ix = ix + incx                                                  ADIO5795
        iy = iy + incy                                                  ADIO5796
   10 continue                                                          ADIO5797
      return                                                            ADIO5798
c                                                                       ADIO5799
c        code for both increments equal to 1                            ADIO5800
c                                                                       ADIO5801
c                                                                       ADIO5802
c        clean-up loop                                                  ADIO5803
c                                                                       ADIO5804
   20 m = mod(n,7)                                                      ADIO5805
      if( m .eq. 0 ) go to 40                                           ADIO5806
      do 30 i = 1,m                                                     ADIO5807
        dy(i) = dx(i)                                                   ADIO5808
   30 continue                                                          ADIO5809
      if( n .lt. 7 ) return                                             ADIO5810
   40 mp1 = m + 1                                                       ADIO5811
      do 50 i = mp1,n,7                                                 ADIO5812
        dy(i) = dx(i)                                                   ADIO5813
        dy(i + 1) = dx(i + 1)                                           ADIO5814
        dy(i + 2) = dx(i + 2)                                           ADIO5815
        dy(i + 3) = dx(i + 3)                                           ADIO5816
        dy(i + 4) = dx(i + 4)                                           ADIO5817
        dy(i + 5) = dx(i + 5)                                           ADIO5818
        dy(i + 6) = dx(i + 6)                                           ADIO5819
   50 continue                                                          ADIO5820
      return                                                            ADIO5821
      end                                                               ADIO5822
                                                                        ADIO5823
*---------------------------------------------------------------------* ADIO5824
*                                                                       ADIO5825
      double precision function dnrm2 ( n, dx, incx)                    ADIO5826
      integer i, incx, ix, j, n, next                                   ADIO5827
      double precision  dx(1), cutlo, cuthi, hitest, sum, xmax,zero,one ADIO5828
                                                                        ADIO5829
!---------------------------------------------------------------------- ADIO5830
!     double precision dlamch                                           ADIO5831
!     external dlamch                                                   ADIO5832
!---------------------------------------------------------------------- ADIO5833
                                                                        ADIO5834
      data   zero, one /0.0d0, 1.0d0/                                   ADIO5835
c                                                                       ADIO5836
c     euclidean norm of the n-vector stored in dx() with storage        ADIO5837
c     increment incx .                                                  ADIO5838
c     if    n .le. 0 return with result = 0.                            ADIO5839
c     if n .ge. 1 then incx must be .ge. 1                              ADIO5840
c                                                                       ADIO5841
c           c.l.lawson, 1978 jan 08                                     ADIO5842
c     modified to correct failure to update ix, 1/25/92.                ADIO5843
c     modified 3/93 to return if incx .le. 0.                           ADIO5844
c                                                                       ADIO5845
c     four phase method     using two built-in constants that are       ADIO5846
c     hopefully applicable to all machines.                             ADIO5847
c         cutlo = maximum of  dsqrt(u/eps)  over all known machines.    ADIO5848
c         cuthi = minimum of  dsqrt(v)      over all known machines.    ADIO5849
c     where                                                             ADIO5850
c         eps = smallest no. such that eps + 1. .gt. 1.                 ADIO5851
c         u   = smallest positive no.   (underflow limit)               ADIO5852
c         v   = largest  no.            (overflow  limit)               ADIO5853
c                                                                       ADIO5854
c     brief outline of algorithm..                                      ADIO5855
c                                                                       ADIO5856
c     phase 1    scans zero components.                                 ADIO5857
c     move to phase 2 when a component is nonzero and .le. cutlo        ADIO5858
c     move to phase 3 when a component is .gt. cutlo                    ADIO5859
c     move to phase 4 when a component is .ge. cuthi/m                  ADIO5860
c     where m = n for x() real and m = 2*n for complex.                 ADIO5861
c                                                                       ADIO5862
c     values for cutlo and cuthi..                                      ADIO5863
c     from the environmental parameters listed in the imsl converter    ADIO5864
c     document the limiting values are as follows..                     ADIO5865
c     cutlo, s.p.   u/eps = 2**(-102) for  honeywell.  close seconds areADIO5866
c                   univac and dec at 2**(-103)                         ADIO5867
c                   thus cutlo = 2**(-51) = 4.44089e-16                 ADIO5868
c     cuthi, s.p.   v = 2**127 for univac, honeywell, and dec.          ADIO5869
c                   thus cuthi = 2**(63.5) = 1.30438e19                 ADIO5870
c     cutlo, d.p.   u/eps = 2**(-67) for honeywell and dec.             ADIO5871
c                   thus cutlo = 2**(-33.5) = 8.23181d-11               ADIO5872
c     cuthi, d.p.   same as s.p.  cuthi = 1.30438d19                    ADIO5873
c     data cutlo, cuthi / 8.232d-11,  1.304d19 /                        ADIO5874
c     data cutlo, cuthi / 4.441e-16,  1.304e19 /                        ADIO5875
      data cutlo, cuthi / 8.232d-11,  1.304d19 /                        ADIO5876
                                                                        ADIO5877
!---------------------------------------------------------------------- ADIO5878
!     CUTLO = DSQRT(DLAMCH('U')/DLAMCH('P'))                            ADIO5879
!     CUTHI = DSQRT(DLAMCH('O'))                                        ADIO5880
!---------------------------------------------------------------------- ADIO5881
                                                                        ADIO5882
      if(n .gt. 0 .and. incx.gt.0) go to 10                             ADIO5883
         dnrm2  = zero                                                  ADIO5884
         go to 300                                                      ADIO5885
c                                                                       ADIO5886
   10 assign 30 to next                                                 ADIO5887
      sum = zero                                                        ADIO5888
      i = 1                                                             ADIO5889
      ix = 1                                                            ADIO5890
c                                                 begin main loop       ADIO5891
   20    go to next,(30, 50, 70, 110)                                   ADIO5892
   30 if( dabs(dx(i)) .gt. cutlo) go to 85                              ADIO5893
      assign 50 to next                                                 ADIO5894
      xmax = zero                                                       ADIO5895
c                                                                       ADIO5896
c                        phase 1.  sum is zero                          ADIO5897
c                                                                       ADIO5898
   50 if( dx(i) .eq. zero) go to 200                                    ADIO5899
      if( dabs(dx(i)) .gt. cutlo) go to 85                              ADIO5900
c                                                                       ADIO5901
c                                prepare for phase 2.                   ADIO5902
      assign 70 to next                                                 ADIO5903
      go to 105                                                         ADIO5904
c                                                                       ADIO5905
c                                prepare for phase 4.                   ADIO5906
c                                                                       ADIO5907
  100 continue                                                          ADIO5908
      ix = j                                                            ADIO5909
      assign 110 to next                                                ADIO5910
      sum = (sum / dx(i)) / dx(i)                                       ADIO5911
  105 xmax = dabs(dx(i))                                                ADIO5912
      go to 115                                                         ADIO5913
c                                                                       ADIO5914
c                   phase 2.  sum is small.                             ADIO5915
c                             scale to avoid destructive underflow.     ADIO5916
c                                                                       ADIO5917
   70 if( dabs(dx(i)) .gt. cutlo ) go to 75                             ADIO5918
c                                                                       ADIO5919
c                     common code for phases 2 and 4.                   ADIO5920
c                     in phase 4 sum is large.  scale to avoid overflow.ADIO5921
c                                                                       ADIO5922
  110 if( dabs(dx(i)) .le. xmax ) go to 115                             ADIO5923
         sum = one + sum * (xmax / dx(i))**2                            ADIO5924
         xmax = dabs(dx(i))                                             ADIO5925
         go to 200                                                      ADIO5926
c                                                                       ADIO5927
  115 sum = sum + (dx(i)/xmax)**2                                       ADIO5928
      go to 200                                                         ADIO5929
c                                                                       ADIO5930
c                                                                       ADIO5931
c                  prepare for phase 3.                                 ADIO5932
c                                                                       ADIO5933
   75 sum = (sum * xmax) * xmax                                         ADIO5934
c                                                                       ADIO5935
c                                                                       ADIO5936
c     for real or d.p. set hitest = cuthi/n                             ADIO5937
c     for complex      set hitest = cuthi/(2*n)                         ADIO5938
c                                                                       ADIO5939
   85 hitest = cuthi/float( n )                                         ADIO5940
c                                                                       ADIO5941
c                   phase 3.  sum is mid-range.  no scaling.            ADIO5942
c                                                                       ADIO5943
      do 95 j = ix,n                                                    ADIO5944
      if(dabs(dx(i)) .ge. hitest) go to 100                             ADIO5945
         sum = sum + dx(i)**2                                           ADIO5946
         i = i + incx                                                   ADIO5947
   95 continue                                                          ADIO5948
      dnrm2 = dsqrt( sum )                                              ADIO5949
      go to 300                                                         ADIO5950
c                                                                       ADIO5951
  200 continue                                                          ADIO5952
      ix = ix + 1                                                       ADIO5953
      i = i + incx                                                      ADIO5954
      if( ix .le. n ) go to 20                                          ADIO5955
c                                                                       ADIO5956
c              end of main loop.                                        ADIO5957
c                                                                       ADIO5958
c              compute square root and adjust for scaling.              ADIO5959
c                                                                       ADIO5960
      dnrm2 = xmax * dsqrt(sum)                                         ADIO5961
  300 continue                                                          ADIO5962
      return                                                            ADIO5963
      end                                                               ADIO5964
*---------------------------------------------------------------------* ADIO5965
*                                                                       ADIO5966
      integer function idamax(n,dx,incx)                                ADIO5967
c                                                                       ADIO5968
c     finds the index of element having max. absolute value.            ADIO5969
c     jack dongarra, linpack, 3/11/78.                                  ADIO5970
c     modified 3/93 to return if incx .le. 0.                           ADIO5971
c                                                                       ADIO5972
      double precision dx(1),dmax                                       ADIO5973
      integer i,incx,ix,n                                               ADIO5974
c                                                                       ADIO5975
      idamax = 0                                                        ADIO5976
      if( n.lt.1 .or. incx.le.0 ) return                                ADIO5977
      idamax = 1                                                        ADIO5978
      if(n.eq.1)return                                                  ADIO5979
      if(incx.eq.1)go to 20                                             ADIO5980
c                                                                       ADIO5981
c        code for increment not equal to 1                              ADIO5982
c                                                                       ADIO5983
      ix = 1                                                            ADIO5984
      dmax = dabs(dx(1))                                                ADIO5985
      ix = ix + incx                                                    ADIO5986
      do 10 i = 2,n                                                     ADIO5987
         if(dabs(dx(ix)).le.dmax) go to 5                               ADIO5988
         idamax = i                                                     ADIO5989
         dmax = dabs(dx(ix))                                            ADIO5990
    5    ix = ix + incx                                                 ADIO5991
   10 continue                                                          ADIO5992
      return                                                            ADIO5993
c                                                                       ADIO5994
c        code for increment equal to 1                                  ADIO5995
c                                                                       ADIO5996
   20 dmax = dabs(dx(1))                                                ADIO5997
      do 30 i = 2,n                                                     ADIO5998
         if(dabs(dx(i)).le.dmax) go to 30                               ADIO5999
         idamax = i                                                     ADIO6000
         dmax = dabs(dx(i))                                             ADIO6001
   30 continue                                                          ADIO6002
      return                                                            ADIO6003
      end                                                               ADIO6004
*----------------------------------------------------------------------*ADIO6005
                                                                        ADIO6006
      DOUBLE PRECISION FUNCTION DLAMCH( CMACH )                         ADIO6007
*                                                                       ADIO6008
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6009
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6010
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6011
*     October 31, 1992                                                  ADIO6012
*                                                                       ADIO6013
*     .. Scalar Arguments ..                                            ADIO6014
      CHARACTER          CMACH                                          ADIO6015
*     ..                                                                ADIO6016
*                                                                       ADIO6017
*  Purpose                                                              ADIO6018
*  =======                                                              ADIO6019
*                                                                       ADIO6020
*  DLAMCH determines double precision machine parameters.               ADIO6021
*                                                                       ADIO6022
*  Arguments                                                            ADIO6023
*  =========                                                            ADIO6024
*                                                                       ADIO6025
*  CMACH   (input) CHARACTER*1                                          ADIO6026
*          Specifies the value to be returned by DLAMCH:                ADIO6027
*          = 'E' or 'e',   DLAMCH := eps                                ADIO6028
*          = 'S' or 's ,   DLAMCH := sfmin                              ADIO6029
*          = 'B' or 'b',   DLAMCH := base                               ADIO6030
*          = 'P' or 'p',   DLAMCH := eps*base                           ADIO6031
*          = 'N' or 'n',   DLAMCH := t                                  ADIO6032
*          = 'R' or 'r',   DLAMCH := rnd                                ADIO6033
*          = 'M' or 'm',   DLAMCH := emin                               ADIO6034
*          = 'U' or 'u',   DLAMCH := rmin                               ADIO6035
*          = 'L' or 'l',   DLAMCH := emax                               ADIO6036
*          = 'O' or 'o',   DLAMCH := rmax                               ADIO6037
*                                                                       ADIO6038
*          where                                                        ADIO6039
*                                                                       ADIO6040
*          eps   = relative machine precision                           ADIO6041
*          sfmin = safe minimum, such that 1/sfmin does not overflow    ADIO6042
*          base  = base of the machine                                  ADIO6043
*          prec  = eps*base                                             ADIO6044
*          t     = number of (base) digits in the mantissa              ADIO6045
*          rnd   = 1.0 when rounding occurs in addition, 0.0 otherwise  ADIO6046
*          emin  = minimum exponent before (gradual) underflow          ADIO6047
*          rmin  = underflow threshold - base**(emin-1)                 ADIO6048
*          emax  = largest exponent before overflow                     ADIO6049
*          rmax  = overflow threshold  - (base**emax)*(1-eps)           ADIO6050
*                                                                       ADIO6051
* ===================================================================== ADIO6052
*                                                                       ADIO6053
*     .. Parameters ..                                                  ADIO6054
      DOUBLE PRECISION   ONE, ZERO                                      ADIO6055
      PARAMETER          ( ONE = 1.0D+0, ZERO = 0.0D+0 )                ADIO6056
*     ..                                                                ADIO6057
*     .. Local Scalars ..                                               ADIO6058
      LOGICAL            FIRST, LRND                                    ADIO6059
      INTEGER            BETA, IMAX, IMIN, IT                           ADIO6060
      DOUBLE PRECISION   BASE, EMAX, EMIN, EPS, PREC, RMACH, RMAX, RMIN,ADIO6061
     $                   RND, SFMIN, SMALL, T                           ADIO6062
*     ..                                                                ADIO6063
*     .. External Functions ..                                          ADIO6064
      LOGICAL            LSAME                                          ADIO6065
      EXTERNAL           LSAME                                          ADIO6066
*     ..                                                                ADIO6067
*     .. External Subroutines ..                                        ADIO6068
      EXTERNAL           DLAMC2                                         ADIO6069
*     ..                                                                ADIO6070
*     .. Save statement ..                                              ADIO6071
      SAVE               FIRST, EPS, SFMIN, BASE, T, RND, EMIN, RMIN,   ADIO6072
     $                   EMAX, RMAX, PREC                               ADIO6073
*     ..                                                                ADIO6074
*     .. Data statements ..                                             ADIO6075
      DATA               FIRST / .TRUE. /                               ADIO6076
*     ..                                                                ADIO6077
*     .. Executable Statements ..                                       ADIO6078
*                                                                       ADIO6079
      IF( FIRST ) THEN                                                  ADIO6080
         FIRST = .FALSE.                                                ADIO6081
         CALL DLAMC2( BETA, IT, LRND, EPS, IMIN, RMIN, IMAX, RMAX )     ADIO6082
         BASE = BETA                                                    ADIO6083
         T = IT                                                         ADIO6084
         IF( LRND ) THEN                                                ADIO6085
            RND = ONE                                                   ADIO6086
            EPS = ( BASE**( 1-IT ) ) / 2                                ADIO6087
         ELSE                                                           ADIO6088
            RND = ZERO                                                  ADIO6089
            EPS = BASE**( 1-IT )                                        ADIO6090
         END IF                                                         ADIO6091
         PREC = EPS*BASE                                                ADIO6092
         EMIN = IMIN                                                    ADIO6093
         EMAX = IMAX                                                    ADIO6094
         SFMIN = RMIN                                                   ADIO6095
         SMALL = ONE / RMAX                                             ADIO6096
         IF( SMALL.GE.SFMIN ) THEN                                      ADIO6097
*                                                                       ADIO6098
*           Use SMALL plus a bit, to avoid the possibility of rounding  ADIO6099
*           causing overflow when computing  1/sfmin.                   ADIO6100
*                                                                       ADIO6101
            SFMIN = SMALL*( ONE+EPS )                                   ADIO6102
         END IF                                                         ADIO6103
      END IF                                                            ADIO6104
*                                                                       ADIO6105
      IF( LSAME( CMACH, 'E' ) ) THEN                                    ADIO6106
         RMACH = EPS                                                    ADIO6107
      ELSE IF( LSAME( CMACH, 'S' ) ) THEN                               ADIO6108
         RMACH = SFMIN                                                  ADIO6109
      ELSE IF( LSAME( CMACH, 'B' ) ) THEN                               ADIO6110
         RMACH = BASE                                                   ADIO6111
      ELSE IF( LSAME( CMACH, 'P' ) ) THEN                               ADIO6112
         RMACH = PREC                                                   ADIO6113
      ELSE IF( LSAME( CMACH, 'N' ) ) THEN                               ADIO6114
         RMACH = T                                                      ADIO6115
      ELSE IF( LSAME( CMACH, 'R' ) ) THEN                               ADIO6116
         RMACH = RND                                                    ADIO6117
      ELSE IF( LSAME( CMACH, 'M' ) ) THEN                               ADIO6118
         RMACH = EMIN                                                   ADIO6119
      ELSE IF( LSAME( CMACH, 'U' ) ) THEN                               ADIO6120
         RMACH = RMIN                                                   ADIO6121
      ELSE IF( LSAME( CMACH, 'L' ) ) THEN                               ADIO6122
         RMACH = EMAX                                                   ADIO6123
      ELSE IF( LSAME( CMACH, 'O' ) ) THEN                               ADIO6124
         RMACH = RMAX                                                   ADIO6125
      END IF                                                            ADIO6126
*                                                                       ADIO6127
      DLAMCH = RMACH                                                    ADIO6128
      RETURN                                                            ADIO6129
*                                                                       ADIO6130
*     End of DLAMCH                                                     ADIO6131
*                                                                       ADIO6132
      END                                                               ADIO6133
*                                                                       ADIO6134
************************************************************************ADIO6135
*                                                                       ADIO6136
      SUBROUTINE DLAMC1( BETA, T, RND, IEEE1 )                          ADIO6137
*                                                                       ADIO6138
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6139
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6140
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6141
*     October 31, 1992                                                  ADIO6142
*                                                                       ADIO6143
*     .. Scalar Arguments ..                                            ADIO6144
      LOGICAL            IEEE1, RND                                     ADIO6145
      INTEGER            BETA, T                                        ADIO6146
*     ..                                                                ADIO6147
*                                                                       ADIO6148
*  Purpose                                                              ADIO6149
*  =======                                                              ADIO6150
*                                                                       ADIO6151
*  DLAMC1 determines the machine parameters given by BETA, T, RND, and  ADIO6152
*  IEEE1.                                                               ADIO6153
*                                                                       ADIO6154
*  Arguments                                                            ADIO6155
*  =========                                                            ADIO6156
*                                                                       ADIO6157
*  BETA    (output) INTEGER                                             ADIO6158
*          The base of the machine.                                     ADIO6159
*                                                                       ADIO6160
*  T       (output) INTEGER                                             ADIO6161
*          The number of ( BETA ) digits in the mantissa.               ADIO6162
*                                                                       ADIO6163
*  RND     (output) LOGICAL                                             ADIO6164
*          Specifies whether proper rounding  ( RND = .TRUE. )  or      ADIO6165
*          chopping  ( RND = .FALSE. )  occurs in addition. This may notADIO6166
*          be a reliable guide to the way in which the machine performs ADIO6167
*          its arithmetic.                                              ADIO6168
*                                                                       ADIO6169
*  IEEE1   (output) LOGICAL                                             ADIO6170
*          Specifies whether rounding appears to be done in the IEEE    ADIO6171
*          'round to nearest' style.                                    ADIO6172
*                                                                       ADIO6173
*  Further Details                                                      ADIO6174
*  ===============                                                      ADIO6175
*                                                                       ADIO6176
*  The routine is based on the routine  ENVRON  by Malcolm and          ADIO6177
*  incorporates suggestions by Gentleman and Marovich. See              ADIO6178
*                                                                       ADIO6179
*     Malcolm M. A. (1972) Algorithms to reveal properties of           ADIO6180
*        floating-point arithmetic. Comms. of the ACM, 15, 949-951.     ADIO6181
*                                                                       ADIO6182
*     Gentleman W. M. and Marovich S. B. (1974) More on algorithms      ADIO6183
*        that reveal properties of floating point arithmetic units.     ADIO6184
*        Comms. of the ACM, 17, 276-277.                                ADIO6185
*                                                                       ADIO6186
* ===================================================================== ADIO6187
*                                                                       ADIO6188
*     .. Local Scalars ..                                               ADIO6189
      LOGICAL            FIRST, LIEEE1, LRND                            ADIO6190
      INTEGER            LBETA, LT                                      ADIO6191
      DOUBLE PRECISION   A, B, C, F, ONE, QTR, SAVEC, T1, T2            ADIO6192
*     ..                                                                ADIO6193
*     .. External Functions ..                                          ADIO6194
      DOUBLE PRECISION   DLAMC3                                         ADIO6195
      EXTERNAL           DLAMC3                                         ADIO6196
*     ..                                                                ADIO6197
*     .. Save statement ..                                              ADIO6198
      SAVE               FIRST, LIEEE1, LBETA, LRND, LT                 ADIO6199
*     ..                                                                ADIO6200
*     .. Data statements ..                                             ADIO6201
      DATA               FIRST / .TRUE. /                               ADIO6202
*     ..                                                                ADIO6203
*     .. Executable Statements ..                                       ADIO6204
*                                                                       ADIO6205
      IF( FIRST ) THEN                                                  ADIO6206
         FIRST = .FALSE.                                                ADIO6207
         ONE = 1                                                        ADIO6208
*                                                                       ADIO6209
*        LBETA,  LIEEE1,  LT and  LRND  are the  local values  of  BETA,ADIO6210
*        IEEE1, T and RND.                                              ADIO6211
*                                                                       ADIO6212
*        Throughout this routine  we use the function  DLAMC3  to ensureADIO6213
*        that relevant values are  stored and not held in registers,  orADIO6214
*        are not affected by optimizers.                                ADIO6215
*                                                                       ADIO6216
*        Compute  a = 2.0**m  with the  smallest positive integer m suchADIO6217
*        that                                                           ADIO6218
*                                                                       ADIO6219
*           fl( a + 1.0 ) = a.                                          ADIO6220
*                                                                       ADIO6221
         A = 1                                                          ADIO6222
         C = 1                                                          ADIO6223
*                                                                       ADIO6224
*+       WHILE( C.EQ.ONE )LOOP                                          ADIO6225
   10    CONTINUE                                                       ADIO6226
         IF( C.EQ.ONE ) THEN                                            ADIO6227
            A = 2*A                                                     ADIO6228
            C = DLAMC3( A, ONE )                                        ADIO6229
            C = DLAMC3( C, -A )                                         ADIO6230
            GO TO 10                                                    ADIO6231
         END IF                                                         ADIO6232
*+       END WHILE                                                      ADIO6233
*                                                                       ADIO6234
*        Now compute  b = 2.0**m  with the smallest positive integer m  ADIO6235
*        such that                                                      ADIO6236
*                                                                       ADIO6237
*           fl( a + b ) .gt. a.                                         ADIO6238
*                                                                       ADIO6239
         B = 1                                                          ADIO6240
         C = DLAMC3( A, B )                                             ADIO6241
*                                                                       ADIO6242
*+       WHILE( C.EQ.A )LOOP                                            ADIO6243
   20    CONTINUE                                                       ADIO6244
         IF( C.EQ.A ) THEN                                              ADIO6245
            B = 2*B                                                     ADIO6246
            C = DLAMC3( A, B )                                          ADIO6247
            GO TO 20                                                    ADIO6248
         END IF                                                         ADIO6249
*+       END WHILE                                                      ADIO6250
*                                                                       ADIO6251
*        Now compute the base.  a and c  are neighbouring floating pointADIO6252
*        numbers  in the  interval  ( beta**t, beta**( t + 1 ) )  and soADIO6253
*        their difference is beta. Adding 0.25 to c is to ensure that itADIO6254
*        is truncated to beta and not ( beta - 1 ).                     ADIO6255
*                                                                       ADIO6256
         QTR = ONE / 4                                                  ADIO6257
         SAVEC = C                                                      ADIO6258
                                                                        ADIO6259
         C = DLAMC3( C, -A )                                            ADIO6260
         LBETA = C + QTR                                                ADIO6261
*                                                                       ADIO6262
*        Now determine whether rounding or chopping occurs,  by adding aADIO6263
*        bit  less  than  beta/2  and a  bit  more  than  beta/2  to  a.ADIO6264
*                                                                       ADIO6265
         B = LBETA                                                      ADIO6266
         F = DLAMC3( B / 2, -B / 100 )                                  ADIO6267
         C = DLAMC3( F, A )                                             ADIO6268
         IF( C.EQ.A ) THEN                                              ADIO6269
            LRND = .TRUE.                                               ADIO6270
         ELSE                                                           ADIO6271
            LRND = .FALSE.                                              ADIO6272
         END IF                                                         ADIO6273
         F = DLAMC3( B / 2, B / 100 )                                   ADIO6274
         C = DLAMC3( F, A )                                             ADIO6275
         IF( ( LRND ) .AND. ( C.EQ.A ) )                                ADIO6276
     $      LRND = .FALSE.                                              ADIO6277
*                                                                       ADIO6278
*        Try and decide whether rounding is done in the  IEEE  'round toADIO6279
*        nearest' style. B/2 is half a unit in the last place of the twoADIO6280
*        numbers A and SAVEC. Furthermore, A is even, i.e. has last  bitADIO6281
*        zero, and SAVEC is odd. Thus adding B/2 to A should not  changeADIO6282
*        A, but adding B/2 to SAVEC should change SAVEC.                ADIO6283
*                                                                       ADIO6284
         T1 = DLAMC3( B / 2, A )                                        ADIO6285
         T2 = DLAMC3( B / 2, SAVEC )                                    ADIO6286
         LIEEE1 = ( T1.EQ.A ) .AND. ( T2.GT.SAVEC ) .AND. LRND          ADIO6287
*                                                                       ADIO6288
*        Now find  the  mantissa, t.  It should  be the  integer part ofADIO6289
*        log to the base beta of a,  however it is safer to determine  tADIO6290
*        by powering.  So we find t as the smallest positive integer forADIO6291
*        which                                                          ADIO6292
*                                                                       ADIO6293
*           fl( beta**t + 1.0 ) = 1.0.                                  ADIO6294
*                                                                       ADIO6295
         LT = 0                                                         ADIO6296
         A = 1                                                          ADIO6297
         C = 1                                                          ADIO6298
*                                                                       ADIO6299
*+       WHILE( C.EQ.ONE )LOOP                                          ADIO6300
   30    CONTINUE                                                       ADIO6301
         IF( C.EQ.ONE ) THEN                                            ADIO6302
            LT = LT + 1                                                 ADIO6303
            A = A*LBETA                                                 ADIO6304
            C = DLAMC3( A, ONE )                                        ADIO6305
            C = DLAMC3( C, -A )                                         ADIO6306
            GO TO 30                                                    ADIO6307
         END IF                                                         ADIO6308
*+       END WHILE                                                      ADIO6309
*                                                                       ADIO6310
      END IF                                                            ADIO6311
*                                                                       ADIO6312
      BETA = LBETA                                                      ADIO6313
      T = LT                                                            ADIO6314
      RND = LRND                                                        ADIO6315
      IEEE1 = LIEEE1                                                    ADIO6316
      RETURN                                                            ADIO6317
*                                                                       ADIO6318
*     End of DLAMC1                                                     ADIO6319
*                                                                       ADIO6320
      END                                                               ADIO6321
*                                                                       ADIO6322
************************************************************************ADIO6323
*                                                                       ADIO6324
      SUBROUTINE DLAMC2( BETA, T, RND, EPS, EMIN, RMIN, EMAX, RMAX )    ADIO6325
*                                                                       ADIO6326
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6327
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6328
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6329
*     October 31, 1992                                                  ADIO6330
*                                                                       ADIO6331
*     .. Scalar Arguments ..                                            ADIO6332
      LOGICAL            RND                                            ADIO6333
      INTEGER            BETA, EMAX, EMIN, T                            ADIO6334
      DOUBLE PRECISION   EPS, RMAX, RMIN                                ADIO6335
*     ..                                                                ADIO6336
*                                                                       ADIO6337
*  Purpose                                                              ADIO6338
*  =======                                                              ADIO6339
*                                                                       ADIO6340
*  DLAMC2 determines the machine parameters specified in its argument   ADIO6341
*  list.                                                                ADIO6342
*                                                                       ADIO6343
*  Arguments                                                            ADIO6344
*  =========                                                            ADIO6345
*                                                                       ADIO6346
*  BETA    (output) INTEGER                                             ADIO6347
*          The base of the machine.                                     ADIO6348
*                                                                       ADIO6349
*  T       (output) INTEGER                                             ADIO6350
*          The number of ( BETA ) digits in the mantissa.               ADIO6351
*                                                                       ADIO6352
*  RND     (output) LOGICAL                                             ADIO6353
*          Specifies whether proper rounding  ( RND = .TRUE. )  or      ADIO6354
*          chopping  ( RND = .FALSE. )  occurs in addition. This may notADIO6355
*          be a reliable guide to the way in which the machine performs ADIO6356
*          its arithmetic.                                              ADIO6357
*                                                                       ADIO6358
*  EPS     (output) DOUBLE PRECISION                                    ADIO6359
*          The smallest positive number such that                       ADIO6360
*                                                                       ADIO6361
*             fl( 1.0 - EPS ) .LT. 1.0,                                 ADIO6362
*                                                                       ADIO6363
*          where fl denotes the computed value.                         ADIO6364
*                                                                       ADIO6365
*  EMIN    (output) INTEGER                                             ADIO6366
*          The minimum exponent before (gradual) underflow occurs.      ADIO6367
*                                                                       ADIO6368
*  RMIN    (output) DOUBLE PRECISION                                    ADIO6369
*          The smallest normalized number for the machine, given by     ADIO6370
*          BASE**( EMIN - 1 ), where  BASE  is the floating point value ADIO6371
*          of BETA.                                                     ADIO6372
*                                                                       ADIO6373
*  EMAX    (output) INTEGER                                             ADIO6374
*          The maximum exponent before overflow occurs.                 ADIO6375
*                                                                       ADIO6376
*  RMAX    (output) DOUBLE PRECISION                                    ADIO6377
*          The largest positive number for the machine, given by        ADIO6378
*          BASE**EMAX * ( 1 - EPS ), where  BASE  is the floating point ADIO6379
*          value of BETA.                                               ADIO6380
*                                                                       ADIO6381
*  Further Details                                                      ADIO6382
*  ===============                                                      ADIO6383
*                                                                       ADIO6384
*  The computation of  EPS  is based on a routine PARANOIA by           ADIO6385
*  W. Kahan of the University of California at Berkeley.                ADIO6386
*                                                                       ADIO6387
* ===================================================================== ADIO6388
*                                                                       ADIO6389
*     .. Local Scalars ..                                               ADIO6390
      LOGICAL            FIRST, IEEE, IWARN, LIEEE1, LRND               ADIO6391
      INTEGER            GNMIN, GPMIN, I, LBETA, LEMAX, LEMIN, LT,      ADIO6392
     $                   NGNMIN, NGPMIN                                 ADIO6393
      DOUBLE PRECISION   A, B, C, HALF, LEPS, LRMAX, LRMIN, ONE, RBASE, ADIO6394
     $                   SIXTH, SMALL, THIRD, TWO, ZERO                 ADIO6395
*     ..                                                                ADIO6396
*     .. External Functions ..                                          ADIO6397
      DOUBLE PRECISION   DLAMC3                                         ADIO6398
      EXTERNAL           DLAMC3                                         ADIO6399
*     ..                                                                ADIO6400
*     .. External Subroutines ..                                        ADIO6401
      EXTERNAL           DLAMC1, DLAMC4, DLAMC5                         ADIO6402
*     ..                                                                ADIO6403
*     .. Intrinsic Functions ..                                         ADIO6404
      INTRINSIC          ABS, MAX, MIN                                  ADIO6405
*     ..                                                                ADIO6406
*     .. Save statement ..                                              ADIO6407
      SAVE               FIRST, IWARN, LBETA, LEMAX, LEMIN, LEPS, LRMAX,ADIO6408
     $                   LRMIN, LT                                      ADIO6409
*     ..                                                                ADIO6410
*     .. Data statements ..                                             ADIO6411
      DATA               FIRST / .TRUE. / , IWARN / .FALSE. /           ADIO6412
*     ..                                                                ADIO6413
*     .. Executable Statements ..                                       ADIO6414
*                                                                       ADIO6415
      IF( FIRST ) THEN                                                  ADIO6416
         FIRST = .FALSE.                                                ADIO6417
         ZERO = 0                                                       ADIO6418
         ONE = 1                                                        ADIO6419
         TWO = 2                                                        ADIO6420
*                                                                       ADIO6421
*        LBETA, LT, LRND, LEPS, LEMIN and LRMIN  are the local values ofADIO6422
*        BETA, T, RND, EPS, EMIN and RMIN.                              ADIO6423
*                                                                       ADIO6424
*        Throughout this routine  we use the function  DLAMC3  to ensureADIO6425
*        that relevant values are stored  and not held in registers,  orADIO6426
*        are not affected by optimizers.                                ADIO6427
*                                                                       ADIO6428
*        DLAMC1 returns the parameters  LBETA, LT, LRND and LIEEE1.     ADIO6429
*                                                                       ADIO6430
         CALL DLAMC1( LBETA, LT, LRND, LIEEE1 )                         ADIO6431
*                                                                       ADIO6432
*        Start to find EPS.                                             ADIO6433
*                                                                       ADIO6434
         B = LBETA                                                      ADIO6435
         A = B**( -LT )                                                 ADIO6436
         LEPS = A                                                       ADIO6437
*                                                                       ADIO6438
*        Try some tricks to see whether or not this is the correct  EPS.ADIO6439
*                                                                       ADIO6440
         B = TWO / 3                                                    ADIO6441
         HALF = ONE / 2                                                 ADIO6442
         SIXTH = DLAMC3( B, -HALF )                                     ADIO6443
         THIRD = DLAMC3( SIXTH, SIXTH )                                 ADIO6444
         B = DLAMC3( THIRD, -HALF )                                     ADIO6445
         B = DLAMC3( B, SIXTH )                                         ADIO6446
         B = ABS( B )                                                   ADIO6447
         IF( B.LT.LEPS )                                                ADIO6448
     $      B = LEPS                                                    ADIO6449
*                                                                       ADIO6450
         LEPS = 1                                                       ADIO6451
*                                                                       ADIO6452
*+       WHILE( ( LEPS.GT.B ).AND.( B.GT.ZERO ) )LOOP                   ADIO6453
   10    CONTINUE                                                       ADIO6454
         IF( ( LEPS.GT.B ) .AND. ( B.GT.ZERO ) ) THEN                   ADIO6455
            LEPS = B                                                    ADIO6456
            C = DLAMC3( HALF*LEPS, ( TWO**5 )*( LEPS**2 ) )             ADIO6457
            C = DLAMC3( HALF, -C )                                      ADIO6458
            B = DLAMC3( HALF, C )                                       ADIO6459
            C = DLAMC3( HALF, -B )                                      ADIO6460
            B = DLAMC3( HALF, C )                                       ADIO6461
            GO TO 10                                                    ADIO6462
         END IF                                                         ADIO6463
*+       END WHILE                                                      ADIO6464
*                                                                       ADIO6465
         IF( A.LT.LEPS )                                                ADIO6466
     $      LEPS = A                                                    ADIO6467
*                                                                       ADIO6468
*        Computation of EPS complete.                                   ADIO6469
*                                                                       ADIO6470
*        Now find  EMIN.  Let A = + or - 1, and + or - (1 + BASE**(-3)).ADIO6471
*        Keep dividing  A by BETA until (gradual) underflow occurs. ThisADIO6472
*        is detected when we cannot recover the previous A.             ADIO6473
*                                                                       ADIO6474
         RBASE = ONE / LBETA                                            ADIO6475
         SMALL = ONE                                                    ADIO6476
         DO 20 I = 1, 3                                                 ADIO6477
            SMALL = DLAMC3( SMALL*RBASE, ZERO )                         ADIO6478
   20    CONTINUE                                                       ADIO6479
         A = DLAMC3( ONE, SMALL )                                       ADIO6480
         CALL DLAMC4( NGPMIN, ONE, LBETA )                              ADIO6481
         CALL DLAMC4( NGNMIN, -ONE, LBETA )                             ADIO6482
         CALL DLAMC4( GPMIN, A, LBETA )                                 ADIO6483
         CALL DLAMC4( GNMIN, -A, LBETA )                                ADIO6484
         IEEE = .FALSE.                                                 ADIO6485
*                                                                       ADIO6486
         IF( ( NGPMIN.EQ.NGNMIN ) .AND. ( GPMIN.EQ.GNMIN ) ) THEN       ADIO6487
            IF( NGPMIN.EQ.GPMIN ) THEN                                  ADIO6488
               LEMIN = NGPMIN                                           ADIO6489
*            ( Non twos-complement machines, no gradual underflow;      ADIO6490
*              e.g.,  VAX )                                             ADIO6491
            ELSE IF( ( GPMIN-NGPMIN ).EQ.3 ) THEN                       ADIO6492
               LEMIN = NGPMIN - 1 + LT                                  ADIO6493
               IEEE = .TRUE.                                            ADIO6494
*            ( Non twos-complement machines, with gradual underflow;    ADIO6495
*              e.g., IEEE standard followers )                          ADIO6496
            ELSE                                                        ADIO6497
               LEMIN = MIN( NGPMIN, GPMIN )                             ADIO6498
*            ( A guess; no known machine )                              ADIO6499
               IWARN = .TRUE.                                           ADIO6500
            END IF                                                      ADIO6501
*                                                                       ADIO6502
         ELSE IF( ( NGPMIN.EQ.GPMIN ) .AND. ( NGNMIN.EQ.GNMIN ) ) THEN  ADIO6503
            IF( ABS( NGPMIN-NGNMIN ).EQ.1 ) THEN                        ADIO6504
               LEMIN = MAX( NGPMIN, NGNMIN )                            ADIO6505
*            ( Twos-complement machines, no gradual underflow;          ADIO6506
*              e.g., CYBER 205 )                                        ADIO6507
            ELSE                                                        ADIO6508
               LEMIN = MIN( NGPMIN, NGNMIN )                            ADIO6509
*            ( A guess; no known machine )                              ADIO6510
               IWARN = .TRUE.                                           ADIO6511
            END IF                                                      ADIO6512
*                                                                       ADIO6513
         ELSE IF( ( ABS( NGPMIN-NGNMIN ).EQ.1 ) .AND.                   ADIO6514
     $            ( GPMIN.EQ.GNMIN ) ) THEN                             ADIO6515
            IF( ( GPMIN-MIN( NGPMIN, NGNMIN ) ).EQ.3 ) THEN             ADIO6516
               LEMIN = MAX( NGPMIN, NGNMIN ) - 1 + LT                   ADIO6517
*            ( Twos-complement machines with gradual underflow;         ADIO6518
*              no known machine )                                       ADIO6519
            ELSE                                                        ADIO6520
               LEMIN = MIN( NGPMIN, NGNMIN )                            ADIO6521
*            ( A guess; no known machine )                              ADIO6522
               IWARN = .TRUE.                                           ADIO6523
            END IF                                                      ADIO6524
*                                                                       ADIO6525
         ELSE                                                           ADIO6526
            LEMIN = MIN( NGPMIN, NGNMIN, GPMIN, GNMIN )                 ADIO6527
*         ( A guess; no known machine )                                 ADIO6528
            IWARN = .TRUE.                                              ADIO6529
         END IF                                                         ADIO6530
***                                                                     ADIO6531
* Comment out this if block if EMIN is ok                               ADIO6532
         IF( IWARN ) THEN                                               ADIO6533
            FIRST = .TRUE.                                              ADIO6534
            WRITE( 6, FMT = 9999 )LEMIN                                 ADIO6535
         END IF                                                         ADIO6536
***                                                                     ADIO6537
*                                                                       ADIO6538
*        Assume IEEE arithmetic if we found denormalised  numbers above,ADIO6539
*        or if arithmetic seems to round in the  IEEE style,  determinedADIO6540
*        in routine DLAMC1. A true IEEE machine should have both  thingsADIO6541
*        true; however, faulty machines may have one or the other.      ADIO6542
*                                                                       ADIO6543
         IEEE = IEEE .OR. LIEEE1                                        ADIO6544
*                                                                       ADIO6545
*        Compute  RMIN by successive division by  BETA. We could computeADIO6546
*        RMIN as BASE**( EMIN - 1 ),  but some machines underflow duringADIO6547
*        this computation.                                              ADIO6548
*                                                                       ADIO6549
         LRMIN = 1                                                      ADIO6550
         DO 30 I = 1, 1 - LEMIN                                         ADIO6551
            LRMIN = DLAMC3( LRMIN*RBASE, ZERO )                         ADIO6552
   30    CONTINUE                                                       ADIO6553
*                                                                       ADIO6554
*        Finally, call DLAMC5 to compute EMAX and RMAX.                 ADIO6555
*                                                                       ADIO6556
         CALL DLAMC5( LBETA, LT, LEMIN, IEEE, LEMAX, LRMAX )            ADIO6557
      END IF                                                            ADIO6558
*                                                                       ADIO6559
      BETA = LBETA                                                      ADIO6560
      T = LT                                                            ADIO6561
      RND = LRND                                                        ADIO6562
      EPS = LEPS                                                        ADIO6563
      EMIN = LEMIN                                                      ADIO6564
      RMIN = LRMIN                                                      ADIO6565
      EMAX = LEMAX                                                      ADIO6566
      RMAX = LRMAX                                                      ADIO6567
*                                                                       ADIO6568
      RETURN                                                            ADIO6569
*                                                                       ADIO6570
 9999 FORMAT( / / ' WARNING. The value EMIN may be incorrect:-',        ADIO6571
     $      '  EMIN = ', I8, /                                          ADIO6572
     $      ' If, after inspection, the value EMIN looks',              ADIO6573
     $      ' acceptable please comment out ',                          ADIO6574
     $      / ' the IF block as marked within the code of routine',     ADIO6575
     $      ' DLAMC2,', / ' otherwise supply EMIN explicitly.', / )     ADIO6576
*                                                                       ADIO6577
*     End of DLAMC2                                                     ADIO6578
*                                                                       ADIO6579
      END                                                               ADIO6580
*                                                                       ADIO6581
************************************************************************ADIO6582
*                                                                       ADIO6583
      DOUBLE PRECISION FUNCTION DLAMC3( A, B )                          ADIO6584
*                                                                       ADIO6585
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6586
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6587
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6588
*     October 31, 1992                                                  ADIO6589
*                                                                       ADIO6590
*     .. Scalar Arguments ..                                            ADIO6591
      DOUBLE PRECISION   A, B                                           ADIO6592
*     ..                                                                ADIO6593
*                                                                       ADIO6594
*  Purpose                                                              ADIO6595
*  =======                                                              ADIO6596
*                                                                       ADIO6597
*  DLAMC3  is intended to force  A  and  B  to be stored prior to doing ADIO6598
*  the addition of  A  and  B ,  for use in situations where optimizers ADIO6599
*  might hold one of these in a register.                               ADIO6600
*                                                                       ADIO6601
*  Arguments                                                            ADIO6602
*  =========                                                            ADIO6603
*                                                                       ADIO6604
*  A, B    (input) DOUBLE PRECISION                                     ADIO6605
*          The values A and B.                                          ADIO6606
*                                                                       ADIO6607
* ===================================================================== ADIO6608
*                                                                       ADIO6609
*     .. Executable Statements ..                                       ADIO6610
*                                                                       ADIO6611
      DLAMC3 = A + B                                                    ADIO6612
*                                                                       ADIO6613
      RETURN                                                            ADIO6614
*                                                                       ADIO6615
*     End of DLAMC3                                                     ADIO6616
*                                                                       ADIO6617
      END                                                               ADIO6618
*                                                                       ADIO6619
************************************************************************ADIO6620
*                                                                       ADIO6621
      SUBROUTINE DLAMC4( EMIN, START, BASE )                            ADIO6622
*                                                                       ADIO6623
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6624
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6625
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6626
*     October 31, 1992                                                  ADIO6627
*                                                                       ADIO6628
*     .. Scalar Arguments ..                                            ADIO6629
      INTEGER            BASE, EMIN                                     ADIO6630
      DOUBLE PRECISION   START                                          ADIO6631
*     ..                                                                ADIO6632
*                                                                       ADIO6633
*  Purpose                                                              ADIO6634
*  =======                                                              ADIO6635
*                                                                       ADIO6636
*  DLAMC4 is a service routine for DLAMC2.                              ADIO6637
*                                                                       ADIO6638
*  Arguments                                                            ADIO6639
*  =========                                                            ADIO6640
*                                                                       ADIO6641
*  EMIN    (output) EMIN                                                ADIO6642
*          The minimum exponent before (gradual) underflow, computed by ADIO6643
*          setting A = START and dividing by BASE until the previous A  ADIO6644
*          can not be recovered.                                        ADIO6645
*                                                                       ADIO6646
*  START   (input) DOUBLE PRECISION                                     ADIO6647
*          The starting point for determining EMIN.                     ADIO6648
*                                                                       ADIO6649
*  BASE    (input) INTEGER                                              ADIO6650
*          The base of the machine.                                     ADIO6651
*                                                                       ADIO6652
* ===================================================================== ADIO6653
*                                                                       ADIO6654
*     .. Local Scalars ..                                               ADIO6655
      INTEGER            I                                              ADIO6656
      DOUBLE PRECISION   A, B1, B2, C1, C2, D1, D2, ONE, RBASE, ZERO    ADIO6657
*     ..                                                                ADIO6658
*     .. External Functions ..                                          ADIO6659
      DOUBLE PRECISION   DLAMC3                                         ADIO6660
      EXTERNAL           DLAMC3                                         ADIO6661
*     ..                                                                ADIO6662
*     .. Executable Statements ..                                       ADIO6663
*                                                                       ADIO6664
      A = START                                                         ADIO6665
      ONE = 1                                                           ADIO6666
      RBASE = ONE / BASE                                                ADIO6667
      ZERO = 0                                                          ADIO6668
      EMIN = 1                                                          ADIO6669
      B1 = DLAMC3( A*RBASE, ZERO )                                      ADIO6670
      C1 = A                                                            ADIO6671
      C2 = A                                                            ADIO6672
      D1 = A                                                            ADIO6673
      D2 = A                                                            ADIO6674
*+    WHILE( ( C1.EQ.A ).AND.( C2.EQ.A ).AND.                           ADIO6675
*    $       ( D1.EQ.A ).AND.( D2.EQ.A )      )LOOP                     ADIO6676
   10 CONTINUE                                                          ADIO6677
      IF( ( C1.EQ.A ) .AND. ( C2.EQ.A ) .AND. ( D1.EQ.A ) .AND.         ADIO6678
     $    ( D2.EQ.A ) ) THEN                                            ADIO6679
         EMIN = EMIN - 1                                                ADIO6680
         A = B1                                                         ADIO6681
         B1 = DLAMC3( A / BASE, ZERO )                                  ADIO6682
         C1 = DLAMC3( B1*BASE, ZERO )                                   ADIO6683
         D1 = ZERO                                                      ADIO6684
         DO 20 I = 1, BASE                                              ADIO6685
            D1 = D1 + B1                                                ADIO6686
   20    CONTINUE                                                       ADIO6687
         B2 = DLAMC3( A*RBASE, ZERO )                                   ADIO6688
         C2 = DLAMC3( B2 / RBASE, ZERO )                                ADIO6689
         D2 = ZERO                                                      ADIO6690
         DO 30 I = 1, BASE                                              ADIO6691
            D2 = D2 + B2                                                ADIO6692
   30    CONTINUE                                                       ADIO6693
         GO TO 10                                                       ADIO6694
      END IF                                                            ADIO6695
*+    END WHILE                                                         ADIO6696
*                                                                       ADIO6697
      RETURN                                                            ADIO6698
*                                                                       ADIO6699
*     End of DLAMC4                                                     ADIO6700
*                                                                       ADIO6701
      END                                                               ADIO6702
*                                                                       ADIO6703
************************************************************************ADIO6704
*                                                                       ADIO6705
      SUBROUTINE DLAMC5( BETA, P, EMIN, IEEE, EMAX, RMAX )              ADIO6706
*                                                                       ADIO6707
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6708
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6709
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6710
*     October 31, 1992                                                  ADIO6711
*                                                                       ADIO6712
*     .. Scalar Arguments ..                                            ADIO6713
      LOGICAL            IEEE                                           ADIO6714
      INTEGER            BETA, EMAX, EMIN, P                            ADIO6715
      DOUBLE PRECISION   RMAX                                           ADIO6716
*     ..                                                                ADIO6717
*                                                                       ADIO6718
*  Purpose                                                              ADIO6719
*  =======                                                              ADIO6720
*                                                                       ADIO6721
*  DLAMC5 attempts to compute RMAX, the largest machine floating-point  ADIO6722
*  number, without overflow.  It assumes that EMAX + abs(EMIN) sum      ADIO6723
*  approximately to a power of 2.  It will fail on machines where this  ADIO6724
*  assumption does not hold, for example, the Cyber 205 (EMIN = -28625, ADIO6725
*  EMAX = 28718).  It will also fail if the value supplied for EMIN is  ADIO6726
*  too large (i.e. too close to zero), probably with overflow.          ADIO6727
*                                                                       ADIO6728
*  Arguments                                                            ADIO6729
*  =========                                                            ADIO6730
*                                                                       ADIO6731
*  BETA    (input) INTEGER                                              ADIO6732
*          The base of floating-point arithmetic.                       ADIO6733
*                                                                       ADIO6734
*  P       (input) INTEGER                                              ADIO6735
*          The number of base BETA digits in the mantissa of a          ADIO6736
*          floating-point value.                                        ADIO6737
*                                                                       ADIO6738
*  EMIN    (input) INTEGER                                              ADIO6739
*          The minimum exponent before (gradual) underflow.             ADIO6740
*                                                                       ADIO6741
*  IEEE    (input) LOGICAL                                              ADIO6742
*          A logical flag specifying whether or not the arithmetic      ADIO6743
*          system is thought to comply with the IEEE standard.          ADIO6744
*                                                                       ADIO6745
*  EMAX    (output) INTEGER                                             ADIO6746
*          The largest exponent before overflow                         ADIO6747
*                                                                       ADIO6748
*  RMAX    (output) DOUBLE PRECISION                                    ADIO6749
*          The largest machine floating-point number.                   ADIO6750
*                                                                       ADIO6751
* ===================================================================== ADIO6752
*                                                                       ADIO6753
*     .. Parameters ..                                                  ADIO6754
      DOUBLE PRECISION   ZERO, ONE                                      ADIO6755
      PARAMETER          ( ZERO = 0.0D0, ONE = 1.0D0 )                  ADIO6756
*     ..                                                                ADIO6757
*     .. Local Scalars ..                                               ADIO6758
      INTEGER            EXBITS, EXPSUM, I, LEXP, NBITS, TRY, UEXP      ADIO6759
      DOUBLE PRECISION   OLDY, RECBAS, Y, Z                             ADIO6760
*     ..                                                                ADIO6761
*     .. External Functions ..                                          ADIO6762
      DOUBLE PRECISION   DLAMC3                                         ADIO6763
      EXTERNAL           DLAMC3                                         ADIO6764
*     ..                                                                ADIO6765
*     .. Intrinsic Functions ..                                         ADIO6766
      INTRINSIC          MOD                                            ADIO6767
*     ..                                                                ADIO6768
*     .. Executable Statements ..                                       ADIO6769
*                                                                       ADIO6770
*     First compute LEXP and UEXP, two powers of 2 that bound           ADIO6771
*     abs(EMIN). We then assume that EMAX + abs(EMIN) will sum          ADIO6772
*     approximately to the bound that is closest to abs(EMIN).          ADIO6773
*     (EMAX is the exponent of the required number RMAX).               ADIO6774
*                                                                       ADIO6775
      LEXP = 1                                                          ADIO6776
      EXBITS = 1                                                        ADIO6777
   10 CONTINUE                                                          ADIO6778
      TRY = LEXP*2                                                      ADIO6779
      IF( TRY.LE.( -EMIN ) ) THEN                                       ADIO6780
         LEXP = TRY                                                     ADIO6781
         EXBITS = EXBITS + 1                                            ADIO6782
         GO TO 10                                                       ADIO6783
      END IF                                                            ADIO6784
      IF( LEXP.EQ.-EMIN ) THEN                                          ADIO6785
         UEXP = LEXP                                                    ADIO6786
      ELSE                                                              ADIO6787
         UEXP = TRY                                                     ADIO6788
         EXBITS = EXBITS + 1                                            ADIO6789
      END IF                                                            ADIO6790
*                                                                       ADIO6791
*     Now -LEXP is less than or equal to EMIN, and -UEXP is greater     ADIO6792
*     than or equal to EMIN. EXBITS is the number of bits needed to     ADIO6793
*     store the exponent.                                               ADIO6794
*                                                                       ADIO6795
      IF( ( UEXP+EMIN ).GT.( -LEXP-EMIN ) ) THEN                        ADIO6796
         EXPSUM = 2*LEXP                                                ADIO6797
      ELSE                                                              ADIO6798
         EXPSUM = 2*UEXP                                                ADIO6799
      END IF                                                            ADIO6800
*                                                                       ADIO6801
*     EXPSUM is the exponent range, approximately equal to              ADIO6802
*     EMAX - EMIN + 1 .                                                 ADIO6803
*                                                                       ADIO6804
      EMAX = EXPSUM + EMIN - 1                                          ADIO6805
      NBITS = 1 + EXBITS + P                                            ADIO6806
*                                                                       ADIO6807
*     NBITS is the total number of bits needed to store a               ADIO6808
*     floating-point number.                                            ADIO6809
*                                                                       ADIO6810
      IF( ( MOD( NBITS, 2 ).EQ.1 ) .AND. ( BETA.EQ.2 ) ) THEN           ADIO6811
*                                                                       ADIO6812
*        Either there are an odd number of bits used to store a         ADIO6813
*        floating-point number, which is unlikely, or some bits are     ADIO6814
*        not used in the representation of numbers, which is possible,  ADIO6815
*        (e.g. Cray machines) or the mantissa has an implicit bit,      ADIO6816
*        (e.g. IEEE machines, Dec Vax machines), which is perhaps the   ADIO6817
*        most likely. We have to assume the last alternative.           ADIO6818
*        If this is true, then we need to reduce EMAX by one because    ADIO6819
*        there must be some way of representing zero in an implicit-bit ADIO6820
*        system. On machines like Cray, we are reducing EMAX by one     ADIO6821
*        unnecessarily.                                                 ADIO6822
*                                                                       ADIO6823
         EMAX = EMAX - 1                                                ADIO6824
      END IF                                                            ADIO6825
*                                                                       ADIO6826
      IF( IEEE ) THEN                                                   ADIO6827
*                                                                       ADIO6828
*        Assume we are on an IEEE machine which reserves one exponent   ADIO6829
*        for infinity and NaN.                                          ADIO6830
*                                                                       ADIO6831
         EMAX = EMAX - 1                                                ADIO6832
      END IF                                                            ADIO6833
*                                                                       ADIO6834
*     Now create RMAX, the largest machine number, which should         ADIO6835
*     be equal to (1.0 - BETA**(-P)) * BETA**EMAX .                     ADIO6836
*                                                                       ADIO6837
*     First compute 1.0 - BETA**(-P), being careful that the            ADIO6838
*     result is less than 1.0 .                                         ADIO6839
*                                                                       ADIO6840
      RECBAS = ONE / BETA                                               ADIO6841
      Z = BETA - ONE                                                    ADIO6842
      Y = ZERO                                                          ADIO6843
      DO 20 I = 1, P                                                    ADIO6844
         Z = Z*RECBAS                                                   ADIO6845
         IF( Y.LT.ONE )                                                 ADIO6846
     $      OLDY = Y                                                    ADIO6847
         Y = DLAMC3( Y, Z )                                             ADIO6848
   20 CONTINUE                                                          ADIO6849
      IF( Y.GE.ONE )                                                    ADIO6850
     $   Y = OLDY                                                       ADIO6851
*                                                                       ADIO6852
*     Now multiply by BETA**EMAX to get RMAX.                           ADIO6853
*                                                                       ADIO6854
      DO 30 I = 1, EMAX                                                 ADIO6855
         Y = DLAMC3( Y*BETA, ZERO )                                     ADIO6856
   30 CONTINUE                                                          ADIO6857
*                                                                       ADIO6858
      RMAX = Y                                                          ADIO6859
      RETURN                                                            ADIO6860
*                                                                       ADIO6861
*     End of DLAMC5                                                     ADIO6862
*                                                                       ADIO6863
      END                                                               ADIO6864
                                                                        ADIO6865
                                                                        ADIO6866
                                                                        ADIO6867
      LOGICAL          FUNCTION LSAME( CA, CB )                         ADIO6868
*                                                                       ADIO6869
*  -- LAPACK auxiliary routine (version 2.0) --                         ADIO6870
*     Univ. of Tennessee, Univ. of California Berkeley, NAG Ltd.,       ADIO6871
*     Courant Institute, Argonne National Lab, and Rice University      ADIO6872
*     September 30, 1994                                                ADIO6873
*                                                                       ADIO6874
*     .. Scalar Arguments ..                                            ADIO6875
      CHARACTER          CA, CB                                         ADIO6876
*     ..                                                                ADIO6877
*                                                                       ADIO6878
*  Purpose                                                              ADIO6879
*  =======                                                              ADIO6880
*                                                                       ADIO6881
*  LSAME returns .TRUE. if CA is the same letter as CB regardless of    ADIO6882
*  case.                                                                ADIO6883
*                                                                       ADIO6884
*  Arguments                                                            ADIO6885
*  =========                                                            ADIO6886
*                                                                       ADIO6887
*  CA      (input) CHARACTER*1                                          ADIO6888
*  CB      (input) CHARACTER*1                                          ADIO6889
*          CA and CB specify the single characters to be compared.      ADIO6890
*                                                                       ADIO6891
* ===================================================================== ADIO6892
*                                                                       ADIO6893
*     .. Intrinsic Functions ..                                         ADIO6894
      INTRINSIC          ICHAR                                          ADIO6895
*     ..                                                                ADIO6896
*     .. Local Scalars ..                                               ADIO6897
      INTEGER            INTA, INTB, ZCODE                              ADIO6898
*     ..                                                                ADIO6899
*     .. Executable Statements ..                                       ADIO6900
*                                                                       ADIO6901
*     Test if the characters are equal                                  ADIO6902
*                                                                       ADIO6903
      LSAME = CA.EQ.CB                                                  ADIO6904
      IF( LSAME )                                                       ADIO6905
     $   RETURN                                                         ADIO6906
*                                                                       ADIO6907
*     Now test for equivalence if both characters are alphabetic.       ADIO6908
*                                                                       ADIO6909
      ZCODE = ICHAR( 'Z' )                                              ADIO6910
*                                                                       ADIO6911
*     Use 'Z' rather than 'A' so that ASCII can be detected on Prime    ADIO6912
*     machines, on which ICHAR returns a value with bit 8 set.          ADIO6913
*     ICHAR('A') on Prime machines returns 193 which is the same as     ADIO6914
*     ICHAR('A') on an EBCDIC machine.                                  ADIO6915
*                                                                       ADIO6916
      INTA = ICHAR( CA )                                                ADIO6917
      INTB = ICHAR( CB )                                                ADIO6918
*                                                                       ADIO6919
      IF( ZCODE.EQ.90 .OR. ZCODE.EQ.122 ) THEN                          ADIO6920
*                                                                       ADIO6921
*        ASCII is assumed - ZCODE is the ASCII code of either lower or  ADIO6922
*        upper case 'Z'.                                                ADIO6923
*                                                                       ADIO6924
         IF( INTA.GE.97 .AND. INTA.LE.122 ) INTA = INTA - 32            ADIO6925
         IF( INTB.GE.97 .AND. INTB.LE.122 ) INTB = INTB - 32            ADIO6926
*                                                                       ADIO6927
      ELSE IF( ZCODE.EQ.233 .OR. ZCODE.EQ.169 ) THEN                    ADIO6928
*                                                                       ADIO6929
*        EBCDIC is assumed - ZCODE is the EBCDIC code of either lower orADIO6930
*        upper case 'Z'.                                                ADIO6931
*                                                                       ADIO6932
         IF( INTA.GE.129 .AND. INTA.LE.137 .OR.                         ADIO6933
     $       INTA.GE.145 .AND. INTA.LE.153 .OR.                         ADIO6934
     $       INTA.GE.162 .AND. INTA.LE.169 ) INTA = INTA + 64           ADIO6935
         IF( INTB.GE.129 .AND. INTB.LE.137 .OR.                         ADIO6936
     $       INTB.GE.145 .AND. INTB.LE.153 .OR.                         ADIO6937
     $       INTB.GE.162 .AND. INTB.LE.169 ) INTB = INTB + 64           ADIO6938
*                                                                       ADIO6939
      ELSE IF( ZCODE.EQ.218 .OR. ZCODE.EQ.250 ) THEN                    ADIO6940
*                                                                       ADIO6941
*        ASCII is assumed, on Prime machines - ZCODE is the ASCII code  ADIO6942
*        plus 128 of either lower or upper case 'Z'.                    ADIO6943
*                                                                       ADIO6944
         IF( INTA.GE.225 .AND. INTA.LE.250 ) INTA = INTA - 32           ADIO6945
         IF( INTB.GE.225 .AND. INTB.LE.250 ) INTB = INTB - 32           ADIO6946
      END IF                                                            ADIO6947
      LSAME = INTA.EQ.INTB                                              ADIO6948
*                                                                       ADIO6949
*     RETURN                                                            ADIO6950
*                                                                       ADIO6951
*     End of LSAME                                                      ADIO6952
*                                                                       ADIO6953
      END                                                               ADIO6954
