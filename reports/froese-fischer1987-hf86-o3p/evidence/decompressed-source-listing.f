AATKHF86.  GENERAL HARTREE-FOCK PROGRAM.  C.F. FISCHER.                 AATK0000
REF. IN COMP. PHYS. COMMUN. 43 (1987) 355                               AATK0000
*     ------------------------------------------------------------------AATK0001
*                                                                       AATK0002
*     A GENERAL HARTREE-FOCK PROGRAM                                    AATK0003
*                                                                       AATK0004
*     by C. Froese Fischer                                              AATK0005
*        Vanderbilt University                                          AATK0006
*        Nashville, TN 37235 USA                                        AATK0007
*                                                                       AATK0008
*     April, 1986                                                       AATK0009
*                                                                       AATK0010
*     ------------------------------------------------------------------AATK0011
*                                                                       AATK0012
*                                                                       AATK0013
*     All comments in the program listing assume the radial function P  AATK0014
*     is the solution of an equation of the form                        AATK0015
*                                                                       AATK0016
*      P" + ( 2Z/R - Y - L(L+1)/R**2 - E)P = X + T                      AATK0017
*                                                                       AATK0018
*     where Y is called a potential function                            AATK0019
*           X is called an exchange function, and                       AATK0020
*           T includes contributions from off-diagonal energy parameter AATK0021
*                                                                       AATK0022
*     The program uses LOG(Z*R) as independent variable and             AATK0023
*                      P/SQRT(R) as dependent variable.                 AATK0024
*     As a result all equations must be transformed as described in     AATK0025
*     Sec. 6-2 and 6-4 of the book - ``The Hartree-Fock Method for      AATK0026
*     Atoms'',Wiley Interscience, 1977, by Charlotte FROESE FISCHER.    AATK0027
*     (All references to equations and sections refer to this book.)    AATK0028
*                                                                       AATK0029
*     This program is written as a double precision FORTRAN77           AATK0030
*     program.  However, on computers with a word length of 48 bits or  AATK0031
*     more it should be run as a single precision program.  Such con-   AATK0032
*     version is facilitated through the use of IMPLICIT type declar-   AATK0033
*     ations and the initialization of many double precision            AATK0034
*     constants in the INIT program.                                    AATK0035
*                                                                       AATK0036
*                                                                       AATK0037
*     ------------------------------------------------------------------AATK0038
*       M A I N    P R O G R A M                                        AATK0039
*     ------------------------------------------------------------------AATK0040
*                                                                       AATK0041
*       The MAIN program controls the overall calculation  that         AATK0042
*   may  consist  of  a  series of atoms or ions in an iso-electronic   AATK0043
*   sequence.  Initial  estimates  for  the first are obtained either   AATK0044
*   from a file WFN.INP, if it exists, and scaled for the appropriate   AATK0045
*   Z, if necessary, or from a screened hydrogenic approximation.  All  AATK0046
*   others are  obtained  by  scaling  the previous results using the   AATK0047
*   scaling of Sec.  (7-2).                                             AATK0048
*                                                                       AATK0049
*                                                                       AATK0050
*                                                                       AATK0051
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0052
      PARAMETER(NOD=220,NWFD=20)                                        AATK0053
      LOGICAL FAIL,OMIT,REL,ALL,TRACE,PRINT,STRONG                      AATK0054
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK0055
      CHARACTER ANS*1, ASTER                                            AATK0056
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK0057
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK0058
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0059
     :  S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR           AATK0060
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0061
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0062
      INTEGER OUF                                                       AATK0063
      COMMON /INOUT/ IUF,OUF                                            AATK0064
      LOGICAL OLD                                                       AATK0065
      DATA ASTER/'*'/                                                   AATK0066
*                                                                       AATK0067
*  *****  WRITE OUT HEADER                                              AATK0068
*                                                                       AATK0069
      PRINT 9                                                           AATK0070
9     FORMAT(///////22X,'=============================',                AATK0071
     :             /22X,' H A R T R E E - F O C K . 86',                AATK0072
     :             /22X,'=============================')                AATK0073
*                                                                       AATK0074
*  *****  WRITE OUT DIMENSION INFORMATION                               AATK0075
*                                                                       AATK0076
      PRINT 99, 'NWF',(NWFD),'NO',(NOD)                                 AATK0077
99    FORMAT(//15X,'THE DIMENSIONS FOR THE CURRENT VERSION ARE:'/13X,   AATK0078
     :       2(10X,2(A6,'=',I3,4X)/)/)                                  AATK0079
*                                                                       AATK0080
*  *****  INITIALIZE                                                    AATK0081
*                                                                       AATK0082
      CALL INIT                                                         AATK0083
*                                                                       AATK0084
*  ***** SET UNIT NUMBERS AND OPEN FILES                                AATK0085
*                                                                       AATK0086
1     PRINT '(//A/A//)', ' START OF CASE',' ============='              AATK0087
      INQUIRE(FILE='WFN.INP',EXIST=OLD)                                 AATK0088
      IF (OLD) THEN                                                     AATK0089
         IUF =  21                                                      AATK0090
         OPEN(UNIT=IUF,FILE='WFN.INP',STATUS='OLD',                     AATK0091
     :        FORM='UNFORMATTED')                                       AATK0092
      ELSE                                                              AATK0093
         IUF = 0                                                        AATK0094
      END IF                                                            AATK0095
      OUF = 31                                                          AATK0096
      OPEN(UNIT=OUF,FILE='WFN.OUT',STATUS='NEW',FORM='UNFORMATTED')     AATK0097
      OPEN(UNIT=3,FILE='HF.LOG',STATUS='NEW')                           AATK0098
*                                                                       AATK0099
      FAIL = .FALSE.                                                    AATK0100
      DO 4 I=1,(NWFD)                                                   AATK0101
      DPM(I) = D10                                                      AATK0102
      DO 4 J=1,(NWFD)                                                   AATK0103
      E(I,J) = D0                                                       AATK0104
4     CONTINUE                                                          AATK0105
*                                                                       AATK0106
*  *****  DETERMINE DATA ABOUT THE PROBLEM                              AATK0107
*                                                                       AATK0108
      CALL DATA                                                         AATK0109
*                                                                       AATK0110
*  *****  SET PARAMETERS TO THEIR DEFAULT VALUE                         AATK0111
*                                                                       AATK0112
13    PRINT = .FALSE.                                                   AATK0113
      SCFTOL = 1.D-8                                                    AATK0114
      NSCF = 12                                                         AATK0115
      IC = 2 + (NWF+1-IB)/4                                             AATK0116
      TRACE = .FALSE.                                                   AATK0117
      IF (IB .LE. NWF) THEN                                             AATK0118
         PRINT '(/A)',                                                  AATK0119
     :              ' Default values for remaining parameters? (Y/N/H) 'AATK0120
         READ(5,'(A)') ANS                                              AATK0121
         IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h') THEN                       AATK0122
            CALL HELP(4)                                                AATK0123
            GO TO 13                                                    AATK0124
         END IF                                                         AATK0125
         IF (ANS .NE. 'Y' .AND. ANS .NE. 'y') THEN                      AATK0126
*                                                                       AATK0127
*  *****  ADDITIONAL PARAMETERS                                         AATK0128
*                                                                       AATK0129
   50       PRINT '(/A)', ' Default values (NO,STRONG) ? (Y/N/H) '      AATK0130
            READ(5,'(A)') ANS                                           AATK0131
            IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h') THEN                    AATK0132
               CALL HELP(3)                                             AATK0133
               GO TO 50                                                 AATK0134
            END IF                                                      AATK0135
            IF (ANS .NE. 'Y' .AND. ANS .NE. 'y') THEN                   AATK0136
               PRINT *, ' Enter values in FORMAT(I3,1X,L1) '            AATK0137
               READ(5,'(I3,1X,L1)') NO, STRONG                          AATK0138
               IF (NO .GT. (NOD)) THEN                                  AATK0139
                  PRINT '(A,A,I4)',' TOO MANY POINTS: the allowed',     AATK0140
     :              ' MAXIMUM is ', (NOD)                               AATK0141
                  GO TO 50                                              AATK0142
               END IF                                                   AATK0143
               ND = NO - 2                                              AATK0144
               OMIT = .NOT. STRONG                                      AATK0145
            END IF                                                      AATK0146
 16         PRINT '(A,A)',' Default values for PRINT, SCFTOL ? (Y/N/H)' AATK0147
            READ(5,'(A)') ANS                                           AATK0148
            IF ( ANS .EQ. 'H' .OR. ANS .EQ. 'h' ) THEN                  AATK0149
               CALL HELP(5)                                             AATK0150
               GO TO 16                                                 AATK0151
            ENDIF                                                       AATK0152
            IF ( ANS .NE. 'Y' .AND. ANS .NE. 'y'  ) THEN                AATK0153
               PRINT '(A)',' Input FORMAT(L1, 1X, E6.1) '               AATK0154
               READ(5,'(L1,1X,E6.1)') PRINT, SCFTOL                     AATK0155
            END IF                                                      AATK0156
17          PRINT '(A)', ' Default values for NSCF, IC ? (Y/N/H) '      AATK0157
            READ(5,'(A)') ANS                                           AATK0158
            IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h' ) THEN                   AATK0159
               CALL HELP(6)                                             AATK0160
               GO TO 17                                                 AATK0161
            END IF                                                      AATK0162
            IF (ANS .NE. 'Y' .AND. ANS .NE. 'y' ) THEN                  AATK0163
               PRINT '(A)', ' Input FORMAT(I2, 1X, I1) '                AATK0164
               READ(5,'(I2,1X,I1)') NSCF, IC                            AATK0165
            END IF                                                      AATK0166
18          PRINT '(A)', ' Default values for TRACE ? (Y/N/H) '         AATK0167
            READ(5,'(A)') ANS                                           AATK0168
            IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h' ) THEN                   AATK0169
               CALL HELP(7)                                             AATK0170
               GO TO 18                                                 AATK0171
            END IF                                                      AATK0172
            IF (ANS .EQ. 'N' .OR. ANS .EQ. 'n') TRACE = .TRUE.          AATK0173
         END IF                                                         AATK0174
      END IF                                                            AATK0175
*                                                                       AATK0176
*                                                                       AATK0177
*  *****  PERFORM THE MCHF ITERATION                                    AATK0178
*                                                                       AATK0179
      CALL SCF(ETOTAL,SCFTOL,EREL)                                      AATK0180
*                                                                       AATK0181
*  *****  OUTPUT RESULTS IF PRINT = .TRUE.                              AATK0182
*                                                                       AATK0183
      CALL OUTPUT(PRINT)                                                AATK0184
15    IF (FAIL) GO TO 6                                                 AATK0185
      CALL SUMMRY(ETOTAL,EREL)                                          AATK0186
19    PRINT '(/A)', ' Additional parameters ? (Y/N/H) '                 AATK0187
      READ(5,'(A)') ANS                                                 AATK0188
      IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h') THEN                          AATK0189
         CALL HELP(8)                                                   AATK0190
         GO TO 19                                                       AATK0191
      END IF                                                            AATK0192
      IF (ANS .EQ. 'Y' .OR. ANS .EQ. 'y') CALL MENU                     AATK0193
*                                                                       AATK0194
*  *****  CHECK FOR ISOELECTRONIC SEQUENCE OR END OF CASE.              AATK0195
*                                                                       AATK0196
20    PRINT '(/A)',' Do you wish to continue along the sequence ? '     AATK0197
      READ(5,'(A1)') ANS                                                AATK0198
      IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h') THEN                          AATK0199
         CALL HELP(9)                                                   AATK0200
         GO TO 20                                                       AATK0201
      END IF                                                            AATK0202
      IF (ANS .EQ. 'Y' .OR. ANS .EQ.'y') THEN                           AATK0203
          PRINT *, '   Enter: ATOM, ZZ, (ACC(I),I=1,NWF) in ',          AATK0204
     :             ' format(A6,F6.0,(20F3.1))'                          AATK0205
          READ(5,'(A6,F6.0,(20F3.1))') ATOM, ZZ, (ACC(I),I=1,NWF)       AATK0206
*                                                                       AATK0207
*  *****  SCALE RESULTS FOR ANOTHER MEMBER OF THE ISOELECTRONIC SEQUENCEAATK0208
*                                                                       AATK0209
          CALL SCALE(ZZ)                                                AATK0210
          WRITE (3,14) ATOM,TERM                                        AATK0211
14        FORMAT(1H1,9X,2A6)                                            AATK0212
          CALL ORTHOG                                                   AATK0213
          GO TO 13                                                      AATK0214
      END IF                                                            AATK0215
*                                                                       AATK0216
*  *****  DETERMINE END OF CASE                                         AATK0217
*                                                                       AATK0218
6     PRINT '(//A/A//)', ' END OF CASE',' ==========='                  AATK0219
      STOP                                                              AATK0220
      END                                                               AATK0221
*                                                                       AATK0222
*     ----------------------------------------------------------------  AATK0223
*               A                                                       AATK0224
*     ----------------------------------------------------------------  AATK0225
*                                                                       AATK0226
*       Determine the coefficient in the potential for electron i of    AATK0227
*       Y~k(j,j)                                                        AATK0228
                                                                        AATK0229
      DOUBLE PRECISION FUNCTION A(I,J,K)                                AATK0230
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0231
      PARAMETER(NOD=220,NWFD=20)                                        AATK0232
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK0233
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0234
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0235
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK0236
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK0237
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0238
     :  S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR           AATK0239
*                                                                       AATK0240
      IF (I.GT.NCLOSD .AND. J.GT.NCLOSD) THEN                           AATK0241
         ISTART = IJPTR(I-NCLOSD,J-NCLOSD) + 1                          AATK0242
         A = COEF(ISTART + K/2)                                         AATK0243
      ELSE IF (I.EQ.J) THEN                                             AATK0244
         C = SUM(I) - D1                                                AATK0245
         IF (K.EQ.0) THEN                                               AATK0246
            A = C                                                       AATK0247
         ELSE                                                           AATK0248
            A = -C*CA(L(I),K)                                           AATK0249
         END IF                                                         AATK0250
      ELSE IF (K.EQ.0) THEN                                             AATK0251
         A = SUM(J)                                                     AATK0252
      ELSE                                                              AATK0253
         A = D0                                                         AATK0254
      END IF                                                            AATK0255
      END                                                               AATK0256
*                                                                       AATK0257
*     ----------------------------------------------------------------  AATK0258
*               A D D                                                   AATK0259
*     ----------------------------------------------------------------  AATK0260
*                                                                       AATK0261
*     Add a Slater integral to the data structure associated with the   AATK0262
*     energy expression                                                 AATK0263
*                                                                       AATK0264
      SUBROUTINE ADD(C,K,I,J,FIRST)                                     AATK0265
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0266
      PARAMETER(NOD=220,NWFD=20)                                        AATK0267
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK0268
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0269
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0270
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK0271
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK0272
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0273
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK0274
      LOGICAL FIRST                                                     AATK0275
*                                                                       AATK0276
      IP = IJPTR(I-NCLOSD,J-NCLOSD)                                     AATK0277
                                                                        AATK0278
      IF (FIRST) THEN                                                   AATK0279
         COEF(IP+K/2+1) = C/SUM(I) + COEF(IP+K/2+1)                     AATK0280
        ELSE                                                            AATK0281
           IP = IP + MIN(L(I),L(J)) +1 + (K-ABS(L(I)-L(J)))/2 + 1       AATK0282
         COEF(IP) = COEF(IP) + C/SUM(I)                                 AATK0283
        END IF                                                          AATK0284
      END                                                               AATK0285
*                                                                       AATK0286
*     ----------------------------------------------------------------  AATK0287
*               A R R A Y                                               AATK0288
*     ----------------------------------------------------------------  AATK0289
*                                                                       AATK0290
*     Set up the data structure associated with the average energy      AATK0291
*                                                                       AATK0292
      SUBROUTINE ARRAY                                                  AATK0293
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0294
      PARAMETER(NOD=220,NWFD=20)                                        AATK0295
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK0296
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0297
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0298
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK0299
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK0300
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0301
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK0302
*                                                                       AATK0303
      IP = 0                                                            AATK0304
      DO 10 I = NCLOSD+1,NWF                                            AATK0305
         ISUMI = SUM(I)                                                 AATK0306
         DSUMI = SUM(I) - ISUMI                                         AATK0307
         DO 12 J = NCLOSD+1,NWF                                         AATK0308
            ISUMJ = SUM(J)                                              AATK0309
            DSUMJ = SUM(J) - ISUMJ                                      AATK0310
            IF ( I .NE. J) THEN                                         AATK0311
         C = SUM(J)                                                     AATK0312
         IF (DSUMI .NE. D0 .AND. DSUMJ .NE. D0)                         AATK0313
     :              C = (DSUMI*(ISUMI+1)*ISUMJ +                        AATK0314
     :                   DSUMJ*(ISUMJ+1)*ISUMI)/SUM(I)                  AATK0315
            ELSE                                                        AATK0316
         C = SUM(I) - D1                                                AATK0317
         IF (DSUMI .NE. D0)                                             AATK0318
     :              C = (ISUMI*(SUM(I)+DSUMI-1))/SUM(I)                 AATK0319
            END IF                                                      AATK0320
*                                                                       AATK0321
            IJPTR(I-NCLOSD,J-NCLOSD) = IP                               AATK0322
*                                                                       AATK0323
*  *****        Direct contribution                                     AATK0324
*                                                                       AATK0325
            DO 14 K = 0,2*MIN0(L(I),L(J)),2                             AATK0326
         IP = IP + 1                                                    AATK0327
         IF (IP .GT. (100))                                             AATK0328
     :               STOP ' COEF array too small: MAX = (100)'          AATK0329
         COEF(IP) = D0                                                  AATK0330
               IF (K .EQ. 0) THEN                                       AATK0331
                COEF(IP) = C                                            AATK0332
         ELSE IF (I .EQ. J) THEN                                        AATK0333
                COEF(IP) = -C*CA(L(I),K)                                AATK0334
         END IF                                                         AATK0335
 14         CONTINUE                                                    AATK0336
*                                                                       AATK0337
*  *****        Exchange contribution                                   AATK0338
*                                                                       AATK0339
            IF (I .NE. J) THEN                                          AATK0340
            DO 16 K = ABS(L(I)-L(J)),L(I)+L(J),2                        AATK0341
         IP = IP + 1                                                    AATK0342
         IF (IP .GT. (100))                                             AATK0343
     :               STOP ' COEF array too small: MAX = (100)'          AATK0344
         COEF(IP) = -C*CB(L(I),L(J),K)                                  AATK0345
 16         CONTINUE                                                    AATK0346
            END IF                                                      AATK0347
 12      CONTINUE                                                       AATK0348
 10   CONTINUE                                                          AATK0349
      END                                                               AATK0350
*                                                                       AATK0351
*     ----------------------------------------------------------------  AATK0352
*               B                                                       AATK0353
*     ----------------------------------------------------------------  AATK0354
*                                                                       AATK0355
*     Determine the coefficient of the Y~k(i,j)P(j) term in the exchangeAATK0356
*     expression of electron i                                          AATK0357
*                                                                       AATK0358
      DOUBLE PRECISION FUNCTION B(I,J,K)                                AATK0359
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0360
      PARAMETER(NOD=220,NWFD=20)                                        AATK0361
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK0362
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0363
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0364
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK0365
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK0366
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0367
     :  S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR           AATK0368
*                                                                       AATK0369
      IF (I.EQ.J) THEN                                                  AATK0370
         B = D0                                                         AATK0371
      ELSE IF (I.GT.NCLOSD .AND. J.GT.NCLOSD) THEN                      AATK0372
*                                                                       AATK0373
*   ..... LL is the number of direct terms                              AATK0374
*         ISTART the beginning of the exchange terms                    AATK0375
*                                                                       AATK0376
         LL = MIN(L(I),L(J)) + 1                                        AATK0377
         ISTART = IJPTR(I-NCLOSD,J-NCLOSD) + 1 + LL                     AATK0378
         KK = (K - ABS(L(I)-L(J)))/2                                    AATK0379
         B = COEF(ISTART + KK)                                          AATK0380
      ELSE                                                              AATK0381
         B = -SUM(J)*CB(L(I),L(J),K)                                    AATK0382
      END IF                                                            AATK0383
      END                                                               AATK0384
*                                                                       AATK0385
*     ------------------------------------------------------------------AATK0386
*               B W I N T                                               AATK0387
*     ------------------------------------------------------------------AATK0388
*                                                                       AATK0389
      SUBROUTINE BWINT(LC,LO)                                           AATK0390
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK0391
      COMMON/BLUME/COEFN2(4),COEFNK(4),COEFVK(4)                        AATK0392
*                                                                       AATK0393
* ... LC IS THE L-VALUE OF THE FILLED SUBSHELL, LO IS THE L-VALUE       AATK0394
*     OF THE PARTIALLY-FILLED SUBSHELL.                                 AATK0395
*                                                                       AATK0396
      IF(LC.LE.3.AND.LO.LE.4) GO TO 1                                   AATK0397
      PRINT 100, LC,LO                                                  AATK0398
  100 FORMAT (37H INCORRECT CALLING OF BWINT WITH LC =,I2,6H, LO =,I2)  AATK0399
    1 LC1 = LC + 1                                                      AATK0400
      GO TO (10,20,30,40), LC1                                          AATK0401
   10 GO TO (11,12,13,14), LO                                           AATK0402
*                                                                       AATK0403
* ... S-P                                                               AATK0404
*                                                                       AATK0405
   11 COEFNK(1) = 1.D0                                                  AATK0406
      COEFN2(1) = -2.D0                                                 AATK0407
      COEFVK(1) = 1.D0                                                  AATK0408
      RETURN                                                            AATK0409
*                                                                       AATK0410
* ... S-D                                                               AATK0411
*                                                                       AATK0412
   12 COEFNK(1) = 6.D0/5.D0                                             AATK0413
      COEFN2(1) = -9.D0/5.D0                                            AATK0414
      COEFVK(1) = 3.D0/5.D0                                             AATK0415
      RETURN                                                            AATK0416
*                                                                       AATK0417
* ... S-F                                                               AATK0418
*                                                                       AATK0419
   13 COEFNK(1) = 9.D0/7.D0                                             AATK0420
      COEFN2(1) = -12.D0/7.D0                                           AATK0421
      COEFVK(1) = 3.D0/7.D0                                             AATK0422
      RETURN                                                            AATK0423
*                                                                       AATK0424
* ... S-G                                                               AATK0425
*                                                                       AATK0426
   14 COEFNK(1) = 4.D0/3.D0                                             AATK0427
      COEFN2(1) = -5.D0/3.D0                                            AATK0428
      COEFVK(1) = 1.D0/3.D0                                             AATK0429
      RETURN                                                            AATK0430
   20 GO TO (21,22,23,24), LO                                           AATK0431
*                                                                       AATK0432
* ... P-P                                                               AATK0433
*                                                                       AATK0434
   21 COEFNK(1) = 0.D0                                                  AATK0435
      COEFN2(1) = 3.D0                                                  AATK0436
      COEFVK(1) = 9.D0/5.D0                                             AATK0437
      RETURN                                                            AATK0438
*                                                                       AATK0439
* ... P-D                                                               AATK0440
*                                                                       AATK0441
   22 COEFNK(1) = 3.D0/7.D0                                             AATK0442
      COEFNK(2) = 36.D0/35.D0                                           AATK0443
      COEFN2(1) = -12.D0/5.D0                                           AATK0444
      COEFN2(2) = 0.D0                                                  AATK0445
      COEFVK(1) = 3.D0/5.D0                                             AATK0446
      COEFVK(2) = 36.D0/35.D0                                           AATK0447
      RETURN                                                            AATK0448
*                                                                       AATK0449
* ... P-F                                                               AATK0450
*                                                                       AATK0451
   23 COEFNK(1) = 1.D0/7.D0                                             AATK0452
      COEFNK(2) = 10.D0/7.D0                                            AATK0453
      COEFN2(1) = -18.D0/7.D0                                           AATK0454
      COEFN2(2) = 0.D0                                                  AATK0455
      COEFVK(1) = 18.D0/35.D0                                           AATK0456
      COEFVK(2) = 5.D0/7.D0                                             AATK0457
      RETURN                                                            AATK0458
*                                                                       AATK0459
* ... P-G                                                               AATK0460
*                                                                       AATK0461
   24 COEFNK(1) = 5.D0/77.D0                                            AATK0462
      COEFNK(2) = 18.D0/11.D0                                           AATK0463
      COEFN2(1) = -18.D0/7.D0                                           AATK0464
      COEFN2(2) = 0.D0                                                  AATK0465
      COEFVK(1) = 3.D0/7.D0                                             AATK0466
      COEFVK(2) = 6.D0/11.D0                                            AATK0467
      RETURN                                                            AATK0468
   30 GO TO (31,32,33,34), LO                                           AATK0469
*                                                                       AATK0470
* ... D-P                                                               AATK0471
*                                                                       AATK0472
   31 COEFNK(1) = 59.D0/7.D0                                            AATK0473
      COEFNK(2) = -18.D0/7.D0                                           AATK0474
      COEFN2(1) = -4.D0                                                 AATK0475
      COEFN2(2) = 0.D0                                                  AATK0476
      COEFVK(1) = -1.D0                                                 AATK0477
      COEFVK(2) = 18.D0/7.D0                                            AATK0478
      RETURN                                                            AATK0479
*                                                                       AATK0480
* ... D-D                                                               AATK0481
*                                                                       AATK0482
   32 COEFNK(1) = 6.D0/7.D0                                             AATK0483
      COEFNK(2) = 0.D0                                                  AATK0484
      COEFN2(1) = 3.D0                                                  AATK0485
      COEFN2(2) = 0.D0                                                  AATK0486
      COEFVK(1) = 3.D0/7.D0                                             AATK0487
      COEFVK(2) = 10.D0/7.D0                                            AATK0488
      RETURN                                                            AATK0489
*                                                                       AATK0490
* ... D-F                                                               AATK0491
*                                                                       AATK0492
   33 COEFNK(1) = 9.D0/7.D0                                             AATK0493
      COEFNK(2) = -13.D0/77.D0                                          AATK0494
      COEFNK(3) = 75.D0/77.D0                                           AATK0495
      COEFN2(1) = -18.D0/7.D0                                           AATK0496
      COEFN2(2) = 0.D0                                                  AATK0497
      COEFN2(3) = 0.D0                                                  AATK0498
      COEFVK(1) = 3.D0/7.D0                                             AATK0499
      COEFVK(2) = 3.D0/7.D0                                             AATK0500
      COEFVK(3) = 75.D0/77.D0                                           AATK0501
      RETURN                                                            AATK0502
*                                                                       AATK0503
* ... D-G                                                               AATK0504
*                                                                       AATK0505
   34 COEFNK(1) = 741.D0/693.D0                                         AATK0506
      COEFNK(2) = -215.D0/429.D0                                        AATK0507
      COEFNK(3) = 210.D0/143.D0                                         AATK0508
      COEFN2(1) = -3.D0                                                 AATK0509
      COEFN2(2) = 0.D0                                                  AATK0510
      COEFN2(3) = 0.D0                                                  AATK0511
      COEFVK(1) = 3.D0/7.D0                                             AATK0512
      COEFVK(2) = 255.D0/693.D0                                         AATK0513
      COEFVK(3) = 105.D0/143.D0                                         AATK0514
      RETURN                                                            AATK0515
   40 GO TO (41,42,43,44), LO                                           AATK0516
*                                                                       AATK0517
* ... F-P                                                               AATK0518
*                                                                       AATK0519
   41 COEFNK(1) = 52.D0/3.D0                                            AATK0520
      COEFNK(2) = -20.D0/3.D0                                           AATK0521
      COEFN2(1) = -9.D0                                                 AATK0522
      COEFN2(2) = 0.D0                                                  AATK0523
      COEFVK(1) = -9.D0/5.D0                                            AATK0524
      COEFVK(2) = 10.D0/3.D0                                            AATK0525
      RETURN                                                            AATK0526
*                                                                       AATK0527
* ... F-D                                                               AATK0528
*                                                                       AATK0529
   42 COEFNK(1) = 5.D0                                                  AATK0530
      COEFNK(2) = 142.D0/55.D0                                          AATK0531
      COEFNK(3) = -20.D0/11.D0                                          AATK0532
      COEFN2(1) = -18.D0/5.D0                                           AATK0533
      COEFN2(2) = 0.D0                                                  AATK0534
      COEFN2(3) = 0.D0                                                  AATK0535
      COEFVK(1) = -3.D0/5.D0                                            AATK0536
      COEFVK(2) = 2.D0/5.D0                                             AATK0537
      COEFVK(3) = 20.D0/11.D0                                           AATK0538
      RETURN                                                            AATK0539
*                                                                       AATK0540
* ... F-F                                                               AATK0541
*                                                                       AATK0542
   43 COEFNK(1) = 1.D0                                                  AATK0543
      COEFNK(2) = 5.D0/11.D0                                            AATK0544
      COEFNK(3) = 0.D0                                                  AATK0545
      COEFN2(1) = 3.D0                                                  AATK0546
      COEFN2(2) = 0.D0                                                  AATK0547
      COEFN2(3) = 0.D0                                                  AATK0548
      COEFVK(1) = 1.D0/5.D0                                             AATK0549
      COEFVK(2) = 5.D0/11.D0                                            AATK0550
      COEFVK(3) = 175.D0/143.D0                                         AATK0551
      RETURN                                                            AATK0552
*                                                                       AATK0553
* ... F-G                                                               AATK0554
*                                                                       AATK0555
   44 COEFNK(1) = 53.D0/33.D0                                           AATK0556
      COEFNK(2) = 57.D0/143.D0                                          AATK0557
      COEFNK(3) = -115.D0/429.D0                                        AATK0558
      COEFNK(4) = 392.D0/429.D0                                         AATK0559
      COEFN2(1) = -8.D0/3.D0                                            AATK0560
      COEFN2(2) = 0.D0                                                  AATK0561
      COEFN2(3) = 0.D0                                                  AATK0562
      COEFN2(4) = 0.D0                                                  AATK0563
      COEFVK(1) = 1.D0/3.D0                                             AATK0564
      COEFVK(2) = 3.D0/11.D0                                            AATK0565
      COEFVK(3) = 57.D0/143.D0                                          AATK0566
      COEFVK(4) = 392.D0/429.D0                                         AATK0567
      RETURN                                                            AATK0568
      END                                                               AATK0569
