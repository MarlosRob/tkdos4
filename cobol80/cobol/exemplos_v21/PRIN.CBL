       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC X(10) VALUE "ORIGINAL".
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       INICIO.
           PERFORM CHAMA 2 TIMES.
           DISPLAY "PRIN: " A " " B.
           CALL "NAOTEM" USING A
             ON EXCEPTION DISPLAY "EXCECAO OK"
             NOT ON EXCEPTION DISPLAY "ERRADO"
           END-CALL.
           CALL "SUBB" USING BY CONTENT A
             ON EXCEPTION DISPLAY "ERRADO 2"
             NOT ON EXCEPTION DISPLAY "NOT EXCECAO OK"
           END-CALL.
           DISPLAY "FIM " A.
           CALL "NAOTEM".
           STOP RUN.
       CHAMA.
           ADD 1 TO I.
           CALL "SUBA" USING A B.
           DISPLAY "VOLTA " I " " A " " B.
