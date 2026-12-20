       IDENTIFICATION DIVISION.
       PROGRAM-ID. FT3.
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
           MOVE FUNCTION FDOB(N) TO R.
           DISPLAY "FUNCTION " R.
           COMPUTE R = FDOB(500) + 1.
           DISPLAY "LITERAL " R.
           IF FDOB(3) = 6 DISPLAY "IF OK".
           COMPUTE R = FDOB(FDOB(2)).
           DISPLAY "ANINHADA " R.
           DISPLAY "DISPLAY " FDOB(7).
           MOVE FNOME("AB") TO T.
           DISPLAY "[" T "]".
           STOP RUN.