*                                                                       AATK0570
*     ----------------------------------------------------------------  AATK0571
*               B W Z E T A                                             AATK0572
*     ----------------------------------------------------------------  AATK0573
*                                                                       AATK0574
*                                                                       AATK0575
*  ***** COMPUTES THE NUCLEAR SPIN-ORBIT PARAMETER AND THE              AATK0576
*        CORRECTIONS FOR THE OTHER ELECTRONS                            AATK0577
*      USING THE FORMULA DERIVED BY Blume and Watson.                   AATK0578
*                                                                       AATK0579
      DOUBLE PRECISION FUNCTION BWZETA(I1)                              AATK0580
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0581
      PARAMETER(NOD=220,NWFD=20)                                        AATK0582
      COMMON/BLUME/COEFN2(4),COEFNK(4),COEFVK(4)                        AATK0583
*                                                                       AATK0584
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0585
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0586
*                                                                       AATK0587
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK0588
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK0589
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0590
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK0591
      DIMENSION SS(3)                                                   AATK0592
*                                                                       AATK0593
*                                                                       AATK0594
      ZETA = FINE*Z*QUADR(I1,I1,-3)                                     AATK0595
      LB = L(I1)                                                        AATK0596
      DO 10 I = 1,NWF                                                   AATK0597
       IF (I .EQ. I1) GO TO 10                                          AATK0598
         LA = L(I)                                                      AATK0599
         ZETA = ZETA -SUM(I)*SN(I1, I, I1, I, 0)                        AATK0600
       IF (SUM(I) .NE. 4*L(I)+2) GO TO 10                               AATK0601
         CALL BWINT(LA,LB)                                              AATK0602
         KE1 = 2                                                        AATK0603
         IF (LA .NE. LB) KE1 = IABS(LA-LB)                              AATK0604
         IP = 0                                                         AATK0605
         DO 20 K = KE1,LA+LB,2                                          AATK0606
            IP = IP+1                                                   AATK0607
            ZETA = ZETA+COEFN2(IP)*SN(I1, I, I, I1, K-2)                AATK0608
     :                 +COEFNK(IP)*SN(I, I1, I1, I, K)                  AATK0609
     :                 +COEFVK(IP)*(V(I1,I,I,I1,K-1)-V(I,I1,I1,I,K-1))  AATK0610
   20    CONTINUE                                                       AATK0611
   10 CONTINUE                                                          AATK0612
      ZETA = D2*ZETA                                                    AATK0613
      C= SUM(I1)                                                        AATK0614
      IF (C .NE. D1) THEN                                               AATK0615
         SS(1) = SN(I1,I1,I1,I1,0)                                      AATK0616
         C = C + C - D3                                                 AATK0617
         ZETA = ZETA - C*SS(1)                                          AATK0618
         IF (LB .EQ. 2) THEN                                            AATK0619
            SS(2) = SN(I1,I1,I1,I1,2)                                   AATK0620
            ZETA = ZETA + SS(2)*6.D0/7.D0                               AATK0621
         ELSE IF (LB .EQ. 3) THEN                                       AATK0622
            SS(2) = SN(I1,I1,I1,I1,2)                                   AATK0623
            SS(3) = SN(I1,I1,I1,I1,4)                                   AATK0624
            ZETA = ZETA + SS(2) + SS(3)/2.2D0                           AATK0625
         END IF                                                         AATK0626
      END IF                                                            AATK0627
      BWZETA = ZETA                                                     AATK0628
      END                                                               AATK0629
*                                                                       AATK0630
*     ------------------------------------------------------------------AATK0631
*               C A                                                     AATK0632
*     ------------------------------------------------------------------AATK0633
*                                                                       AATK0634
*                                                                       AATK0635
      DOUBLE PRECISION FUNCTION CA(L,K)                                 AATK0636
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0637
      COMMON /EAV/CCA(10),CCB(35)                                       AATK0638
*                                                                       AATK0639
      IF (L .LE. 4) THEN                                                AATK0640
         CA = CCA((L*(L-1) + K)/2)                                      AATK0641
       ELSE                                                             AATK0642
         CA = RME(L,L,K)**2                                             AATK0643
      END IF                                                            AATK0644
      END                                                               AATK0645
*                                                                       AATK0646
*     ----------------------------------------------------------------- AATK0647
*                 C B                                                   AATK0648
*     ----------------------------------------------------------------- AATK0649
*                                                                       AATK0650
*                                                                       AATK0651
      DOUBLE PRECISION FUNCTION CB(L,LP,K)                              AATK0652
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0653
      COMMON /EAV/CCA(10),CCB(35)                                       AATK0654
      INTEGER ICBPTR(0:4)                                               AATK0655
      DATA    ICBPTR/1,6,14,23,31/                                      AATK0656
*                                                                       AATK0657
             IF (L .LE. LP) THEN                                        AATK0658
                 L1 = L                                                 AATK0659
                 L2 = LP                                                AATK0660
              ELSE                                                      AATK0661
                 L1 = LP                                                AATK0662
                 L2 = L                                                 AATK0663
             END IF                                                     AATK0664
             IF ( L2 .LE. 4) THEN                                       AATK0665
                CB = CCB(ICBPTR(L1)+(K+L1-L2)/2+(L1+1)*(L2-L1))         AATK0666
               ELSE                                                     AATK0667
                CB = RME(L,LP,K)**2/(2*(2*L+1)*(2*LP+1))                AATK0668
             END IF                                                     AATK0669
      END                                                               AATK0670
*                                                                       AATK0671
*     ------------------------------------------------------------------AATK0672
*               D A T A                                                 AATK0673
*     ------------------------------------------------------------------AATK0674
*                                                                       AATK0675
*       Data concerning the number of configurations (NCFG), the number AATK0676
*   and type of electrons in each  configuration,  as  well  as  data   AATK0677
*   associated with the energy expression are read and stored.          AATK0678
*                                                                       AATK0679
      SUBROUTINE DATA                                                   AATK0680
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK0681
      PARAMETER(NOD=220,NWFD=20)                                        AATK0682
      CHARACTER CONFIG*50,ATOM*6,TERM*6,ANS*1,STRING*50                 AATK0683
      CHARACTER*3 EL,EL1,EL2,EL3,EL4,EL5,EL6,ELCSD(18),ELI(5)           AATK0684
      LOGICAL FAIL,OMIT,REL,ALL,TRACE,FIRST,STRONG,DONE,ORDERD          AATK0685
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK0686
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK0687
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK0688
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK0689
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK0690
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK0691
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK0692
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK0693
      COMMON ZZ(NWFD),IND(NWFD)                                         AATK0694
      INTEGER OUF                                                       AATK0695
      COMMON /INOUT/ IUF,OUF                                            AATK0696
      CHARACTER*1 ASTER,W                                               AATK0697
      DATA ASTER/'*'/                                                   AATK0698
*                                                                       AATK0699
    1 FORMAT(18(1X,A3))                                                 AATK0700
    7 FORMAT(A3,F6.0,I3,I3,F3.1)                                        AATK0701
*                                                                       AATK0702
*  *****  READ 'ATOM' CARD                                              AATK0703
*                                                                       AATK0704
5     PRINT '(A/A)', ' Enter ATOM,TERM,Z',                              AATK0705
     :   ' Examples: O,3P,8. or Oxygen,AV,8.'                           AATK0706
      READ(5,'(A50)') STRING                                            AATK0707
      I = INDEX(STRING,',')                                             AATK0708
      IF ( I .EQ. 0) THEN                                               AATK0709
          PRINT *,' ATOM, TERM, and Z must be separated by commas '     AATK0710
          GO TO 5                                                       AATK0711
      END IF                                                            AATK0712
      ATOM = STRING(1:I-1)                                              AATK0713
      J = INDEX(STRING(I+1:),',')                                       AATK0714
      IF ( J .EQ. 0) THEN                                               AATK0715
          PRINT *,' ATOM, TERM, and Z must be separated by commas '     AATK0716
          GO TO 5                                                       AATK0717
      END IF                                                            AATK0718
      TERM = STRING(I+1:I+J-1)                                          AATK0719
      READ(STRING(I+J+1:), '(F3.0)') Z                                  AATK0720
*                                                                       AATK0721
*  *****  INPUT COMMON CLOSED SHELLS                                    AATK0722
*                                                                       AATK0723
   2  PRINT *                                                           AATK0724
      PRINT *,' List the CLOSED shells in the fields indicated ',       AATK0725
     :        '(blank line if none)'                                    AATK0726
      PRINT *,' ... ... ... ... ... ... ... ... etc.'                   AATK0727
      READ(5,1) (ELCSD(I),I=1,18)                                       AATK0728
*                                                                       AATK0729
*  *****  INPUT THE CONFIGURATION                                       AATK0730
*                                                                       AATK0731
      PRINT '(/A,A/A)',' Enter electrons outside CLOSED shells ',       AATK0732
     : '(blank line if none)',' Example: 2s(1)2p(3)'                    AATK0733
      READ(5,'(A)')  STRING                                             AATK0734
      CALL REFORM(STRING, CONFIG)                                       AATK0735
*                                                                       AATK0736
*      Determine the number of closed shells                            AATK0737
*                                                                       AATK0738
      I = 0                                                             AATK0739
      SS = D0                                                           AATK0740
   12 IF (ELCSD(I+1) .NE. '   ') THEN                                   AATK0741
         I = I+1                                                        AATK0742
         EL(I) = ELCSD(I)                                               AATK0743
         J = 3                                                          AATK0744
         IF (EL(I)(1:1) .NE. ' ') J = 2                                 AATK0745
         L(I) = LVAL(EL(I)(J:J))                                        AATK0746
         N(I) = ICHAR(EL(I)(J-1:J-1)) - ICHAR('1') + 1                  AATK0747
         IFULL = 2*(2*L(I)+1)                                           AATK0748
         SUM(I) = IFULL                                                 AATK0749
         S(I) = SS + IFULL/2                                            AATK0750
         SS = SS + IFULL                                                AATK0751
         METH(I) = 1                                                    AATK0752
         ACC(I) = D0                                                    AATK0753
         IND(I) = 0                                                     AATK0754
         IF (IUF .NE. 0)  IND(I) = -1                                   AATK0755
         IF( I .LT. 18) GO TO 12                                        AATK0756
         STOP ' TOO MANY CLOSED SHELLS: MAX = 18'                       AATK0757
      END IF                                                            AATK0758
      NCLOSD = I                                                        AATK0759
*                                                                       AATK0760
*  *****  DETERMINE THE OTHER ELECTRONS                                 AATK0761
*                                                                       AATK0762
      MAXORB = NCLOSD                                                   AATK0763
      STRING = CONFIG                                                   AATK0764
      J = 2                                                             AATK0765
      I = 0                                                             AATK0766
 16   IF (STRING(J:J+2) .NE. '   ' ) THEN                               AATK0767
*                                                                       AATK0768
*  --------- An electron has been found; is it a new one?               AATK0769
*                                                                       AATK0770
         I = I+1                                                        AATK0771
         IF (I .GT. (5)) STOP ' TOO MANY SHELLS: MAX= (5)'              AATK0772
         EL1 = STRING(J:J+2)                                            AATK0773
         K = NCLOSD + 1                                                 AATK0774
 17      IF (K .LE. MAXORB) THEN                                        AATK0775
            IF ( EL(K) .NE. EL1 ) THEN                                  AATK0776
               K = K+1                                                  AATK0777
               IF (K .GT. (NWFD)) THEN                                  AATK0778
                  PRINT '(A,I4)',' TOO MANY ELECTRONS: MAX =',NWFD      AATK0779
                  GO TO 2                                               AATK0780
               ELSE                                                     AATK0781
                  GO TO 17                                              AATK0782
               END IF                                                   AATK0783
            END IF                                                      AATK0784
         ELSE                                                           AATK0785
*                                                                       AATK0786
*  ------------  A new electron has been found; add it to the list      AATK0787
*                                                                       AATK0788
            MAXORB = K                                                  AATK0789
            EL(MAXORB) = EL1                                            AATK0790
            READ(STRING(J+4:J+7),'(F4.0)') SUM(K)                       AATK0791
         END IF                                                         AATK0792
         J = J+10                                                       AATK0793
         IF (J .LT. (50)) GO TO 16                                      AATK0794
      END IF                                                            AATK0795
*                                                                       AATK0796
*  -----  The list of electrons has been determined                     AATK0797
*                                                                       AATK0798
      PRINT 19, MAXORB,(EL(J),J=1,MAXORB)                               AATK0799
   19 FORMAT(/' There are ',I3,' orbitals as follows:'/(1X,18(1X,A3)))  AATK0800
      NWF = MAXORB                                                      AATK0801
      IF (NIT .LT. 0) NIT=NWF                                           AATK0802
21    PRINT '(/A,A)', ' Orbitals to be varied: ',                       AATK0803
     :  'ALL/NONE/=i (last i)/comma delimited list/H'                   AATK0804
      READ '(A)', STRING                                                AATK0805
      IF (STRING(1:1) .EQ. 'h' .OR. STRING(1:1) .EQ. 'H') THEN          AATK0806
       CALL HELP(1)                                                     AATK0807
       GO TO 21                                                         AATK0808
      ELSE IF (STRING(1:3) .EQ. 'ALL' .OR. STRING(1:3) .EQ. 'all') THEN AATK0809
         NIT = NWF                                                      AATK0810
      ELSE IF (STRING(1:4).EQ.'NONE' .OR. STRING(1:4).EQ.'none') THEN   AATK0811
         NIT = 0                                                        AATK0812
      ELSE IF (INDEX(STRING,'=') .NE. 0) THEN                           AATK0813
         J = INDEX(STRING,'=')                                          AATK0814
         READ(STRING(J+1:),*) NIT                                       AATK0815
      ELSE                                                              AATK0816
         NIT = 0                                                        AATK0817
         J = 1                                                          AATK0818
22       NEXT = INDEX(STRING(J:),',')                                   AATK0819
*                                                                       AATK0820
*        ***  Search for last electron label which need not be followed AATK0821
*             by a comma                                                AATK0822
*                                                                       AATK0823
         IF (NEXT .EQ. 0 .AND. STRING(J:J+2) .NE. '   ')                AATK0824
     :       NEXT = INDEX(STRING(J+1:),' ') + 1                         AATK0825
         IF (NEXT .GE. 1) THEN                                          AATK0826
            IF (NEXT .EQ. 4) THEN                                       AATK0827
               EL1 = STRING(J:J+2)                                      AATK0828
            ELSE IF (NEXT .EQ. 3) THEN                                  AATK0829
               EL1 = ' '//STRING(J:J+1)                                 AATK0830
            ELSE                                                        AATK0831
               PRINT *, 'Electron labels must be separated by commas;'  AATK0832
               PRINT *, ' each label must contain 2 or 3 characters'    AATK0833
               GO TO 21                                                 AATK0834
            END IF                                                      AATK0835
            CALL REORD(EL,EL1,NWF,IERR)                                 AATK0836
            IF (IERR .EQ. 0) THEN                                       AATK0837
               NIT = NIT + 1                                            AATK0838
               J = J + NEXT                                             AATK0839
               IF (J .LT. 72) GO TO 22                                  AATK0840
            ELSE                                                        AATK0841
               PRINT *, ' Case must match as well as position of',      AATK0842
     :                  ' imbedded blanks'                              AATK0843
               PRINT *,' For 3rd character of label to be blank',       AATK0844
     :                 ' follow blank with comma'                       AATK0845
                                                                        AATK0846
               GO TO 21                                                 AATK0847
            END IF                                                      AATK0848
         END IF                                                         AATK0849
      END IF                                                            AATK0850
*                                                                       AATK0851
      IB = NWF - NIT + 1                                                AATK0852
      IF (NIT .NE. 0) THEN                                              AATK0853
23       PRINT '(/A)', ' Default electron parameters ? (Y/N/H) '        AATK0854
         READ '(A)', ANS                                                AATK0855
         IF ( ANS .EQ. 'H' .OR. ANS .EQ. 'h' ) THEN                     AATK0856
            CALL HELP(2)                                                AATK0857
            GO TO 23                                                    AATK0858
         END IF                                                         AATK0859
      ELSE                                                              AATK0860
         ANS = 'Y'                                                      AATK0861
      END IF                                                            AATK0862
      IF ( ANS .NE. 'Y' .AND. ANS .NE. 'y') PRINT '(A,A)',              AATK0863
     :   ' S, IND, METH, ACC for non-closed Shell electrons: '          AATK0864
      DO 20 I = NCLOSD+1,NWF                                            AATK0865
         IF ( ANS .EQ. 'Y' .OR. ANS .EQ. 'y') THEN                      AATK0866
            S(I) = SS + (SUM(I)-D1)/D2                                  AATK0867
            SS = SS + SUM(I)                                            AATK0868
            METH(I) = 1                                                 AATK0869
            ACC(I) = D0                                                 AATK0870
            IND(I) = 0                                                  AATK0871
            IF (IUF .NE. 0)  IND(I) = -1                                AATK0872
         ELSE                                                           AATK0873
            PRINT '(A,A)' , EL(I),':  '                                 AATK0874
            READ(5,*) S(I),IND(I),METH(I),ACC(I)                        AATK0875
         END IF                                                         AATK0876
         J = 2                                                          AATK0877
         IF (EL(I)(1:1) .EQ. ' ') J = 3                                 AATK0878
         L(I) = LVAL(EL(I)(J:J))                                        AATK0879
         N(I) = ICHAR(EL(I)(J-1:J-1)) - ICHAR('1') + 1                  AATK0880
         IF (IND(I) .NE. 1) THEN                                        AATK0881
            EK(I) = D0                                                  AATK0882
            AZ(I) =  D0                                                 AATK0883
         END IF                                                         AATK0884
 20   CONTINUE                                                          AATK0885
*                                                                       AATK0886
*  *****  DEFINE ALL ORBITALS IN THE CONFIGURATION TO BE ORTHOGONAL     AATK0887
*                                                                       AATK0888
       DO 34 I = 1,NWF                                                  AATK0889
         E(I,I) = D0                                                    AATK0890
         DO 33 J = 1,I-1                                                AATK0891
            E(I,J) = D0                                                 AATK0892
            IF (L(I) .EQ. L(J)) E(I,J) = 1.D-5                          AATK0893
            E(J,I) = E(I,J)                                             AATK0894
   33       CONTINUE                                                    AATK0895
   34 CONTINUE                                                          AATK0896
      IB = NWF - NIT + 1                                                AATK0897
      NO = NOD                                                          AATK0898
      ND = NO - 2                                                       AATK0899
      STRONG = .FALSE.                                                  AATK0900
      WRITE (3,62) ATOM,TERM,Z,(EL(I),INT(SUM(I)),I=1,NCLOSD)           AATK0901
