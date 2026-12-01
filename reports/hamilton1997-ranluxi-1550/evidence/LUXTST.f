      PROGRAM LUXTST                                                        0001
C         Exercise for the RANLUX Pseudorandom number generator.            0002
C                                                                           0003
      DIMENSION RVEC(1000)                                                  0004
      DIMENSION ISDEXT(25)                                                  0005
C                                                                           0006
C         check that we get the right numbers (machine-indep.)              0007
      WRITE (6,'(/A)')  '  CALL RANLUX(RVEC,100)'                           0008
      CALL RANLUX(RVEC,100)                                                 0009
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX default numbers   1-  5:',         0010
     +    (RVEC(L),L=1,5)                                                   0011
      CALL RANLUX(RVEC,100)                                                 0012
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX default numbers 101-105:',         0013
     +    (RVEC(L),L=1,5)                                                   0014
C                                                                           0015
      WRITE (6,'(/A)')  '  CALL RLUXGO(0,0,0,0)'                            0016
      CALL RLUXGO(0,0,0,0)                                                  0017
      CALL RANLUX(RVEC,100)                                                 0018
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX luxury level 0,   1-  5:',         0019
     +    (RVEC(L),L=1,5)                                                   0020
      CALL RANLUX(RVEC,100)                                                 0021
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX luxury level 0, 101-105:',         0022
     +    (RVEC(L),L=1,5)                                                   0023
C                                                                           0024
      WRITE (6,'(/A)')  '   CALL RLUXGO(389,1,0,0)'                         0025
      CALL RLUXGO(389,1,0,0)                                                0026
      CALL RANLUX(RVEC,100)                                                 0027
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX luxury p=389,   1-  5:',           0028
     +    (RVEC(L),L=1,5)                                                   0029
      CALL RANLUX(RVEC,100)                                                 0030
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX luxury p=389, 101-105:',           0031
     +    (RVEC(L),L=1,5)                                                   0032
C                                                                           0033
      WRITE (6,'(/A)')  '  CALL RLUXGO(75,0,0,0)'                           0034
      CALL RLUXGO(75,0,0,0)                                                 0035
      CALL RANLUX(RVEC,100)                                                 0036
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX luxury p= 75,   1-  5:',           0037
     +    (RVEC(L),L=1,5)                                                   0038
      CALL RANLUX(RVEC,100)                                                 0039
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX luxury p= 75, 101-105:',           0040
     +    (RVEC(L),L=1,5)                                                   0041
C                                                                           0042
      WRITE (6,'(/A)')  '  test restarting from the full vector'            0043
      CALL RLUXUT(ISDEXT)                                                   0044
      WRITE (6,'(/A/(1X,5I14))') '  current RANLUX status saved:',ISDEXT    0045
      CALL RANLUX(RVEC,100)                                                 0046
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX numbers 1- 5:',                    0047
     +    (RVEC(L),L=1,5)                                                   0048
      CALL RANLUX(RVEC,100)                                                 0049
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX numbers 101-105:',                 0050
     +    (RVEC(L),L=1,5)                                                   0051
C                                                                           0052
      WRITE (6,'(/A)')   '   previous RANLUX status will be restored'       0053
      CALL RLUXIN(ISDEXT)                                                   0054
      CALL RANLUX(RVEC,100)                                                 0055
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX numbers 1- 5:',                    0056
     +    (RVEC(L),L=1,5)                                                   0057
      CALL RANLUX(RVEC,100)                                                 0058
      WRITE (6,'(A/9X,5F12.8)') ' RANLUX numbers 101-105:',                 0059
     +    (RVEC(L),L=1,5)                                                   0060
