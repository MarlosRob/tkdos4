       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS VALUE ZEROS.
          02 F1 PIC XX.
          02 F2 PIC X(3).
          02 G3.
             03 F3 PIC 99.
             03 F4 PIC X VALUE "A".
       01 OUTRO PIC X(3).
       01 BRANCOS VALUE SPACES.
          02 B1 PIC 9(2).
          02 B2 PIC X(2).
       77 N7 PIC 99.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" FLAGS "][" OUTRO "][" BRANCOS "][" N7 "]".
           STOP RUN.
