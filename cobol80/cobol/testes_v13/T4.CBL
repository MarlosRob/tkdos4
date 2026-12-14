       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ ASSIGN TO 'ESTOQUE.DAT'
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ARQ.
       01  REG.
           05 RCOD  PIC 9(05).
           05 RNOM  PIC X(20).
           05 RQTD  PIC 9(05).
       WORKING-STORAGE SECTION.
       01  WN   PIC 9(02) VALUE ZEROS.
       01  WD   PIC 9(02) VALUE ZEROS.
       01  WM   PIC 9(02) VALUE 60.
       01  WF   PIC X(01) VALUE 'N'.
       PROCEDURE DIVISION.
       P0.
           PERFORM VARYING WN FROM 1 BY 1 UNTIL WN > 5
              EVALUATE TRUE
                 WHEN WN <= 2
                    DISPLAY WN ' MENOR OU IGUAL A 2'
                 WHEN WN >= 4
                    DISPLAY WN ' MAIOR OU IGUAL A 4'
                 WHEN OTHER
                    DISPLAY WN ' E 3'
              END-EVALUATE
           END-PERFORM
           EVALUATE WN
              WHEN 6 DISPLAY 'WN 6 OK'
              WHEN OTHER DISPLAY 'ERRADO'
           END-EVALUATE
           OPEN INPUT ARQ
           PERFORM UNTIL WF = 'S'
              READ ARQ
                 AT END MOVE 'S' TO WF
              END-READ
              IF WF = 'N'
                 DISPLAY RCOD ' ' RNOM
              ELSE
                 CONTINUE
              END-IF
           END-PERFORM
           CLOSE ARQ
           PERFORM 3 TIMES
              DISPLAY 'TRES VEZES'
           END-PERFORM
           PERFORM P1
           DISPLAY 'PROFUNDIDADE ' WD ' ' WM
           MOVE 0 TO WD
           MOVE 70 TO WM
           PERFORM P1
           STOP RUN.
       P1.
           ADD 1 TO WD
           IF WD < WM
              PERFORM P1
           END-IF
           SUBTRACT 1 FROM WD.
