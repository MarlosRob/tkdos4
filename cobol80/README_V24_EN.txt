COBOL-80 V2.4 FOR TK-DOS 4 (2026-12-20)
=======================================

WHAT IS NEW
- User functions (FUNCTION-ID) inside expressions: with
  REPOSITORY. FUNCTION name. a program uses name(a b) or
  FUNCTION name(a b) in MOVE, COMPUTE, IF and DISPLAY, also nested:
  DOUBLE(DOUBLE(2)). A literal argument is converted to the parameter
  type (DOUBLE(500)). Functions without arguments: FUNCTION name.
  EXIT FUNCTION returns from a function.
- CALL with the program name in a field: CALL WS-PROG USING a.
  CALL ... USING BY VALUE x (handled as BY CONTENT).
- 88 name VALUE a FALSE b and 88 name VALUE a WHEN SET TO FALSE IS b;
  SET name TO FALSE.
- Condition names with a subscript: IF OPEN(I), SET CLOSED(I) TO TRUE,
  NOT OPEN(2), WHEN OPEN(4).
- New functions: SUM, MAX and MIN (list or table(ALL)), CHAR(n) and
  DATE-OF-INTEGER(n). SORT of a WORKING-STORAGE table:
  SORT table ON ASCENDING|DESCENDING KEY field (first key is used;
  without KEY the whole element is the key).
- Level 78 constant in OCCURS; STRING without DELIMITED (= BY SIZE);
  stray END-IF after the period; ACCEPT x FROM TIME STAMP (= TIME);
  ACCEPT OMITTED (waits for ENTER); INITIALIZE ... REPLACING ... BY "x"
  and BY ALL "x"; IS GLOBAL and IS EXTERNAL (ignored, single program);
  LEADING/TRAILING without SIGN; 88 VALUE ALL SPACES; PERFORM UNTIL
  EXIT (leave with EXIT PERFORM); reference modification starting at
  name+n (TXT(P + 1:2)); X IS >= a AND IS <= b; NOT ON SIZE ERROR
  after ON SIZE ERROR; WORKING-STORAGE without DATA DIVISION; SELECT
  OPTIONAL; RECORD DELIMITER (ignored).
- Sources with the sequence number one column to the right (space and
  6 digits) and statements running past column 72 (columns 72 and 73
  both used: the line goes up to column 80).
- COBRT.LIB and COBFIL.LIB are the same as in V2.2/V2.3: older programs
  do not need to be recompiled.

LIMITS OF THIS VERSION
- Arguments of the new functions (SUM, MAX, MIN, CHAR,
  DATE-OF-INTEGER) are names, literals or another FUNCTION; arithmetic
  inside the argument (CHAR(ORD("A") + 5)) is not accepted.
- A literal passed to a subprogram loaded from disk (separate .COM) is
  copied byte by byte, as in V2.3; the conversion works for
  subprograms compiled into the same .COM.
  Example on disk 15: COBOL NOVOS24 builds DOBRO in and shows
  CONTA: 00242 (right). If DOBRO was compiled alone first (DOBRO.COM
  on the disk), NOVOS24 uses that one and shows CONTA: 02042 (wrong).
  Delete DOBRO.COM first. Fix: convert the literal in COBFIL.LIB too
  (estimated 15-25k tokens).
- table(ALL) works with single-level OCCURS tables only.

TESTS (SIMULATOR ONLY, NOT ON THE REAL TK)
- 687 programs from large projects: 468 compile (V2.3: 399); none that
  compiled in V2.3 stopped compiling. Apress book: 81 of 113 (V2.3: 77).
  Internet: 234 of 576 (V2.3: 187). Coboldicas: 58 of 80 (V2.3: 57).
  70 Microsoft COBOL-80 screens, PROG023A and PROG40: same as V2.3.
  15 disks: boot, EDIT, compile and run the examples: same.
- A program that uses a FUNCTION is 784 bytes bigger than in V2.3,
  because it carries the larger functions module.
- A program with CALL may be a few bytes bigger (EX8: 2,038 -> 2,052),
  with the same output.

LEFT OUT (WITH REASON AND COST)
- ALTERNATE RECORD KEY (8 programs, 6 from the book): needs a second
  index per file in COBFIL (40-60k tokens, estimated).
- Nested programs (3 from the book): the TK compiles each program from
  its own file; nested programs in one source need another way to read
  the source (25-35k tokens, estimated).
- typedef (7 RocketSoft programs): phase 1 of the compiler has 11 bytes
  free; code must leave phase 1 first (15-20k tokens, estimated).
- Report Writer (3 from the book, chapter 18): a whole REPORT SECTION,
  too big for the TK.

DISKS (15)
- New COBOL.COM and COBOL.OVL on the disks with the compiler.
- COBOL.OVL grew 13 sectors (49,152 bytes). To keep 40,960 bytes free on
  every disk, NOVOS18.CBL moved from disk 06 to the new disk 15 (V24),
  which also holds the NOVOS24.CBL example and the DOBRO.CBL function.
  Free space: 40,960 to 79,616 bytes (40 to 77.75 KB).
