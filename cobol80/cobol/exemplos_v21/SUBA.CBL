       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CONTA PIC 99 VALUE 0.
       LINKAGE SECTION.
       01 LA PIC 9(4).
       01 LB PIC X(10).
       PROCEDURE DIVISION USING LA LB.
       INICIO.
           ADD 1 TO CONTA.
           PERFORM DOBRA 2 TIMES.
           DISPLAY "SUBA: " LA " " LB " " CONTA.
           MOVE "MUDOU" TO LB.
           CALL "SUBB" USING LA.
           GOBACK.
       DOBRA.
           ADD LA TO LA.
