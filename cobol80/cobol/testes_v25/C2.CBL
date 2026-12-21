       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 EP PIC X(6) OCCURS 3 TIMES.
       01 PI PIC 9 VALUE 2.
       01 W3 PIC X(3).
       PROCEDURE DIVISION.
           MOVE "AB333C" TO EP(2).
           DISPLAY "[" EP(PI)(3:3) "]".
           DISPLAY "[" EP(2)(1:2) "]".
           MOVE EP(PI)(3:3) TO W3.
           DISPLAY "[" W3 "]".
           STOP RUN.
