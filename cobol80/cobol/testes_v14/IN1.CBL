       IDENTIFICATION DIVISION.
       PROGRAM-ID. IN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NOME PIC X(10) VALUE "111ABC1   ".
       01 W-CPF  PIC X(14) VALUE "123.456.789-01".
       01 N1 PIC 99 VALUE 0.
       01 N2 PIC 99 VALUE 0.
       01 N3 PIC 99 VALUE 0.
       01 N4 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       INICIO.
           INSPECT W-NOME TALLYING  N1
                   FOR LEADING '1'
           DISPLAY "LEAD1 " N1
           INSPECT W-NOME
                          TALLYING N2
                          FOR ALL " "
           DISPLAY "ESP " N2
           INSPECT W-CPF TALLYING N3 FOR ALL '.'
           INSPECT W-CPF TALLYING N4 FOR ALL '-'
           DISPLAY "PONTOS " N3 " TRACOS " N4
           INSPECT W-NOME REPLACING LEADING "1" BY "*"
           DISPLAY "[" W-NOME "]"
           STOP RUN.
