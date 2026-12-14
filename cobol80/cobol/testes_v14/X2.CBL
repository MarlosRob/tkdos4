       IDENTIFICATION DIVISION.
       PROGRAM-ID. X2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       INICIO.
           MOVE 5 TO N
           PERFORM P1
           MOVE 20 TO N
           PERFORM P1
           DISPLAY "FIM"
           STOP RUN.
       P1.
           DISPLAY "P1 " N
           IF N > 10
              EXIT PARAGRAPH
           END-IF
           DISPLAY "PEQUENO".
       P2.
           DISPLAY "ERRO P2".
