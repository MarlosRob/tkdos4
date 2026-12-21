       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ ASSIGN TO "ALT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS CODIGO
               ALTERNATE RECORD KEY IS NOME WITH DUPLICATES
               ALTERNATE RECORD KEY IS CIDADE WITH DUPLICATES
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD ARQ.
       01 REG.
          05 CODIGO PIC 9(3).
          05 NOME   PIC X(6).
          05 CIDADE PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 FIM PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT ARQ.
           MOVE 5 TO CODIGO MOVE "PEDRO" TO NOME MOVE "RIO" TO CIDADE
           WRITE REG.
           DISPLAY "W " CODIGO " " ST.
           MOVE 2 TO CODIGO MOVE "ANA" TO NOME MOVE "SP" TO CIDADE
           WRITE REG.
           DISPLAY "W " CODIGO " " ST.
           MOVE 9 TO CODIGO MOVE "BIA" TO NOME MOVE "RIO" TO CIDADE
           WRITE REG.
           DISPLAY "W " CODIGO " " ST.
           MOVE 1 TO CODIGO MOVE "PEDRO" TO NOME MOVE "BH" TO CIDADE
           WRITE REG.
           DISPLAY "W " CODIGO " " ST.
           MOVE 7 TO CODIGO MOVE "CAIO" TO NOME MOVE "SP" TO CIDADE
           WRITE REG.
           DISPLAY "W " CODIGO " " ST.
           DISPLAY "WRITE " ST.
           CLOSE ARQ.
           OPEN INPUT ARQ.
           MOVE "PEDRO" TO NOME.
           READ ARQ KEY IS NOME INVALID KEY DISPLAY "NAO ACHOU".
           DISPLAY "KEY NOME " ST " " CODIGO NOME CIDADE.
           READ ARQ NEXT RECORD.
           DISPLAY "NEXT     " ST " " CODIGO NOME CIDADE.
           MOVE LOW-VALUES TO NOME.
           START ARQ KEY IS NOT LESS THAN NOME.
           DISPLAY "POR NOME:".
           PERFORM LISTA.
           MOVE "RIO" TO CIDADE.
           START ARQ KEY IS EQUAL TO CIDADE.
           DISPLAY "CIDADE RIO:".
           PERFORM LISTA.
           MOVE "RIO" TO CIDADE.
           START ARQ KEY IS GREATER THAN CIDADE.
           DISPLAY "CIDADE > RIO:".
           PERFORM LISTA.
           MOVE 0 TO CODIGO.
           START ARQ KEY IS GREATER THAN CODIGO.
           DISPLAY "POR CODIGO:".
           PERFORM LISTA.
           CLOSE ARQ.
           OPEN I-O ARQ.
           MOVE 9 TO CODIGO.
           READ ARQ.
           MOVE "ZECA" TO NOME.
           REWRITE REG.
           DISPLAY "REWRITE " ST.
           MOVE 2 TO CODIGO.
           DELETE ARQ.
           DISPLAY "DELETE " ST.
           MOVE LOW-VALUES TO NOME.
           START ARQ KEY IS NOT LESS THAN NOME.
           DISPLAY "DEPOIS, POR NOME:".
           PERFORM LISTA.
           CLOSE ARQ.
           STOP RUN.
       LISTA.
           MOVE 0 TO FIM.
           PERFORM UNTIL FIM = 1
              READ ARQ NEXT RECORD AT END MOVE 1 TO FIM
              END-READ
              IF FIM = 0 DISPLAY "  " CODIGO " " NOME " " CIDADE
           END-PERFORM.