62    FORMAT(1H1///9X,33HHARTREE-FOCK WAVE FUNCTIONS FOR  ,2A6,4H Z =,  AATK0902
     : F5.1//14X,'Core =',5(1X,A3,'(',I4,')')/(20X,5(1X,A3,'(',I4,')')))AATK0903
      WRITE (3,'(5X,A15,A50)')  'Configuration =',CONFIG                AATK0904
68    CONTINUE                                                          AATK0905
      WRITE (3,71)                                                      AATK0906
71    FORMAT(//9X,10HINPUT DATA/9X,10H----- ----//13X,13HWAVE FUNCTION, AATK0907
     :   11H  PROCEDURE/17X,22HNL  SIGMA METH ACC OPT///)               AATK0908
      DO 79 I = 1,NWF                                                   AATK0909
         WRITE (3,78) I,EL(I),N(I),L(I),S(I),METH(I),ACC(I),IND(I)      AATK0910
78       FORMAT(I8, 2X,A3,2I3,F7.1,I4,F4.1,I4)                          AATK0911
79    CONTINUE                                                          AATK0912
      OMIT = .NOT. STRONG                                               AATK0913
*                                                                       AATK0914
      CALL ARRAY                                                        AATK0915
      CALL ENEXPR(TERM, DONE)                                           AATK0916
      IF (.NOT. DONE) THEN                                              AATK0917
*                                                                       AATK0918
*  ---  Case needs additional data                                      AATK0919
*                                                                       AATK0920
         PRINT 85                                                       AATK0921
85       FORMAT(/' The program could not derive the energy expression'/ AATK0922
     :           ' Select one of the following options and enter:'/     AATK0923
     :           '    1  Re-enter the term and configuration'/          AATK0924
     :           '    2  Enter the deviations from Eav as input'/       AATK0925
     :           '    3  STOP'/)                                        AATK0926
         READ *, ISELEC                                                 AATK0927
         GO TO (5,86,99) ISELEC                                         AATK0928
86       PRINT 83                                                       AATK0929
83       FORMAT(/' Input data for deviations from the average energy'/  AATK0930
     :   ' First FK integrals, then GK integrals in indicated format'/  AATK0931
     :   '  cc.ccccccccccFkk(el1,el2)  - terminate each list with an *',AATK0932
     :   ' in the F column')                                            AATK0933
         FIRST = .TRUE.                                                 AATK0934
*                                                                       AATK0935
*  *****  READ 'FK' AND 'GK' CARDS, OMITTING THE HEADER IF A FILE       AATK0936
*                                                                       AATK0937
82       READ (5,84) CFG,W,KFG,EL1,EL2                                  AATK0938
84       FORMAT(F14.8,A1,I2,1X,A3,1X,A3)                                AATK0939
         IF ( W .NE. ASTER ) THEN                                       AATK0940
            CALL EPTR(EL,EL1, IFG, *99)                                 AATK0941
            CALL EPTR(EL,EL2, JFG, *99)                                 AATK0942
            CALL ADD(CFG,KFG,IFG,JFG,FIRST)                             AATK0943
            CALL ADD(CFG,KFG,JFG,IFG,FIRST)                             AATK0944
            GO TO 82                                                    AATK0945
         ELSE IF (FIRST) THEN                                           AATK0946
            FIRST = .FALSE.                                             AATK0947
            GO TO 82                                                    AATK0948
         END IF                                                         AATK0949
      END IF                                                            AATK0950
*                                                                       AATK0951
*  *****  COMPUTE THE INITIAL ARRAY AND INITIAL RADIAL FUNCTIONS        AATK0952
*                                                                       AATK0953
      CALL WAVEFN                                                       AATK0954
*                                                                       AATK0955
*      ... Define an order for the functions to be iterated             AATK0956
*                                                                       AATK0957
      DO 90 JP = 1,NWF                                                  AATK0958
         IORD(JP) = JP                                                  AATK0959
90    CONTINUE                                                          AATK0960
91    ORDERD = .TRUE.                                                   AATK0961
      DO 92 JP = IB,NWF-1                                               AATK0962
         N1 = N(IORD(JP))                                               AATK0963
         L1 = L(IORD(JP))                                               AATK0964
         N2 = N(IORD(JP+1))                                             AATK0965
         L2 = L(IORD(JP+1))                                             AATK0966
         IF (N1.GT.N2 .OR. (N1.EQ.N2 .AND. L1.GT.L2)) THEN              AATK0967
            ITEMP = IORD(JP)                                            AATK0968
            IORD(JP) = IORD(JP+1)                                       AATK0969
            IORD(JP+1) = ITEMP                                          AATK0970
            ORDERD = .FALSE.                                            AATK0971
         END IF                                                         AATK0972
92    CONTINUE                                                          AATK0973
      IF (.NOT. ORDERD) GO TO 91                                        AATK0974
      RETURN                                                            AATK0975
99    STOP                                                              AATK0976
      END                                                               AATK0977
*                                                                       AATK0978
*     ------------------------------------------------------------------AATK0979
*                       D E                                             AATK0980
*     ------------------------------------------------------------------AATK0981
*                                                                       AATK0982
*       This routine controls the solution of the differenttial equationAATK0983
*   for the radial function P  .  One of three methods is selected -    AATK0984
*                            I1                                         AATK0985
*   M1, M2, or M3 -  for solving the equations,  the  initial  choice   AATK0986
*   being determined by an input paramter, METH(I), except when no      AATK0987
*   exchange is present, in which case M2 is selected. (For further     AATK0988
*   information see Sec. 7-4)                                           AATK0989
*                                                                       AATK0990
*        Value of METH(I)     Method                                    AATK0991
*        ---------------      ------                                    AATK0992
*        < or =1            M1 with search for an acceptable solution   AATK0993
*             =2            M2 with search for an acceptable solution   AATK0994
*             =3            M3 without any checking                     AATK0995
*                                                                       AATK0996
*   If M1 fails to find an acceptable solution, the radial  functions   AATK0997
*   are  orthogonalized,  off-diagonal  energy parameters recomputed,   AATK0998
*   and the method tried again.   Should it continue to fail, METH(I)   AATK0999
*   is set to 2.                                                        AATK1000
*                                                                       AATK1001
*                                                                       AATK1002
      SUBROUTINE DE(I1)                                                 AATK1003
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1004
      PARAMETER(NOD=220,NWFD=20)                                        AATK1005
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK1006
      LOGICAL FAIL,OMIT,REL,ALL,TRACE,CHANGE                            AATK1007
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK1008
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK1009
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1010
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1011
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1012
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1013
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK1014
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK1015
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK1016
      COMMON P2(NOD),HQ(NOD),XX(NOD),V,B4,CN,C,XY,XP,                   AATK1017
     :     AZZ,PP,FN,EM,FM,EU,FU,DELTAE,M,NODE,MK,KK,NJ                 AATK1018
      CHARACTER*3 ASTER(3)                                              AATK1019
      DATA ASTER(1),ASTER(2),ASTER(3)/'  ','* ','**'/                   AATK1020
*                                                                       AATK1021
      I = I1                                                            AATK1022
      ED2 = E(I,I)                                                      AATK1023
      KK= MAX0(1,METH(I))                                               AATK1024
      IF (NWF .EQ. 1) KK = 2                                            AATK1025
      NODE = N(I) - L(I) - 1                                            AATK1026
*                                                                       AATK1027
*  *****  CALL METHD1 TO SOLVE THE DIFFERENTIAL EQUATION                AATK1028
*                                                                       AATK1029
      CALL METHD1(I)                                                    AATK1030
      IF ( FAIL ) GO TO 25                                              AATK1031
*                                                                       AATK1032
12    PN = DSQRT(QUAD(I,M,PDE,PDE))                                     AATK1033
      DO 9 J = 1,M                                                      AATK1034
9     PDE(J) = PDE(J)/PN                                                AATK1035
      AZZ = AZZ/PN                                                      AATK1036
*                                                                       AATK1037
*  *****  CHECK IF DIFFERENT METHOD SHOULD BE USED                      AATK1038
*                                                                       AATK1039
      IF ( KK .EQ. 1 ) THEN                                             AATK1040
         IF (DABS(D1 -ED2/E(I,I)) .LT. 0.005D0  .AND.                   AATK1041
     :       DMAX1(DABS(D1 - PN), DABS(D1/PN - D1)) .GT. 0.20D0 ) THEN  AATK1042
            METH(I) = 2                                                 AATK1043
            KK = 2                                                      AATK1044
            GO TO 25                                                    AATK1045
         END IF                                                         AATK1046
      ELSE                                                              AATK1047
         IF (DABS(D1 - ED2/E(I,I)) .LT. 0.0001D0 .AND.                  AATK1048
     :       IC .GT. 1) IC = IC -1                                      AATK1049
      END IF                                                            AATK1050
*                                                                       AATK1051
*  *****  SET THE ACCELERATING PARAMETER                                AATK1052
*                                                                       AATK1053
13    IF (IPR .NE. I) THEN                                              AATK1054
         ACC(I) = .75*ACC(I)                                            AATK1055
      ELSE                                                              AATK1056
         ED2 = ED2 - E(I,I)                                             AATK1057
         IF (ED1*ED2 .GT. D0 ) THEN                                     AATK1058
            ACC(I) = .75*ACC(I)                                         AATK1059
         ELSE                                                           AATK1060
            ACC(I) = (D1 + D3*ACC(I))/D4                                AATK1061
         END IF                                                         AATK1062
      END IF                                                            AATK1063
33    C = ACC(I)                                                        AATK1064
      CD = D1 - C                                                       AATK1065
*                                                                       AATK1066
*   *****  IMPROVE THE ESTIMATES                                        AATK1067
*                                                                       AATK1068
      MAX(I) = M                                                        AATK1069
      DP     = D0                                                       AATK1070
      DO 21 J = 1,M                                                     AATK1071
      DIFF = P(J,I)-PDE(J)                                              AATK1072
      DP     = DMAX1(DP    ,DABS(DIFF)*R2(J))                           AATK1073
21    P(J,I) = PDE(J) + C*DIFF                                          AATK1074
      IF (M .EQ. NO) GO TO 26                                           AATK1075
      M = M + 1                                                         AATK1076
      DO 24 J = M,NO                                                    AATK1077
24    P(J,I) = D0                                                       AATK1078
      AZ(I) = CD*AZZ + C*AZ(I)                                          AATK1079
      AZZ = AZ(I)                                                       AATK1080
*                                                                       AATK1081
*  *****  CHECK THE ORTHOGONALIZATION                                   AATK1082
*                                                                       AATK1083
26    NN = NWF                                                          AATK1084
      IF (OMIT) NN = IB - 1                                             AATK1085
      IJ = 0                                                            AATK1086
      DPW = DP/DSQRT(SUM(I))                                            AATK1087
      M = MAX(I)                                                        AATK1088
      CHANGE = .FALSE.                                                  AATK1089
      DO 60 J = 1,NN                                                    AATK1090
         IF (E(I,J) .NE. D0 .AND. I .NE. J ) THEN                       AATK1091
          IF (DPM(J) .LT. DSQRT(SUM(J))*DPW .OR. J .LT. IB ) THEN       AATK1092
*                                                                       AATK1093
*        ORTHOGONALITY CONDITION APPLIES                                AATK1094
*                                                                       AATK1095
            C = QUADR(I,J,0)                                            AATK1096
            WRITE(6,63) EL(J),EL(I),C                                   AATK1097
63          FORMAT(6X,'<',A3,'|',A3,'>=',1PD8.1)                        AATK1098
            M = MAX0(M,MAX(J))                                          AATK1099
            DO 64 JJ = 1,M                                              AATK1100
               P(JJ,I) = P(JJ,I) - C*P(JJ,J)                            AATK1101
64          CONTINUE                                                    AATK1102
            AZZ = AZZ - C*AZ(J)                                         AATK1103
          CHANGE = .TRUE.                                               AATK1104
          END IF                                                        AATK1105
       END IF                                                           AATK1106
60    CONTINUE                                                          AATK1107
      IF (CHANGE .OR. C.NE.D0) THEN                                     AATK1108
         PNN = DSQRT(QUADR(I,I,0))                                      AATK1109
         DO 66 J = 1,M                                                  AATK1110
            P(J,I) = P(J,I)/PNN                                         AATK1111
66       CONTINUE                                                       AATK1112
         AZZ = AZZ/PNN                                                  AATK1113
      END IF                                                            AATK1114
      M = NO                                                            AATK1115
67    IF (DABS(P(M,I)) .LT. 1.D-15) THEN                                AATK1116
         P(M,I) = D0                                                    AATK1117
         M = M-1                                                        AATK1118
         GO TO 67                                                       AATK1119
      END IF                                                            AATK1120
      MAX(I) = M                                                        AATK1121
      IF (AZZ .GT. D0) AZ(I) = DMAX1(AZZ,D5*AZ(I))                      AATK1122
      WRITE (6,17) EL(I),E(I,I),AZ(I),PN,ASTER(KK),DP                   AATK1123
17    FORMAT(20X,A3,2F15.7,F12.7, A2,1PD10.2)                           AATK1124
      DPM(I) = DP                                                       AATK1125
      IF (IPR .EQ. I1) THEN                                             AATK1126
         ED1 = ED2                                                      AATK1127
      ELSE                                                              AATK1128
         ED1 = ED2 - E(I1,I1)                                           AATK1129
      END IF                                                            AATK1130
      IPR = I1                                                          AATK1131
      RETURN                                                            AATK1132
*                                                                       AATK1133
*  *****  IF METHD1 FAILED TO FIND AN ACCEPTABLE SOLUTION, ORTHOGONALIZEAATK1134
*  *****  THE ESTIMATES AND TRY AGAIN                                   AATK1135
*                                                                       AATK1136
25    IF (I .EQ. IB) GO TO 27                                           AATK1137
      CALL ORTHOG                                                       AATK1138
      CALL GRANGE                                                       AATK1139
27    CALL METHD1(I)                                                    AATK1140
      IF ( FAIL ) THEN                                                  AATK1141
*                                                                       AATK1142
*  *****  ERROR RETURN FROM SECOND TRY.  IF M1 WAS USED,SWITCH TO       AATK1143
*         M2 AND TRY ONCE MORE.                                         AATK1144
*                                                                       AATK1145
         IF ( KK .EQ. 2) RETURN                                         AATK1146
         KK = 2                                                         AATK1147
         GO TO 27                                                       AATK1148
      ELSE                                                              AATK1149
         GO TO 12                                                       AATK1150
      END IF                                                            AATK1151
      END                                                               AATK1152
*                                                                       AATK1153
*     ------------------------------------------------------------------AATK1154
*                       D E V                                           AATK1155
*     ------------------------------------------------------------------AATK1156
*                                                                       AATK1157
*     Add the deviations to the average energy for a partially filled   AATK1158
*       p- or d- shell                                                  AATK1159
*                                                                       AATK1160
      SUBROUTINE DEV(IEL, L, Q, I, DONE)                                AATK1161
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1162
                                                                        AATK1163
      LOGICAL DONE                                                      AATK1164
      INTEGER F2PP(6), F2DD(45), F4DD(45)                               AATK1165
      DATA    F2PP/-3,3,12,-9,0,6/                                      AATK1166
      DATA    F2DD/-58,77,50,-13,140,                                   AATK1167
*             ... d3 coefficients                                       AATK1168
     :       -93,42,-12,-57,123,105,69,-12,                             AATK1169
*             ... d4 coefficients                                       AATK1170
     :        -105,-69,-24,66,12,39,21,57,                              AATK1171
     :        -51,30,48,84,219,111,210,138,                             AATK1172
*             ... d5 coefficients                                       AATK1173
     :        -175,-85,23,-22,-112,-76,-58,167,                         AATK1174
     :        23,-85,59,140,104,86,320,113/                             AATK1175
      DATA    F4DD/5,-70,15,50,140,                                     AATK1176
*             ... d3 coefficients                                       AATK1177
     :        -30,-105,30,55,-45,105,-15,30,                            AATK1178
*             ... d4 coefficients                                       AATK1179
     :        -105,15,-10,45,-30,-45,70,-55,                            AATK1180
     :        75,135,20, 0,30,-15,210,-30,                              AATK1181
*             ... d5 coefficients                                       AATK1182
     :        -175,-50,-40,-85,35,50,110,-15,                           AATK1183
     :        -5,125,-25,140,20,-40,-100,-55/                           AATK1184
                                                                        AATK1185
      DONE = .TRUE.                                                     AATK1186
      N = Q                                                             AATK1187
      IF (N .GT. 2*L+1) N = 4*L+2 - N                                   AATK1188
      IF (N .GT. 1) THEN                                                AATK1189
         IF (L .EQ. 1) THEN                                             AATK1190
            CALL ADD(2*F2PP(I)/25.D0,2,IEL,IEL,.TRUE.)                  AATK1191
         ELSE IF (L .EQ. 2) THEN                                        AATK1192
            I = I-6                                                     AATK1193
            CALL ADD(2*F2DD(I)/441.D0,2,IEL,IEL,.TRUE.)                 AATK1194
            CALL ADD(2*F4DD(I)/441.D0,4,IEL,IEL,.TRUE.)                 AATK1195
         ELSE                                                           AATK1196
            DONE = .FALSE.                                              AATK1197
         END IF                                                         AATK1198
      END IF                                                            AATK1199
      RETURN                                                            AATK1200
      END                                                               AATK1201
*                                                                       AATK1202
*     ------------------------------------------------------------------AATK1203
*                              D Y K                                    AATK1204
*     ------------------------------------------------------------------AATK1205
*                                                                       AATK1206
*       Stores in YK the values of the integral of                      AATK1207
*              k                                                        AATK1208
*       P (s/r) (dP /ds - P /s) integrated over the interval (0,r)      AATK1209
*        i         j       j                                            AATK1210
*                                                                       AATK1211
*   which enter into the spin-orbit calculation.                        AATK1212
*                                                                       AATK1213
*                                                                       AATK1214
      SUBROUTINE DYK(I,J,K)                                             AATK1215
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1216
      PARAMETER(NOD=220,NWFD=20)                                        AATK1217
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1218
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1219
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1220
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1221
      DEN = L(I)+ L(J)+ 2 + K                                           AATK1222
      FACT = L(J)                                                       AATK1223
      DO 1 JJ =1,2                                                      AATK1224
1     YK(JJ) = FACT*P(JJ,I)*P(JJ,J)*R(JJ)/DEN                           AATK1225
      A = EH**K                                                         AATK1226
      AA = A*A                                                          AATK1227
      A = D4*A                                                          AATK1228
      F1 = FACT*P(1,I)*P(1,J)*R(1)                                      AATK1229
      F2 = FACT*P(2,I)*P(2,J)*R(2)                                      AATK1230
      DO 8 M =3,ND                                                      AATK1231
         F3 = (-P(M+2,J) + D8*(P(M+1,J)-P(M-1,J)) + P(M-2,J))/(D6*H)    AATK1232
         F3 = D5*P(M,I)*(F3 - P(M,J))*R(M)                              AATK1233
         YK(M) = YK(M-2)*AA + H3*(F3+ A*F2 + AA*F1)                     AATK1234
         F1 = F2                                                        AATK1235
         F2 = F3                                                        AATK1236
8     CONTINUE                                                          AATK1237
      A = A*(EH)**3                                                     AATK1238
      AA = A*A/D16                                                      AATK1239
      C = 2*K+3                                                         AATK1240
      HH = C*H3                                                         AATK1241
      YK(NO)= YK(ND)                                                    AATK1242
      F1 = YK(NO)                                                       AATK1243
      F2 = F1                                                           AATK1244
      DO 9 MM = 3,NO                                                    AATK1245
         M = NO -MM+1                                                   AATK1246
         F3 =YK(M)                                                      AATK1247
         YK(M) = YK(M+2)*AA + HH*(F3 +A*F2 + AA*F1)                     AATK1248
         F1 = F2                                                        AATK1249
         F2 = F3                                                        AATK1250
9     CONTINUE                                                          AATK1251
      RETURN                                                            AATK1252
      END                                                               AATK1253
*                                                                       AATK1254
*     ------------------------------------------------------------------AATK1255
*                       E K I N                                         AATK1256
*     ------------------------------------------------------------------AATK1257
*                                                                       AATK1258
*       Returns the value of the integral of                            AATK1259
*                                                                       AATK1260
*         (2/r)P (Y P  + X )                                            AATK1261
*               j  i i    i                                             AATK1262
*                                                                       AATK1263
*   integrated with respect to r.                                       AATK1264
*                                                                       AATK1265
*                                                                       AATK1266
      DOUBLE PRECISION FUNCTION EKIN(I,II,REL)                          AATK1267
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1268
      PARAMETER(NOD=220,NWFD=20)                                        AATK1269
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1270
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1271
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1272
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1273
      LOGICAL REL                                                       AATK1274
      CALL XCH(I,2)                                                     AATK1275
      CALL POTL(I,REL)                                                  AATK1276
      DO 1 J=1,NO                                                       AATK1277
         YK(J) = YR(J)                                                  AATK1278
         YR(J) = P(J,II)                                                AATK1279
1     CONTINUE                                                          AATK1280
      EKIN = D2*QUADS(I,II,1) + QUAD(II,NO ,YR,X)                       AATK1281
      RETURN                                                            AATK1282
      END                                                               AATK1283
*                                                                       AATK1284
*     ------------------------------------------------------------------AATK1285
*                       E N E R G Y                                     AATK1286
*     ------------------------------------------------------------------AATK1287
*                                                                       AATK1288
*       Determines the position of the electron in the electron list    AATK1289
*                                                                       AATK1290
      SUBROUTINE ENERGY(ETOTAL)                                         AATK1291
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1292
      PARAMETER(NOD=220,NWFD=20)                                        AATK1293
      LOGICAL FAIL,OMIT,REL,ALL,TRACE                                   AATK1294
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK1295
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK1296
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK1297
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1298
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1299
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK1300
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK1301
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1302
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1303
*                                                                       AATK1304
*  *****  COMPUTE KINETIC ENERGY IF NECESSARY                           AATK1305
*                                                                       AATK1306
      DO 50 I = 1,NWF                                                   AATK1307
50    EK(I) = -D5*HL(EL,I,I,REL)                                        AATK1308
*                                                                       AATK1309
      ETOTAL = D0                                                       AATK1310
      DO 10 I = 1,NWF                                                   AATK1311
         ETOTAL = ETOTAL + SUM(I)*(EK(I))                               AATK1312
         DO 12 J = 1,I                                                  AATK1313
            DO 11 K = 0,2*MIN0(L(I),L(J)),2                             AATK1314
               C = A(I,J,K)*SUM(I)                                      AATK1315
         IF (I .EQ. J) C = C/D2                                         AATK1316
               IF (ABS(C).NE.D0) ETOTAL = ETOTAL + C*FK(I,J,K,REL)      AATK1317
 11         CONTINUE                                                    AATK1318
 12      CONTINUE                                                       AATK1319
         DO 15 J = 1,I-1                                                AATK1320
            DO 14 K = ABS(L(I)-L(J)),L(I)+L(J),2                        AATK1321
         C = B(I,J,K)*SUM(I)                                            AATK1322
         IF (ABS(C).NE.D0) ETOTAL=ETOTAL+C*GK(I,J,K,REL)                AATK1323
 14         CONTINUE                                                    AATK1324
 15      CONTINUE                                                       AATK1325
 10     CONTINUE                                                        AATK1326
      END                                                               AATK1327
*                                                                       AATK1328
*     ------------------------------------------------------------------AATK1329
*                       E N E X P R                                     AATK1330
*     ------------------------------------------------------------------AATK1331
*                                                                       AATK1332
*     Determine the deviations to the average energy for the following: AATK1333
*        i) an open p- or d-shell                                       AATK1334
*       ii) a single electron or hole, any l                            AATK1335
*      iii) an s-electron and a single electron, any l                  AATK1336
*       iv) an s-electron and an open p- or d-shell                     AATK1337
*        v) an open p-shell and a single electron, any l                AATK1338
*                                                                       AATK1339
      SUBROUTINE ENEXPR(TERM, DONE)                                     AATK1340
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1341
      PARAMETER(NOD=220,NWFD=20)                                        AATK1342
      CHARACTER TERM*6,SL*2,SENOR*1,EL1*3,EL2*3,PSL*2,SLM*2,SLP*2       AATK1343
      LOGICAL DONE                                                      AATK1344
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1345
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1346
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK1347
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK1348
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1349
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1350
      INTEGER SUMTAB(5),PARTAB(11),PTRTAB(11),LTAB(54),                 AATK1351
     :   NOS(2),PLVAL(11),PACVAL,SP,PS1,PS2                             AATK1352
*                                                                       AATK1353
*     ... FINT, GINT1, and GINT2 are coefficients of polynomials        AATK1354
*         in l, tabulated by Slater,                                    AATK1355
*                                                                       AATK1356
*                                                                       AATK1357
      INTEGER FINT(3,54),GINT1(3,54),GINT2(3,54)                        AATK1358
      CHARACTER*1 PARCH(11)                                             AATK1359
*                                                                       AATK1360
*     ... coefficients of F2 integrals for p(n)l(1) configurations      AATK1361
*                                                                       AATK1362
      DATA FINT/2,-1,0,-4,-4,3,2,5,3,2,-1,0,-4,-4,3,2,5,3,              AATK1363
     :   -2,1,0,4,4,-3,-2,-5,-3,-2,1,0,4,4,-3,-2,-5,-3,                 AATK1364
     :   4,-2,0,-2,-11,6,-4,-4,15,-2,7,15,4,10,6,0,0,0,                 AATK1365
     :   0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,         AATK1366
     :   0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,         AATK1367
     :   2,-1,0,-4,-4,3,2,5,3,2,-1,0,-4,-4,3,2,5,3,                     AATK1368
     :   -4,2,0,2,11,-6,4,4,-15,2,-7,-15,-4,-10,-6,0,0,0,               AATK1369
     :   -2,1,0,4,4,-3,-2,-5,-3,-2,1,0,4,4,-3,-2,-5,-3/                 AATK1370
*                                                                       AATK1371
*     ... coefficients of G(l-1) integrals                              AATK1372
*                                                                       AATK1373
      DATA GINT1/-10,5,0,2,11,-6,2,-1,-6,14,-7,0,2,-13,6,2,-1,6,        AATK1374
     :   -8,4,0,-8,4,0,4,10,0,10,-5,0,10,-5,0,4,-8,0,                   AATK1375
     :   -8,4,0,-2,13,-6,2,11,-12,4,4,-12,4,-2,-12,0,0,0,-6,3,0,10,-5,0,AATK1376
     :   -6,3,0,-6,3,0,-4,8,3,0,12,3,6,9,0,-6,3,0,6,21,12,12,12,-27,    AATK1377
     :   12,-6,27,6,-15,-12,-6,3,0,0,6,-3,0,0,-3,6,-3,0,0,-6,3,12,6,3,  AATK1378
     :   -4,2,0,-4,2,0,-4,2,0,-4,2,0,14,11,-9,14,-7,-9,-4,-2,0,-4,2,0,  AATK1379
     :   -2,7,3,2,11,3,8,8,0,0,0,0,-2,1,0,-2,1,0,-2,1,0,-2,1,0,-2,1,0,  AATK1380
     :   22,13,0/                                                       AATK1381
*                                                                       AATK1382
*     ... coefficients of G(l+1) integrals                              AATK1383
*                                                                       AATK1384
      DATA GINT2/2,5,-3,2,-7,-15,-10,-25,-15,2,5,9,2,17,21,14,35,21,    AATK1385
     :   4,-2,-6,-8,-20,-12,-8,-20,-12,4,16,12,10,25,15,10,25,15,       AATK1386
     :   4,10,0,4,4,-12,2,-7,-21,-2,-17,-21,-8,-20,-12,0,0,0,           AATK1387
     :   -6,-15,-9,10,25,15,6,3,-3,0,-12,-9,-4,-16,-9,-6,-15,-9,        AATK1388
     :   -6,-15,-9,6,27,9,12,30,-9,12,12,-27,6,-9,-27,-6,-15,-9,        AATK1389
     :   0,0,-3,0,-6,-9,-6,-15,-9,12,18,9,0,6,9,6,15,9,                 AATK1390
     :   -4,-10,-6,-4,-10,-6,-4,-10,-6,14,35,12,14,17,-6,-4,-10,-6,     AATK1391
     :   8,8,0,2,-7,-6,-2,-11,-6,-4,-10,-6,-4,-10,-6,0,0,0,             AATK1392
     :   -2,-5,-3,-2,-5,-3,-2,-5,-3,22,31,9,-2,-5,-3,-2,-5,-3/          AATK1393
*                                                                       AATK1394
*     ... Encoded term value -- S = LTAB/10                             AATK1395
*                         Lterm = L + (LTAB mod 10 - 5)                 AATK1396
*         Example:  LTAB = 36 with L = 2  is 3F                         AATK1397
*                                                                       AATK1398
      DATA LTAB/36,35,34,16,15,14,46,45,44,26,25,24,27,26,25,24,        AATK1399
     :   23,25,55,35,37,36,35,34,33,17,16,15,14,13,36,35,34,16,15,14,   AATK1400
     :   46,45,44,26,25,24,27,26,25,24,23,25,36,35,34,16,15,14/         AATK1401
      DATA SUMTAB/1,4,7,10,11/                                          AATK1402
      DATA PARTAB/2,3,1,1,4,2,2,3,1,1,2/                                AATK1403
      DATA PTRTAB/6,12,17,18,20,30,36,42,47,48,54/                      AATK1404
      DATA PLVAL/1,1,2,0,0,2,1,1,2,0,1/                                 AATK1405
      DATA PARCH/'P','P','D','S','S','D','P','P','D','S','P'/           AATK1406
*                                                                       AATK1407
      IP = 1                                                            AATK1408
 1    IF (TERM(IP:IP) .EQ. ' ') THEN                                    AATK1409
         IP = IP+1                                                      AATK1410
         GO TO 1                                                        AATK1411
      END IF                                                            AATK1412
      SL = TERM(IP:IP+1)                                                AATK1413
      SENOR = ' '                                                       AATK1414
      IF (IP.LE.4) SENOR = TERM(IP+2:IP+2)                              AATK1415
*                                                                       AATK1416
*   ---  convert lowercase L symbol to uppercase                        AATK1417
*                                                                       AATK1418
      IF (SL(2:2).GT.'a' .AND. SL(2:2).LT.'z')                          AATK1419
     :    SL(2:2) = CHAR(ICHAR(SL(2:2)) + ICHAR('A') - ICHAR('a'))      AATK1420
*                                                                       AATK1421
*  ---  determine if FK or GK data needs to be input                    AATK1422
*                                                                       AATK1423
      IL = 0                                                            AATK1424
      IS = 0                                                            AATK1425
      J = 1                                                             AATK1426
      DO 2 I = NCLOSD+1, NWF                                            AATK1427
         IF (SUM(I) .NE. 4*L(I)+2 .AND. SUM(I) .NE. 0.D0) THEN          AATK1428
            IF (J.GT.2) THEN                                            AATK1429
               IF (SL .NE. 'AV' .AND. SL .NE. 'aV') THEN                AATK1430
                  DONE=.FALSE.                                          AATK1431
               ELSE                                                     AATK1432
                  DONE = .TRUE.                                         AATK1433
               END IF                                                   AATK1434
               RETURN                                                   AATK1435
            ENDIF                                                       AATK1436
            NOS(J) = I                                                  AATK1437
            J = J + 1                                                   AATK1438
            IF (L(I) .EQ. 0 .AND. IS .EQ. 0) THEN                       AATK1439
               IS = IS + 1                                              AATK1440
               IIS = I                                                  AATK1441
            ELSE                                                        AATK1442
               IL = IL + 1                                              AATK1443
               IIL = I                                                  AATK1444
            END IF                                                      AATK1445
         END IF                                                         AATK1446
 2    CONTINUE                                                          AATK1447
      IF (SL .NE. 'AV' .AND. SL .NE. 'aV' .AND. IS+IL.NE.0) THEN        AATK1448
         DONE = .FALSE.                                                 AATK1449
         C = 0.D0                                                       AATK1450
         IF (IS+IL .LE. 2 .AND. IL .LE. 1) THEN                         AATK1451
            IF (IS .EQ. 0 .AND. IL .EQ. 1) THEN                         AATK1452
3              CALL LOOKTM(L(IIL),SL,SENOR,SUM(IIL),IP,NSL)             AATK1453
               IF (NSL .GT. 1) THEN                                     AATK1454
                  PRINT *,' Ambiguous term: enter seniority'            AATK1455
                  READ (*,'(A1)') SENOR                                 AATK1456
                  GO TO 3                                               AATK1457
               END IF                                                   AATK1458
               CALL DEV(IIL,L(IIL),SUM(IIL),IP,DONE)                    AATK1459
            ELSE IF (IS .EQ. 1 .AND. IL .EQ. 1) THEN                    AATK1460
               SLM = SL                                                 AATK1461
               SLP = SL                                                 AATK1462
               SLM(1:1) = CHAR(ICHAR(SLM(1:1)) - 1)                     AATK1463
               SLP(1:1) = CHAR(ICHAR(SLP(1:1)) + 1)                     AATK1464
               CALL LOOKTM(L(IIL),SLM,SENOR,SUM(IIL),IPM,NSLM)          AATK1465
               CALL LOOKTM(L(IIL),SLP,SENOR,SUM(IIL),IPP,NSLP)          AATK1466
               IF (NSLM+NSLP .EQ. 0) THEN                               AATK1467
                  DONE = .FALSE.                                        AATK1468
                  RETURN                                                AATK1469
               ELSE IF (NSLM .EQ. 1 .AND. NSLP .EQ. 0) THEN             AATK1470
                  SL = SLM                                              AATK1471
                  IP = IPM                                              AATK1472
               ELSE IF (NSLM .EQ. 0 .AND. NSLP .EQ. 1) THEN             AATK1473
                  SL = SLP                                              AATK1474
                  IP = IPP                                              AATK1475
               ELSE IF (NSLM .EQ. 1 .AND. NSLP .EQ. 1) THEN             AATK1476
4                 PRINT'(A,A3,A,A3)',' Ambiguous l**n term: enter',     AATK1477
     :                   SLM, ' or ',SLP                                AATK1478
                  READ(*,'(A2)') SL                                     AATK1479
                  IF (SL .EQ. SLM) THEN                                 AATK1480
                     IP = IPM                                           AATK1481
                  ELSE IF (SL .EQ. SLP) THEN                            AATK1482
                     IP = IPP                                           AATK1483
                  ELSE                                                  AATK1484
                     PRINT *, ' Term not allowed: re-enter'             AATK1485
                     GO TO 4                                            AATK1486
                  END IF                                                AATK1487
               ELSE                                                     AATK1488
5                 PRINT '(A,A)', ' Ambiguous l**n parent term:',        AATK1489
     :                   'Enter term and seniority'                     AATK1490
                  READ(*,'(A2,A1)') SL, SENOR                           AATK1491
                  IF (SENOR .EQ. ' ') THEN                              AATK1492
                        PRINT *, 'Seniority is needed'                  AATK1493
                        GO TO 5                                         AATK1494
                  END IF                                                AATK1495
                  CALL LOOKTM(L(IIL),SL,SENOR,SUM(IIL),IP,NSL)          AATK1496
                  IF (NSL .NE. 1) THEN                                  AATK1497
                     PRINT '(A,A3,A,A3,A)', ' Allowed terms are ',      AATK1498
     :                    SLM, ' or ', SLP,' plus seniority'            AATK1499
                     GO TO 5                                            AATK1500
                  END IF                                                AATK1501
               END IF                                                   AATK1502
               CALL DEV(IIL,L(IIL),SUM(IIL),IP,DONE)                    AATK1503
               IF (DONE ) THEN                                          AATK1504
                  SP = ICHAR(SL(1:1)) - ICHAR('0')                      AATK1505
                  CSP = (SP - 1)/2.                                     AATK1506
                  IF (SL .EQ. SLM) THEN                                 AATK1507
                     C = -CSP/(2*L(IIL)+1)                              AATK1508
                  ELSE                                                  AATK1509
                     C = (CSP + 1)/(2*L(IIL)+1)                         AATK1510
                  END IF                                                AATK1511
                  CALL ADD(C,L(IIL),IIS,IIL,.FALSE.)                    AATK1512
                  CALL ADD(C,L(IIL),IIL,IIS,.FALSE.)                    AATK1513
               END IF                                                   AATK1514
            ELSE IF (IS .EQ. 1 .AND. IL .EQ. 0) THEN                    AATK1515
               DONE = .TRUE.                                            AATK1516
            END IF                                                      AATK1517
         ELSE                                                           AATK1518
            IF (((L(NOS(1)).EQ.1).AND.(SUM(NOS(2)).EQ.1.D0)).OR.        AATK1519
     :          ((L(NOS(2)).EQ.1).AND.(SUM(NOS(1)).EQ.1.D0))) THEN      AATK1520
               IF (L(NOS(1)).EQ.1.AND.SUM(NOS(2)).EQ.1.D0) THEN         AATK1521
                  ISUMP=SUM(NOS(1))                                     AATK1522
                  NP = NOS(1)                                           AATK1523
                  NL = NOS(2)                                           AATK1524
               ELSE                                                     AATK1525
                  ISUMP = SUM(NOS(2))                                   AATK1526
                  NP = NOS(2)                                           AATK1527
                  NL = NOS(1)                                           AATK1528
               ENDIF                                                    AATK1529
               SP=ICHAR(SL(1:1))-ICHAR('0')                             AATK1530
               LP=LVAL(SL(2:2))                                         AATK1531
               PS1=SP+1                                                 AATK1532
               PS2=SP-1                                                 AATK1533
               IF (ISUMP.EQ.1) THEN                                     AATK1534
                  IPTR1=1                                               AATK1535
               ELSE                                                     AATK1536
                  IPTR1=SUMTAB(ISUMP-1)+1                               AATK1537
               END IF                                                   AATK1538
               IPTR2=SUMTAB(ISUMP)                                      AATK1539
               NOMACH=0                                                 AATK1540
               CALL LOOKUP(PARTAB,IPTR1,IPTR2,IND,NOMACH,PS1)           AATK1541
               CALL LOOKUP(PARTAB,IPTR1,IPTR2,IND,NOMACH,PS2)           AATK1542
               PSL(1:1)=CHAR(PARTAB(IND)+ ICHAR('0'))                   AATK1543
               PSL(2:2)=PARCH(IND)                                      AATK1544
               IF (NOMACH.GT.1) THEN                                    AATK1545
                  PRINT *,' AMBIGUOUS PARENT CASE'                      AATK1546
 10               PRINT *,' ENTER THE SL TERM FOR p(n) SUBSHELL'        AATK1547
                  READ (*,'(A)')PSL                                     AATK1548
                  IF (PSL(2:2).GT.'a'.AND.PSL(2:2).LT.'z')              AATK1549
     :                   PSL(2:2)=CHAR(ICHAR(PSL(2:2))+ICHAR('A')       AATK1550
     :                                                -ICHAR('a'))      AATK1551
                  PS1=ICHAR(PSL(1:1))-ICHAR('0')                        AATK1552
                  PS2=LVAL(PSL(2:2))                                    AATK1553
                  CALL LOOKUP(PLVAL,IPTR1,IPTR2,IND,NOMACH,PS2)         AATK1554
                  IF ((NOMACH.NE.1).AND.(PARTAB(IND).NE.PS1))           AATK1555
     :                    GO TO 10                                      AATK1556
               END IF                                                   AATK1557
               IF (ISUMP.EQ.1) THEN                                     AATK1558
                  IPTR1=1                                               AATK1559
               ELSE                                                     AATK1560
                  IPTR1=PTRTAB(IND-1)+1                                 AATK1561
               END IF                                                   AATK1562
               IPTR2 = PTRTAB(IND)                                      AATK1563
               LV=L(NL)                                                 AATK1564
               PACVAL=SP*10+LP-LV+5                                     AATK1565
               NOMACH=0                                                 AATK1566
               CALL LOOKUP(LTAB,IPTR1,IPTR2,IND,NOMACH,PACVAL)          AATK1567
               IF (NOMACH.NE.1) THEN                                    AATK1568
                  DONE=.FALSE.                                          AATK1569
                  RETURN                                                AATK1570
               ENDIF                                                    AATK1571
               VAL1=((FINT(1,IND)*LV+FINT(2,IND))*LV+FINT(3,IND))       AATK1572
     :                  /(5.D0*(2*LV-1)*(2*LV+3))                       AATK1573
               VAL2=((GINT1(1,IND)*LV+GINT1(2,IND))*LV+GINT1(3,IND))    AATK1574
     :                  /(2.D0*(2*LV+1)*(2*LV-1)**2)                    AATK1575
               VAL3=((GINT2(1,IND)*LV+GINT2(2,IND))*LV+GINT2(3,IND))    AATK1576
     :                  /(2.D0*(2*LV+1)*(2*LV+3)**2)                    AATK1577
*                                                                       AATK1578
*     ...  Add contributions from between p-subshell and l-electron     AATK1579
*                                                                       AATK1580
               CALL ADD(VAL1,2,NP,NL,.TRUE.)                            AATK1581
               CALL ADD(VAL1,2,NL,NP,.TRUE.)                            AATK1582
               CALL ADD(VAL2,LV-1,NP,NL,.FALSE.)                        AATK1583
               CALL ADD(VAL2,LV-1,NL,NP,.FALSE.)                        AATK1584
               CALL ADD(VAL3,LV+1,NP,NL,.FALSE.)                        AATK1585
               CALL ADD(VAL3,LV+1,NL,NP,.FALSE.)                        AATK1586
