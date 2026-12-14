       IDENTIFICATION DIVISION.
       PROGRAM-ID. R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DATA8      PIC 9(8) VALUE 20261214.
       01  ANO        PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY 'INICIO'.
           MOVE DATA8(1:4) TO ANO.
           DISPLAY 'ANO ' ANO.
           DISPLAY 'MES ' DATA8(5:2).
           DISPLAY 'DIA ' DATA8(7:).
           STOP RUN.
