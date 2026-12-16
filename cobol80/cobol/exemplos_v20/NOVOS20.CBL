       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOVOS20.
      * V2.0: SORT com USING/GIVING e com INPUT/OUTPUT PROCEDURE.
      * Cria ENTRA.DAT, ordena por nome e por valor (maior primeiro).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ENTRA ASSIGN TO "ENTRA.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SAIDA ASSIGN TO "SAIDA.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT TRAB ASSIGN TO "TRAB.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD ENTRA.
       01 REG-E.
          02 E-NOME PIC X(8).
          02 E-VAL PIC 9(3).
       FD SAIDA.
       01 REG-S PIC X(11).
       SD TRAB.
       01 REG-T.
          02 T-NOME PIC X(8).
          02 T-VAL PIC 9(3).
       WORKING-STORAGE SECTION.
       01 FIM PIC 9 VALUE 0.
       01 I PIC 99.
       01 P PIC 99.
       01 NOMES PIC X(40) VALUE
           "MARIA   JOAO    ANA     PEDRO   CARLOS  ".
       01 VALS PIC X(15) VALUE "050120050300010".
       PROCEDURE DIVISION.
       INICIO.
           OPEN OUTPUT ENTRA
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
              COMPUTE P = (I - 1) * 8 + 1
              MOVE NOMES(P:8) TO E-NOME
              COMPUTE P = (I - 1) * 3 + 1
              MOVE VALS(P:3) TO E-VAL
              WRITE REG-E
           END-PERFORM
           CLOSE ENTRA
           SORT TRAB ON ASCENDING KEY T-NOME
                USING ENTRA GIVING SAIDA
           DISPLAY "POR NOME:"
           PERFORM MOSTRA
           SORT TRAB ON DESCENDING KEY T-VAL ASCENDING KEY T-NOME
                INPUT PROCEDURE IS LER
                OUTPUT PROCEDURE IS ESCR
           STOP RUN.
       MOSTRA.
           MOVE 0 TO FIM
           OPEN INPUT SAIDA
           PERFORM UNTIL FIM = 1
              READ SAIDA AT END MOVE 1 TO FIM
                 NOT AT END DISPLAY REG-S
              END-READ
           END-PERFORM
           CLOSE SAIDA.
       LER.
           MOVE 0 TO FIM
           OPEN INPUT ENTRA
           PERFORM UNTIL FIM = 1
              READ ENTRA AT END MOVE 1 TO FIM
                 NOT AT END RELEASE REG-T FROM REG-E
              END-READ
           END-PERFORM
           CLOSE ENTRA.
       ESCR.
           DISPLAY "POR VALOR DESC E NOME:"
           MOVE 0 TO FIM
           PERFORM UNTIL FIM = 1
              RETURN TRAB AT END MOVE 1 TO FIM
                 NOT AT END DISPLAY T-NOME " " T-VAL
              END-RETURN
           END-PERFORM.