C                                                                           0061
      WRITE (6,'(/A)')  '     test the restarting by skipping'              0062
      CALL RLUXGO(4,7674985,0,0)                                            0063
      CALL RLUXAT(I1,I2,I3,I4)                                              0064
      WRITE (6,'(A,4I10)')  '  RLUXAT values =',I1,I2,I3,I4                 0065
      DO 150 LI= 1, 10                                                      0066
  150 CALL RANLUX(RVEC,1000)                                                0067
      CALL RLUXAT(I1,I2,I3,I4)                                              0068
      WRITE (6,'(A,4I10)')  '  RLUXAT values =',I1,I2,I3,I4                 0069
      CALL RANLUX(RVEC,200)                                                 0070
      WRITE (6,'(A,2F10.6)')  '  Next and 200th numbers are:',              0071
     +                             RVEC(1), RVEC(200)                       0072
      CALL RLUXGO(I1,I2,I3,I4)                                              0073
      CALL RANLUX(RVEC,200)                                                 0074
      WRITE (6,'(A,2F10.6)')  '  Next and 200th numbers are:',              0075
     +                             RVEC(1), RVEC(200)                       0076
C                                                                           0077
      WRITE (6,'(/A)') ' The following should provoke an error message'     0078
      CALL RLUXGO(4,11111,31,0)                                             0079
      STOP                                                                  0080
C                                                                           0081
      END                                                                   0082
      SUBROUTINE RANLUX(RVEC,LENV)                                          0084
c                                                                           0085
C     Subtract-and-borrow random number generator proposed by               0086
C     Marsaglia and Zaman, implemented by F. James with the name            0087
C     RCARRY in 1991, and later improved by Martin Luescher                 0088
C     in 1993 to produce "Luxury Pseudorandom Numbers".                     0089
c                                                                           0090
C     Fortran 77 coded by F. James, 1993                                    0091
C     Converted to perform the recursion with integer arithmetic,           0092
C        K. G. Hamilton, 1996                                               0093
c     (Most of these changes are in lower case letters.)                    0094
C                                                                           0095
C     References:                                                           0096
C     M. Luscher, Computer Physics Communications  79 (1994) 100            0097
C     F. James, Computer Physics Communications 79 (1994) 111               0098
C     F. James, Computer Physics Communications 97 (1996) 357               0099
C                                                                           0100
C   LUXURY LEVELS.                                                          0101
C   ------ ------      The available luxury levels are:                     0102
C                                                                           0103
C  level 0  (p=24): equivalent to the original RCARRY of Marsaglia          0104
C           and Zaman, very long period, but fails many tests.              0105
C  level 1  (p=48): considerable improvement in quality over level 0,       0106
C           now passes the gap test, but still fails spectral test.         0107
C  level 2  (p=97): passes all known tests, but theoretically still         0108
C           defective.                                                      0109
C  level 3  (p=223): DEFAULT VALUE.  Any theoretically possible             0110
C           correlations have very small chance of being observed.          0111
C  level 4  (p=389): highest possible luxury, all 24 bits chaotic.          0112
C                                                                           0113
C!!! ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++     0114
C!!!  Calling sequences for RANLUX:                                  ++     0115
C!!!      CALL RANLUX (RVEC, LEN)   returns a vector RVEC of LEN     ++     0116
C!!!                   32-bit random floating point numbers between  ++     0117
C!!!                   zero (not included) and one (also not incl.). ++     0118
C!!!      CALL RLUXGO(LUX,INT,K1,K2) initializes the generator from  ++     0119
C!!!               one 32-bit integer INT and sets Luxury Level LUX  ++     0120
C!!!               which is integer between zero and MAXLEV, or if   ++     0121
C!!!               LUX .GT. 24, it sets p=LUX directly.  K1 and K2   ++     0122
C!!!               should be set to zero unless restarting at a break++     0123
C!!!               point given by output of RLUXAT (see RLUXAT).     ++     0124
C!!!      CALL RLUXAT(LUX,INT,K1,K2) gets the values of four integers++     0125
C!!!               which can be used to restart the RANLUX generator ++     0126
C!!!               at the current point by calling RLUXGO.  K1 and K2++     0127
C!!!               specify how many numbers were generated since the ++     0128
C!!!               initialization with LUX and INT.  The restarting  ++     0129
C!!!               skips over  K1+K2*E9   numbers, so it can be long.++     0130
C!!!   A more efficient but less convenient way of restarting is by: ++     0131
C!!!      CALL RLUXIN(ISVEC)    restarts the generator from vector   ++     0132
C!!!                   ISVEC of 25 32-bit integers (see RLUXUT)      ++     0133
C!!!      CALL RLUXUT(ISVEC)    outputs the current values of the 25 ++     0134
C!!!                 32-bit integer seeds, to be used for restarting ++     0135
C!!!      ISVEC must be dimensioned 25 in the calling program        ++     0136
C!!! ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++     0137
      DIMENSION RVEC(LENV)                                                  0138
      DIMENSION ISEEDS(24), ISDEXT(25)                                      0139
      PARAMETER (MAXLEV=4, LXDFLT=3)                                        0140
      DIMENSION NDSKIP(0:MAXLEV)                                            0141
      DIMENSION NEXT(24)                                                    0142
      integer   iuni, icarry, maskhi, masklo                                0143
      PARAMETER (IGIGA=1000000000, JSDFLT=314159265)                        0144
      PARAMETER (ITWO24=16777216, ICONS=2147483563)                         0145
      parameter (masklo=itwo24-1)                                           0146
      SAVE NOTYET, I24, J24, icarry, ISEEDS, TWOM24, TWOM12, LUXLEV         0147
      SAVE NSKIP, NDSKIP, IN24, NEXT, KOUNT, MKOUNT, INSEED                 0148
      INTEGER LUXLEV                                                        0149
      LOGICAL NOTYET                                                        0150
      DATA NOTYET, LUXLEV, IN24, KOUNT, MKOUNT /.TRUE., LXDFLT, 0,0,0/      0151
      DATA I24,J24,icarry/24,10,0/                                          0152
