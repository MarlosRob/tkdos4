      * DOBRO: funcao do usuario (FUNCTION-ID) usada pelo NOVOS24
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOBRO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       01 LR PIC 9(5).
       PROCEDURE DIVISION USING LN RETURNING LR.
           COMPUTE LR = LN * 2.
           GOBACK.
       END FUNCTION DOBRO.
