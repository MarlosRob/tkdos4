       IDENTIFICATION DIVISION.
       PROGRAM-ID. E2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99 VALUE 0.
       01 Q PIC 99 VALUE 4.
       01 F PIC X VALUE "N".
       01 A PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       INICIO.
           PERFORM VARYING I FROM 1 BY 1 UNTIL
                   (I > Q) OR
                   (F EQUAL 'S')
              IF I = 3 MOVE 'S' TO F END-IF
           END-PERFORM
           DISPLAY "I " I
           IF (A > 3) AND (A < Q + 2) DISPLAY "OK1".
           IF (A + 1 > 5) DISPLAY "OK2".
           IF NOT (A = 4) DISPLAY "OK3".
           DISPLAY "FIM"
           STOP RUN.
