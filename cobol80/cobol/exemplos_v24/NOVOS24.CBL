      * NOVOS24: o que a V2.4 aceita a mais
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOVOS24.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOBRO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       78 QTD VALUE 5.
       01 UFS VALUE "PR030SP010RJ050MG020BA040".
          05 UF OCCURS QTD.
             10 SIGLA PIC XX.
             10 POP   PIC 999.
                88 GRANDE VALUE 40 THRU 999.
       01 LIGADO PIC 9 VALUE 0.
          88 ACESO VALUE 1 WHEN SET TO FALSE IS 0.
       01 I     PIC 9.
       01 N     PIC 9(4) VALUE 21.
       01 R     PIC 9(5).
       01 D     PIC 9(8).
       01 DIAS  PIC 9(7).
       01 TXT   PIC X(20).
       PROCEDURE DIVISION.
           DISPLAY "DOBRO(N): " DOBRO(N).
           COMPUTE R = DOBRO(100) + DOBRO(N).
           DISPLAY "CONTA: " R.
           COMPUTE R = FUNCTION SUM(POP(ALL)).
           DISPLAY "SOMA: " R.
           COMPUTE R = FUNCTION MAX(POP(ALL)).
           DISPLAY "MAIOR: " R.
           SORT UF ON ASCENDING KEY SIGLA.
           DISPLAY "SORT: " UFS(1:15).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > QTD
              IF GRANDE(I) DISPLAY "GRANDE: " SIGLA(I)
              END-IF
           END-PERFORM.
           SET ACESO TO TRUE.
           SET ACESO TO FALSE.
           DISPLAY "FALSE: " LIGADO.
           MOVE 0 TO I.
           PERFORM UNTIL EXIT
              ADD 1 TO I
              IF I = 3 EXIT PERFORM END-IF
           END-PERFORM.
           DISPLAY "UNTIL EXIT: " I.
           COMPUTE DIAS = FUNCTION INTEGER-OF-DATE(20261220) + 15.
           MOVE FUNCTION DATE-OF-INTEGER(DIAS) TO D.
           DISPLAY "+15 DIAS: " D.
           STRING "LETRA " FUNCTION CHAR(66) INTO TXT.
           DISPLAY TXT.
           ADD 99999 TO R ON SIZE ERROR DISPLAY "ESTOUROU"
              NOT ON SIZE ERROR DISPLAY "CABE".
           STOP RUN.