*                                                                       AATK1587
*     ... Add deviations for p-subshell                                 AATK1588
*                                                                       AATK1589
               CALL LOOKTM(1,PSL,' ',SUM(NP),IP,NSL)                    AATK1590
               CALL DEV(NP,1,SUM(NP),IP,DONE)                           AATK1591
            ELSE                                                        AATK1592
               DONE = .FALSE.                                           AATK1593
            END IF                                                      AATK1594
         END IF                                                         AATK1595
      ELSE                                                              AATK1596
         DONE = .TRUE.                                                  AATK1597
      END IF                                                            AATK1598
      RETURN                                                            AATK1599
      END                                                               AATK1600
*                                                                       AATK1601
*     ------------------------------------------------------------------AATK1602
*                       E P T R                                         AATK1603
*     ------------------------------------------------------------------AATK1604
*                                                                       AATK1605
*       Determines the position of the electron in the electron list    AATK1606
*                                                                       AATK1607
      SUBROUTINE EPTR(EL,ELSYMB, IEL, *)                                AATK1608
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1609
      CHARACTER EL(*)*3, ELSYMB*3, BL*3                                 AATK1610
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1611
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1612
      DATA BL/'   '/                                                    AATK1613
*                                                                       AATK1614
* ***** SEARCH ELECTRON LIST FOR LSYMB                                  AATK1615
*                                                                       AATK1616
      IF ( ELSYMB .EQ. BL ) THEN                                        AATK1617
         IEL = 0                                                        AATK1618
         RETURN                                                         AATK1619
      ENDIF                                                             AATK1620
      DO 10 I=1,NWF                                                     AATK1621
         IF (EL(I) .EQ. ELSYMB ) THEN                                   AATK1622
            IEL = I                                                     AATK1623
            RETURN                                                      AATK1624
         ENDIF                                                          AATK1625
10    CONTINUE                                                          AATK1626
      IEL = -1                                                          AATK1627
      PRINT 20, ELSYMB                                                  AATK1628
20    FORMAT(/10X,A3,' NOT FOUND IN ELECTRON LIST')                     AATK1629
      RETURN 1                                                          AATK1630
      END                                                               AATK1631
*                                                                       AATK1632
*     ----------------------------------------------------------------- AATK1633
*           F A C T R L                                                 AATK1634
*     ----------------------------------------------------------------- AATK1635
*                                                                       AATK1636
*                                                                       AATK1637
      SUBROUTINE FACTRL(NFACT)                                          AATK1638
*                                                                       AATK1639
*      GAM(I) = LOG( GAMMA(I-1) ), WHERE GAMMA(I) = FACTORIAL I-1       AATK1640
*                                                                       AATK1641
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1642
*                                                                       AATK1643
      COMMON/FACT/GAM(100)                                              AATK1644
      DATA ZERO,ONE,TWO/0.D0,1.D0,2.D0/                                 AATK1645
*                                                                       AATK1646
      GAMMA=ONE                                                         AATK1647
      GAM(1) = ZERO                                                     AATK1648
      DO 1 I=1,NFACT-1                                                  AATK1649
         GAMMA=I*GAMMA                                                  AATK1650
         GAM(I+1) = DLOG(GAMMA)                                         AATK1651
    1 CONTINUE                                                          AATK1652
      DO 20 I = NFACT+1,(100)                                           AATK1653
         X = I-1                                                        AATK1654
         GAM(I) = GAM(I-1) + DLOG(X)                                    AATK1655
   20 CONTINUE                                                          AATK1656
      RETURN                                                            AATK1657
      END                                                               AATK1658
*                                                                       AATK1659
*     ------------------------------------------------------------------AATK1660
*                 F K                                                   AATK1661
*     ------------------------------------------------------------------AATK1662
*                             k                                         AATK1663
*       Returns the value of F (i,j)                                    AATK1664
*                                                                       AATK1665
*                                                                       AATK1666
      DOUBLE PRECISION FUNCTION FK(I,J,K,REL)                           AATK1667
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1668
      LOGICAL REL                                                       AATK1669
      CALL YKF(I,I,K,REL)                                               AATK1670
      FK = QUADS(J,J,1)                                                 AATK1671
      RETURN                                                            AATK1672
      END                                                               AATK1673
*                                                                       AATK1674
*     ------------------------------------------------------------------AATK1675
*                 G K                                                   AATK1676
*     ------------------------------------------------------------------AATK1677
*                             k                                         AATK1678
*       Returns the value of G (i,j).                                   AATK1679
*                                                                       AATK1680
*                                                                       AATK1681
      DOUBLE PRECISION FUNCTION GK(I,J,K,REL)                           AATK1682
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1683
      LOGICAL REL                                                       AATK1684
      CALL YKF(I,J,K,REL)                                               AATK1685
      GK = QUADS(I,J,1)                                                 AATK1686
      RETURN                                                            AATK1687
      END                                                               AATK1688
*                                                                       AATK1689
*     ------------------------------------------------------------------AATK1690
*               G R A N G E                                             AATK1691
*     ------------------------------------------------------------------AATK1692
*                                                                       AATK1693
*       Controls the calculation of off-diagonal energy parameters.     AATK1694
*   It searches for all pairs (i,j) which are constrained through  an   AATK1695
*   orthogonality requirement.   Eq. (7-10) is used to calculate the    AATK1696
*   parameter.                                                          AATK1697
*                                                                       AATK1698
      SUBROUTINE GRANGE                                                 AATK1699
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1700
      PARAMETER(NOD=220,NWFD=20)                                        AATK1701
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK1702
      LOGICAL FAIL,OMIT,REL,ALL,TRACE,DIAG,FIRST                        AATK1703
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK1704
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1705
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1706
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1707
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1708
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK1709
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK1710
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK1711
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK1712
*                                                                       AATK1713
*  *****  ROTATE PAIRS CONNECTED BY ORTHOGONALITY BUT NOT WHEN ONE OF   AATK1714
*         THE ORBITALS IS SIMULTANEOUSLY ORTHOGONAL TO A NON-ORTHOGONAL AATK1715
*         PAIR                                                          AATK1716
*                                                                       AATK1717
      DO 1 I = IB,NWF-1                                                 AATK1718
         DO 2 J = I+1,NWF                                               AATK1719
            IF (DABS(E(I,J)) .GT. 1.D-10) CALL ROTATE(I,J)              AATK1720
2        CONTINUE                                                       AATK1721
1     CONTINUE                                                          AATK1722
*                                                                       AATK1723
*  *****   COMPUTE OFF-DIAGONAL ENERGY PARAMETERS                       AATK1724
*                                                                       AATK1725
      DO 10 I = MAX0(2,IB),NWF                                          AATK1726
         DO 12 J = 1,I-1                                                AATK1727
           IF (DABS(E(I,J)) .GT. 1.D-10) THEN                           AATK1728
        IF ( J .LT. IB) THEN                                            AATK1729
           E(I,J) = HL(EL,I,J,REL) - EKIN(I,J,REL)                      AATK1730
           E(J,I) = D0                                                  AATK1731
        ELSE IF (SUM(I) .EQ. SUM(J)) THEN                               AATK1732
           C=HL(EL,I,J,REL)-(EKIN(I,J,REL)+EKIN(J,I,REL))/D2            AATK1733
           E(I,J) = C                                                   AATK1734
           E(J,I) = C                                                   AATK1735
        ELSE                                                            AATK1736
           RES = D0                                                     AATK1737
           DO 14 II = 1,NWF                                             AATK1738
             IF (II.EQ.I .OR. II.EQ.J) THEN                             AATK1739
                DO 22 K = 0,2*L(I),2                                    AATK1740
                  IF(II.EQ.I) THEN                                      AATK1741
                    C= A(I,I,K)-A(J,I,K)-B(J,I,K)                       AATK1742
                    IF (DABS(C).GT.1.D-10)                              AATK1743
     :                          RES = RES + C*RK(I,I,I,J,K,REL)         AATK1744
                  ELSE IF (II.EQ.J) THEN                                AATK1745
                    C= A(J,J,K)-A(I,J,K)-B(I,J,K)                       AATK1746
                    IF (DABS(C).GT.1.D-10)                              AATK1747
     :                         RES = RES - C*RK(J,J,J,I,K,REL)          AATK1748
                  END IF                                                AATK1749
22              CONTINUE                                                AATK1750
             ELSE                                                       AATK1751
                DO 24 K = 0,2*MIN0(L(I),L(II)),2                        AATK1752
                    C = A(I,II,K) - A(J,II,K)                           AATK1753
                    IF (DABS(C).GT.1.D-10)                              AATK1754
     :                          RES = RES + C*RK(I,II,J,II,K,REL)       AATK1755
                    KK = ABS(L(I)-L(II)) + K                            AATK1756
                    C = B(I,II,KK) - B(J,II,KK)                         AATK1757
                    IF(DABS(C) .GT. 1.D-10)                             AATK1758
     :                            RES = RES + C*RK(I,II,II,J,KK,REL)    AATK1759
24              CONTINUE                                                AATK1760
             END IF                                                     AATK1761
 14        CONTINUE                                                     AATK1762
           E(I,J) = D2*SUM(J)*RES/(SUM(I)-SUM(J))                       AATK1763
           E(J,I) = SUM(I)*E(I,J)/SUM(J)                                AATK1764
              END IF                                                    AATK1765
           END IF                                                       AATK1766
           IF (DABS(E(I,J)) .GT. 1.D-10) THEN                           AATK1767
              WRITE(6,35) EL(I),EL(J),E(I,J),EL(J),EL(I),E(J,I)         AATK1768
35            FORMAT(7X,2(3X,'E(',2A3,') =',F12.5))                     AATK1769
           END IF                                                       AATK1770
 12      CONTINUE                                                       AATK1771
 10   CONTINUE                                                          AATK1772
      RETURN                                                            AATK1773
      END                                                               AATK1774
                                                                        AATK1775
*                                                                       AATK1776
*     ------------------------------------------------------------------AATK1777
*               H E L P                                                 AATK1778
*     ------------------------------------------------------------------AATK1779
*                                                                       AATK1780
*       Provide HELP information about the data requested               AATK1781
*                                                                       AATK1782
      SUBROUTINE HELP(CASE)                                             AATK1783
      INTEGER CASE                                                      AATK1784
*                                                                       AATK1785
      GO TO (10,20,30,40,50,60,70,80,90,100) CASE                       AATK1786
