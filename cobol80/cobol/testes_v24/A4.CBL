       IDENTIFICATION DIVISION.
       PROGRAM-ID. A4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       78 TAM VALUE 4.
       01 TB PIC 99 OCCURS TAM TIMES.
       01 I PIC 9.
       01 R PIC X(20).
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > TAM
              MOVE I TO TB(I)
           END-PERFORM.
           DISPLAY TB(4).
           STRING "A" "B" INTO R.
           DISPLAY R.
           ACCEPT R FROM TIME STAMP.
           IF I = 5 DISPLAY "FIM". END-IF.
           STOP RUN.