C                               default                                     0153
C  Luxury Level   0     1     2   *3*    4                                  0154
      DATA NDSKIP/0,   24,   73,  199,  365 /                               0155
Corresponds to p=24    48    97   223   389                                 0156
C     time factor 1     2     3     6    10   on slow workstation           0157
C                 1    1.5    2     3     5   on fast mainframe             0158
c                                                                           0159
c     MASKLO is a word in which the rightmost 24 bits are set and the       0160
c     higher ones are clear.  MASKHI is MASKLO's complement: one with       0161
c     24 clear bits on the right, and all the higher ones set.              0162
c     If using 32-bit words, MASKLO=z'00FFFFFF', and MASKHI=z'FF000000'.    0163
c     Thus, ANDing with MASKLO gives a 24-bit reduced result,               0164
c     while ANDing with MASKHI indicates if there was a "carry."            0165
c                                                                           0166
      maskhi = not(masklo)                                                  0167
C                                                                           0168
C     NOTYET is .TRUE. if no initialization has been performed yet.         0169
C     Default Initialization by Multiplicative Congruential                 0170
c                                                                           0171
      IF (NOTYET) THEN                                                      0172
         NOTYET = .FALSE.                                                   0173
         JSEED = JSDFLT                                                     0174
         INSEED = JSEED                                                     0175
         WRITE(6,'(A,I12)') ' RANLUX DEFAULT INITIALIZATION: ',JSEED        0176
         LUXLEV = LXDFLT                                                    0177
         NSKIP = NDSKIP(LUXLEV)                                             0178
         LP = NSKIP + 24                                                    0179
         IN24 = 0                                                           0180
         KOUNT = 0                                                          0181
         MKOUNT = 0                                                         0182
         WRITE(6,'(A,I2,A,I4)')  ' RANLUX DEFAULT LUXURY LEVEL =  ',        0183
     +       LUXLEV,'      p =',LP                                          0184
         TWOM24 = 1.                                                        0185
         DO 25 I= 1, 24                                                     0186
           TWOM24 = TWOM24 * 0.5                                            0187
           K = JSEED/53668                                                  0188
           JSEED = 40014*(JSEED-K*53668)-K*12211                            0189
           IF (JSEED .LT. 0)  JSEED = JSEED+ICONS                           0190
           ISEEDS(I) = MOD(JSEED,ITWO24)                                    0191
           NEXT(I) = I-1                                                    0192
   25    CONTINUE                                                           0193
         TWOM12 = TWOM24 * 4096.                                            0194
         NEXT(1) = 24                                                       0195
         I24 = 24                                                           0196
         J24 = 10                                                           0197
         icarry = 0                                                         0198
         if (iand(iseeds(24),maskhi).ne.0) icarry = 1                       0199
      ENDIF                                                                 0200
