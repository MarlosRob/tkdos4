       IDENTIFICATION DIVISION.
       PROGRAM-ID. FT2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FDOB
           FUNCTION FNOME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 R PIC 9(5).
       01 T PIC X(12).
       PROCEDURE DIVISION.
           MOVE FDOB(N) TO R.
           DISPLAY "MOVE " R.
           COMPUTE R = FDOB(500) + 1.
           DISPLAY "COMPUTE " R.
           IF FDOB(3) = 6 DISPLAY "IF OK".
           MOVE FNOME("ABC") TO T.
           DISPLAY "[" T "]".
           STOP RUN.
