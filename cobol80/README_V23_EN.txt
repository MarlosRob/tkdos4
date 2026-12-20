COBOL-80 V2.3 FOR TK-DOS 4 (20 Dec 2026)
========================================

WHAT CHANGED
- Functions inside expressions: FUNCTION NUMVAL, REM and RANDOM(seed)
  inside COMPUTE, IF and MOVE (e.g. MOVE FUNCTION NUMVAL(X) TO Y).
  TRIM/UPPER-CASE/LOWER-CASE/REVERSE of a subscripted name or of a
  literal. LENGTH of a function and of a subscripted item.
- RETURN-CODE exists in every program (77 RETURN-CODE PIC S9(4) COMP).
- FUNCTION-ID name. / PROCEDURE DIVISION ... RETURNING name. /
  END FUNCTION name.: the function becomes a subprogram; the result is
  the last parameter. Callers use CALL "NAME" USING a RETURNING r.
  The form r = NAME(a) inside an expression is NOT accepted yet (the TK
  compiles each source on its own and does not know the result type).
- FD without VALUE OF FILE-ID or ASSIGN 'name': the disk file takes the
  FD name (up to 15 letters).
- START ... KEY >= and GREATER THAN OR EQUAL TO.
- Reference modification with a variable length: NAME(1:LEN).
- INSPECT x CONVERTING "abc" TO "xyz" (literals only, up to 12 letters).
- EQUALS in conditions; CANCEL (accepted and ignored); ACCEPT x FROM
  SYSIN/CONSOLE; CALL ... RETURNING.
- 66 name RENAMES a [THRU b].
- # and _ in names (WS_TOTAL, COUNT#).
- COMP/BINARY/COMP-5 with 10 to 18 digits (stored as COMP-3; same
  values, only the memory format changes).
- PROGRAM-ID without a period; ADD a TO literal GIVING b; OCCURS m TO n
  [TIMES] DEPENDING ON x (the table always has its maximum size).
- Old defect fixed (V2.2 and earlier): a field larger than memory
  (e.g. PIC X(20000)) gave COMPILER INTERNAL ERROR, because the
  compiler filled the field over COBRT.LIB before checking its size.
  It now checks first and reports PROGRAM TOO LARGE.
- COBRT.LIB and COBFIL.LIB are the same as V2.2: V2.2 programs do not
  need to be recompiled.

TESTS (SIMULATOR ONLY, NOT ON A REAL TK)
- See the delivery report (687 programs from large projects, 576 from
  the internet, Coboldicas, MS tests, 14 disks).

LEFT OUT (WITH THE REASON)
- ALTERNATE RECORD KEY (8 programs): needs a second index per file; the
  indexes already fill the RAM under the ROM together with COBFIL.
- Programs too large (62) and NAME TABLE FULL (22): the TK memory is
  fully used while compiling. Of the 62, 36 have more than 4 KB of data
  alone (estimated from the source) and 26 use no files.

DISKS (14, SAME LAYOUT AS V2.2)
- New COBOL.COM and COBOL.OVL on the disks with the compiler (01 to 11
  and 13); new example NOVOS23.CBL on disk 06.
- COBOL.OVL grew by 9 sectors; with it the disks would have 37.6 to
  40.2 KB free. To keep 40 KB or more, XCOPY.COM was taken off the disks
  with the compiler (it stays on disk 14, utilities, and on the plain
  TK-DOS 4 disk). Free space now: 43 to 46 KB.
