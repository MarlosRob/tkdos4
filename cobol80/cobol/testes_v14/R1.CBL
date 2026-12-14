       IDENTIFICATION DIVISION.
       PROGRAM-ID. R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DATA8      PIC 9(8) VALUE 20261214.
       01  ANO        PIC 9(4).
       01  TEXTO      PIC X(10) VALUE 'ABCDEFGHIJ'.
       01  I          PIC 99.
       01  N          PIC 9(2) VALUE 3.
       01  J          PIC 99.
       01  INV        PIC X(10).
       01  SAIDA      PIC X(20) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE DATA8(1:4) TO ANO.
           DISPLAY 'ANO ' ANO ' MES ' DATA8(5:2) ' DIA ' DATA8(7:).
           MOVE 'XY' TO TEXTO(3:2).
           DISPLAY TEXTO.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
              COMPUTE J = 11 - I
              MOVE TEXTO(I:1) TO INV(J:1)
           END-PERFORM.
           DISPLAY 'INV ' INV.
           IF TEXTO(N:1) = 'X'
              DISPLAY 'POS 3 = X'
           END-IF.
           MOVE TEXTO(1:LENGTH OF ANO) TO SAIDA.
           DISPLAY '[' SAIDA ']'.
           DISPLAY 'FIM'.
           STOP RUN.
