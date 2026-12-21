COBOL-80 V2.5 FOR TK-DOS 4 (2026-12-21)
=======================================

WHAT IS NEW
- ALTERNATE RECORD KEY on indexed files (up to 2 alternate keys per
  file, with or without WITH DUPLICATES):
  READ file KEY IS alternate-key, START file KEY IS =|>|>=|NOT <
  alternate-key and READ NEXT in that key's order. WRITE, REWRITE and
  DELETE keep the alternate keys up to date.
  The alternate index lives in memory only and is rebuilt at OPEN by
  reading the records: the file on disk has the same format as in V2.4.
  Records with the same alternate key come back in the order they were
  written.
- Nested programs in the same source (IDENTIFICATION DIVISION inside
  another program, up to END PROGRAM): CALL "NAME" finds the program in
  the same source and compiles it into the same .COM.
  PROGRAM-ID name IS INITIAL: its data goes back to the initial values
  on every CALL. The program name may be a reserved word
  (PROGRAM-ID. Dynamic).
- A literal passed to a subprogram loaded from disk (separate .COM) is
  now converted to the parameter type, as for a subprogram compiled in
  (the V2.4 limit was fixed in COBFIL.LIB).
- Reference modification after a subscript: TABLE(I)(3:2).
- New functions: MEAN, RANGE, SQRT and SECONDS-PAST-MIDNIGHT.
- Group with VALUE ZEROS / SPACES (the items inside get the figurative
  constant).
- DISPLAY and ACCEPT with LINE field and COLUMN field (position taken
  from a variable); REVERSED and BLINKING accepted (the TK has no such
  effects).
- EXIT SECTION; STOP RUN RETURNING n and GOBACK RETURNING n; DISPLAY
  "A" & "B" (joined literals); BINARY-DOUBLE; DEPENDING ON name OF
  group; START ... KEY name OF record; SELECT ... SHARING (accepted).

LIMITS OF THIS VERSION
- ALTERNATE without WITH DUPLICATES accepts repeated keys (no status
  22).
- A nested program that uses GLOBAL data of the outer program is not
  accepted (the TK compiles each program as a separate unit). CALL with
  the name in a variable does not find nested programs.
- Up to 4 nested programs per source; names compared by their first
  11 letters.

TESTS (SIMULATOR ONLY, NOT ON THE REAL TK)
Each number: what it measures / what it does not / where tested.
- 687 programs from 16 large projects: V2.4 compiled 467, V2.5
  compiles 491 (+24, none lost). Measures: compiles with no error.
  Does not measure: correct run. Where: simulator.
- Apress book (113 programs, inside the 687): 81 -> 88. Same label.
- Coboldicas: 56 -> 57 of 80 (gained PROGVSAM). Internet (Rosetta Code
  and 2 repositories): 231 -> 238 of 576. None lost. Measures: compiles
  and writes the .COM. Does not measure: output. Where: simulator.
- 70 tests from the Microsoft COBOL-80 manual: 70 screens equal to
  V2.4. PROG023A and PROG40: final screen equal to V2.4, line by line.
  CALLT (subprograms): same output. Measures: screen text. Does not
  measure: real TK. Where: simulator.
- Alternate keys: book 17-4 + 17-5 with 21 films (by director, by
  title, READ KEY JAWS) and test D2 (WRITE/READ/REWRITE/DELETE) checked
  against the expected result. Where: simulator.
- Nested programs: book 16-1 (Steady 5/7, Dynamic 5/12), 16-9
  (36/23/23, checked against a Python computation) and 16-2 with a
  subprogram from disk (1000004 valid, 1234567 invalid). Where: simulator.
- Sizes: COBOL.OVL 51,968 bytes (V2.4: 49,152), COBFIL.LIB 7,021
  (V2.4: 6,090). V2.4 programs run without recompiling (COBRT.LIB
  changed 1 byte, same signature). Where: measured on the files.
- Nothing was tested on a real TK.

LEFT OUT (WITH THE REASON)
- typedef and "::" (7 RocketSoft programs): phase 1 of the compiler is
  down to 1 free byte; it would have to be split into more pieces.
- Bigger name table (programs that stop at NAME TABLE FULL): there is no
  free memory while compiling; it would need a table on disk.
- COPY ... REPLACING: part A of the compiler has 2 free bytes.
- Report Writer (REPORT SECTION): too big for the TK.
