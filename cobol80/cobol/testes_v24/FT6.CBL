       IDENTIFICATION DIVISION.
       PROGRAM-ID. FT6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC 9 VALUE 0.
          88 LIGADO VALUE 1 WHEN SET TO FALSE IS 0.
       01 EOFL PIC 9 VALUE 0.
          88 FIM VALUE 1 FALSE 0.
       01 TAB.
          05 PORTA PIC X OCCURS 5.
             88 ABERTA VALUE "A".
             88 FECHADA VALUE "F".
       01 I PIC 9.
       PROCEDURE DIVISION.
           SET LIGADO TO TRUE.
           DISPLAY "TRUE " FLAG.
           SET LIGADO TO FALSE.
           DISPLAY "FALSE " FLAG.
           SET FIM TO TRUE.
           SET FIM TO FALSE.
           DISPLAY "FIM " EOFL.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
              SET FECHADA(I) TO TRUE
           END-PERFORM.
           SET ABERTA(2) TO TRUE.
           MOVE 4 TO I.
           SET ABERTA(I) TO TRUE.
           DISPLAY "TAB " TAB.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
              IF ABERTA(I) DISPLAY "ABERTA " I
              END-IF
           END-PERFORM.
           IF NOT FECHADA(2) DISPLAY "NOT OK".
           EVALUATE TRUE
              WHEN ABERTA(4) DISPLAY "WHEN OK"
              WHEN OTHER DISPLAY "WHEN ERRO"
           END-EVALUATE.
           IF LIGADO DISPLAY "ERRO" ELSE DISPLAY "LIGADO OK".
           STOP RUN.
