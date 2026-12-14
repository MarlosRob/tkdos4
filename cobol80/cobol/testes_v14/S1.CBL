       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB.
          05 ITEM OCCURS 5 TIMES INDEXED BY IX.
             10 COD PIC 99.
             10 NOM PIC X(6).
       01 PROC PIC 99 VALUE 0.
       01 ST PIC X VALUE "A".
          88 APROVADO VALUE "A".
          88 CANCELADO VALUE "C".
       01 K PIC 9.
       PROCEDURE DIVISION.
       INICIO.
           MOVE 10 TO COD(1) MOVE "ANA" TO NOM(1)
           MOVE 20 TO COD(2) MOVE "BIA" TO NOM(2)
           MOVE 30 TO COD(3) MOVE "CAIO" TO NOM(3)
           MOVE 40 TO COD(4) MOVE "DANI" TO NOM(4)
           MOVE 50 TO COD(5) MOVE "EVA" TO NOM(5)
           MOVE 30 TO PROC
           SET IX TO 1
           SEARCH ITEM
               AT END DISPLAY "NAO ACHOU 1"
               WHEN COD (IX) = PROC
                  DISPLAY "ACHOU " NOM(IX) " POS " IX
           END-SEARCH
           MOVE 99 TO PROC
           SET IX TO 1
           SEARCH ITEM
               AT END DISPLAY "NAO ACHOU 99"
               WHEN COD (IX) = PROC
                  DISPLAY "ERRO"
           END-SEARCH
           MOVE 50 TO PROC
           SEARCH ALL ITEM
               AT END DISPLAY "ERRO2"
               WHEN COD (IX) = PROC
                  DISPLAY "ALL " NOM(IX)
           END-SEARCH
           SET IX TO 2
           SEARCH ITEM
               WHEN COD (IX) = 10 DISPLAY "ERRO3"
               WHEN COD (IX) > 25
                  SEARCH ITEM
                     WHEN NOM (IX) = "EVA" DISPLAY "DENTRO " IX
                  END-SEARCH
                  DISPLAY "FORA " IX
           END-SEARCH
           SET CANCELADO TO TRUE
           DISPLAY "ST " ST
           IF APROVADO DISPLAY "ERRO4" ELSE DISPLAY "CANC OK".
           SET APROVADO TO TRUE
           IF APROVADO DISPLAY "APROV OK".
           SET IX TO 3
           SET K TO IX
           DISPLAY "K " K
           DISPLAY "FIM"
           STOP RUN.
