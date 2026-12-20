       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       01 T PIC X(6) VALUE "ABCDEF".
       01 P PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           PERFORM UNTIL EXIT
              ADD 1 TO N
              IF N > 3 EXIT PERFORM END-IF
           END-PERFORM.
           DISPLAY "N " N.
           DISPLAY T(P + 1:2).
           IF N IS >= 1 AND IS <= 9 DISPLAY "ABREV".
           ADD 999 TO N ON SIZE ERROR DISPLAY "ERRO"
              NOT ON SIZE ERROR DISPLAY "OK"
           END-ADD.
           STOP RUN.
