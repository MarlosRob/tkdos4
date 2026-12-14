       IDENTIFICATION DIVISION.
       PROGRAM-ID. I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ANTES      PIC X(04) VALUE 'AAAA'.
       01  GRUPO.
           05  G-NOME     PIC X(05) VALUE 'NOME1'.
           05  G-NUM      PIC 9(03) VALUE 123.
           05  FILLER     PIC X(02) VALUE '--'.
           05  G-SIN      PIC S9(02) VALUE -45.
           05  G-BIN      PIC 9(04) COMP VALUE 999.
           05  G-ED       PIC ZZ9 VALUE 7.
           05  G-FLAG     PIC X VALUE 'S'.
               88  G-SIM  VALUE 'S'.
       01  DEPOIS     PIC X(04) VALUE 'BBBB'.
       01  TABELA.
           05  T-ITEM OCCURS 3 TIMES.
               10  T-COD  PIC 9(02).
               10  T-NOM  PIC X(03).
               10  T-SUB  OCCURS 2 TIMES PIC 9.
       01  FIM        PIC X(04) VALUE 'CCCC'.
       01  SOLTO      PIC 9(03) VALUE 456.
       01  W-I        PIC 9.
       01  W-J        PIC 9.
       PROCEDURE DIVISION.
           MOVE ALL 'X' TO TABELA.
           DISPLAY 'TAB ' TABELA.
           INITIALIZE GRUPO TABELA.
           DISPLAY ANTES '/' G-NOME '/' G-NUM '/' G-SIN.
           DISPLAY G-BIN '/' G-ED '/' G-FLAG '/' DEPOIS.
           DISPLAY 'TAB ' TABELA '/' FIM.
           DISPLAY '[' GRUPO ']'.
           ADD 1 TO T-COD(3) T-SUB(3 2).
           DISPLAY T-COD(3) T-SUB(3 2).
           INITIALIZE SOLTO.
           DISPLAY 'SOLTO ' SOLTO.
           MOVE 'ZZZZZ' TO G-NOME.
           INITIALIZE GRUPO REPLACING NUMERIC DATA BY ZEROES
                            ALPHANUMERIC BY ZEROS.
           DISPLAY G-NOME '/' G-FLAG.
           STOP RUN.