*                                                                       AATK1787
10    PRINT 11                                                          AATK1788
*  ***** Which orbitals varied?                                         AATK1789
11    FORMAT(//1X,'Response  ALL will vary all orbitals'/               AATK1790
     :         11X,'NONE will not vary any orbitals'/                   AATK1791
     :         11X,'=n (integer n), will vary last n'/                  AATK1792
     :         11X,'with comma delimited list will vary',               AATK1793
     :         1X,'only the orbitals in the list'//)                    AATK1794
      RETURN                                                            AATK1795
                                                                        AATK1796
20    PRINT 21                                                          AATK1797
*  ***** Default electron parameters ?                                  AATK1798
21    FORMAT(//1X,                                                      AATK1799
     :  'Response  N  will prompt the user for:'//                      AATK1800
     :   7X,'S     : Screening parameter  (Real number) '/7X,           AATK1801
     :  'IND   : Indicator specifying the type of initial estimate'/    AATK1802
     :  15X,'0 - Screened hydrogenic functions'/                        AATK1803
     :  14X,'-1 - Search for functions in wavefunction file; if'/       AATK1804
     :  20X,'not present use screened hydrogenic.'/                     AATK1805
     :  7X,'METH  : Method for solving the differential equation'/      AATK1806
     :  15X,'1 - Method 1 solves the boundary value problem for an'     AATK1807
     :  /20X,'acceptable solution which need not be normalized.'/       AATK1808
     :  15X,'2 - Method 2 solves the boundary value problem for '/      AATK1809
     :  20X,'an acceptable solution which is normalized to first'/      AATK1810
     :  20X,'order. If the exchange function is identically zero the '/ AATK1811
     :  20X,'program will automatically select Method 2.'/              AATK1812
     :  15X,'3 - Method 3 is similar to Method 1 but omits all checks'/ AATK1813
     :  20X,'for acceptability.'/                                       AATK1814
     :  7X,'ACC   : Inital accelerating factor '/                       AATK1815
     :  18X,'( Real number such that 0 .LE. ACC .LT. 1 )'//)            AATK1816
      RETURN                                                            AATK1817
                                                                        AATK1818
30    PRINT 31                                                          AATK1819
*  ***** Default values (NO,STRONG) ?                                   AATK1820
31    FORMAT(//1X,                                                      AATK1821
     :  'Response  Y will set default values as follows'//              AATK1822
     :  10X,'NO - Maximum number of points in the range of the '/       AATK1823
     :  15X,'function is set to 200.'/                                  AATK1824
     :  10X,'Strong - is logically set to .FALSE.'//                    AATK1825
     :  1X,'Response N  will prompt the user for'//                     AATK1826
     :  10X,'NO - Maximum number of points in the range of '/           AATK1827
     :  15X,'the function which should be a positive integer'/          AATK1828
     :  15X,'from 160 for a small atom to 220 for a large atom.'/       AATK1829
     :  10X,'Strong - may be set to .TRUE. or .FALSE by user.'//)       AATK1830
      RETURN                                                            AATK1831
                                                                        AATK1832
40    PRINT 41                                                          AATK1833
*  ***** Default values for remaining parameters ?                      AATK1834
41    FORMAT(//1X,                                                      AATK1835
     :  1X,'Response  Y --Sets the following default values'//          AATK1836
     :  10X,'PRINT=.FALSE.'/10X,'SCFTOL=1.D-8'/10X,'NSCF=12'/           AATK1837
     :  10X,'IC=2 + (NWF + 1 - IB)/4'/10X,'TRACE=.FALSE.'//             AATK1838
     :  1X,'Response  N --prompts user for new parameter values.'//)    AATK1839
      RETURN                                                            AATK1840
                                                                        AATK1841
50    PRINT 51                                                          AATK1842
*  ***** Default values for PRINT, SCFTOL ?                             AATK1843
51    FORMAT(//1X,                                                      AATK1844
     :  1X,'Response  Y --Default value for PRINT is .FALSE. thus'/     AATK1845
     :  16X,'radial functions are NOT printed.'//                       AATK1846
     :  16X,'SCFTOL -the initial value of the parameter defining the'/  AATK1847
     :  16X,'self-consistency tolerance for radial functions is set'/   AATK1848
     :  16X,'to a default value of  1.D-8 .'//                          AATK1849
     :  1X,'Response  N --prompts user for new values of PRINT and '    AATK1850
     :  'SCFTOL .'//)                                                   AATK1851
      RETURN                                                            AATK1852
                                                                        AATK1853
60    PRINT 61                                                          AATK1854
*  ***** Default values for NSCF,  IC ?                                 AATK1855
61    FORMAT(//1X,                                                      AATK1856
     :  1X,'Response  Y --NSCF, the maximum number of cycles for'/      AATK1857
     :  16X,'the SCF process is set to default value of 12 and'/        AATK1858
     :  'IC is set to 2 + (NWF + 1 -IB)/4 .'//                          AATK1859
     :  1X,'Response  N --user prompted for new NSCF and IC values'//)  AATK1860
      RETURN                                                            AATK1861
                                                                        AATK1862
70    PRINT 71                                                          AATK1863
*  ***** Default values for TRACE ?                                     AATK1864
71    FORMAT(//1X,                                                      AATK1865
     :  'Response  Y --sets trace to default value of .FALSE. thus a'/  AATK1866
     :  16X,'trace of energy adjustment will  NOT  be printed.'//       AATK1867
     :  1X,'Response  N --prompts the user for the new value of trace.'/AATK1868
     :  16X,'If .TRUE. a trace will be printed showing the energy '     AATK1869
     :  'adjustment'/16X,'process used by METHD1 for finding an'        AATK1870
     :  ' acceptable solution'/16X,'with the correct number of'         AATK1871
     :  ' nodes.'//)                                                    AATK1872
      RETURN                                                            AATK1873
                                                                        AATK1874
80    PRINT 81                                                          AATK1875
*  ***** Additional parameters ?                                        AATK1876
81    FORMAT(//1X,                                                      AATK1877
     :  'Response  Y --additional values may be computed for '/         AATK1878
     :  16X,'SLATER OR MAGNETIC INTEGRALS'/                             AATK1879
     :  16X,'EXPECTATION VALUES OF R**K'/                               AATK1880
     :  /16X,'ELECTRON DENSITY AT THE NUCLEUS'/16X,'SPIN-ORBIT '        AATK1881
     :  'PARAMETER'/16X,'TRANSITION INTEGRALS'//                        AATK1882
     :  1X,'Response  N --additional parameter computation is '         AATK1883
     :  'skipped'//)                                                    AATK1884
      RETURN                                                            AATK1885
                                                                        AATK1886
90    PRINT 91                                                          AATK1887
*  ***** Do you wish to continue along the sequence ?                   AATK1888
91    FORMAT(//1X,                                                      AATK1889
     :  'Response  Y --sequence is continued'//                         AATK1890
     :  1X,'Response  N --current case is ended, but new case may be'/  AATK1891
     :  16X,'started'//)                                                AATK1892
      RETURN                                                            AATK1893
                                                                        AATK1894
100   PRINT 101                                                         AATK1895
*  ***** Do you wish to continue ?                                      AATK1896
101   FORMAT(//1X,                                                      AATK1897
     :  'Response  Y --prompts user for additional iterations and'/     AATK1898
     :  16X,'new IC.  Then performs additional NSCF self-consistent'/   AATK1899
     :  16X,'field iterations.'//                                       AATK1900
     :  1X,'Response  N --terminates the calculation.'//)               AATK1901
      RETURN                                                            AATK1902
      END                                                               AATK1903
*                                                                       AATK1904
*     ------------------------------------------------------------------AATK1905
*                 H L                                                   AATK1906
*     ------------------------------------------------------------------AATK1907
*                                                                       AATK1908
*       Returns the value of <i~L~j>, using a special formula to        AATK1909
*  preserve symmetry.                                                   AATK1910
*                                                                       AATK1911
      DOUBLE PRECISION FUNCTION HL(EL,I,J,REL)                          AATK1912
      PARAMETER (NOD=220,NWFD=20)                                       AATK1913
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1914
      CHARACTER EL(*)*3                                                 AATK1915
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1916
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1917
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK1918
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK1919
      LOGICAL REL                                                       AATK1920
      IF (IABS(L(I)-L(J)) .EQ. 0) GO TO 3                               AATK1921
      PRINT 4, EL(I),L(I),EL(J),L(J)                                    AATK1922
4     FORMAT(10X,'UNALLOWED L VALUES OCCURRED IN HL SUBROUTINE'/        AATK1923
     :   2(10X,A3,' HAS L = ',I3))                                      AATK1924
      STOP                                                              AATK1925
3     LI = L(I)                                                         AATK1926
      C = 2*LI + 1                                                      AATK1927
      A1 = -D2/(C*(LI+1))                                               AATK1928
      A2 = A1/((C+D2)*(LI+1))                                           AATK1929
      A3 = A2/((LI+2)*(LI+1))                                           AATK1930
      ZR = Z*R(1)                                                       AATK1931
      HL = H*C*P(1,I)*P(1,J)*(D1+ZR*(A1+ZR*(A2+ZR*A3)))                 AATK1932
      MM = MIN0(MAX(I)+3,MAX(J)+3,ND-1)                                 AATK1933
      K = 2                                                             AATK1934
      C = D4/D3                                                         AATK1935
      DI1 = P(K+1,I) - P(K-1,I)                                         AATK1936
      DI2 = P(K+1,I) - D2*P(K,I) + P(K-1,I)                             AATK1937
      DJ1 = P(K+1,J) - P(K-1,J)                                         AATK1938
      DJ2 = P(K+1,J) - D2*P(K,J) + P(K-1,J)                             AATK1939
      HL = HL + DI1*DJ1 + C*DI2*DJ2                                     AATK1940
      DO 1 K = 4,MM,2                                                   AATK1941
      DI1 = P(K+1,I) - P(K-1,I)                                         AATK1942
      DI2 = P(K+1,I) - D2*P(K,I) + P(K-1,I)                             AATK1943
      DI4 = P(K+2,I) - D4*(P(K+1,I)+P(K-1,I)) + D6*P(K,I) +P(K-2,I)     AATK1944
      DI3 = P(K+2,I) - P(K-2,I) - D2*DI1                                AATK1945
      DI5 = P(K+3,I)-P(K-3,I) - D4*(P(K+2,I)-P(K-2,I))                  AATK1946
     :   + 5.D0*(P(K+1,I)-P(K-1,I))                                     AATK1947
      DI6 = P(K+3,I)+P(K-3,I) - D6*(P(K+2,I)+P(K-2,I))                  AATK1948
     :   + 15.D0*(P(K+1,I)+P(K-1,I)) - 20.D0*P(K,I)                     AATK1949
      DJ1 = P(K+1,J) - P(K-1,J)                                         AATK1950
      DJ2 = P(K+1,J) - D2*P(K,J) + P(K-1,J)                             AATK1951
      DJ4 = P(K+2,J) - D4*(P(K+1,J)+P(K-1,J)) + D6*P(K,J) +P(K-2,J)     AATK1952
      DJ3 = P(K+2,J) - P(K-2,J) - D2*DJ1                                AATK1953
      DJ5 = P(K+3,J)-P(K-3,J) - D4*(P(K+2,J)-P(K-2,J))                  AATK1954
     :   + 5.D0*(P(K+1,J)-P(K-1,J))                                     AATK1955
      DJ6 = P(K+3,J)+P(K-3,J) - D6*(P(K+2,J)+P(K-2,J))                  AATK1956
     :   + 15.D0*(P(K+1,J)+P(K-1,J)) - 20.D0*P(K,J)                     AATK1957
1     HL = HL + DI1*DJ1 + C*DI2*DJ2 + (DI3*DJ3 + DI2*DJ4+DI4*DJ2)/45.D0 AATK1958
     :  -(DI3*DJ5+DI5*DJ3)/252.D0 - (DI2*DJ6+DI6*DJ2-1.1*DI4*DJ4)/378.D0AATK1959
      TZ = Z + Z                                                        AATK1960
      C = (LI + D5)**2                                                  AATK1961
      HL2 = D5*(TZ*R(1) - C)*P(1,I)*P(1,J)                              AATK1962
      DO 2 K = 2,MM,2                                                   AATK1963
2     HL2 = HL2 + D2*(TZ*R(K) - C)*P(K,I)*P(K,J)                        AATK1964
     :   + (TZ*R(K+1) - C)*P(K+1,I)*P(K+1,J)                            AATK1965
      HL = -HL/(D2*H) + HL2*H1                                          AATK1966
      IF (REL) HL=HL-D2*RSHIFT(I,J)                                     AATK1967
      RETURN                                                            AATK1968
      END                                                               AATK1969
*                                                                       AATK1970
*     ------------------------------------------------------------------AATK1971
*               H N O R M                                               AATK1972
*     ------------------------------------------------------------------AATK1973
*                                                                       AATK1974
*       Returns the value of the normalization constant for an (nl)     AATK1975
*   hydrogenic function with nuclear charge ZZ.                         AATK1976
*                                                                       AATK1977
*                                                                       AATK1978
      DOUBLE PRECISION FUNCTION HNORM(N,L,ZZ)                           AATK1979
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK1980
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK1981
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK1982
      M = L + L + 1                                                     AATK1983
      A = N + L                                                         AATK1984
      B = M                                                             AATK1985
      T = A                                                             AATK1986
      D = B                                                             AATK1987
      M = M - 1                                                         AATK1988
      IF (M .EQ. 0) GO TO 2                                             AATK1989
      DO 1 I = 1,M                                                      AATK1990
      A = A - D1                                                        AATK1991
      B = B - D1                                                        AATK1992
      T = T*A                                                           AATK1993
1     D = D*B                                                           AATK1994
2     HNORM = DSQRT(ZZ*T)/( N*D)                                        AATK1995
      RETURN                                                            AATK1996
      END                                                               AATK1997
*                                                                       AATK1998
*     ------------------------------------------------------------------AATK1999
*               H W F                                                   AATK2000
*     ------------------------------------------------------------------AATK2001
*                                                                       AATK2002
*       Returns the value of an unnormalized (nl) hydrogenic function   AATK2003
*   with nuclear charge ZZ and radius r.                                AATK2004
*                                                                       AATK2005
*                                                                       AATK2006
      DOUBLE PRECISION FUNCTION HWF(N,L,ZZ,R)                           AATK2007
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2008
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2009
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2010
      K = N-L-1                                                         AATK2011
      P = D1                                                            AATK2012
      A = D1                                                            AATK2013
      B = K                                                             AATK2014
      C = N+ L                                                          AATK2015
      X = -D2*ZZ*R/N                                                    AATK2016
*                                                                       AATK2017
*  *****  TEST IF UNDERFLOW MAY OCCUR, IF SO SET HWF = 0                AATK2018
*                                                                       AATK2019
      IF ( X .LT. -150.D0 ) GO TO 5                                     AATK2020
      IF (K) 1,2,3                                                      AATK2021
3     DO 4 I = 1,K                                                      AATK2022
      P = D1 + A/B*P/C*X                                                AATK2023
      A = A + D1                                                        AATK2024
      B = B - D1                                                        AATK2025
4     C = C - D1                                                        AATK2026
2     HWF = P*DEXP(X/D2)*(-X)**(L+1)                                    AATK2027
      RETURN                                                            AATK2028
1     PRINT 7, N,L,ZZ,R                                                 AATK2029
7     FORMAT(51H FORBIDDEN COMBINATION OF N AND L IN HWF SUBPROGRAM/    AATK2030
     :    4H N = ,I4,6H   L = ,I4,6H   Z = ,F6.1,6H   R = ,F8.4)        AATK2031
      STOP                                                              AATK2032
5     HWF = D0                                                          AATK2033
      RETURN                                                            AATK2034
      END                                                               AATK2035
*                                                                       AATK2036
*     ------------------------------------------------------------------AATK2037
*               I N I T                                                 AATK2038
*     ------------------------------------------------------------------AATK2039
*                                                                       AATK2040
*       Initializes basic constants of the program including those      AATK2041
*   which define the average energy of a configuration.                 AATK2042
*                                                                       AATK2043
*                                                                       AATK2044
      SUBROUTINE INIT                                                   AATK2045
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2046
      COMMON /EAV/CCA(10),CCB(35)                                       AATK2047
      COMMON /FACT/GAM(100)                                             AATK2048
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2049
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2050
*                                                                       AATK2051
*  *****  SET THE COMMONLY USED DOUBLE PRECISION CONSTANTS              AATK2052
*                                                                       AATK2053
      D0  =  0.D0                                                       AATK2054
      D1  =  1.D0                                                       AATK2055
      D2  =  2.D0                                                       AATK2056
      D3  =  3.D0                                                       AATK2057
      D4  =  4.D0                                                       AATK2058
      D5  =  1.D0/2.D0                                                  AATK2059
      D6  =  6.D0                                                       AATK2060
      D8  =  8.D0                                                       AATK2061
      D10 = 10.D0                                                       AATK2062
      D12 = 12.D0                                                       AATK2063
      D16 = 16.D0                                                       AATK2064
      D30 = 30.D0                                                       AATK2065
*                                                                       AATK2066
*  ***** Set the factorial needed by RME                                AATK2067
*                                                                       AATK2068
      CALL FACTRL(32)                                                   AATK2069
*                                                                       AATK2070
*  *****  SET FINE STRUCTURE CONSTANT                                   AATK2071
*                                                                       AATK2072
      FINE = 0.25D0/(137.036)**2                                        AATK2073
*                                                                       AATK2074
*  *****  SET THE STARTING POINT, STEP SIZE, AND RELATED PARAMETERS     AATK2075
*                                                                       AATK2076
      RHO = -4.D0                                                       AATK2077
      H   = 1./16.D0                                                    AATK2078
      H1 = H/1.5                                                        AATK2079
      H3 = H/3.                                                         AATK2080
      CH = H*H/12.                                                      AATK2081
      EH = DEXP(-H)                                                     AATK2082
      NO=220                                                            AATK2083
      ND = NO - 2                                                       AATK2084
*                                                                       AATK2085
*  *****  AVERAGE INTERACTIONS FOR EQUIVALENT ELECTRONS                 AATK2086
*                                                                       AATK2087
*  *****  P - P                                                         AATK2088
*                                                                       AATK2089
      CCA(1) = 2.D0/25.D0                                               AATK2090
*                                                                       AATK2091
*  *****  D - D                                                         AATK2092
*                                                                       AATK2093
      CCA(2) = 2.D0/63.D0                                               AATK2094
      CCA(3) = 2.D0/63.D0                                               AATK2095
*                                                                       AATK2096
*  *****  F - F                                                         AATK2097
*                                                                       AATK2098
      CCA(4) =   4.D0/ 195.D0                                           AATK2099
      CCA(5) =   2.D0/ 143.D0                                           AATK2100
      CCA(6) = 100.D0/5577.D0                                           AATK2101
*                                                                       AATK2102
*  *****  G - G                                                         AATK2103
*                                                                       AATK2104
      CCA(7) =   20.D0/  1309.D0                                        AATK2105
      CCA(8) =  162.D0/ 17017.D0                                        AATK2106
      CCA(9) =   20.D0/  2431.D0                                        AATK2107
      CCA(10) = 4410.D0/371943.D0                                       AATK2108
*                                                                       AATK2109
*                                                                       AATK2110
*  ***** AVERAGE INTERACTIONS FOR NON-EQUIVALENT ELECTRONS              AATK2111
*                                                                       AATK2112
*  *****  S - ( S, P, D, F, G )                                         AATK2113
*                                                                       AATK2114
      CCB(1) = 1.D0/ 2.D0                                               AATK2115
      CCB(2) = 1.D0/ 6.D0                                               AATK2116
      CCB(3) = 1.D0/10.D0                                               AATK2117
      CCB(4) = 1.D0/14.D0                                               AATK2118
      CCB(5) = 1.D0/18.D0                                               AATK2119
*                                                                       AATK2120
*  *****  P - ( P, D, F, G )                                            AATK2121
*                                                                       AATK2122
      CCB(6) = 1.D0/  6.D0                                              AATK2123
      CCB(7) = 1.D0/ 15.D0                                              AATK2124
      CCB(8) = 1.D0/ 15.D0                                              AATK2125
      CCB(9) = 3.D0/ 70.D0                                              AATK2126
      CCB(10) = 3.D0/ 70.D0                                             AATK2127
      CCB(11) = 2.D0/ 63.D0                                             AATK2128
      CCB(12) = 2.D0/ 63.D0                                             AATK2129
      CCB(13) = 5.D0/198.D0                                             AATK2130
*                                                                       AATK2131
*  *****  D - ( D, F, G )                                               AATK2132
*                                                                       AATK2133
      CCB(14) =  1.D0/ 10.D0                                            AATK2134
      CCB(15) =  1.D0/ 35.D0                                            AATK2135
      CCB(16) =  1.D0/ 35.D0                                            AATK2136
      CCB(17) =  3.D0/ 70.D0                                            AATK2137
      CCB(18) =  2.D0/105.D0                                            AATK2138
      CCB(19) =  5.D0/231.D0                                            AATK2139
      CCB(20) =  1.D0/ 35.D0                                            AATK2140
      CCB(21) = 10.D0/693.D0                                            AATK2141
      CCB(22) =  5.D0/286.D0                                            AATK2142
*                                                                       AATK2143
*  *****  F - ( F, G )                                                  AATK2144
*                                                                       AATK2145
      CCB(23) =  1.D0/  14.D0                                           AATK2146
      CCB(24) =  2.D0/ 105.D0                                           AATK2147
      CCB(25) =  1.D0/  77.D0                                           AATK2148
      CCB(26) = 50.D0/3003.D0                                           AATK2149
      CCB(27) =  2.D0/  63.D0                                           AATK2150
      CCB(28) =  1.D0/  77.D0                                           AATK2151
      CCB(29) = 10.D0/1001.D0                                           AATK2152
      CCB(20) = 35.D0/2574.D0                                           AATK2153
*                                                                       AATK2154
*  *****  G - ( G )                                                     AATK2155
*                                                                       AATK2156
      CCB(31) =   1.D0/   18.D0                                         AATK2157
      CCB(32) =  10.D0/  693.D0                                         AATK2158
      CCB(33) =   9.D0/ 1001.D0                                         AATK2159
      CCB(34) =  10.D0/ 1287.D0                                         AATK2160
      CCB(35) = 245.D0/21879.D0                                         AATK2161
      RETURN                                                            AATK2162
      END                                                               AATK2163
                                                                        AATK2164
*     ------------------------------------------------------------------AATK2165
*                       L O O K - T M                                   AATK2166
*     ------------------------------------------------------------------AATK2167
*                                                                       AATK2168
*     Add the deviations to the average energy for a partially filled   AATK2169
*       p- or d- shell                                                  AATK2170
*                                                                       AATK2171
      SUBROUTINE LOOKTM( L, SL, SEN, Q, IP, NSL)                        AATK2172
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2173
                                                                        AATK2174
      CHARACTER SL*2, SEN*1                                             AATK2175
      INTEGER IPTR(5)                                                   AATK2176
      CHARACTER*3 TERMS(51)                                             AATK2177
      DATA    IPTR/6,11,19,35,51/                                       AATK2178
      DATA        TERMS/'3P2','1D2','1S0','4S3','2D3','2P1',            AATK2179
*             .. d2 and d3 terms                                        AATK2180
     :      '3F2','3P2','1G2','1D2','1S0','4F3','4P3','2H3','2G3',      AATK2181
     :      '2F3','2D1','2D3','2P3',                                    AATK2182
*            ... d4 terms ...                                           AATK2183
     :       '5D4','3H4','3G4','3F2','3F4','3D4','3P2','3P4',           AATK2184
     :       '1I4','1G2','1G4','1F4','1D2','1D4','1S0','1S4',           AATK2185
*            ... d5 terms ...                                           AATK2186
     :       '6S5','4G5','4F3','4D5','4P3','2I5','2H3','2G3',           AATK2187
     :       '2G5','2F3','2F5','2D1','2D3','2D5','2P3','2S5'/           AATK2188
                                                                        AATK2189
*                                                                       AATK2190
*  --- search for a partially unfilled p- or d-shell                    AATK2191
*                                                                       AATK2192
      N = Q                                                             AATK2193
      IF (N .GT. 2*L+1) N = 4*L+2 - N                                   AATK2194
      IP = 0                                                            AATK2195
      NSL = 0                                                           AATK2196
      IF (N .GT. 1  .AND. L .LE. 2) THEN                                AATK2197
         IF (L .EQ. 1) THEN                                             AATK2198
            IBEGIN = 1                                                  AATK2199
            IEND = 6                                                    AATK2200
         ELSE                                                           AATK2201
            IBEGIN = IPTR(N-1) + 1                                      AATK2202
            IEND = IPTR(N)                                              AATK2203
         END IF                                                         AATK2204
1        I = IBEGIN                                                     AATK2205
10       IF (SL .EQ. TERMS(I)(1:2)) THEN                                AATK2206
            IF (SEN .EQ. ' ' .OR. SEN .EQ. TERMS(I)(3:3)) THEN          AATK2207
               NSL = NSL + 1                                            AATK2208
               IP = I                                                   AATK2209
            END IF                                                      AATK2210
         END IF                                                         AATK2211
         I = I+1                                                        AATK2212
         IF (I .LE. IEND) GO TO 10                                      AATK2213
      ELSE IF ( N .EQ. 1 .AND. SL(1:1) .EQ. '2') THEN                   AATK2214
         NSL = 1                                                        AATK2215
      END IF                                                            AATK2216
      RETURN                                                            AATK2217
      END                                                               AATK2218
*                                                                       AATK2219
*     ----------------------------------------------------------------- AATK2220
*                L O O K - U P                                          AATK2221
*     ----------------------------------------------------------------- AATK2222
*                                                                       AATK2223
      SUBROUTINE LOOKUP(TAB,P1,P2,IND,NO,KEY)                           AATK2224
      INTEGER TAB(*),P1,P2,IND,NO,KEY                                   AATK2225
      DO 40 I = P1,P2                                                   AATK2226
         IF (TAB(I).EQ.KEY) THEN                                        AATK2227
            NO = NO + 1                                                 AATK2228
            IND = I                                                     AATK2229
         END IF                                                         AATK2230
40    CONTINUE                                                          AATK2231
      END                                                               AATK2232
*                                                                       AATK2233
*     ----------------------------------------------------------------- AATK2234
*                 L V A L                                               AATK2235
*     ----------------------------------------------------------------- AATK2236
*                                                                       AATK2237
*                                                                       AATK2238
      INTEGER FUNCTION LVAL(SYMBOL)                                     AATK2239
      CHARACTER*1 SYMBOL                                                AATK2240
      CHARACTER*22 SET                                                  AATK2241
      DATA         SET/'spdfghiklmnSPDFGHIKLMN'/                        AATK2242
      LOCATE = INDEX(SET,SYMBOL)                                        AATK2243
      IF ( LOCATE .LE. 11) THEN                                         AATK2244
            LVAL = LOCATE - 1                                           AATK2245
         ELSE                                                           AATK2246
            LVAL = LOCATE - 12                                          AATK2247
      ENDIF                                                             AATK2248
      RETURN                                                            AATK2249
      END                                                               AATK2250
*                                                                       AATK2251
*     ------------------------------------------------------------------AATK2252
*               M E N U                                                 AATK2253
*     ------------------------------------------------------------------AATK2254
*                                                                       AATK2255
*                                                                       AATK2256
*     This routine evaluates a variety of atomic parameters as          AATK2257
*     requested by the user.                                            AATK2258
*                                                                       AATK2259
*                                                                       AATK2260
      SUBROUTINE MENU                                                   AATK2261
                                                                        AATK2262
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2263
      PARAMETER(NOD=220,NWFD=20)                                        AATK2264
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK2265
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK2266
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2267
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2268
      LOGICAL FAIL,OMIT,REL,ALL,TRACE                                   AATK2269
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK2270
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK2271
     :  S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR           AATK2272
                                                                        AATK2273
      CHARACTER*3 EL1,EL2,EL3,EL4,ANS*1,FUNC*1                          AATK2274
                                                                        AATK2275
4     PRINT 5                                                           AATK2276
5     FORMAT(//5X,                                                      AATK2277
     :  ' These various functions are available:',//                    AATK2278
     :  10X,'1 - EXPECTATION VALUES OF R**K'/                           AATK2279
     :  10X,'2 - SLATER OR MAGNETIC INTEGRALS'/                         AATK2280
     :  10X,'3 - ELECTRON DENSITY AT THE NUCLEUS'/                      AATK2281
     :  10X,'4 - SPIN-ORBIT PARAMETER'/                                 AATK2282
     :  10X,'5 - TRANSITION INTEGRALS'/                                 AATK2283
     :  10X,'6 - EXIT TO MAIN PROGRAM'/)                                AATK2284
      PRINT '(5X,A)','Input number corresponding to your selection:'    AATK2285
      READ(5,'(I1)') IFUNC                                              AATK2286
      GO TO (10,20,30,40,50,60) IFUNC                                   AATK2287
                                                                        AATK2288
*  ****  COMPUTE EXPECTATION VALUES                                     AATK2289
                                                                        AATK2290
10    PRINT '(/5X,A,/A,T22,A)',                                         AATK2291
     :  'INPUT LABEL FOR ELECTRON FOLLOWED BY k: Example',              AATK2292
     :  '   2p  3','FORMAT(1X,A3,I3) '                                  AATK2293
      READ(5,'(1X,A3,I3)') EL1,K                                        AATK2294
      CALL EPTR(EL,EL1,I,*10)                                           AATK2295
      RKEV = QUADR(I,I,K)                                               AATK2296
      WRITE(3,12) EL1,K,EL1,RKEV                                        AATK2297
      PRINT 12, EL1,K,EL1,RKEV                                          AATK2298
12    FORMAT(/15X,' VALUE OF <',A3,'|R**',I2,'|',A3,'> = ',1PD14.7,     AATK2299
     :         ' a.u.'/)                                                AATK2300
      GO TO 4                                                           AATK2301
                                                                        AATK2302
*  ****  DETERMINE SLATER INTEGRALS  FK, GK, RK, NK, MK, VK             AATK2303
                                                                        AATK2304
                                                                        AATK2305
20    PRINT '(/5X,A/A,T22,A)',                                          AATK2306
     : 'INPUT PARAMETERS FOR  Fk,Gk,Rk,Nk,Mk or Vk INTEGRAL: Example',  AATK2307
     : ' F 0( 1s, 2s)','FORMAT:  (A1,I2,1X,4(A3,1X)) '                  AATK2308
      READ(5,'(A1,I2,1X,4(A3,1X))') FUNC,K,EL1,EL2,EL3,EL4              AATK2309
      IF (FUNC .GE. 'a' .AND. FUNC .LE. 'z')                            AATK2310
     :   FUNC = CHAR(ICHAR(FUNC) + ICHAR('A') - ICHAR('a'))             AATK2311
      CALL EPTR(EL,EL1,I1,*20)                                          AATK2312
      CALL EPTR(EL,EL2,I2,*20)                                          AATK2313
      IF ( EL3 .NE. ' ') CALL EPTR(EL,EL3,I3,*20)                       AATK2314
      IF ( EL4 .NE. ' ') CALL EPTR(EL,EL4,I4,*20)                       AATK2315
      IF (FUNC .EQ. 'F' ) THEN                                          AATK2316
        SI = FK(I1,I2,K,REL)                                            AATK2317
      ELSE IF (FUNC .EQ. 'G') THEN                                      AATK2318
        SI = GK(I1,I2,K,REL)                                            AATK2319
      ELSE IF (FUNC .EQ. 'R') THEN                                      AATK2320
        SI = RK(I1,I2,I3,I4,K,REL)                                      AATK2321
      ELSE IF (FUNC .EQ. 'N') THEN                                      AATK2322
        SI = SN(I1,I2,I2,I1,K)                                          AATK2323
      ELSE IF (FUNC .EQ. 'M') THEN                                      AATK2324
        SI = SN(I1,I2,I1,I2,K)                                          AATK2325
      ELSE IF (FUNC .EQ. 'V') then                                      AATK2326
        SI = V(I1,I2,I2,I1) - V(I2,I1,I1,I2,K)                          AATK2327
      ELSE                                                              AATK2328
        PRINT 41                                                        AATK2329
41              FORMAT(15X,'INTEGRAL UNKNOWN: RE-ENTER')                AATK2330
        GO TO 20                                                        AATK2331
      END IF                                                            AATK2332
      IF (FUNC .NE. 'R') THEN                                           AATK2333
         WRITE(3,25) FUNC,K,EL1,EL2,SI,219474.D0*SI                     AATK2334
         PRINT 25, FUNC,K,EL1,EL2,SI,219474.D0*SI                       AATK2335
25       FORMAT(/15X,                                                   AATK2336
     :  'INTEGRAL  ',A1,I2,'(',A3,',',A3,') = ',1PD14.7,' a.u.'/        AATK2337
     :   40X,0PF14.3,' cm-1'/)                                          AATK2338
      ELSE                                                              AATK2339
         WRITE(3,26) FUNC,K,EL1,EL2,EL3,EL4,SI,219474.D0*SI             AATK2340
         PRINT 26, FUNC,K,EL1,EL2,EL3,EL4,SI,219474.D0*SI               AATK2341
26       FORMAT(/15X,                                                   AATK2342
     :  'INTEGRAL  ',A1,I2,'(',2A3,',',2A3,') = ',1PD14.7,' a.u.'/      AATK2343
     :   46X,0PF14.3,' cm-1'/)                                          AATK2344
      END IF                                                            AATK2345
      GO TO 4                                                           AATK2346
                                                                        AATK2347
*  ****  COMPUTE ELECTRON DENSITY AT THE NUCLEUS                        AATK2348
                                                                        AATK2349
30    PRINT '(/5X,A/A,T22,A)',                                          AATK2350
     :  'INPUT IDENTIFYING LABEL FOR ELECTRON: Example',                AATK2351
     :  '   1s','FORMAT(1X,A3) '                                        AATK2352
      READ(5,'(1X,A3)') EL1                                             AATK2353
      CALL EPTR (EL,EL1,I,*30)                                          AATK2354
      LL = L(I)                                                         AATK2355
      IF (LL .EQ. 0) THEN                                               AATK2356
         D = AZ(I)**2                                                   AATK2357
      ELSE                                                              AATK2358
         D = 0                                                          AATK2359
      END IF                                                            AATK2360
      WRITE(3,32) EL1,D                                                 AATK2361
      PRINT 32, EL1,D                                                   AATK2362
32    FORMAT(/15X,'DENSITY AT THE NUCLEUS FOR ',A3,' = ',1PD14.7,       AATK2363
     :     ' a.u.'/)                                                    AATK2364
      GO TO 4                                                           AATK2365
                                                                        AATK2366
*  ****  COMPUTE SPIN-ORBIT PARAMETER                                   AATK2367
                                                                        AATK2368
40    PRINT '(/,5X,A/A,T22,A)',                                         AATK2369
     :  'INPUT IDENTIFYING LABEL FOR ELECTRON: Example',                AATK2370
     :  '   2p','FORMAT(1X,A3) '                                        AATK2371
      READ(5,'(1X,A3)') EL1                                             AATK2372
      CALL EPTR (EL,EL1,I,*40)                                          AATK2373
      ZETA = 0.D0                                                       AATK2374
      IF (L(I) .NE. 0)  ZETA = BWZETA(I)                                AATK2375
      ZETACM = 219474*ZETA                                              AATK2376
      WRITE(3,43) EL1,ZETA,ZETACM                                       AATK2377
      PRINT 43, EL1,ZETA,ZETACM                                         AATK2378
43    FORMAT(/15X,'SPIN-ORBIT PARAMETER FOR ',A3,' = ',1PD14.7,         AATK2379
     :        ' a.u.'/46X,0PF14.3,' cm-1'/)                             AATK2380
      GO TO 4                                                           AATK2381
                                                                        AATK2382
*  ****  COMPUTE TRANSITION INTEGRALS                                   AATK2383
                                                                        AATK2384
50    PRINT '(/5X,A/A,T22,A)',                                          AATK2385
     :  'INPUT IDENTIFYING LABELS AND POWER OF R: Example',             AATK2386
     :  ' T 1( 2s, 2p)','FORMAT:  (A1,I2,2(1X,A3)) '                    AATK2387
      READ(5,'(A1,I2,1X,A3,1X,A3)') FUNC,K,EL1,EL2                      AATK2388
      CALL EPTR (EL,EL1,I1,*50)                                         AATK2389
      CALL EPTR (EL,EL2,I2,*50)                                         AATK2390
      TI = QUADR(I1,I2,K)                                               AATK2391
      WRITE(3,52) FUNC,K,EL1,EL2,TI                                     AATK2392
      PRINT 52, FUNC,K,EL1,EL2,TI                                       AATK2393
52    FORMAT(/15X,                                                      AATK2394
     :  'INTEGRAL  ',A1,I2,'(',A3,',',A3,') = ',1PD14.7,' a.u.'/)       AATK2395
      GO TO 4                                                           AATK2396
60    RETURN                                                            AATK2397
      END                                                               AATK2398
*                                                                       AATK2399
*     ------------------------------------------------------------------AATK2400
*               M E T H O D                                             AATK2401
*     ------------------------------------------------------------------AATK2402
*                                                                       AATK2403
*       Uses M1, M2, or M3 to solve the radial equation. If the input   AATK2404
*   data indicated METH(I) = 3, then this  solution  is  returned  to   AATK2405
*   DE.  Otherwise,  the routine searches for an acceptable  solution   AATK2406
*   which  is  both  positive  near  the  origin and has the required   AATK2407
*   number  of nodes.                                                   AATK2408
*                                                                       AATK2409
      SUBROUTINE METHD1(I)                                              AATK2410
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2411
      PARAMETER(NOD=220,NWFD=20)                                        AATK2412
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK2413
      LOGICAL V2,FIRST                                                  AATK2414
      LOGICAL FAIL,OMIT,REL,ALL,TRACE                                   AATK2415
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK2416
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK2417
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK2418
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK2419
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2420
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2421
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2422
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2423
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK2424
      COMMON P2(NOD),HQ(NOD),XX(NOD),V,B4,CN,C,XY,XP,                   AATK2425
     :     AZZ,PP,FN,EM,FM,EU,FU,DELTAE,M,NODE,MK,KK,NJ                 AATK2426
      DIMENSION P1(NOD)                                                 AATK2427
      EQUIVALENCE (PDE(1),P1(1))                                        AATK2428
*                                                                       AATK2429
*  *****  'FIRST' MUST BE 'TRUE' THE FIRST TIME SOLVE IS CALLED FOR     AATK2430
*  *****  POTENTIAL AND EXCHANGE TO BE COMPUTED                         AATK2431
*  *****  'EU' IS THE UPPER BOUND OF THE ENERGY PARAMETER               AATK2432
*  *****  'EM' IS THE MINIMUM VALUE OF THE ENERGY PARAMETER             AATK2433
*                                                                       AATK2434
      FIRST = .TRUE.                                                    AATK2435
      FAIL = .FALSE.                                                    AATK2436
      EM = D0                                                           AATK2437
      EU = ((Z - DMIN1(D5*S(I),D2*S(I)))/N(I))**2                       AATK2438
      FU = EU                                                           AATK2439
      MK = 0                                                            AATK2440
17    CALL SOLVE(I,FIRST,REL)                                           AATK2441
*                                                                       AATK2442
*  *****  IF KK EQUALS 3, OMIT THE NODE CHECKING                        AATK2443
*                                                                       AATK2444
      IF (KK .EQ. 3) GO TO 51                                           AATK2445
*                                                                       AATK2446
*  *****  COUNT THE NUMBER OF NODES                                     AATK2447
*                                                                       AATK2448
      MN = M                                                            AATK2449
      NC = NODEC(MN)                                                    AATK2450
      IF (TRACE) WRITE (6,99) EL(I),NC,MN,NJ,PDE(MN),ED,EU,EM,DELTAE    AATK2451
99    FORMAT(2X,A3,' NC =',I3,' MN =',I3,' NJ =',I3,' PDE(MN) =',       AATK2452
     :   D10.2,' ED =',D10.2,' EU =',D10.2,' EM =',D10.2,               AATK2453
     :   ' DELTAE =',D10.2)                                             AATK2454
*                                                                       AATK2455
*  *****  IF NODE COUNT IS OFF BY NO MORE THAN 1 AND DELTAE IS STILL    AATK2456
*  *****  QUITE LARGE, APPLY THE DELTAE CORRECTION                      AATK2457
*                                                                       AATK2458
      IF (IABS(NC-NODE) .EQ. 1 .AND. DABS(DELTAE/ED) .GT. 0.02D0)       AATK2459
     :      GO TO 46                                                    AATK2460
*                                                                       AATK2461
*  *****  BRANCH ACCORDING TO WHETHER THE NODE COUNT IS TOO SMALL,      AATK2462
*  *****  JUST RIGHT, OR TOO LARGE                                      AATK2463
*                                                                       AATK2464
12    IF (NC - NODE ) 8,9,10                                            AATK2465
*                                                                       AATK2466
*  *****  THE SOLUTION HAS THE CORRECT NUMBER OF NODES                  AATK2467
*                                                                       AATK2468
9     V2 = DABS(DELTAE) .LT. 1.D-3 .OR. DABS(DELTAE)/ED .LT. 1.D-5      AATK2469
      IF (PDE(MN) .LT. D0 .AND. .NOT. V2) GO TO 46                      AATK2470
      IF (PDE(MN) .GT. D0) GO TO 51                                     AATK2471
      DO 52 J = 1,NO                                                    AATK2472
52    PDE(J) = - PDE(J)                                                 AATK2473
      PP = -D2 - PP                                                     AATK2474
51    AZZ = AZD*(D1 + PP)                                               AATK2475
      E(I,I) = ED                                                       AATK2476
      RETURN                                                            AATK2477
*                                                                       AATK2478
*  *****  THE SOLUTION HAS TOO FEW NODES                                AATK2479
*                                                                       AATK2480
8     IF (PDE(MN) .LE. D0) GO TO 11                                     AATK2481
      DEL = D1 - ED/EU                                                  AATK2482
      EU = ED                                                           AATK2483
      IF ( DEL .LT. .05D0) FU = FU*((L(I)+1+NC)/FN)**2.5                AATK2484
      IF (DEL  .GE. .05D0) FU = ED*((L(I)+1+NC)/FN)**2.5                AATK2485
      IF (FU .LT. EM) FU = D5*(EU + EM)                                 AATK2486
      IF (DABS(FU - ED) .LT. 0.001D0) GO TO 27                          AATK2487
      ED = FU                                                           AATK2488
      GO TO 33                                                          AATK2489
*                                                                       AATK2490
*  *****  TRY A NEW VALUE OF ED WHICH MUST LIE WITHIN THE UPPER AND     AATK2491
*  *****  LOWER BOUND                                                   AATK2492
*                                                                       AATK2493
11    EDP = ED                                                          AATK2494
      ED = ED*((L(I)+1+NC)/FN)**2.5                                     AATK2495
      IF (ED .GE. EU ) ED = D5*(EU + EDP)                               AATK2496
      IF (ED .LE. EM ) ED = D5*(EM + EDP)                               AATK2497
33    MK = MK + 1                                                       AATK2498
      IF ( EU .LE. EM ) WRITE(6,30) EM,EU,ED                            AATK2499
30    FORMAT(6X,48HWARNING: DIFFICULTY WITH NODE COUNTING PROCEDURE/    AATK2500
     :   6X,42HLOWER BOUND ON ED GREATER THAN UPPER BOUND/              AATK2501
     :   6X,5HEL = ,F10.6,7H  EU = ,F10.6,7H  ED = ,F10.6)              AATK2502
      FIRST = .FALSE.                                                   AATK2503
      IF ( MK .GT. 3*N(I) .OR. EU-EM .LT. FN**(-3)) GO TO 27            AATK2504
      GO TO 17                                                          AATK2505
*                                                                       AATK2506
*  *****  THE SOLUTION HAS TOO MANY NODES                               AATK2507
*                                                                       AATK2508
10    IF (PDE(MN) .LT. D0) GO TO 11                                     AATK2509
      DEL = D1 - EM/ED                                                  AATK2510
      EM = ED                                                           AATK2511
      IF (DEL .LT. 0.05D0) FM = FM*((L(I)+1+NC)/FN)**2.5                AATK2512
      IF (DEL .GE. 0.05D0) FM = ED*((L(I)+1+NC)/FN)**2.5                AATK2513
      IF (FM .GT. EU) FM = D5*(EU + EM)                                 AATK2514
      IF (DABS(FM - ED) .LT. 0.001D0) GO TO 27                          AATK2515
      ED = FM                                                           AATK2516
      GO TO 33                                                          AATK2517
*                                                                       AATK2518
*  *****  ADJUST ENERGY TO LIE BETWEEN UPPER AND LOWER BOUND            AATK2519
*                                                                       AATK2520
46    ED = ED - DELTAE                                                  AATK2521
      IF ( ED .GE. EM .AND. ED .LE. EU ) GO TO 33                       AATK2522
      EDP = ED                                                          AATK2523
      IF ( NC-NODE .NE. 0 ) ED = (ED+DELTAE)*((L(I)+1+NC)/FN)**2.5      AATK2524
      IF ( ED .GE. EM .AND. ED .LE. EU ) GO TO 33                       AATK2525
      ED = EDP + DELTAE + DELTAE                                        AATK2526
      IF ( ED .GE. EM .AND. ED .LE. EU ) GO TO 33                       AATK2527
      ED = ED -DELTAE                                                   AATK2528
      DELTAE = D5*DELTAE                                                AATK2529
      GO TO 46                                                          AATK2530
*                                                                       AATK2531
*  *****  METHOD WAS UNABLE TO FIND AN ACCEPTABLE SOLUTION              AATK2532
*                                                                       AATK2533
27    WRITE (6,28) KK,EL(I),NC,NJ,ED,EM,EU                              AATK2534
28    FORMAT(10X,6HMETHOD,I2,38H UNABLE TO SOLVE EQUATION FOR ELECTRON, AATK2535
     :   A3/10X,5HNC = ,I3,3X,5HNJ = ,I3,3X,5HED = ,F10.6,3X,5HEL = ,   AATK2536
     :   F10.6,3X,5HEU = ,F10.6)                                        AATK2537
      FAIL = .TRUE.                                                     AATK2538
      RETURN                                                            AATK2539
      END                                                               AATK2540
                                                                        AATK2541
*                                                                       AATK2542
*     ------------------------------------------------------------------AATK2543
*               N M R V S                                               AATK2544
*     ------------------------------------------------------------------AATK2545
*                                                                       AATK2546
*       Given two starting values, PDE(1) and PDE(2), values of PDE(j), AATK2547
*   j=3,4,...,NJ+1 are obtained by outward integration of               AATK2548
*               Y" = YR y + F                                           AATK2549
*   using the discretization  of  Eq.  (6-27 )  with  the  difference   AATK2550
*   correction.  With PDE(NJ) given, the tail procedure is applied to   AATK2551
*   PDE(j),j=NJ+1,  NJ+2,...,MM, where MM is determined automatically   AATK2552
*   and DELTA is the difference between  PDE(NJ+1)  for  outward  and   AATK2553
*   inward integration. (See Eq 6-32, 6-33, and 6-37 for further        AATK2554
*   details.)                                                           AATK2555
*                                                                       AATK2556
*                                                                       AATK2557
      SUBROUTINE NMRVS(NJ,DELTA,MM,PDE,F)                               AATK2558
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2559
      PARAMETER(NOD=220,NWFD=20)                                        AATK2560
      DIMENSION PDE(NOD),F(NOD),A(150),D(150)                           AATK2561
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2562
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2563
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2564
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2565
      EQUIVALENCE (G,G3)                                                AATK2566
*                                                                       AATK2567
*  *****  INTEGRATE OUTWARD TO NJ+1                                     AATK2568
*                                                                       AATK2569
      Y1 = PDE(1)                                                       AATK2570
      Y2= PDE(2)                                                        AATK2571
      G1 = YR(1)                                                        AATK2572
      G2 = YR(2)                                                        AATK2573
      M = NJ + 1                                                        AATK2574
      DO 1 I = 3,M                                                      AATK2575
      G3 = YR(I)                                                        AATK2576
      Y3 = (Y2+Y2-Y1 + (D10*G2*Y2 + G1*Y1) + F(I-1)) / (D1 - G3)        AATK2577
      PDE(I) = Y3                                                       AATK2578
      Y1 = Y2                                                           AATK2579
      Y2 = Y3                                                           AATK2580
      G1 = G2                                                           AATK2581
1     G2 = G3                                                           AATK2582
      DELTA = Y3                                                        AATK2583
*                                                                       AATK2584
*  *****  APPLY THE TAIL PROCEDURE                                      AATK2585
*                                                                       AATK2586
      K = 1                                                             AATK2587
      PDE(M) = -(D1 - G1)*Y1 + F(M)                                     AATK2588
      A(1) = D1 - G                                                     AATK2589
      D(1) = -(D2 + D10*G)                                              AATK2590
22    RATIO = A(K)/D(K)                                                 AATK2591
*                                                                       AATK2592
*  *****  THE INTEGER 149 IN THE NEXT STATEMENT IS THE DIMENSION OF A   AATK2593
*  *****  MINUS 1                                                       AATK2594
*                                                                       AATK2595
      IF (K .GE. (150)-1 .OR. M .EQ. ND) GO TO 23                       AATK2596
      K = K +1                                                          AATK2597
      M = M+1                                                           AATK2598
      G = YR(M)                                                         AATK2599
      A(K) = D1 - G                                                     AATK2600
      D(K) = -(D2 + D10*G) - A(K)*RATIO                                 AATK2601
      PDE(M) = -PDE(M-1)*RATIO + F(M)                                   AATK2602
      IF (DABS(PDE(M))+DABS(PDE(M-1)) .GT. TOL .OR. K .LT. 9) GO TO 22  AATK2603
20    CON =DSQRT(EH)*DEXP(-DSQRT(DABS(G/CH-.25)/RR(M))*(R(M+1)-R(M)))   AATK2604
      PDE(M) = PDE(M)/(D(K) + CON*(D1-  YR(M+1)))                       AATK2605
      J = M+1                                                           AATK2606
      DO 2 I= J,NO                                                      AATK2607
2     PDE(I) = D0                                                       AATK2608
      DO 3 J = 2,K                                                      AATK2609
      I = M-J+1                                                         AATK2610
      II = K-J+1                                                        AATK2611
3     PDE(I) = (PDE(I)-A(II+1)*PDE(I+1))/D(II)                          AATK2612
*                                                                       AATK2613
*  *****  SET DELTA = DIFFERENCE OF THE TWO SOLUTIONS AT NJ+1           AATK2614
*  *****         MM = NUMBER OF POINTS IN THE RANGE OF THE SOLUTION     AATK2615
*                                                                       AATK2616
      DELTA = DELTA - PDE(I)                                            AATK2617
      MM = M                                                            AATK2618
      RETURN                                                            AATK2619
23    WRITE (6,24)                                                      AATK2620
24    FORMAT(6X,52HWARNING: FUNCTIONS TRUNCATED BY NMRVS IN TAIL REGION)AATK2621
      GO TO 20                                                          AATK2622
      END                                                               AATK2623
*                                                                       AATK2624
*     ------------------------------------------------------------------AATK2625
*               N O D E C                                               AATK2626
*     ------------------------------------------------------------------AATK2627
*                                                                       AATK2628
*      Counts the number of nodes of the function PDE(j) in the range   AATK2629
*   j = 40,...,M-10.   The node counting procedure counts the local max AATK2630
*   and min values.   Only nodes between sufficiently large max and     AATK2631
*   min values are counted.                                             AATK2632
*                                                                       AATK2633
*                                                                       AATK2634
      FUNCTION NODEC(M)                                                 AATK2635
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2636
      PARAMETER(NOD=220,NWFD=20)                                        AATK2637
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK2638
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK2639
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2640
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2641
*                                                                       AATK2642
*   ***** FIND MAX|PDE(J)|                                              AATK2643
*                                                                       AATK2644
      MM = M - 10                                                       AATK2645
      DM = 0.D0                                                         AATK2646
      DO 1 J = 40,MM                                                    AATK2647
1     DM = DMAX1(DM, DABS(PDE(J)))                                      AATK2648
*                                                                       AATK2649
*   *****  COUNT THE NUMBER OF LOCAL MAX OR MIN'S                       AATK2650
*                                                                       AATK2651
      NCC = 0                                                           AATK2652
      SIGN = 0.D0                                                       AATK2653
      DIFF1 = PDE(40) - PDE(39)                                         AATK2654
      DO 2 J = 40, MM                                                   AATK2655
      DIFF2 = PDE(J+1) - PDE(J)                                         AATK2656
      IF (DIFF2*DIFF1 .GT. 0.D0 .OR. DIFF1 .EQ. 0.D0) GO TO 2           AATK2657
*                                                                       AATK2658
*   *****  A MAX OR MIN HAS BEEN FOUND.   TEST IF IT IS                 AATK2659
*          SUFFICIENTLY LARGE                                           AATK2660
*                                                                       AATK2661
      IF ( DABS(PDE(J))/DM .LT. 0.05D0 ) GO TO 2                        AATK2662
*                                                                       AATK2663
*   ***** CHECK IF THIS IS THE FIRST SIGNIFICANT MAXIMUM                AATK2664
*                                                                       AATK2665
      IF (SIGN .NE. 0.D0 ) GO TO 4                                      AATK2666
      M = J                                                             AATK2667
      GO TO 3                                                           AATK2668
*                                                                       AATK2669
*   ***** IF NOT THE FIRST, TEST WHETHER A SIGN CHANGE HAS              AATK2670
*         OCCURRED SINCE THE LAST SIGNIFICANT MAX OR MIN                AATK2671
*                                                                       AATK2672
4     IF (PDE(J)*SIGN .GT. 0.D0 ) GO TO 2                               AATK2673
      NCC = NCC + 1                                                     AATK2674
*                                                                       AATK2675
*   ***** RESET FOR THE NEXT NODE                                       AATK2676
*                                                                       AATK2677
3     SIGN = PDE(J)                                                     AATK2678
2     DIFF1 = DIFF2                                                     AATK2679
      NODEC = NCC                                                       AATK2680
      RETURN                                                            AATK2681
      END                                                               AATK2682
*                                                                       AATK2683
*     ------------------------------------------------------------------AATK2684
*               O R T H O G                                             AATK2685
*     ------------------------------------------------------------------AATK2686
*                                                                       AATK2687
*       This routine orthogonalizes the set of radial functions when an AATK2688
*   orthogonality constraint applies.  A Gram-Schmidt type of  process  AATK2689
*   is used.                                                            AATK2690
*                                                                       AATK2691
      SUBROUTINE ORTHOG                                                 AATK2692
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK2693
      PARAMETER(NOD=220,NWFD=20)                                        AATK2694
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK2695
      LOGICAL FAIL,OMIT,REL,ALL,TRACE,OTHER,CHANGE                      AATK2696
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK2697
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2698
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2699
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2700
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2701
      COMMON P2(NOD),HQ(NOD),XX(NOD),V,B4,CN,C,XY,XP,                   AATK2702
     :     AZZ,PP,FN,EM,FM,EU,FU,DELTAE,M,NODE,MK,KK,NJ                 AATK2703
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK2704
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK2705
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK2706
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK2707
*                                                                       AATK2708
      IF (NWF .EQ. 1 .OR. IB .GT. NWF) RETURN                           AATK2709
      WRITE (6,26)                                                      AATK2710
26    FORMAT(/)                                                         AATK2711
      II = MAX0(2,IB)                                                   AATK2712
      DO 2 I = II,NWF                                                   AATK2713
         CHANGE = .FALSE.                                               AATK2714
         AZZ = AZ(I)                                                    AATK2715
         DO 60 J = 1,I-1                                                AATK2716
         IF (E(I,J) .NE. D0 ) THEN                                      AATK2717
*                                                                       AATK2718
*        ORTHOGONALITY CONDITION APPLIES                                AATK2719
*                                                                       AATK2720
            C = QUADR(I,J,0)                                            AATK2721
            IF (DABS(C) .GT. 1.D-10) THEN                               AATK2722
                WRITE(6,63) EL(J),EL(I),C                               AATK2723
63              FORMAT(6X,'<',A3,'|',A3,'>=',1PD8.1)                    AATK2724
                M = MAX0(M,MAX(J))                                      AATK2725
                DO 64 JJ = 1,M                                          AATK2726
                   P(JJ,I) = P(JJ,I) - C*P(JJ,J)                        AATK2727
64              CONTINUE                                                AATK2728
                AZZ = AZZ - C*AZ(J)                                     AATK2729
                CHANGE = .TRUE.                                         AATK2730
            END IF                                                      AATK2731
         END IF                                                         AATK2732
60       CONTINUE                                                       AATK2733
         IF (CHANGE) THEN                                               AATK2734
            PNN = DSQRT(QUADR(I,I,0))                                   AATK2735
         IF (P(1,I) .LT. D0) PNN = - PNN                                AATK2736
         DO 66 JJ = 1,M                                                 AATK2737
            P(JJ,I) = P(JJ,I)/PNN                                       AATK2738
66       CONTINUE                                                       AATK2739
         AZZ = AZZ/PNN                                                  AATK2740
         M = NO                                                         AATK2741
67       IF (DABS(P(M,I)) .LT. 1.D-15) THEN                             AATK2742
            P(M,I) = D0                                                 AATK2743
            M = M-1                                                     AATK2744
            GO TO 67                                                    AATK2745
         END IF                                                         AATK2746
         MAX(I) = M                                                     AATK2747
         AZ(I) = AZZ                                                    AATK2748
      END IF                                                            AATK2749
2     CONTINUE                                                          AATK2750
      RETURN                                                            AATK2751
      END                                                               AATK2752
*                                                                       AATK2753
*     ------------------------------------------------------------------AATK2754
*               O U T P U T                                             AATK2755
*     ------------------------------------------------------------------AATK2756
*                                                                       AATK2757
*       The radial functions and orthogonality integrals are printed,   AATK2758
*   if PRINT is .TRUE.   The  functions  will  also  be  punched  (or   AATK2759
*   stored) on unit OUF, if OUF .NE. 0.                                 AATK2760
*                                                                       AATK2761
      SUBROUTINE OUTPUT(PRINT)                                          AATK2762
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK2763
      PARAMETER(NOD=220,NWFD=20)                                        AATK2764
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK2765
      LOGICAL PRINT                                                     AATK2766
      INTEGER OUF                                                       AATK2767
      COMMON /INOUT/ IUF,OUF                                            AATK2768
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK2769
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK2770
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2771
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2772
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2773
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2774
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK2775
      DIMENSION OUT(8)                                                  AATK2776
      IF ( .NOT. PRINT ) GO TO 30                                       AATK2777
*                                                                       AATK2778
*  *****  PRINT RADIAL FUNCTIONS, 7 PER PAGE                            AATK2779
*                                                                       AATK2780
      ML = IB                                                           AATK2781
2     MU = MIN0(ML+7,NWF)                                               AATK2782
      I = MU - ML + 1                                                   AATK2783
      MX = 0                                                            AATK2784
      DO 1 J = ML,MU                                                    AATK2785
1     MX = MAX0(MX,MAX(J))                                              AATK2786
      WRITE (3,5) ATOM,TERM,(EL(J),J=ML,MU)                             AATK2787
5     FORMAT(1H1,9X,19HWAVE FUNCTIONS FOR  ,2A6//10X,1HR,8(10X,A3))     AATK2788
      K= 0                                                              AATK2789
      KK = 0                                                            AATK2790
      DO 6 J = 1,MX                                                     AATK2791
      DO 9 JJ = ML,MU                                                   AATK2792
      IJ = JJ - ML + 1                                                  AATK2793
9     OUT(IJ) = P(J,JJ)*R2(J)                                           AATK2794
      K = K+1                                                           AATK2795
      IF (K .LE. 10) GO TO 6                                            AATK2796
      K = 1                                                             AATK2797
      KK = KK+1                                                         AATK2798
      IF (KK .LT. 5) GO TO 21                                           AATK2799
      KK = 0                                                            AATK2800
      WRITE (3,23)                                                      AATK2801
23    FORMAT(1H1//)                                                     AATK2802
      GO TO 6                                                           AATK2803
21    WRITE (3,8)                                                       AATK2804
8     FORMAT(1X)                                                        AATK2805
6     WRITE (3,10) R(J),(OUT(JJ),JJ=1,I)                                AATK2806
10    FORMAT(F13.5,F15.6,7F13.6)                                        AATK2807
      DO 15 J = ML,MU                                                   AATK2808
      IJ = J - ML + 1                                                   AATK2809
15    OUT(IJ) = DPM(J)                                                  AATK2810
      WRITE (3,16) (OUT(J),J=1,I)                                       AATK2811
16    FORMAT(4X,10HMAX. DIFF. ,F15.7,7F13.7)                            AATK2812
      ML = ML+8                                                         AATK2813
      IF (ML .LE. NWF) GO TO 2                                          AATK2814
30    IF ( OUF .EQ. 0) GO TO 14                                         AATK2815
*                                                                       AATK2816
*  *****  OUTPUT FUNCTIONS ON UNIT OUF FOR FUTURE INPUT                 AATK2817
*                                                                       AATK2818
      DO 3 I = 1,NWF                                                    AATK2819
      MX = MAX(I)                                                       AATK2820
      WRITE (OUF) ATOM,TERM,EL(I),MX,Z,E(I,I),EK(I),AZ(I),              AATK2821
     :   (P(J,I),J=1,MX)                                                AATK2822
3     CONTINUE                                                          AATK2823
*                                                                       AATK2824
14    RETURN                                                            AATK2825
      END                                                               AATK2826
*                                                                       AATK2827
*     ------------------------------------------------------------------AATK2828
*               P O T L                                                 AATK2829
*     ------------------------------------------------------------------AATK2830
*                                                                       AATK2831
*       Computes and stores the potential function                      AATK2832
*                              2(k-1)                                   AATK2833
*              YR = SUM  a    Y      (j,j;r)                            AATK2834
*                   j,k   ijk                                           AATK2835
*                                                                       AATK2836
      SUBROUTINE POTL(I,REL)                                            AATK2837
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK2838
      PARAMETER(NOD=220,NWFD=20)                                        AATK2839
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2840
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2841
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2842
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2843
      LOGICAL REL                                                       AATK2844
      DO 1 J=1,NO                                                       AATK2845
1     YR(J) = D0                                                        AATK2846
      DO 2 J=1,NWF                                                      AATK2847
      DO 5 K = 0,2*MIN0(L(I),L(J)),2                                    AATK2848
      C = A(I,J,K)                                                      AATK2849
      IF (DABS(C) .LE. 1.D-8) GO TO 5                                   AATK2850
      CALL YKF(J,J,K,REL)                                               AATK2851
      DO 7 JJ=1,NO                                                      AATK2852
7     YR(JJ) = YR(JJ) + C*YK(JJ)                                        AATK2853
5     CONTINUE                                                          AATK2854
2     CONTINUE                                                          AATK2855
      RETURN                                                            AATK2856
      END                                                               AATK2857
*                                                                       AATK2858
*     ------------------------------------------------------------------AATK2859
*               Q U A D                                                 AATK2860
*     ------------------------------------------------------------------AATK2861
*                                                                       AATK2862
*       Evaluates the integral of F(r)G(r) with respect to r , where    AATK2863
*   F(r) and G(r) have the same asymptotic properties as P (r).   The   AATK2864
*                                                         i             AATK2865
*   composite Simpson's rule is used.   The integrand is zero for r >   AATK2866
*   r  .                                                                AATK2867
*    M                                                                  AATK2868
*                                                                       AATK2869
      DOUBLE PRECISION FUNCTION QUAD(I,M,F,G)                           AATK2870
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK2871
      PARAMETER(NOD=220,NWFD=20)                                        AATK2872
      DIMENSION F(NOD),G(NOD)                                           AATK2873
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2874
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2875
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2876
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2877
      D = (D1 + D5*Z*R(1))/(H1*(2*L(I) + 3))                            AATK2878
      QUAD = RR(1)* F(1)*G(1)*( D -D5)                                  AATK2879
      QUAD2 = D0                                                        AATK2880
      DO 1 J = 2,M,2                                                    AATK2881
      QUAD = QUAD + RR(J-1)*F(J-1)*G(J-1)                               AATK2882
      QUAD2 = QUAD2 + RR(J)*F(J)*G(J)                                   AATK2883
1     CONTINUE                                                          AATK2884
      QUAD = H1*(QUAD + D2*QUAD2)                                       AATK2885
      RETURN                                                            AATK2886
      END                                                               AATK2887
*                                                                       AATK2888
*     ------------------------------------------------------------------AATK2889
*                 Q U A D R                                             AATK2890
*     ------------------------------------------------------------------AATK2891
*                                                                       AATK2892
*                                   kk                                  AATK2893
*       Evaluates the integral of  r   P (r) P (r) with respect to r    AATK2894
*                                       i     j                         AATK2895
*                                                                       AATK2896
      DOUBLE PRECISION FUNCTION QUADR(I,J,KK)                           AATK2897
      PARAMETER (NOD=220,NWFD=20)                                       AATK2898
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2899
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2900
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2901
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2902
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2903
      K = KK + 2                                                        AATK2904
      LI = L(I)                                                         AATK2905
      LJ = L(J)                                                         AATK2906
      DEN = LI + LJ + 1 + K                                             AATK2907
      ZR = Z*R(4)                                                       AATK2908
      BI = (P(4,I)/(AZ(I)*R2(4)*R(4)**LI) - D1+ZR/(LI+1) )/ZR**2        AATK2909
      BJ = (P(4,J)/(AZ(J)*R2(4)*R(4)**LJ) - D1+ZR/(LJ+1) )/ZR**2        AATK2910
      ALPHA= (D1/(LI + 1) + D1/(LJ + 1))/(DEN + D1)                     AATK2911
      ZR = Z*R(1)                                                       AATK2912
      BETA = (DEN+D1)*ALPHA**2 - D2*(BI+BJ+D1/((LI+1)*(LJ+1)))/(DEN+D2) AATK2913
      D = P(1,I)*P(1,J)*R(1)**K*(((BETA*ZR+ALPHA)*ZR+D1)/(DEN*H1)+D5)   AATK2914
      DD = D0                                                           AATK2915
      M = MIN0(MAX(I),MAX(J)) - 1                                       AATK2916
      DO 1 JJ = 2,M,2                                                   AATK2917
      JP = JJ + 1                                                       AATK2918
      D = D +P(JP,I)*P(JP,J)*R(JP)**K                                   AATK2919
      DD = DD + P(JJ,I)*P(JJ,J)*R(JJ)**K                                AATK2920
1     CONTINUE                                                          AATK2921
      QUADR = H1*(D + D2*DD)                                            AATK2922
      RETURN                                                            AATK2923
      END                                                               AATK2924
*                                                                       AATK2925
*     ------------------------------------------------------------------AATK2926
*                 Q U A D S                                             AATK2927
*     ------------------------------------------------------------------AATK2928
*                                                                       AATK2929
*                                       kk                              AATK2930
*       Evaluates the integral of  (1/r)   YK(r) P (r) P (r)  with      AATK2931
*                                                 i     j               AATK2932
*   respect to r.                                                       AATK2933
*                                                                       AATK2934
      DOUBLE PRECISION FUNCTION  QUADS(I,J,KK)                          AATK2935
      PARAMETER (NOD=220,NWFD=20)                                       AATK2936
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK2937
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK2938
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK2939
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK2940
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK2941
      DEN = L(I) + L(J) + 3                                             AATK2942
      K = 2 - KK                                                        AATK2943
      CD = D1 + Z*R(1)*(DEN-D1)/((DEN+D1)*((L(I)+1)*(L(J)+1)))          AATK2944
      D = YK(1)*P(1,I)*P(1,J)*R(1)**K*( CD/(DEN*H1)+ D5)                AATK2945
      DD = D0                                                           AATK2946
      MX = MIN0(MAX(I),MAX(J)) - 1                                      AATK2947
      DO 1 M = 2,MX,2                                                   AATK2948
      DD = DD + YK(M)*P(M,I)*P(M,J)*R(M)**K                             AATK2949
      D= D+  YK(M+1)*P(M+1,I)*P(M+1,J)*R(M+1)**K                        AATK2950
1     CONTINUE                                                          AATK2951
      QUADS = H1*(D + D2*DD)                                            AATK2952
      RETURN                                                            AATK2953
      END                                                               AATK2954
*                                                                       AATK2955
*     ------------------------------------------------------------------AATK2956
*               R E F O R M                                             AATK2957
*     ------------------------------------------------------------------AATK2958
*                                                                       AATK2959
*     Convert the free-format STR1 to the fixed 5(1X,A3,1X,I4,1X) formatAATK2960
*     for STR2                                                          AATK2961
*                                                                       AATK2962
      SUBROUTINE REFORM(STR1,STR2)                                      AATK2963
      CHARACTER*50 STR1,STR2,BLANK                                      AATK2964
      DATA                   BLANK/'   '/                               AATK2965
*                                                                       AATK2966
    1 I = 0                                                             AATK2967
      STR2 = BLANK                                                      AATK2968
      IS = 0                                                            AATK2969
    2 JS = INDEX(STR1(IS+1:),'(')                                       AATK2970
      IF (JS .NE. 0) THEN                                               AATK2971
         IF (JS .GT. 5) GO TO 10                                        AATK2972
         I = I+5                                                        AATK2973
         STR2(I-JS+1:I) = STR1(IS+1:IS+JS)                              AATK2974
         IS = IS + JS                                                   AATK2975
         JS = INDEX(STR1(IS+1:),')')                                    AATK2976
         IF (JS .EQ. 0 .OR. JS .GT. 5) GO TO 10                         AATK2977
         I = I+5                                                        AATK2978
         STR2(I-JS+1:I) = STR1(IS+1:IS+JS)                              AATK2979
         IS = IS + JS                                                   AATK2980
         GO TO 2                                                        AATK2981
      END IF                                                            AATK2982
      RETURN                                                            AATK2983
   10 PRINT *,' Error in ',STR1,': Re-enter'                            AATK2984
      READ '(A)',STR1                                                   AATK2985
      GO TO 1                                                           AATK2986
      END                                                               AATK2987
*                                                                       AATK2988
*   --------------------------------------------------------------------AATK2989
*               R E O R D                                               AATK2990
*   --------------------------------------------------------------------AATK2991
*                                                                       AATK2992
*       Reorder the list of first appearance so that the functions to beAATK2993
*   iterated appear last in the list.                                   AATK2994
*                                                                       AATK2995
        SUBROUTINE REORD(OF, ELC, NWF, IERR)                            AATK2996
        CHARACTER*3 OF(30), ELC                                         AATK2997
*                                                                       AATK2998
        IERR = 1                                                        AATK2999
        CALL EPTR(OF, ELC, I, *99)                                      AATK3000
        DO 10 J = I, NWF-1                                              AATK3001
           OF(J) = OF(J+1)                                              AATK3002
10      CONTINUE                                                        AATK3003
        OF(NWF) = ELC                                                   AATK3004
        IERR = 0                                                        AATK3005
99      RETURN                                                          AATK3006
        END                                                             AATK3007
*                                                                       AATK3008
*                                                                       AATK3009
*     ------------------------------------------------------------------AATK3010
*                 R K                                                   AATK3011
*     ------------------------------------------------------------------AATK3012
*                                                                       AATK3013
*                   k                                                   AATK3014
*       Evaluates  R (i, j; ii, jj)                                     AATK3015
*                                                                       AATK3016
      DOUBLE PRECISION FUNCTION RK(I,J,II,JJ,K,REL)                     AATK3017
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK3018
      LOGICAL REL                                                       AATK3019
      CALL YKF(I,II,K,REL)                                              AATK3020
      RK = QUADS(J,JJ,1)                                                AATK3021
      RETURN                                                            AATK3022
      END                                                               AATK3023
*                                                                       AATK3024
*     ------------------------------------------------------------------AATK3025
*                R M E                                                  AATK3026
*     ------------------------------------------------------------------AATK3027
*                                                                       AATK3028
*                                                                       AATK3029
      DOUBLE PRECISION FUNCTION RME(L,LP,K)                             AATK3030
*                                                                       AATK3031
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK3032
*                                                                       AATK3033
      COMMON/FACT/GAM(100)                                              AATK3034
*                                                                       AATK3035
*--- EVALUATES THE REDUCED MATRIX ELEMENT (L//C(K)//LP)  -  SEE FANO    AATK3036
*    AND RACAH, IRREDUCIBLE TENSORIAL SETS, CHAP. 14, P. 81             AATK3037
*                                                                       AATK3038
      IF (MIN0(L,LP) .EQ. 0) THEN                                       AATK3039
         RME = 1.D0                                                     AATK3040
       ELSE IF ( K .EQ. 0) THEN                                         AATK3041
         RME = 2*L+1                                                    AATK3042
         RME = DSQRT(RME)                                               AATK3043
       ELSE                                                             AATK3044
         I2G=L+LP+K                                                     AATK3045
         IG=I2G/2                                                       AATK3046
         IF (I2G - 2*IG .NE. 0) THEN                                    AATK3047
             RME = 0.D0                                                 AATK3048
         ELSE                                                           AATK3049
            I1=IG-L                                                     AATK3050
            I2=IG-LP                                                    AATK3051
            I3=IG-K                                                     AATK3052
            QUSQRT=(2*L+1)*(2*LP+1)                                     AATK3053
            RME=DSQRT(QUSQRT)*DEXP((GAM(2*I1+1)+GAM(2*I2+1)+GAM(2*I3+1)-AATK3054
     :        GAM(I2G+2))/2.D0 +GAM(IG+1)-GAM(I1+1)-GAM(I2+1)-GAM(I3+1))AATK3055
         END IF                                                         AATK3056
      END IF                                                            AATK3057
      RETURN                                                            AATK3058
      END                                                               AATK3059
*                                                                       AATK3060
*     ------------------------------------------------------------------AATK3061
*               R O T A T E                                             AATK3062
*     ------------------------------------------------------------------AATK3063
*                                                                       AATK3064
*        This routine analyses the energy expression to determine the   AATK3065
*   stationary condition with respect to rotation of orbials i and j.   AATK3066
*   If the condition is zero, the off-diagonal energy parameters may    AATK3067
*   be set to zero;  otherwise the orbials are rotated so as to satisfy AATK3068
*   the stationay condition to first order in the perturbation.         AATK3069
*                                                                       AATK3070
*                                                                       AATK3071
      SUBROUTINE ROTATE(I,J)                                            AATK3072
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3073
      PARAMETER(NOD=220,NWFD=20)                                        AATK3074
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK3075
      LOGICAL FAIL,OMIT,REL,ALL,TRACE                                   AATK3076
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK3077
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3078
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3079
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3080
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3081
      COMMON QI,QJ,G,DI,DJ,DII,DJJ,DIJ,DJI                              AATK3082
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK3083
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK3084
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK3085
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK3086
      ALL = .TRUE.                                                      AATK3087
      G = D0                                                            AATK3088
      DG = D0                                                           AATK3089
      QI = SUM(I)                                                       AATK3090
      QJ = SUM(J)                                                       AATK3091
      IF (QI .EQ. D2*(2*L(I)+1) .AND. QJ .EQ. D2*(2*L(J)+1))            AATK3092
     :   GO TO 44                                                       AATK3093
      IF (DABS(QI - QJ) .LT. 1.D-14) GO TO 16                           AATK3094
      C = D5*(QI - QJ)                                                  AATK3095
      G = G -C*HL(EL,I,J,REL)                                           AATK3096
      DG = DG -C*(HL(EL,I,I,REL) - HL(EL,J,J,REL))                      AATK3097
*                                                                       AATK3098
16    DO 13 K = 0,2*L(I),2                                              AATK3099
      C = QI*(A(I,I,K) - A(I,J,K) - B(I,J,K))                           AATK3100
      IF (DABS(C) .LT. 1.D-8) GO TO 21                                  AATK3101
      G = G  + C*RK(I,I,I,J,K,REL)                                      AATK3102
      FKII = FK(I,I,K,REL)                                              AATK3103
      FKIJ = FK(I,J,K,REL)                                              AATK3104
      GKIJ = GK(I,J,K,REL)                                              AATK3105
      DG = DG +C*(FKII - FKIJ - D2*GKIJ)                                AATK3106
21    CJ = QJ*(A(J,J,K) - A(J,I,K) - B(J,I,K))                          AATK3107
      IF (DABS(CJ) .LT. 1.D-8) GO TO 13                                 AATK3108
      FKJJ = FK(J,J,K,REL)                                              AATK3109
      IF (DABS(C) .GE. 1.D-8) GO TO 22                                  AATK3110
      FKIJ = FK(I,J,K,REL)                                              AATK3111
      GKIJ = GK(I,J,K,REL)                                              AATK3112
22    G = G - CJ*RK(J,J,J,I,K,REL)                                      AATK3113
      DG = DG + CJ*(FKJJ -FKIJ - D2*GKIJ)                               AATK3114
13    CONTINUE                                                          AATK3115
      DO 14 M = 1,NWF                                                   AATK3116
      IF (M .EQ. I .OR. M.EQ. J) GO TO 14                               AATK3117
      DO 15 K = 0,2*MIN0(L(I),L(M)),2                                   AATK3118
      C = A(I,M,K)*QI - A(J,M,K)*QJ                                     AATK3119
      IF (DABS(C) .LT. 1.D-8) GO TO 23                                  AATK3120
      G = G + C*RK(I,M,J,M,K,REL)                                       AATK3121
      DG = DG + C*(FK(I,M,K,REL) - FK(J,M,K,REL))                       AATK3122
23    KK = IABS(L(I)-L(M)) + K                                          AATK3123
      C = B(I,M,KK)*QI - B(J,M,KK)*QJ                                   AATK3124
      IF  (DABS(C) .LT. 1.D-8) GO TO 15                                 AATK3125
      G = G + C*RK(I,J,M,M,KK,REL)                                      AATK3126
      DG = DG + C*(GK(I,M,KK,REL) - GK(J,M,KK,REL))                     AATK3127
15    CONTINUE                                                          AATK3128
14    CONTINUE                                                          AATK3129
      IF (DABS(QI-QJ) + DABS(G) + DABS(DG)                              AATK3130
     :   .LE. 2.D-8 ) GO TO 44                                          AATK3131
101   IF (DABS(G)+DABS(DG) .GT. 1.D-8 .OR. DABS(E(I,J)) .GT. 2.D-5) THENAATK3132
         EPS = G/DG                                                     AATK3133
         EPS = DSIGN(DMIN1(DABS(EPS),0.2D0),EPS)                        AATK3134
         DD = DSQRT(D1 + EPS*EPS)                                       AATK3135
         DO 41 JJ = 1,NO                                                AATK3136
            PI = (P(JJ,I) + EPS*P(JJ,J))/DD                             AATK3137
            P(JJ,J) = (P(JJ,J) - EPS*P(JJ,I))/DD                        AATK3138
41          P(JJ,I) = PI                                                AATK3139
      ELSE                                                              AATK3140
         EPS = D0                                                       AATK3141
      END IF                                                            AATK3142
      WRITE (6,100) EL(I),EL(J),G,EL(I),EL(J),DG,EPS                    AATK3143
100   FORMAT(10X,'C(',2A3,') =',F12.5,3X,'V(',2A3,') =',F12.5,          AATK3144
     :       3X,'EPS =',F9.6)                                           AATK3145
      RETURN                                                            AATK3146
*                                                                       AATK3147
*  *****  THE ENERGY IS STATIONARY WITH RESPECT TO ROTATIONS            AATK3148
*                                                                       AATK3149
44    E(I,J) = 1.D-10                                                   AATK3150
      E(J,I) = 1.D-10                                                   AATK3151
      RETURN                                                            AATK3152
      END                                                               AATK3153
*                                                                       AATK3154
*     ------------------------------------------------------------------AATK3155
*               S C A L E                                               AATK3156
*     ------------------------------------------------------------------AATK3157
*                                                                       AATK3158
*       The current radial functions are scaled according to the        AATK3159
*   procedures of Sec. 7-2  .   Values of AZ and E(I,I), the starting   AATK3160
*   values and the diagonal energy parameters are also scaled.          AATK3161
*                                                                       AATK3162
*                                                                       AATK3163
      SUBROUTINE SCALE(ZZ)                                              AATK3164
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3165
      PARAMETER(NOD=220,NWFD=20)                                        AATK3166
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3167
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3168
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3169
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3170
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK3171
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK3172
      COMMON RATIO,SR,SC,SS,F0,F1,F2,F3,PNORM,THETA,K                   AATK3173
      DIMENSION RS(NOD),PS(NOD)                                         AATK3174
      EQUIVALENCE (RS(1),YR(1)),(PS(1),X(1))                            AATK3175
*                                                                       AATK3176
*  *****  SCALE VALUES OF R=RS, P=PS AND ONE-ELECTRON PARAMETERS.       AATK3177
*  *****  GENERATE NEW VALUES OF R, R*R, AND SQRT(R)                    AATK3178
*                                                                       AATK3179
      RATIO = Z/ZZ                                                      AATK3180
      SR = DSQRT(RATIO)                                                 AATK3181
      DO 1 J = 1,NO                                                     AATK3182
      R(J) = R(J)*RATIO                                                 AATK3183
      RR(J) = R(J)*R(J)                                                 AATK3184
1     R2(J) = R2(J)*SR                                                  AATK3185
      DO 2 I = 1,NWF                                                    AATK3186
      SC = (ZZ-S(I))/(Z-S(I))                                           AATK3187
      SS = SC*RATIO                                                     AATK3188
      E(I,I) = E(I,I)*SC**2                                             AATK3189
      DO 3 J = 1,NO                                                     AATK3190
      RS(J) = R(J)/SS                                                   AATK3191
3     PS(J) = P(J,I)*SC                                                 AATK3192
      SC = (ZZ - D5*S(I))/(Z - D5*S(I))                                 AATK3193
      AZ(I) = AZ(I)*SC**(L(I)+1)*DSQRT(SC)                              AATK3194
      K = 3                                                             AATK3195
*                                                                       AATK3196
*  *****  INTERPOLATE THE (RS,PS) FUNCTIONS FOR VALUES OF P AT THE SET  AATK3197
*  *****  OF POINTS R                                                   AATK3198
*                                                                       AATK3199
      DO 4 J = 1,NO                                                     AATK3200
*                                                                       AATK3201
*  *****  SEARCH FOR THE NEAREST ENTRIES IN THE (RS,PS) TABLE           AATK3202
*                                                                       AATK3203
5     IF (K .EQ. ND) GO TO 7                                            AATK3204
      IF (RS(K) .GT. R(J)) GO TO 6                                      AATK3205
      K = K + 1                                                         AATK3206
      GO TO 5                                                           AATK3207
*                                                                       AATK3208
*  *****  INTERPOLATE                                                   AATK3209
*                                                                       AATK3210
6     THETA = DLOG(R(J)/RS(K-1))/H                                      AATK3211
      F0 = PS(K-2)                                                      AATK3212
      F1 = PS(K-1)                                                      AATK3213
      F2 = PS(K)                                                        AATK3214
      F3 = PS(K+1)                                                      AATK3215
      P(J,I) = D5*(F1+F2) + (THETA -D5)*(F2 - F1) +                     AATK3216
     :   THETA*(THETA - D1)*(F0 - F1 - F2 + F3)/D4                      AATK3217
      GO TO 4                                                           AATK3218
7     P(J,I) = D0                                                       AATK3219
4     CONTINUE                                                          AATK3220
      MAX(I) = NO                                                       AATK3221
*                                                                       AATK3222
*  ***** NORMALIZE THE INTERPOLATED FUNCTION                            AATK3223
*                                                                       AATK3224
      PNORM = DSQRT(QUADR(I,I,0))                                       AATK3225
      DO 10 J = 1,NO                                                    AATK3226
10    P(J,I) = P(J,I)/PNORM                                             AATK3227
2     CONTINUE                                                          AATK3228
      Z = ZZ                                                            AATK3229
      RETURN                                                            AATK3230
      END                                                               AATK3231
*                                                                       AATK3232
*     ------------------------------------------------------------------AATK3233
*               S C F                                                   AATK3234
*     ----------------------------------------------------------------- AATK3235
*                                                                       AATK3236
*       This routine controls the SCF procedure described in Chapter    AATK3237
*   7.  If certain input parameters are zero (or blank) they will  be   AATK3238
*   set to their default value.                                         AATK3239
*                                                                       AATK3240
*          Parameter       Default Value                                AATK3241
*          --------        -------------                                AATK3242
*          SCFTOL          1.D-7                                        AATK3243
*          I*              (NWF + 1 - IB)/4 + 3                         AATK3244
*          NSCF            12                                           AATK3245
*                                                                       AATK3246
*   The self-consistency convergence criterion is                       AATK3247
*                                                                       AATK3248
*          Z2 = SQRT( SCFTOL*(Z*NWF/2) )                                AATK3249
*                                                                       AATK3250
*   It is increased by a factor two at the end of each iteration.       AATK3251
*                                                                       AATK3252
*                                                                       AATK3253
      SUBROUTINE SCF(ETOTAL,SCFTOL,EREL)                                AATK3254
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3255
      PARAMETER(NOD=220,NWFD=20)                                        AATK3256
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6,ANS*1                      AATK3257
      LOGICAL FAIL,OMIT,ECONV,REL,ALL,TRACE,LAST,CONV                   AATK3258
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK3259
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK3260
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3261
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3262
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK3263
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK3264
      INTEGER OUF                                                       AATK3265
      COMMON /INOUT/ IUF,OUF                                            AATK3266
*                                                                       AATK3267
*  *****  SET THE SCF CONVERGENCE PARAMETER TO AN OPTIMISTIC VALUE      AATK3268
*                                                                       AATK3269
      REL = .FALSE.                                                     AATK3270
      TOL = DSQRT(Z)*1.D-10                                             AATK3271
      Z2 = SCFTOL*DSQRT(Z*NWF)                                          AATK3272
      WRITE (6,15)                                                      AATK3273
15    FORMAT(//)                                                        AATK3274
      WRITE (6,16) OMIT,SCFTOL,NO                                       AATK3275
   16 FORMAT(10X,44HWEAK ORTHOGONALIZATION DURING THE SCF CYCLE=,L4/    AATK3276
     :       10X,44HSCF CONVERGENCE TOLERANCE (FUNCTIONS)      =,1PD9.2 AATK3277
     :      /10X,44HNUMBER OF POINTS IN THE MAXIMUM RANGE      =,I4)    AATK3278
*                                                                       AATK3279
*  *****  SET ITERATION PARAMETERS                                      AATK3280
*                                                                       AATK3281
      IPR = 0                                                           AATK3282
      DP1 = D0                                                          AATK3283
      ETOTAL = D0                                                       AATK3284
      ICYCLE = 0                                                        AATK3285
      IF ( IB .GT. NWF ) GO TO 17                                       AATK3286
*                                                                       AATK3287
*  *****  PERFORM NSCF SELF-CONSISTENT FIELD ITERATIONS                 AATK3288
*                                                                       AATK3289
      LAST = .FALSE.                                                    AATK3290
9     DO 100 I = 1,NSCF                                                 AATK3291
      ICYCLE = ICYCLE + 1                                               AATK3292
      WRITE(6,7) ICYCLE,Z2                                              AATK3293
7     FORMAT(//10X,17HITERATION NUMBER ,I2/10X,16H----------------//    AATK3294
     : 10X,'SCF CONVERGENCE CRITERIA (SCFTOL*SQRT(Z*NWF)) = ',1PD9.1/)  AATK3295
      DP1 = D0                                                          AATK3296
      CALL GRANGE                                                       AATK3297
*                                                                       AATK3298
*  *****  SOLVE EACH DIFFERENTIAL EQUATION IN TURN                      AATK3299
*                                                                       AATK3300
      WRITE(6,14)                                                       AATK3301
14    FORMAT(/20X,' EL',9X,'ED',13X,'AZ',11X,'NORM',7X,'DPM')           AATK3302
      DO 2 JP = IB,NWF                                                  AATK3303
      J = IORD(JP)                                                      AATK3304
      CALL DE(J)                                                        AATK3305
      IF ( FAIL ) RETURN                                                AATK3306
      DP = DPM(J)*DSQRT(SUM(J))                                         AATK3307
      IF ( DP1 .GE. DP ) GO TO 2                                        AATK3308
      DP1 = DP                                                          AATK3309
      JJ = J                                                            AATK3310
2     CONTINUE                                                          AATK3311
      IF ( DP1 .LT. Z2) GO TO 6                                         AATK3312
*                                                                       AATK3313
*  *****  SOLVE IC DIFFERENTIAL EQUATIONS EACH TIME SELECTING THE       AATK3314
*  *****  ONE WITH THE LARGEST DPM                                      AATK3315
*                                                                       AATK3316
      DO 4 II =1,IC                                                     AATK3317
      CALL DE(JJ)                                                       AATK3318
      IF ( FAIL ) RETURN                                                AATK3319
      DP1 = D0                                                          AATK3320
      DO 5 JP = IB,NWF                                                  AATK3321
      J = IORD(JP)                                                      AATK3322
      DP = DSQRT(SUM(J))*DPM(J)                                         AATK3323
      IF ( DP1 .GT. DP ) GO TO 5                                        AATK3324
      JJ = J                                                            AATK3325
      DP1 = DP                                                          AATK3326
5     CONTINUE                                                          AATK3327
      IF (DP1 .LT. Z2) GO TO 6                                          AATK3328
4     CONTINUE                                                          AATK3329
6     CALL ORTHOG                                                       AATK3330
      IF (DP1 .LT. Z2 .AND. LAST) GO TO 17                              AATK3331
      IF ( I .EQ. NSCF ) GO TO 1                                        AATK3332
*                                                                       AATK3333
*  *****  IF FUNCTIONS APPEAR TO HAVE CONVERGED,SOLVE EACH AGAIN, IN    AATK3334
*  *****  TURN, AND TEST AGAIN                                          AATK3335
*                                                                       AATK3336
      IF (DP1 .LE. Z2) LAST = .TRUE.                                    AATK3337
*                                                                       AATK3338
*  *****  INCREASE THE CONVERGENCE CRITERION FOR SELF-CONSISTENCY       AATK3339
*                                                                       AATK3340
1     Z2 = D2*Z2                                                        AATK3341
      WRITE(6,8) EL(JJ),DP1                                             AATK3342
8     FORMAT(/ 6X,34HLEAST SELF-CONSISTENT FUNCTION IS ,A3,             AATK3343
     :   27H :WEIGHTED MAXIMUM CHANGE =,1PD10.2)                        AATK3344
100   CFGTOL = 1.4D0*CFGTOL                                             AATK3345
18    PRINT 13                                                          AATK3346
13    FORMAT(10X/' SCF ITERATIONS HAVE CONVERGED TO THE ABOVE ACCURACY')AATK3347
      WRITE(3,13)                                                       AATK3348
20    PRINT '(A)',' Do you wish to continue ? (Y/N/H) '                 AATK3349
      READ(5,'(A)') ANS                                                 AATK3350
      IF (ANS .EQ. 'H' .OR. ANS .EQ. 'h') THEN                          AATK3351
         CALL HELP(10)                                                  AATK3352
         GO TO 20                                                       AATK3353
         END IF                                                         AATK3354
      IF (ANS .EQ. 'Y' .OR. ANS .EQ. 'y') THEN                          AATK3355
         PRINT '(A,A)',' Enter the additional iterations and new IC ',  AATK3356
     :                  'in FORMAT(I2, 1X, I2)'                         AATK3357
         READ(5,'(I2, 1X, I2)') NSCF,IC                                 AATK3358
         GO TO 9                                                        AATK3359
      END IF                                                            AATK3360
      FAIL = .TRUE.                                                     AATK3361
*                                                                       AATK3362
*  *****  PERFORM RELATIVISTIC AND NON-RELATIVISTIC CALCULATIONS        AATK3363
*                                                                       AATK3364
17    CONTINUE                                                          AATK3365
      CALL ENERGY(ENONR)                                                AATK3366
      REL = .TRUE.                                                      AATK3367
      CALL ENERGY(ETOTAL)                                               AATK3368
      REL = .FALSE.                                                     AATK3369
      EREL = ETOTAL - ENONR                                             AATK3370
      NIT = NWF - IB + 1                                                AATK3371
      WRITE (3, 105) NIT, DP1                                           AATK3372
105   FORMAT(//10X,'NUMBER OF FUNCTIONS ITERATED          =',I6/        AATK3373
     :         10X,'MAXIMUM WEIGHTED CHANGE IN FUNCTIONS  =',D10.2/)    AATK3374
      RETURN                                                            AATK3375
      END                                                               AATK3376
*                                                                       AATK3377
*     ------------------------------------------------------------------AATK3378
*               S E A R C H                                             AATK3379
*     ------------------------------------------------------------------AATK3380
*                                                                       AATK3381
*       This routine searches for the NJ>70 such that YR(j) > 0 for all AATK3382
*   j > NJ.                                                             AATK3383
*                                                                       AATK3384
*                                                                       AATK3385
      SUBROUTINE SEARCH(NJ,I)                                           AATK3386
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3387
      PARAMETER(NOD=220,NWFD=20)                                        AATK3388
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3389
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3390
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3391
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3392
      IA = 70                                                           AATK3393
      IL = NO                                                           AATK3394
4     IF (YR(IA) .LT. D0) GO TO 3                                       AATK3395
      IA = IA + 2                                                       AATK3396
      IF (IA .LT. IL ) GO TO 4                                          AATK3397
      NJ = MAX0(70,MAX(I)-100)                                          AATK3398
      RETURN                                                            AATK3399
3     NK = (IA + IL)/2                                                  AATK3400
      IF (YR(NK) .LT. D0) GO TO 1                                       AATK3401
      IL = NK                                                           AATK3402
      GO TO 2                                                           AATK3403
1     IA = NK                                                           AATK3404
2     IF (IL - IA .GT. 1) GO TO 3                                       AATK3405
      NJ = IL - 7                                                       AATK3406
      RETURN                                                            AATK3407
      END                                                               AATK3408
*                                                                       AATK3409
*     ------------------------------------------------------------------AATK3410
*                 S H I F T                                             AATK3411
*     ------------------------------------------------------------------AATK3412
*                                                                       AATK3413
*       Computes the mass velocity  and one-body   Darwin term          AATK3414
*   corrections for the relativistic shift in the energy of the electronAATK3415
*   including non-diagonal corrections                                  AATK3416
*                                                                       AATK3417
*                                                                       AATK3418
      DOUBLE PRECISION FUNCTION RSHIFT(I1,I2)                           AATK3419
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK3420
      PARAMETER(NOD=220,NWFD=20)                                        AATK3421
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3422
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3423
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3424
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3425
*                                                                       AATK3426
*  *****  FORM DD  -L(L+1)/RR|P(I)>                                     AATK3427
*                                                                       AATK3428
      FL = L(I1)                                                        AATK3429
      C = (FL+D5)**2                                                    AATK3430
      LL = L(I1) + 1                                                    AATK3431
      L2 = 2*L(I1) + 1                                                  AATK3432
      L3 = 2*L(I1) + 3                                                  AATK3433
      ZZ = Z*Z                                                          AATK3434
      HH = 180.D0*H*H                                                   AATK3435
      MX = MAX0(MAX(I1), MAX(I2))                                       AATK3436
      DO 1 J = 2,MX                                                     AATK3437
1     YK(J) = -D1/RR(J)                                                 AATK3438
*                                                                       AATK3439
*  *****  FORM THE INTEGRAND                                            AATK3440
*                                                                       AATK3441
      I = I1                                                            AATK3442
      A1 = D0                                                           AATK3443
      B1 = D0                                                           AATK3444
      DO 2 KK = 1,2                                                     AATK3445
      B2 = B1                                                           AATK3446
      YY = (P(3,I)+P(1,I) - D2*P(2,I))/(H*H) - C*P(2,I)                 AATK3447
      YK(2) = YY*YK(2)                                                  AATK3448
      YK(3) = YK(3)*((-(P(5,I)+P(1,I)) + D16*(P(4,I)+P(2,I))            AATK3449
     :        -D30*P(3,I))/(D12*H*H) - C*P(3,I))                        AATK3450
      MM = MAX(I) - 3                                                   AATK3451
      DO 11 K =  4,MM                                                   AATK3452
      YY = D2*(P(K+3,I)+P(K-3,I))                                       AATK3453
      YY = YY - 27.D0*(P(K+2,I)+P(K-2,I))                               AATK3454
      YY = YY +  270.D0*(P(K+1,I)+P(K-1,I)) - 490.D0*P(K,I)             AATK3455
      YY = YY/HH - C*P(K,I)                                             AATK3456
      YK(K) = YY*YK(K)                                                  AATK3457
      IF (K .EQ. 4) B1 = (YY/(D2*Z*P(4,I)*R(4)) + D1)/R(4)              AATK3458
11    CONTINUE                                                          AATK3459
      MM = MM + 1                                                       AATK3460
      YK(MM) = YK(MM)*((-(P(MM+2,I)+P(MM-2,I))+D16*(P(MM+1,I)+P(MM-1,I))AATK3461
     :      -D30*P(MM,I))/(D12*H*H) - C*P(MM,I))                        AATK3462
      MM = MM + 1                                                       AATK3463
      YK(MM) = YK(MM)*((P(MM+1,I) + P(MM-1,I) - D2*P(MM,I))/(H*H)       AATK3464
     :         - C*P(MM,I))                                             AATK3465
      A2 = A1                                                           AATK3466
      A1 = (P(1,I)/(AZ(I)*R(1)**L(I)*R2(1)) - D1 +Z*R(1)/LL)/RR(1)      AATK3467
      I = I2                                                            AATK3468
2     CONTINUE                                                          AATK3469
*                                                                       AATK3470
*  ***** DETERMINE CONTRIBUTION FROM NEAR THE NUCLEUS                   AATK3471
*                                                                       AATK3472
      A = (Z/LL - L2*(B1 + B2)/D2)/LL                                   AATK3473
      B = (L2*B1*B2 - D2*(A1 + A2) + (Z/LL**2)*(D2*Z*(D1 + D1/LL)       AATK3474
     :     - L2*(B1 + B2)))/L3                                          AATK3475
      RELSH = -P(4,I1)*P(4,I2)*(D1 + A*R(4) + B*RR(4))*D4*ZZ/L2         AATK3476
      RELSH = RELSH/H1 - D5*YK(4)                                       AATK3477
      RELSH2 = D0                                                       AATK3478
*                                                                       AATK3479
*  *****  INTEGRATE                                                     AATK3480
*                                                                       AATK3481
      DO 50 J = 5,MX,2                                                  AATK3482
      RELSH2 = RELSH2 + YK(J)                                           AATK3483
50    RELSH = RELSH  + YK(J-1)                                          AATK3484
      RELSH  = (RELSH + D2*RELSH2)*H1                                   AATK3485
      IF ( L(I1) .EQ. 0 ) RELSH = RELSH + Z*AZ(I1)*AZ(I2)               AATK3486
      RSHIFT = RELSH*D5*FINE                                            AATK3487
      RETURN                                                            AATK3488
      END                                                               AATK3489
*                                                                       AATK3490
*     ------------------------------------------------------------------AATK3491
*                 S N                                                   AATK3492
*     ------------------------------------------------------------------AATK3493
*                                                                       AATK3494
*                                      3              k                 AATK3495
*       Evaluates the integral of (1/r)  P (r) P (r) Z (i, j; r)  with  AATK3496
*                                         i     j                       AATK3497
*   respect to r.                                                       AATK3498
*                                                                       AATK3499
      DOUBLE PRECISION FUNCTION SN(I,J,II,JJ,K)                         AATK3500
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK3501
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3502
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3503
      CALL ZK(J,JJ,K)                                                   AATK3504
      SN = QUADS(I,II,3)*FINE                                           AATK3505
      RETURN                                                            AATK3506
      END                                                               AATK3507
*                                                                       AATK3508
*     ------------------------------------------------------------------AATK3509
*               S O L V E                                               AATK3510
*     ------------------------------------------------------------------AATK3511
*                                                                       AATK3512
*       When FIRST is .TRUE., SOLVE computes the potential and exchange AATK3513
*   function and initializes variables for the i'th radial  equation.   AATK3514
*   The vector P1 is the solution of the radial equation and P2 the     AATK3515
*   variation of the solution with respect to the energy parameter      AATK3516
*   E(I,I).                                                             AATK3517
*                                                                       AATK3518
*                                                                       AATK3519
      SUBROUTINE SOLVE(I,FIRST,REL)                                     AATK3520
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3521
      PARAMETER(NOD=220,NWFD=20)                                        AATK3522
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK3523
      LOGICAL FIRST                                                     AATK3524
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK3525
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK3526
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3527
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3528
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3529
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3530
      COMMON P2(NOD),HQ(NOD),XX(NOD),V,B4,CN,C,XY,XP,                   AATK3531
     :     AZZ,PP,FN,EM,FM,EU,FU,DELTAE,M,NODE,MK,KK,NJ                 AATK3532
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK3533
      DIMENSION ZERO(NOD),P1(NOD)                                       AATK3534
      EQUIVALENCE (ZERO(1),XX(1)),(PDE(1),P1(1))                        AATK3535
      LOGICAL REL                                                       AATK3536
*                                                                       AATK3537
*  *****  IF FIRST IS 'TRUE', CALL POTL AND XCH AND SET UP ARRAYS       AATK3538
*                                                                       AATK3539
      IF (.NOT. FIRST) GO TO 17                                         AATK3540
      CALL POTL(I,REL)                                                  AATK3541
      CALL XCH(I,3)                                                     AATK3542
      ZINF = DMAX1(0.01D0, Z-YR(ND))                                    AATK3543
      FN = N(I)                                                         AATK3544
      FL = L(I)                                                         AATK3545
      V = YR(1)/R(1)                                                    AATK3546
      B4 = Z*(FL+D4/D3)/((FL+D1)*(FL+D2))                               AATK3547
      CN = (D2*Z/FN)**(L(I) +1)                                         AATK3548
      C = D4*FL +D6                                                     AATK3549
      CD = (FL+D5)**2                                                   AATK3550
      XY = X(1)                                                         AATK3551
      XP = X(2)                                                         AATK3552
      ED = E(I,I)                                                       AATK3553
      X1 = X(1)                                                         AATK3554
      X2 = X(2)                                                         AATK3555
      X3 = X(3)                                                         AATK3556
      X4 = X(4)                                                         AATK3557
      DO 1 J = 3,ND                                                     AATK3558
      X5 = X(J+2)                                                       AATK3559
      X(J) =CH*(-X5+24.D0*(X4+X2) + 194.D0*X3 - X1)/20.D0               AATK3560
      X1 = X2                                                           AATK3561
      X2= X3                                                            AATK3562
      X3 = X4                                                           AATK3563
1     X4 = X5                                                           AATK3564
      X(NO-1) = CH*(X4 + D10*X3 + X2)                                   AATK3565
      DO 4 J = 1,NO                                                     AATK3566
4     YK(J) = -D2*(Z - YR(J))*R(J) + CD                                 AATK3567
      X1 =    CH*P(1,I)*(YK(1)+ED*RR(1))                                AATK3568
      X2 =    CH*P(2,I)*(YK(2)+ED*RR(2))                                AATK3569
      X3 =    CH*P(3,I)*(YK(3)+ED*RR(3))                                AATK3570
      X4 =    CH*P(4,I)*(YK(4)+ED*RR(4))                                AATK3571
      DO 7 J = 3,ND                                                     AATK3572
      X5 =    CH* P(J+2,I)*(YK(J+2)+ED*RR(J+2))                         AATK3573
      X(J) = X(J) - (X5 -D4*(X2 + X4) + D6*X3 +X1)/20.D0                AATK3574
      X1 = X2                                                           AATK3575
      X2 = X3                                                           AATK3576
      X3 = X4                                                           AATK3577
7     X4 = X5                                                           AATK3578
      RL = L(I) + 2.5                                                   AATK3579
      X(2) = R(2)**RL*(X(5)/R(5)**RL - D3*(X(4)/R(4)**RL -              AATK3580
     :     X(3)/R(3)**RL))                                              AATK3581
*                                                                       AATK3582
*  *****  DETERMINE LOWER BOUND ON THE ENERGY PARAMETER                 AATK3583
*                                                                       AATK3584
      IF (KK .NE. 3) GO TO 80                                           AATK3585
      DO 11 JJ = 15,ND                                                  AATK3586
      J = NO - JJ                                                       AATK3587
      IF (YK(J) .LT. D0 ) GO TO 63                                      AATK3588
11    CONTINUE                                                          AATK3589
      WRITE (6,12)                                                      AATK3590
12    FORMAT(10X,'POTENTIAL FUNCTION TOO SMALL - 2R*(Z-Y)<(L+.5)**2')   AATK3591
*     STOP                                                              AATK3592
      GO TO 80                                                          AATK3593
63    EM = -YK(J)/RR(J)                                                 AATK3594
      GO TO 81                                                          AATK3595
80    EM = (ZINF/(FN + D5))**2                                          AATK3596
81    FM = EM                                                           AATK3597
*                                                                       AATK3598
*  *****  DETERMINE DIAGONAL ENERGY PARAMETER                           AATK3599
*                                                                       AATK3600
      F1 = D0                                                           AATK3601
      C11 = D0                                                          AATK3602
      M = MIN0(MAX(I),NO-1)                                             AATK3603
      DO 5 J = 2,M                                                      AATK3604
      FNUM = P(J+1,I) - P(J,I) - P(J,I) + P(J-1,I)                      AATK3605
      FNUM = FNUM - CH*(YK(J+1)*                                        AATK3606
     :   P(J+1,I) + D10*YK(J)*P(J,I) + YK(J-1)*P(J-1,I))-X(J)           AATK3607
      DEL1 = RR(J+1)*P(J+1,I) + D10*RR(J)*P(J,I) + RR(J-1)*P(J-1,I)     AATK3608
      F1 = F1 +P(J,I)*FNUM                                              AATK3609
      C11 = C11 + P(J,I)*DEL1                                           AATK3610
5     CONTINUE                                                          AATK3611
      ED = F1/(C11*CH)                                                  AATK3612
      IF (ED .GT. EM) GO TO 19                                          AATK3613
*                                                                       AATK3614
*  *****  ERROR MESSAGE AND ENERGY ADJUSTMENT FOR AN ENERGY PARAMETER   AATK3615
*  *****  TOO SMALL FOR THE RANGE OF THE FUNCTION                       AATK3616
*                                                                       AATK3617
      WRITE (6,24) ED                                                   AATK3618
24    FORMAT(10X,5HED = ,F10.6,36H; ADJUSTED TO ALLOWED MINIMUM ENERGY )AATK3619
      ED = EM                                                           AATK3620
      IF ( DABS(FM - E(I,I)) .GT. 1.D-6 .OR. KK .EQ. 3 ) GO TO 19       AATK3621
*                                                                       AATK3622
*  ***** RETURN HYDROGENIC FUNCTION                                     AATK3623
*                                                                       AATK3624
      PN = HNORM(N(I),L(I),ZINF)                                        AATK3625
      DO 65 J = 1,NO                                                    AATK3626
65    PDE(J) = PN*HWF(N(I),L(I),ZINF,R(J))/R2(J)                        AATK3627
      AZD = PN*(D2*ZINF/N(I))**(L(I)+1)                                 AATK3628
      PP = D0                                                           AATK3629
      DELTAE = D0                                                       AATK3630
      ED = (ZINF/N(I))**2                                               AATK3631
      WRITE (6,66) EL(I), ZINF                                          AATK3632
66    FORMAT(//10X, 'RETURN HYDROGENIC FUNCTION FOR ',A3,               AATK3633
     :   ' WITH EFFECTIVE CHARGE ',F10.3)                               AATK3634
      RETURN                                                            AATK3635
*                                                                       AATK3636
*  *****  CHECK IF UPPER BOUND IS CORRECT                               AATK3637
*                                                                       AATK3638
19    IF ( D10*ED .LT. EU) GO TO 18                                     AATK3639
      EU = D10*ED                                                       AATK3640
      FU = EU                                                           AATK3641
18    AZD = AZ(I)                                                       AATK3642
17    DO 26 J=1,NO                                                      AATK3643
      YR(J) = (YK(J) + ED*RR(J))*CH                                     AATK3644
26    ZERO(J) = D0                                                      AATK3645
*                                                                       AATK3646
*  *****  SEARCH FOR THE POINT AT WHICH YR BECOMES POSITIVE             AATK3647
*                                                                       AATK3648
      CALL SEARCH(NJ,I)                                                 AATK3649
*                                                                       AATK3650
*  *****  COMPUTE STARTING VALUES FROM SERIES EXPANSION                 AATK3651
*                                                                       AATK3652
      B3 = (V + V + ED - (Z/FN)**2)/C                                   AATK3653
      DO 6 J = 1,2                                                      AATK3654
      HW  = HWF(N(I),L(I),Z,R(J))/CN                                    AATK3655
6     HQ(J)   = AZD*(HW + R(J)**(L(I)+3)*B3*(D1-R(J)*B4))/R2(J)         AATK3656
*                                                                       AATK3657
*  *****  OBTAIN HOMOGENEOUS SOLUTION                                   AATK3658
*                                                                       AATK3659
      CALL NMRVS(NJ,DELH,MH,HQ,ZERO)                                    AATK3660
      P1(1) = HQ(1) + XY/C                                              AATK3661
      P1(2) = HQ(2) + XP/C                                              AATK3662
*                                                                       AATK3663
*  *****  OBTAIN PARTICULAR SOLUTION                                    AATK3664
*                                                                       AATK3665
      CALL NMRVS(NJ,DEL1,M1,P1,X)                                       AATK3666
*                                                                       AATK3667
*  *****  DETERMINE THE ENERGY ADJUSTMENT REQUIRED FOR A SOLUTION WITH  AATK3668
*  *****  GIVEN A0                                                      AATK3669
*                                                                       AATK3670
      M = MAX0(M1,MH)                                                   AATK3671
      PNORM = D0                                                        AATK3672
      DO 50 J = 1,M                                                     AATK3673
50    PNORM = PNORM + RR(J)*HQ(J)*P1(J)                                 AATK3674
      Y1 = P1(NJ-1)                                                     AATK3675
      Y2 = P1(NJ)                                                       AATK3676
      Y3 = P1(NJ+1)                                                     AATK3677
      DELTA = Y2 - Y1 + Y2 - Y3 +YR(NJ-1)*Y1 + D10*YR(NJ)*Y2            AATK3678
     :   + YR(NJ+1)*Y3 + X(NJ)                                          AATK3679
      DELTAE = HQ(NJ)*DELTA/(H*H*PNORM)                                 AATK3680
      PP = -DEL1/DELH                                                   AATK3681
*                                                                       AATK3682
*  *****  MATCH AT THE JOIN FOR A SOLUTION OF THE DIFFERENTIAL EQUATION AATK3683
*                                                                       AATK3684
      DO 13 J = 1,NO                                                    AATK3685
13    P1(J)   = P1(J) + PP*HQ(J)                                        AATK3686
*                                                                       AATK3687
*  *****  IF  THE EQUATIONS APPEAR TO BE NEARLY                         AATK3688
*  ****  SINGULAR, SOLVE THE VARIATIONAL EQUATIONS                      AATK3689
*                                                                       AATK3690
      IF (KK .NE. 2) RETURN                                             AATK3691
      X1 = P(1,I)*RR(1)                                                 AATK3692
      X2 = P(2,I)*RR(2)                                                 AATK3693
      P2(1) = X1/C                                                      AATK3694
      P2(2) = X2/C                                                      AATK3695
      DO 8 J = 3,NO                                                     AATK3696
      X3 = P(J,I)*RR(J)                                                 AATK3697
      XX(J-1) = (D10*X2 + X1 + X3)*CH                                   AATK3698
      X1 = X2                                                           AATK3699
8     X2 = X3                                                           AATK3700
      CALL NMRVS(NJ,DEL2,M2,P2,XX)                                      AATK3701
      AA = -DEL2/DELH                                                   AATK3702
      M = MAX0(M,M2)                                                    AATK3703
      DO 9 J = 1,NO                                                     AATK3704
9     P2(J) = P2(J) + AA*HQ(J)                                          AATK3705
      A11 = QUAD(I,M,P2,P2)                                             AATK3706
      B11 = QUAD(I,M,P1,P2)                                             AATK3707
      C11 = QUAD(I,M,P1,P1) - D1                                        AATK3708
      DISC = B11*B11 - A11*C11                                          AATK3709
      IF ( DISC .LT. D0 ) GO TO 70                                      AATK3710
      DE1 = -(B11+DSQRT(DISC))/A11                                      AATK3711
      DE2 = C11/A11/DE1                                                 AATK3712
      IF ( P1(3)+DE1*P2(3) .LT. D0) DE1 = DE2                           AATK3713
      GO TO 71                                                          AATK3714
70    DE1 = C11/A11                                                     AATK3715
71    DO 301 J = 1,NO                                                   AATK3716
      P1(J) = P1(J) + DE1*P2(J)                                         AATK3717
301   CONTINUE                                                          AATK3718
      PP = PP + DE1*AA                                                  AATK3719
      RETURN                                                            AATK3720
      END                                                               AATK3721
*                                                                       AATK3722
*     ------------------------------------------------------------------AATK3723
*               S U M M R Y                                             AATK3724
*     ------------------------------------------------------------------AATK3725
*                                                                       AATK3726
*       The results of a calculation are summarized.   These include    AATK3727
*   the following for each electron:                                    AATK3728
*                                                                       AATK3729
*          E(NL)   - diagonal energy parameter                          AATK3730
*          I(NL)   - -(1/2)<nl|L|nl>                                    AATK3731
*          KE      - I(NL) + Z <r>                                      AATK3732
*          REL     - Relativistic shift (mass-velocity, Darwin term,    AATK3733
*                    spin-spin contact term)                            AATK3734
*          SIGMA   - screening parameter as defined by Eq. (6-  ).      AATK3735
*          AZ(NL)  - starting parameter, P(r)/r**(l+1) as r -> 0.       AATK3736
*          1/R**3  - expected value of <1/r**3>                         AATK3737
*          1/R     - expected value of <1/r>                            AATK3738
*          R       - expected mean radius                               AATK3739
*          R**2    - expected value of <r**2>                           AATK3740
*                                                                       AATK3741
*   These results are followed by:                                      AATK3742
*                                                                       AATK3743
*          KINETIC ENERGY (EK)                                          AATK3744
*          POTENTIAL ENERGY (EP) = ET - EN                              AATK3745
*          RATIO                 = EP/EN                                AATK3746
*          NON- RELATIVISTIC ENERGY (ET - EREL)                         AATK3747
*          RELATIVISTIC SHIFT (EREL) FOR THE STATE                      AATK3748
*          TOTAL ENERGY (ET)                                            AATK3749
*                                                                       AATK3750
      SUBROUTINE SUMMRY(ET,EREL)                                        AATK3751
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3752
      PARAMETER(NOD=220,NWFD=20)                                        AATK3753
      LOGICAL FAIL,OMIT,REL,ALL,TRACE                                   AATK3754
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK3755
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6                            AATK3756
      INTEGER OUF                                                       AATK3757
      COMMON /INOUT/ IUF,OUF                                            AATK3758
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK3759
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3760
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3761
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK3762
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK3763
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3764
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3765
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK3766
      COMMON R1(NWFD),RM1(NWFD)                                         AATK3767
*                                                                       AATK3768
      PI = ACOS(-D1)                                                    AATK3769
      WRITE (3,9) ATOM,TERM                                             AATK3770
9     FORMAT(/// 24X,'ATOM ',A6,3X,'TERM ',A6//                         AATK3771
     :   2X,'nl',7X,'E(nl)',                                            AATK3772
     :   8X,'I(nl)',7X,'KE(nl)',8X,'Rel(nl)',3X,'S(nl)',7X,'Az(nl)')    AATK3773
      EN = D0                                                           AATK3774
      REL = .FALSE.                                                     AATK3775
*                                                                       AATK3776
*  *****  COMPUTE AND PRINT ONE-ELECTRON PARAMETERS                     AATK3777
*                                                                       AATK3778
      DO 10 I = 1,NWF                                                   AATK3779
      R1(I) = QUADR(I,I,1)                                              AATK3780
      EK(I) = -D5*HL(EL,I,I,REL)                                        AATK3781
      RM1(I) = QUADR(I,I,-1)                                            AATK3782
      EKINP = EK(I) + Z*RM1(I)                                          AATK3783
      EN = EN+ SUM(I)*EKINP                                             AATK3784
      RH = 3*N(I)*N(I) - L(I)*(L(I) + 1)                                AATK3785
      SC = Z - D5*RH/R1(I)                                              AATK3786
      S(I) = SC                                                         AATK3787
      RELS = RSHIFT(I,I)                                                AATK3788
      WRITE (3,15)EL(I),E(I,I),EK(I),EKINP,RELS,S(I),AZ(I)              AATK3789
15    FORMAT(1X,A3,F14.7,3F13.6,F8.3,F14.6)                             AATK3790
10    CONTINUE                                                          AATK3791
*                                                                       AATK3792
*  *****  Compute Moments                                               AATK3793
*                                                                       AATK3794
      WRITE(3,8) 'Delta(R)'                                             AATK3795
 8    FORMAT(//2X,'nl',6X,A8,5X,'1/R**3',7X,'1/R',9X,'R',8X,'R**2')     AATK3796
      DO 11 I = 1,NWF                                                   AATK3797
      RM3 = 0                                                           AATK3798
      IF (L(I) .NE. 0) RM3 = QUADR(I,I,-3)                              AATK3799
      RP2 = QUADR(I,I,2)                                                AATK3800
      RZ = 0.                                                           AATK3801
      IF ( L(I) .EQ. 0) RZ = AZ(I)**2/(4.*PI)                           AATK3802
      WRITE(3,16) EL(I),RZ,RM3,RM1(I),R1(I),RP2                         AATK3803
16    FORMAT(1X,A3,F14.3,F13.4,F11.5,F10.5,F11.5)                       AATK3804
11    CONTINUE                                                          AATK3805
31    ETN = ET - EREL                                                   AATK3806
      EPOTL = ETN - EN                                                  AATK3807
      RATIO = EPOTL/EN                                                  AATK3808
      PRINT 26, ETN,EN,EREL,EPOTL,ET,RATIO                              AATK3809
      WRITE(3,26) ETN,EN,EREL,EPOTL,ET,RATIO                            AATK3810
26    FORMAT(//5X,'TOTAL ENERGY (a.u.)'/5X,'----- ------'/              AATK3811
     : 10X,' Non-Relativistic   ',F15.8,T50,'Potential ',F15.8/         AATK3812
     : 10X,' Relativistic Shift ',F15.8,T50,'Kinetic   ',F15.8/         AATK3813
     : 10X,' Relativistic       ',F15.8,T50,'Ratio     ',F15.9)         AATK3814
13    RETURN                                                            AATK3815
      END                                                               AATK3816
*                                                                       AATK3817
*     ------------------------------------------------------------------AATK3818
*                 V                                                     AATK3819
*     ------------------------------------------------------------------AATK3820
*                                                                       AATK3821
*                  k                                                    AATK3822
*       Evaluates V (i,j) as defined by Blume and Watson (1962).        AATK3823
*                                                                       AATK3824
      DOUBLE PRECISION FUNCTION V(I,J,II,JJ,K)                          AATK3825
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK3826
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3827
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3828
      CALL DYK(I,II,K)                                                  AATK3829
      V = QUADS(J,JJ,2)*FINE                                            AATK3830
      RETURN                                                            AATK3831
      END                                                               AATK3832
*                                                                       AATK3833
*     ------------------------------------------------------------------AATK3834
*               W A V E F N                                             AATK3835
*     ------------------------------------------------------------------AATK3836
*                                                                       AATK3837
*       This routine initializes radial functions by the procedure      AATK3838
*   indicated by IND(I).                                                AATK3839
*                                                                       AATK3840
*         Value of IND(I)     Method                                    AATK3841
*         ---------------     ------                                    AATK3842
*             -1           Functions read from unit IU2                 AATK3843
*              0           Screened hydrogenic functions with ZZ=Z-S(I) AATK3844
*              1           Functions in memory left unchanged           AATK3845
*                                                                       AATK3846
*   The set of functions are then orthogonalized.                       AATK3847
*                                                                       AATK3848
*                                                                       AATK3849
      SUBROUTINE WAVEFN                                                 AATK3850
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK3851
      PARAMETER(NOD=220,NWFD=20)                                        AATK3852
      CHARACTER CONFIG*50,EL*3,ATOM*6,TERM*6,                           AATK3853
     :          EL1*3,AT*6,TT*6,ATM(NWFD)*6,                            AATK3854
     :          TRM(NWFD)*6,TITLE*24                                    AATK3855
      LOGICAL FAIL,OMIT,REL,ALL,TRACE                                   AATK3856
      INTEGER OUF                                                       AATK3857
      COMMON /INOUT/ IUF,OUF                                            AATK3858
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK3859
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK3860
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK3861
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK3862
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK3863
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK3864
     :   S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR          AATK3865
      COMMON ZZ(NWFD),IND(NWFD),PN,Z2,FN,M,K,ZT,                        AATK3866
     :   ETI,EKI,AZI,PT(NOD),MT                                         AATK3867
      COMMON /LABEL/CONFIG,EL(NWFD),ATOM,TERM                           AATK3868
      COMMON /COEFF/COEF(100),IJPTR(5,5)                                AATK3869
*                                                                       AATK3870
*  *****  GENERATE ARRAYS FOR R,R*R AND SQRT(R) WITH A CONSTANT MESH    AATK3871
*  *****  SIZE IN THE LOG(Z*R) VARIABLE                                 AATK3872
*                                                                       AATK3873
      DO 1 I=1,NO                                                       AATK3874
      R(I)= DEXP(RHO)/Z                                                 AATK3875
      RR(I) = R(I)*R(I)                                                 AATK3876
      R2(I) = DSQRT(R(I))                                               AATK3877
1     RHO = RHO + H                                                     AATK3878
      RHO = RHO - NO*H                                                  AATK3879
*                                                                       AATK3880
*  ***** READ THE WAVEFUNCTIONS                                         AATK3881
*                                                                       AATK3882
      IF (IUF .EQ. 0) GO TO 5                                           AATK3883
2     READ(IUF,END=5) AT,TT,EL1,M,ZT,ETI,EKI,AZI,(PT(J),J=1,M)          AATK3884
      CALL EPTR(EL,EL1,I,*2)                                            AATK3885
      IF ( I .GT. 0 .AND. IND(I) .EQ. -1) THEN                          AATK3886
         ATM(I) = AT                                                    AATK3887
         TRM(I) = TT                                                    AATK3888
         MAX(I) = M                                                     AATK3889
         ZZ(I)  = ZT                                                    AATK3890
         C = D1                                                         AATK3891
         IF ( Z .NE. ZT ) C = Z/ZT                                      AATK3892
*                                                                       AATK3893
*  *****  SCALE RESULTS IF CARDS ARE FOR AN ATOM WITH A DIFFERENT Z     AATK3894
*                                                                       AATK3895
         E(I,I) = C*C*ETI                                               AATK3896
         EK(I)  = C*C*EKI                                               AATK3897
         AZ(I)  = AZI*C**(L(I)+1)*DSQRT(C)                              AATK3898
         DO 11 J = 1,M                                                  AATK3899
            P(J,I) = C*PT(J)                                            AATK3900
11       CONTINUE                                                       AATK3901
*                                                                       AATK3902
*  *****  SET REMAINING VALUES IN THE RANGE = 0.                        AATK3903
*                                                                       AATK3904
         IF ( M .EQ. NO ) GO TO 12                                      AATK3905
         M = M +1                                                       AATK3906
         DO 13  J=M,NO                                                  AATK3907
13       P(J,I) = D0                                                    AATK3908
12       IND(I) = -2                                                    AATK3909
      ENDIF                                                             AATK3910
      GO TO 2                                                           AATK3911
*                                                                       AATK3912
*  *****  SET PARAMTERS FOR ELECTRONS AND INITIALIZE FUNCTIONS          AATK3913
*                                                                       AATK3914
5     DO 9 I = 1,NWF                                                    AATK3915
      IF (IND(I)) 7,8,9                                                 AATK3916
*                                                                       AATK3917
*  ***** WAVE FUNCTIONS NOT FOUND IN THE INPUT DATA, SET IND = 0        AATK3918
*                                                                       AATK3919
7     IF ( IND(I) .EQ. -2 ) GO TO 4                                     AATK3920
      IND(I) = 0                                                        AATK3921
      WRITE(6,27) EL(I)                                                 AATK3922
27    FORMAT(8X,'WAVE FUNCTIONS NOT FOUND FOR ',A3)                     AATK3923
*                                                                       AATK3924
*  *****  DETERMINE ESTIMATES OF THE WAVE FUNCTIONS BY THE SCREENED     AATK3925
*  *****  HYDROGENIC APPROXIMATION                                      AATK3926
*                                                                       AATK3927
8     IF ( Z-S(I) .GT. D0 ) THEN                                        AATK3928
         PN = HNORM(N(I),L(I),Z-S(I))                                   AATK3929
      ELSE                                                              AATK3930
       PRINT '(A,A)', ' Effective nuclear charge zero for ',EL(I)       AATK3931
       STOP                                                             AATK3932
      END IF                                                            AATK3933
      DO 3 J=1,NO                                                       AATK3934
      P(J,I) = PN*HWF(N(I),L(I),Z-S(I),R(J))/R2(J)                      AATK3935
3     CONTINUE                                                          AATK3936
      M = NO                                                            AATK3937
30    IF ( DABS(P(M,I)) .GT. 1.D-15 ) GO TO 31                          AATK3938
      P(M,I) = D0                                                       AATK3939
      M = M-1                                                           AATK3940
      GO TO 30                                                          AATK3941
31    MAX(I) = M                                                        AATK3942
*                                                                       AATK3943
*  ***** SET THE AZ(I) VALUE                                            AATK3944
*                                                                       AATK3945
      AZ(I) = PN*(D2*(Z - D5*S(I))/N(I))**(L(I) + 1)                    AATK3946
*                                                                       AATK3947
*  *****  ORTHOGONALIZE TO INNER FUNCTIONS                              AATK3948
*                                                                       AATK3949
4      IF (I .EQ. 1 ) GO TO 9                                           AATK3950
      IM = I - 1                                                        AATK3951
      DO 6 II =1,IM                                                     AATK3952
      IF (E(I,II) .EQ. D0) GO TO 6                                      AATK3953
      PN = QUADR(I,II,0)                                                AATK3954
      IF ( DABS(PN) .GT. 1.D-8 ) THEN                                   AATK3955
         PNN = DSQRT(D1 - PN*PN)                                        AATK3956
         IF (P(50,I) - PN*P(50,II) .LT. D0) PNN = -PNN                  AATK3957
         M = MAX0(MAX(I),MAX(II))                                       AATK3958
         DO 25 J = 1,M                                                  AATK3959
25          P(J,I) =(P(J,I) - PN*P(J,II))/PNN                           AATK3960
      END IF                                                            AATK3961
6     CONTINUE                                                          AATK3962
9     CONTINUE                                                          AATK3963
      WRITE (3,14)                                                      AATK3964
14    FORMAT(/// 8X,18HINITIAL ESTIMATES  //10X,2HNL,                   AATK3965
     :   4X,5HSIGMA,6X,5HE(NL),4X,6HAZ(NL),4X,9HFUNCTIONS//)            AATK3966
*                                                                       AATK3967
*  *****  COMPUTE ONE-ELECTRON ENERGY PARAMETERS IF THEY WERE NOT       AATK3968
*  *****  SPECIFIED ON INPUT.                                           AATK3969
*                                                                       AATK3970
      DO 15 I = 1,NWF                                                   AATK3971
         K = IND(I) + 2                                                 AATK3972
         IF ( IND(I) .EQ. -2 ) THEN                                     AATK3973
            TITLE = ' SCALED '//ATM(I)//TRM(I)                          AATK3974
         ELSE IF (IND(I) .EQ. 0) THEN                                   AATK3975
            TITLE = ' SCREENED HYDROGENIC'                              AATK3976
         ELSE                                                           AATK3977
            TITLE = ' UNCHANGED'                                        AATK3978
         END IF                                                         AATK3979
17       WRITE (3,19) EL(I),S(I),E(I,I),AZ(I),TITLE                     AATK3980
19       FORMAT(9X,A3,F9.2,F11.3,F10.3,3X,A24)                          AATK3981
15    CONTINUE                                                          AATK3982
      RETURN                                                            AATK3983
      END                                                               AATK3984
*                                                                       AATK3985
*     ------------------------------------------------------------------AATK3986
*               X C H                                                   AATK3987
*     ------------------------------------------------------------------AATK3988
*                                                                       AATK3989
*       This routine computes functions associated with the exchange    AATK3990
*   function for the i'th radial equation,  including   contributions   AATK3991
*   from   the  interactions.    The   exact   form  of  the function   AATK3992
*   depends on the value of IOPT.                                       AATK3993
*                                                                       AATK3994
*          Value of IOPT      Function                                  AATK3995
*          -------------      --------                                  AATK3996
*              1             SQRT(r) X(r)                               AATK3997
*              2             X(r)/SQRT(r)                               AATK3998
*              3             r SQRT(r) ( X(r) + SUM e   P )             AATK3999
*                                                    ij  j              AATK4000
*                                                                       AATK4001
      SUBROUTINE XCH(I,IOPT)                                            AATK4002
      IMPLICIT DOUBLE PRECISION (A-H,O-Z)                               AATK4003
      PARAMETER(NOD=220,NWFD=20)                                        AATK4004
      LOGICAL FAIL,OMIT,REL,ALL,TRACE,SAME,EXIT                         AATK4005
      COMMON /TEST/FAIL,OMIT,REL,ALL,TRACE                              AATK4006
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK4007
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK4008
      COMMON /WAVE/PDE(NOD),EK(NWFD),E(NWFD,NWFD),ED,AZD,SUM(NWFD),     AATK4009
     :  S(NWFD),DPM(NWFD),ACC(NWFD),METH(NWFD),IORD(NWFD),IPR           AATK4010
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK4011
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK4012
      DO 1 J=1,NO                                                       AATK4013
1     X(J) = D0                                                         AATK4014
      DO 2 J=1,NWF                                                      AATK4015
      IF (J .NE. I) THEN                                                AATK4016
        DO 3 K=IABS(L(I)-L(J)),L(I)+L(J),2                              AATK4017
          C = B(I,J,K)*D2                                               AATK4018
          IF (DABS(C) .LE. 1.D-10) GO TO 3                              AATK4019
          CALL YKF(I,J,K,REL)                                           AATK4020
          DO 6 JJ =1,NO                                                 AATK4021
6           X(JJ) = X(JJ)+ C*YK(JJ)*P(JJ,J)                             AATK4022
3       CONTINUE                                                        AATK4023
      END IF                                                            AATK4024
2     CONTINUE                                                          AATK4025
4     GO TO (75,76,77),IOPT                                             AATK4026
76    DO 78 J = 1,NO                                                    AATK4027
78    X(J) = X(J)/R(J)                                                  AATK4028
      GO TO 75                                                          AATK4029
77    DO 5 J =1,NO                                                      AATK4030
5     X(J) = R(J)*X(J)                                                  AATK4031
      DO 7 J = 1,NWF                                                    AATK4032
      C = E(I,J)                                                        AATK4033
      IF (DABS(C) .LE. 1.D-10 .OR. (J .EQ. I)) GO TO 7                  AATK4034
      DO 9 JJ = 1,NO                                                    AATK4035
9     X(JJ) = X(JJ) + C*P(JJ,J)*RR(JJ)                                  AATK4036
7     CONTINUE                                                          AATK4037
*                                                                       AATK4038
*  *****  CHECK IF EXCHANGE IS ZERO: IF SO, METHOD 2 SHOULD BE USED.    AATK4039
*                                                                       AATK4040
75    IF (METH(I) .EQ. 2) RETURN                                        AATK4041
      IF ( DABS(X(1)) + DABS(X(2)) + DABS(X(3)) .EQ. D0 ) METH(I) = 2   AATK4042
      RETURN                                                            AATK4043
      END                                                               AATK4044
*                                                                       AATK4045
*     ------------------------------------------------------------------AATK4046
*                 Y K F                                                 AATK4047
*     ------------------------------------------------------------------AATK4048
*                                                                       AATK4049
*               k                                                       AATK4050
*       Stores Y (i, j; r) in the array YK                              AATK4051
*                                                                       AATK4052
*                                                                       AATK4053
      SUBROUTINE YKF(I,J,K,REL)                                         AATK4054
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK4055
      PARAMETER (NOD=220,NWFD=20)                                       AATK4056
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK4057
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK4058
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK4059
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK4060
      LOGICAL REL                                                       AATK4061
      CALL ZK(I,J,K)                                                    AATK4062
      A =    EH**(K+1)                                                  AATK4063
      C = 2*K+1                                                         AATK4064
      A2 = A*A                                                          AATK4065
      H90 = C*H3/D30                                                    AATK4066
      A3 = A2*A*H90                                                     AATK4067
      AI = H90/A                                                        AATK4068
      AN = 114.D0*A*H90                                                 AATK4069
      A34 = 34.D0*H90                                                   AATK4070
      MX = (MIN0(MAX(I),MAX(J))/2)*2                                    AATK4071
      F1 = YK(MX)*EH**K                                                 AATK4072
      F2 = YK(MX)                                                       AATK4073
      F3 = YK(MX-1)                                                     AATK4074
      F4 = YK(MX-2)                                                     AATK4075
      DO 9 M = MX-2,2,-1                                                AATK4076
      F5 = YK(M-1)                                                      AATK4077
      YK(M) = YK(M+2)*A2 + ( AN*F3 + A34*(F4+A2*F2)-F5*AI-F1*A3)        AATK4078
      F1 = F2                                                           AATK4079
      F2 = F3                                                           AATK4080
      F3 = F4                                                           AATK4081
9     F4 = F5                                                           AATK4082
      YK(1) = YK(3)*A2+C*H3*(F4 + D4*A*F3 + A2*F2)                      AATK4083
      IF (.NOT.REL) RETURN                                              AATK4084
      C = C*FINE                                                        AATK4085
      DO 10 M = 1,MX                                                    AATK4086
      YK(M) = YK(M) + C*P(M,I)*P(M,J)                                   AATK4087
10    CONTINUE                                                          AATK4088
      RETURN                                                            AATK4089
      END                                                               AATK4090
*                                                                       AATK4091
*     ------------------------------------------------------------------AATK4092
*                 Z K                                                   AATK4093
*     ------------------------------------------------------------------AATK4094
*                                                                       AATK4095
*               k                                                       AATK4096
*       Stores Z (i, j; r) in the array YK.                             AATK4097
*                                                                       AATK4098
*                                                                       AATK4099
      SUBROUTINE ZK(I,J,K)                                              AATK4100
      PARAMETER (NOD=220,NWFD=20)                                       AATK4101
      IMPLICIT DOUBLE PRECISION(A-H,O-Z)                                AATK4102
      COMMON /PARAM/H,H1,H3,CH,EH,RHO,Z,TOL,NO,ND,NWF,NP,NCFG,IB,IC,ID  AATK4103
     :   ,D0,D1,D2,D3,D4,D5,D6,D8,D10,D12,D16,D30,FINE,NSCF,NCLOSD      AATK4104
      COMMON /RADIAL/R(NOD),RR(NOD),R2(NOD),P(NOD,NWFD),YK(NOD),        AATK4105
     :   YR(NOD),X(NOD),AZ(NWFD),L(NWFD),MAX(NWFD),N(NWFD)              AATK4106
      DEN = L(I) + L(J) + 3+ K                                          AATK4107
      FACT = (D1/(L(I)+1) + D1/(L(J)+1))/(DEN + D1)                     AATK4108
      A = EH**K                                                         AATK4109
      A2 = A*A                                                          AATK4110
      H90 = H/90.D0                                                     AATK4111
      A3 = A2*A*H90                                                     AATK4112
      AI = H90/A                                                        AATK4113
      AN = 114.D0*A*H90                                                 AATK4114
      A34 = 34.D0*H90                                                   AATK4115
      F1 = RR(1)*P(1,I)*P(1,J)                                          AATK4116
      F2 = RR(2)*P(2,I)*P(2,J)                                          AATK4117
      F3 = RR(3)*P(3,I)*P(3,J)                                          AATK4118
      F4 = RR(4)*P(4,I)*P(4,J)                                          AATK4119
      YK(1) = F1*(D1 + Z*R(1)*FACT)/DEN                                 AATK4120
      YK(2) = F2*(D1 + Z*R(2)*FACT)/DEN                                 AATK4121
      YK(3) = YK(1)*A2 + H3*(F3 + D4*A*F2 + A2*F1)                      AATK4122
      MX = (MIN0(MAX(I),MAX(J))/2)*2                                    AATK4123
      DO 8 M = 5,MX                                                     AATK4124
      F5 = (RR(M)*P(M,I))*P(M,J)                                        AATK4125
      YK(M-1) = YK(M-3)*A2 + ( AN*F3 + A34*(F4+A2*F2)-F5*AI-F1*A3)      AATK4126
      F1 = F2                                                           AATK4127
      F2 = F3                                                           AATK4128
      F3 = F4                                                           AATK4129
8     F4 = F5                                                           AATK4130
      M1 = MX - 1                                                       AATK4131
      IF (IABS(I-J)  +  IABS(K) .NE. 0) GO TO 2                         AATK4132
*                                                                       AATK4133
*  *****  FOR Y0(I,I) SET THE LIMIT TO 1 AND REMOVE OSCILLATIONS        AATK4134
*  *****  INTRODUCED BY THE USE OF SIMPSON'S RULE                       AATK4135
*                                                                       AATK4136
      M2 = M1 - 1                                                       AATK4137
      C1 = D1 - YK(M1)                                                  AATK4138
      C2 = D1 - YK(M2)                                                  AATK4139
      DO 3 M = 1,M1,2                                                   AATK4140
      YK(M) = YK(M) + C1                                                AATK4141
3     YK(M+1) = YK(M+1) + C2                                            AATK4142
2     DO 1 M = M1+1,NO                                                  AATK4143
         YK(M) = A*YK(M-1)                                              AATK4144
1     CONTINUE                                                          AATK4145
      END                                                               AATK4146
$ FORTRAN/STANDARD/LIST=HF.LIS hf.for                                   AATK4147
$ LINK hf                                                               AATK4148
!   Case 1.  A standard case using defaults and computing a             AATK4149
!            spin-orbit parameter.                                      AATK4150
!                                                                       AATK4151
$ run hf                                                                AATK4152
O,3P,8.                                                                 AATK4153
  1s  2s                                                                AATK4154
2p(4)                                                                   AATK4155
all                                                                     AATK4156
y                                                                       AATK4157
y                                                                       AATK4158
y                                                                       AATK4159
4                                                                       AATK4160
  2p                                                                    AATK4161
6                                                                       AATK4162
n                                                                       AATK4163
!    Case 2. The He 1s2s 1S problem with input data over-               AATK4164
!            riding defaults and continuing up the iso-                 AATK4165
!            electronic sequence to Li+.                                AATK4166
!                                                                       AATK4167
$ RUN hf                                                                AATK4168
He,1S,2.                                                                AATK4169
                                                                        AATK4170
1s(1)2s(1)                                                              AATK4171
=2                                                                      AATK4172
n                                                                       AATK4173
0.,,,,                                                                  AATK4174
0.,,,,                                                                  AATK4175
n                                                                       AATK4176
n                                                                       AATK4177
200,t                                                                   AATK4178
y                                                                       AATK4179
y                                                                       AATK4180
y                                                                       AATK4181
n                                                                       AATK4182
y                                                                       AATK4183
Li+   3.0                                                               AATK4184
y                                                                       AATK4185
n                                                                       AATK4186
n                                                                       AATK4187
!    Case 3. Core with ambiguous parent term and showing the            AATK4188
!            evaluation of an Rk (Slater) integral.                     AATK4189
!                                                                       AATK4190
$ RUN hf                                                                AATK4191
S,3P,16.                                                                AATK4192
  1s  2s  2p  3s                                                        AATK4193
3p(3)3d(1)                                                              AATK4194
3p,3d                                                                   AATK4195
y                                                                       AATK4196
2D                                                                      AATK4197
y                                                                       AATK4198
y                                                                       AATK4199
2                                                                       AATK4200
R 1( 3s, 3p; 3p, 3d)                                                    AATK4201
6                                                                       AATK4202
n                                                                       AATK4203
$ print hf.log;*                                                        AATK4204
$ print hf.lis                                                          AATK4205
                                                                        AATK****
