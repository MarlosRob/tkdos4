       IDENTIFICATION DIVISION.
       PROGRAM-ID. E1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 B PIC 99 VALUE 3.
       01 I PIC 99 VALUE 0.
       01 J PIC 99 VALUE 2.
       01 T.
          05 N PIC X(3) OCCURS 5.
       01 C PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       INICIO.
           IF A > B * 3 DISPLAY "OK1" ELSE DISPLAY "ERRO1".
           IF A - B = 7 DISPLAY "OK2" ELSE DISPLAY "ERRO2".
           IF A NOT < B + 8 DISPLAY "ERRO3" ELSE DISPLAY "OK3".
           IF 2 * (A + B) = 26 DISPLAY "OK4" ELSE DISPLAY "ERRO4".
           IF A = 10 AND B + 1 = 4 DISPLAY "OK5" ELSE DISPLAY "ERRO5".
           IF A > 20 - J * 6 DISPLAY "OK6" ELSE DISPLAY "ERRO6".
           MOVE "CCC" TO N(1). MOVE "AAA" TO N(2).
           MOVE "BBB" TO N(3). MOVE "EEE" TO N(4). MOVE "DDD" TO N(5).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5 - 1
              IF N (I) > N (I + 1)
                 ADD 1 TO C
              END-IF
           END-PERFORM.
           DISPLAY "TROCAS " C.
           IF A = 10 OR 11 DISPLAY "OK7".
           IF A > B AND < 12 DISPLAY "OK8".
           IF A IS NUMERIC DISPLAY "OK9".
           IF B IS POSITIVE DISPLAY "OK10".
           DISPLAY "FIM".
           STOP RUN.