C                                                                           0201
C     The Generator proper: "Subtract-with-borrow",                         0202
C     as proposed by Marsaglia and Zaman,                                   0203
C     Florida State University, March, 1989                                 0204
C                                                                           0205
      DO 100 IVEC= 1, LENV                                                  0206
      iuni = iseeds(j24) - iseeds(i24) - icarry                             0207
      if (iand(iuni,maskhi).ne.0) then                                      0208
         iuni = iand(iuni,masklo)                                           0209
         icarry = 1                                                         0210
      else                                                                  0211
         icarry = 0                                                         0212
      endif                                                                 0213
      iseeds(i24) = iuni                                                    0214
      I24 = NEXT(I24)                                                       0215
      J24 = NEXT(J24)                                                       0216
      uni = float(iuni)*twom24                                              0217
c                                                                           0218
C     Small numbers (with less than 12 "significant" bits) are "padded,"    0219
C     and zero is forbidden in case someone takes a logarithm               0220
c                                                                           0221
      if (uni .lt. twom12) then                                             0222
         uni = uni + (float(iseeds(j24))*twom24)*twom24                     0223
         if (uni .le. 0.0) uni = twom24*twom24                              0224
      endif                                                                 0225
      rvec(ivec) = uni                                                      0226
c                                                                           0227
C     Skipping to luxury.  As proposed by Martin Luscher.                   0228
c                                                                           0229
      IN24 = IN24 + 1                                                       0230
      IF (IN24 .EQ. 24)  THEN                                               0231
         IN24 = 0                                                           0232
         KOUNT = KOUNT + NSKIP                                              0233
         DO 90 ISK= 1, NSKIP                                                0234
         iuni = iseeds(j24) - iseeds(i24) - icarry                          0235
         if (iand(iuni,maskhi).ne.0) then                                   0236
           iuni = iand(iuni,masklo)                                         0237
           icarry = 1                                                       0238
         else                                                               0239
           icarry = 0                                                       0240
         endif                                                              0241
         iseeds(i24) = iuni                                                 0242
         I24 = NEXT(I24)                                                    0243
         J24 = NEXT(J24)                                                    0244
   90    CONTINUE                                                           0245
      ENDIF                                                                 0246
  100 CONTINUE                                                              0247
      KOUNT = KOUNT + LENV                                                  0248
      IF (KOUNT .GE. IGIGA)  THEN                                           0249
         MKOUNT = MKOUNT + 1                                                0250
         KOUNT = KOUNT - IGIGA                                              0251
      ENDIF                                                                 0252
      RETURN                                                                0253
C                                                                           0254
C--------------------------------------------------------------------       0255
C     Entry to input integer seeds from previous run                        0256
C--------------------------------------------------------------------       0257
C                                                                           0258
      ENTRY RLUXIN(ISDEXT)                                                  0259
      NOTYET = .FALSE.                                                      0260
      TWOM24 = 1.                                                           0261
      DO 195 I= 1, 24                                                       0262
      NEXT(I) = I-1                                                         0263
  195 TWOM24 = TWOM24 * 0.5                                                 0264
      NEXT(1) = 24                                                          0265
      TWOM12 = TWOM24 * 4096.                                               0266
      WRITE(6,'(A)') ' FULL INITIALIZATION OF RANLUX WITH 25 INTEGERS:'     0267
      WRITE(6,'(5X,5I12)') ISDEXT                                           0268
      DO 200 I= 1, 24                                                       0269
      iseeds(i) = isdext(i)                                                 0270
  200 CONTINUE                                                              0271
      icarry = 0                                                            0272
      if (isdext(25) .lt. 0) icarry = 1                                     0273
      ISD = IABS(ISDEXT(25))                                                0274
      I24 = MOD(ISD,100)                                                    0275
      ISD = ISD/100                                                         0276
      J24 = MOD(ISD,100)                                                    0277
      ISD = ISD/100                                                         0278
      IN24 = MOD(ISD,100)                                                   0279
      ISD = ISD/100                                                         0280
      LUXLEV = ISD                                                          0281
      IF (LUXLEV .LE. MAXLEV) THEN                                          0282
         NSKIP = NDSKIP(LUXLEV)                                             0283
         WRITE (6,'(A,I2)') ' RANLUX LUXURY LEVEL SET BY RLUXIN TO: ',      0284
     +                       LUXLEV                                         0285
      ELSE  IF (LUXLEV .GE. 24) THEN                                        0286
         NSKIP = LUXLEV - 24                                                0287
         WRITE (6,'(A,I5)') ' RANLUX P-VALUE SET BY RLUXIN TO:',LUXLEV      0288
      ELSE                                                                  0289
         NSKIP = NDSKIP(MAXLEV)                                             0290
         WRITE (6,'(A,I5)') ' RANLUX ILLEGAL LUXURY RLUXIN: ',LUXLEV        0291
         LUXLEV = MAXLEV                                                    0292
      ENDIF                                                                 0293
      INSEED = -1                                                           0294
      RETURN                                                                0295
