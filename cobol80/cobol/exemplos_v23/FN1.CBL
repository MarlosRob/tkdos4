       IDENTIFICATION DIVISION.
       PROGRAM-ID. FN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OP PIC X(30) VALUE "abcde  hello world  xyz".
       01 REC.
          05 NM PIC X(10) VALUE "  joao   ".
       01 TB.
          05 IT PIC X(6) OCCURS 3 TIMES.
       01 I PIC 9 VALUE 2.
       01 R PIC X(20).
       PROCEDURE DIVISION.
           MOVE "UM" TO IT(1).
           MOVE " DOIS " TO IT(2).
           MOVE "TRES" TO IT(3).
           MOVE FUNCTION UPPER-CASE(WS-OP(6:12)) TO R
           DISPLAY "[" R "]"
           DISPLAY "[" FUNCTION TRIM(NM OF REC) "]"
           DISPLAY "[" FUNCTION TRIM(IT(I)) "]"
           MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(NM)) TO R
           DISPLAY "[" R "]"
           DISPLAY "[" FUNCTION REVERSE(IT(3)) "]"
           DISPLAY "[" FUNCTION LOWER-CASE("ABC") "]"
           DISPLAY "[" FUNCTION TRIM("  lit  ") "]"
           STOP RUN.
