       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 EP PIC X(6) OCCURS 3 TIMES.
       01 PI PIC 9 VALUE 2.
       01 N PIC 9(5).
       PROCEDURE DIVISION.
           MOVE "AB333C" TO EP(2).
           IF EP (PI)(3:3) = '333' DISPLAY "SUB+PED OK".
           IF EP(PI)(3:3) = '333' DISPLAY "SUB+PED2 OK".
           DISPLAY "UM " & "DOIS".
           STOP RUN RETURNING 0.
