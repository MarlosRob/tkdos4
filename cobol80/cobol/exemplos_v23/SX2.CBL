       IDENTIFICATION DIVISION.
       PROGRAM-ID. SX2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CONFIG ASSIGN TO DISK
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IDX ASSIGN TO "IDX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IK.
       DATA DIVISION.
       FILE SECTION.
       FD CONFIG.
       01 CREC PIC X(10).
       FD IDX.
       01 IREC.
          05 IK PIC X(3).
          05 IV PIC X(5).
       WORKING-STORAGE SECTION.
       01 W PIC X(10) VALUE "ABCDEFGHIJ".
       01 L PIC 99 VALUE 4.
       01 S PIC 9 VALUE 2.
       01 K PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT CONFIG.
           MOVE "LINHA1" TO CREC.
           WRITE CREC.
           CLOSE CONFIG.
           OPEN INPUT CONFIG.
           READ CONFIG.
           DISPLAY "[" CREC "]".
           CLOSE CONFIG.
           DISPLAY "[" W(1:L) "]".
           MOVE 6 TO L.
           DISPLAY "[" W(S:L) "]".
           MOVE W(3:L) TO K.
           DISPLAY "[" K "]".
           OPEN OUTPUT IDX.
           MOVE "AAA" TO IK. MOVE "UM" TO IV. WRITE IREC.
           MOVE "CCC" TO IK. MOVE "TRES" TO IV. WRITE IREC.
           MOVE "EEE" TO IK. MOVE "CINCO" TO IV. WRITE IREC.
           CLOSE IDX.
           OPEN INPUT IDX.
           MOVE "BBB" TO IK.
           START IDX KEY >= IK INVALID KEY DISPLAY "INV1".
           READ IDX NEXT.
           DISPLAY "GE " IK.
           MOVE "CCC" TO IK.
           START IDX KEY IS GREATER THAN OR EQUAL TO IK
               INVALID KEY DISPLAY "INV2".
           READ IDX NEXT.
           DISPLAY "GOE " IK.
           MOVE "CCC" TO IK.
           START IDX KEY > IK INVALID KEY DISPLAY "INV3".
           READ IDX NEXT.
           DISPLAY "GT " IK.
           CLOSE IDX.
           STOP RUN.