C                                                                           0296
C--------------------------------------------------------------------       0297
C     Entry to ouput seeds as integers                                      0298
C--------------------------------------------------------------------       0299
C                                                                           0300
      ENTRY RLUXUT(ISDEXT)                                                  0301
      DO 300 I= 1, 24                                                       0302
        isdext(i) = iseeds(i)                                               0303
  300 CONTINUE                                                              0304
      ISDEXT(25) = I24 + 100*J24 + 10000*IN24 + 1000000*LUXLEV              0305
      if (icarry .ne. 0.)  isdext(25) = -isdext(25)                         0306
      RETURN                                                                0307
C                                                                           0308
C--------------------------------------------------------------------       0309
C     Entry to output the "convenient" restart point                        0310
C--------------------------------------------------------------------       0311
C                                                                           0312
      ENTRY RLUXAT(LOUT,INOUT,K1,K2)                                        0313
      LOUT = LUXLEV                                                         0314
      INOUT = INSEED                                                        0315
      K1 = KOUNT                                                            0316
      K2 = MKOUNT                                                           0317
      RETURN                                                                0318
C                                                                           0319
C--------------------------------------------------------------------       0320
C     Entry to initialize from one or three integers                        0321
C--------------------------------------------------------------------       0322
C                                                                           0323
      ENTRY RLUXGO(LUX,INS,K1,K2)                                           0324
c                                                                           0325
c     LUX either selects a luxury level, or specifies a skipping            0326
c     number (p) directly.                                                  0327
c                                                                           0328
      IF (LUX .LT. 0) THEN                                                  0329
         LUXLEV = LXDFLT                                                    0330
      ELSE IF (LUX .LE. MAXLEV) THEN                                        0331
         LUXLEV = LUX                                                       0332
      ELSE IF (LUX .LT. 24 .OR. LUX .GT. 2000) THEN                         0333
         LUXLEV = MAXLEV                                                    0334
         WRITE (6,'(A,I7)') ' RANLUX ILLEGAL LUXURY RLUXGO: ',LUX           0335
      ELSE                                                                  0336
         LUXLEV = LUX                                                       0337
         DO 310 ILX= 0, MAXLEV                                              0338
           IF (LUX .EQ. NDSKIP(ILX)+24)  LUXLEV = ILX                       0339
  310    CONTINUE                                                           0340
      ENDIF                                                                 0341
      IF (LUXLEV .LE. MAXLEV)  THEN                                         0342
         NSKIP = NDSKIP(LUXLEV)                                             0343
         WRITE(6,'(A,I2,A,I4)') ' RANLUX LUXURY LEVEL SET BY RLUXGO :',     0344
     +        LUXLEV,'     P=', NSKIP+24                                    0345
      ELSE                                                                  0346
          NSKIP = LUXLEV - 24                                               0347
          WRITE (6,'(A,I5)') ' RANLUX P-VALUE SET BY RLUXGO TO:',LUXLEV     0348
      ENDIF                                                                 0349
      IN24 = 0                                                              0350
