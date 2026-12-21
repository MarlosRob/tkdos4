       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       PRINCIPAL SECTION.
       P1.
           PERFORM S1.
           DISPLAY "VOLTOU N=" N.
           STOP RUN.
       S1 SECTION.
       S1A.
           MOVE 1 TO N.
           IF N = 1 EXIT SECTION.
           MOVE 8 TO N.
       S1B.
           MOVE 9 TO N.
