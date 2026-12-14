       IDENTIFICATION DIVISION.
       PROGRAM-ID. DC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAXA       PIC 9(3)V99 VALUE 5,37.
       01  IENE       PIC 9(3)V999 VALUE 0,034.
       01  VALOR      PIC 9(7)V99 VALUE ZEROS.
       01  MASC       PIC Z.ZZZ.ZZ9,99.
       01  MASC2      PIC ***.**9,99.
       01  MASC3      PIC -ZZ9,999.
       01  NUM        PIC S9(3)V999.
       PROCEDURE DIVISION.
           MOVE 1234,5 TO VALOR.
           MOVE VALOR TO MASC.
           DISPLAY 'VALOR  [' MASC ']'.
           COMPUTE VALOR = VALOR * TAXA.
           MOVE VALOR TO MASC.
           DISPLAY 'X 5,37 [' MASC ']'.
           MOVE 1,5 TO MASC2.
           DISPLAY 'ASTER  [' MASC2 ']'.
           MOVE IENE TO MASC3.
           DISPLAY 'IENE   [' MASC3 ']'.
           COMPUTE NUM = 2,5 - 3,75.
           MOVE NUM TO MASC3.
           DISPLAY 'NEG    [' MASC3 ']'.
           MOVE ZEROS TO MASC2.
           DISPLAY 'ZERO   [' MASC2 ']'.
           STOP RUN.
