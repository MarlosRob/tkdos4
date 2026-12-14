       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WI   PIC 9(02) VALUE ZEROS.
       01  WF   PIC X(01) VALUE 'N'.
       PROCEDURE DIVISION.
       P0 SECTION.
           PERFORM VARYING WI FROM 1 BY 1 UNTIL
                               WF EQUAL 'S'
               PERFORM P1
               IF WI > 3
                  MOVE 'S' TO WF
               END-IF
           END-PERFORM
           DISPLAY 'FIM ' WI
           STOP RUN.
       P1 SECTION.
           DISPLAY 'P1 ' WI.
       P1-END. EXIT.
