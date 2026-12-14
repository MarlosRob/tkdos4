      * C1.CBL - V1.4: LINHA DE CONTINUACAO (COLUNA 7 = -)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(60) VALUE "ABCDEFGHIJ
      -    "KLMNOP".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       INICIO.
           DISPLAY "UM DOIS TRES ****************************************
      -    "QUATRO".
           DISPLAY "[" MSG "]".
           DISPLAY 'ASPAS SIMPLES ------------------------------------------
      -        'FIM'.
           MOVE 5 TO N.
           DISPLAY "N=" N.
           STOP RUN.
