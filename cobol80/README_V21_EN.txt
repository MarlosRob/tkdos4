COBOL-80 V2.1 FOR TK-DOS 4 - CALL FROM DISK (12/16/2026)
=========================================================

WHAT CHANGED
- CALL "NAME" now loads NAME.COM from disk when the call runs.
  Before, the subprogram had to be inside the main .COM, and programs
  with several subprograms gave PROGRAM TOO BIG.
- A subprogram compiled alone (PROCEDURE DIVISION USING ...) is now
  written as NAME.COM ("(FOR CALL FROM DISK)").
  If it is too large to run alone, the compiler shows
  SUBPROGRAM TOO LARGE / NOT SAVED: IT GOES INTO THE CALLER .COM
  and it still goes into the main program's .COM, as in V2.0.
- BY REFERENCE and BY CONTENT parameters, CALL inside a subprogram,
  ON EXCEPTION and NOT ON EXCEPTION.

HOW TO USE (the PRIN, SUBA and SUBB example is on DISCO4)
1. Compile the subprograms first:  COBOL SUBA   COBOL SUBB
2. Then the main program:          COBOL PRIN
3. Run the main program:           PRIN
When the main program is compiled, for each CALL "NAME":
- NAME.COM is on the disk -> call from disk (NAME.COM is read at run time);
- no NAME.COM but NAME.CBL exists -> the subprogram goes inside the same
  .COM, as in V2.0;
- neither exists -> call from disk (NAME.COM must exist at run time).
NAME.COM is searched in the current drive and in the PATH.

RULES OF CALL FROM DISK
- The subprogram's WORKING-STORAGE goes back to its initial values on
  each CALL.
- STOP RUN inside the subprogram ends the whole program
  (use GOBACK or EXIT PROGRAM to return to the main program).
- Running the subprogram directly at A> just ends.
- Errors at CALL time (without ON EXCEPTION the program stops with the
  message; with ON EXCEPTION the exception block runs):
    SUBPROGRAM NOT FOUND: NAME
    OUT OF MEMORY IN CALL OF NAME
    READ ERROR IN CALL OF NAME
    COBRT.LIB OF ANOTHER VERSION IN NAME
    NOT A SUBPROGRAM: NAME
- COBFIL.LIB must be on the disk (it does the loading).

RECOMPILE
- COBRT.LIB changed: programs compiled with V2.0 must be compiled again.
- English edition: two runtime messages are shorter now
  (ERROR: EXPRESSION TOO COMPLEX, ERROR: PERFORM TOO DEEP), so COBRT.LIB
  stays at $AB00 as in V2.0.

DISKS
- The 6 disks are the ones from entrega_m20 (TK-DOS 4 version q) with
  COBOL-80 V2.1 in place of V2.0. BASICDOS.SYS and the demos stay.
- New DISCO7_TRABALHO (work disk): same as DISCO1 without the 4 example
  .CBL files, for compiling large programs. 20,480 bytes free.
- The compiler grew 2,304 bytes (CALL from disk), so each disk with the
  compiler has 2,304 bytes less free space than in V2.0. Example:
  PROG045A (8,331 bytes compiled) no longer fits on DISCO1; on DISCO7 it
  compiles with 1,280 bytes left.
- Free bytes: DISCO1 16,896, DISCO2 13,312, DISCO3 14,336, DISCO4 13,056,
  DISCO5 8,704, DISCO6 27,904, DISCO7 20,480.
- Programs that use CALL grew 530 to 630 bytes.
- Everything tested in the simulator only.

REGRESSION (simulator only, compared with V2.0)
- Coboldicas (80): none lost; 5 more compile (CALL from disk).
- Internet (576): 152 -> 163. 0369 (variadic) said SUBPROGRAM OK because
  V2.0 did not check a subprogram's PROCEDURE DIVISION; V2.1 checks it and
  stops at DELIMITED REPEATED (GnuCOBOL extension, never supported).
- Microsoft manual tests (70): 67 same; M17, M18 and M43 now compile
  (the called subprogram is not on the test disk).
- PROG023A and PROG40, disks 1 to 4 and the English edition: same output.
