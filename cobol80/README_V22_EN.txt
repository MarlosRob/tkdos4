COBOL-80 V2.2 FOR TK-DOS 4 - NAME TABLE (12/17/2026)
====================================================

WHAT CHANGED
- Programs with many names in WORKING-STORAGE, LOCAL-STORAGE and
  LINKAGE stopped with TABLE FULL. Now each name of 5 letters or more
  in those sections takes only 4 bytes in the compiler table (a key
  computed from the name) instead of the whole name.
- FILE SECTION names and paragraph names are still stored whole (SORT
  and the UNDEFINED PARAGRAPH message use the name).
- Data names are now limited to 63 letters (was 100).
- Generated programs (.COM), COBFIL.LIB and COBRT.LIB are the same as
  V2.1: V2.1 programs do not need to be recompiled.
- Fix: PROCEDURE DIVISION USING BY REFERENCE / BY CONTENT / BY VALUE
  in a subprogram gave MISSING PERIOD (BY) since V2.1. Now accepted
  (BY VALUE is handled as BY REFERENCE).

TESTS (SIMULATOR ONLY)
- Same as V2.1: 80 Coboldicas programs, 576 internet programs, MS
  tests, CALL with SUBA/SUBB, disks 1 to 4.
- 687 programs from large projects: 338 compile (V2.0: 239); none of
  those that compiled before stopped compiling.

LIMITS (MEASURED IN THE SIMULATOR ONLY)
- Two different names with the same key would be taken as one name.
  Among 27,291 distinct names from 1,922 internet sources there was no
  such case. Theoretical chance: about 1 in 100,000 per program with
  300 names.
- Compiling is about 5% slower (3 programs measured).
- Of 46 test programs that gave TABLE FULL in V2.1: 5 now compile, 14
  stop at PROGRAM TOO BIG, 22 still give TABLE FULL (reading 25-30%
  more lines), 5 stop at another error.

FILES
- English edition: bin/EN. The 7 disks are Portuguese.
- Tested only in the simulator, not on a real TK. Needs a TK 64K.