c                                                                           0351
c     INS can supply a seed value.  If INS=0, default seed is used.         0352
c                                                                           0353
      IF (INS .LT. 0)  WRITE (6,'(A)')                                      0354
     +   ' Illegal initialization by RLUXGO, negative input seed'           0355
      IF (INS .GT. 0)  THEN                                                 0356
        JSEED = INS                                                         0357
        WRITE(6,'(A,3I12)') ' RANLUX INITIALIZED BY RLUXGO FROM SEEDS',     0358
     +      JSEED, K1,K2                                                    0359
      ELSE                                                                  0360
        JSEED = JSDFLT                                                      0361
        WRITE(6,'(A)')' RANLUX INITIALIZED BY RLUXGO FROM DEFAULT SEED'     0362
      ENDIF                                                                 0363
      INSEED = JSEED                                                        0364
      NOTYET = .FALSE.                                                      0365
      TWOM24 = 1.                                                           0366
      DO 325 I= 1, 24                                                       0367
        TWOM24 = TWOM24 * 0.5                                               0368
        K = JSEED/53668                                                     0369
        JSEED = 40014*(JSEED-K*53668)-K*12211                               0370
        IF (JSEED .LT. 0)  JSEED = JSEED+ICONS                              0371
        ISEEDS(I) = MOD(JSEED,ITWO24)                                       0372
        NEXT(I) = I-1                                                       0373
  325 CONTINUE                                                              0374
      TWOM12 = TWOM24 * 4096.                                               0375
      NEXT(1) = 24                                                          0376
      I24 = 24                                                              0377
      J24 = 10                                                              0378
      icarry = 0                                                            0379
      if (iseeds(24) .eq. 0) icarry = 1                                     0380
c                                                                           0381
C     If restarting at a break point, skip K1 + IGIGA*K2                    0382
C     Note that this is the number of numbers delivered to                  0383
C     the user PLUS the number skipped (if luxury .GT. 0).                  0384
c                                                                           0385
      KOUNT = K1                                                            0386
      MKOUNT = K2                                                           0387
      IF (K1+K2 .NE. 0)  THEN                                               0388
        maskhi = not(masklo)                                                0389
        DO 500 IOUTER=1,K2+1                                                0390
          INNER = IGIGA                                                     0391
          IF (IOUTER .EQ. K2+1)  INNER = K1                                 0392
          DO 450 ISK= 1, INNER                                              0393
            iuni = iseeds(j24) - iseeds(i24) - icarry                       0394
            if (iand(iuni,maskhi).ne.0) then                                0395
              iuni = iand(iuni,masklo)                                      0396
              icarry = 1                                                    0397
            else                                                            0398
              icarry = 0                                                    0399
            endif                                                           0400
            iseeds(i24) = iuni                                              0401
            I24 = NEXT(I24)                                                 0402
            J24 = NEXT(J24)                                                 0403
  450     CONTINUE                                                          0404
  500   CONTINUE                                                            0405
C         Get the right value of IN24 by direct calculation                 0406
        IN24 = MOD(KOUNT, NSKIP+24)                                         0407
        IF (MKOUNT .GT. 0)  THEN                                            0408
           IZIP = MOD(IGIGA, NSKIP+24)                                      0409
           IZIP2 = MKOUNT*IZIP + IN24                                       0410
           IN24 = MOD(IZIP2, NSKIP+24)                                      0411
        ENDIF                                                               0412
C       Now IN24 had better be between zero and 23 inclusive                0413
        IF (IN24 .GT. 23) THEN                                              0414
           WRITE (6,'(A/A,3I11,A,I5)')                                      0415
     +    '  Error in RESTARTING with RLUXGO:','  The values', INS,         0416
     +     K1, K2, ' cannot occur at luxury level', LUXLEV                  0417
           IN24 = 0                                                         0418
        ENDIF                                                               0419
      ENDIF                                                                 0420
      RETURN                                                                0421
      END                                                                   0422
