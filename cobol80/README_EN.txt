COBOL-80 FOR TK-DOS 4 V2.0 - SOURCES
(English version of LEIAME.txt)

cobol/cbuild.py      builds COBOL.COM, COBOL.OVL, COBRT.LIB and COBFIL.LIB:
                     TKDOS=<folder with the TK-DOS 4 version o sources> python3 cbuild.py
cobol/mkcrt.py       generates crt.asm (run-time routines) from the crt_*.asm parts
                     crt.asm becomes COBRT.LIB (loaded from $AB00 to $BFFF)
cobol/ldr.asm        COBRT.LIB loader: placed at the start of every .COM and of COBOL.COM
cobol/cb1..cb10.asm  compiler (cb1 loading and overlay, cb2/cb2c/cb2f data division,
                     cb3 common, cb4/cb5 procedure division, cb6 files, cb7 V1.4 new statements
                     in phase 2b), cbmsg.asm messages
cobol/bank.asm       V1.6: bank switching for phase 2b: cb6+cb8 (files, INITIALIZE)
                     and cb9 (SEARCH, INSPECT, STRING, UNSTRING) read from COBOL.OVL when used
cobol/cobfil.asm     COBFIL.LIB (sequential, relative and indexed files)
cobol/mod_*.asm      modules the compiler adds to a program only when it uses them
cobol/deftest_entrega.py  file list of the release disk (used by the TK-DOS 4 build.py)
cobol/sim.py, t_m1.py     simulator and test script (need the TK-DOS 4 sources)
cobol/exemplos*, testes_m5  test programs used in milestones 1 to 5
cobol/regressao      V1.1 scripts: compare V1.0 x V1.1 screens, measure start-up time, release disk
ferramentas/          list of reserved words taken from the original COBOL-80, and the guide generator

Release disk: in the TK-DOS 4 (version l) source folder,
BOOT=1 SYS=sys_shell.asm OUT=COBOL80_TKDOS4.dsk DEFTEST=.../cobol/deftest_entrega.py python3 build.py
Tested only in the TK-DOS 4 simulator.

ENGLISH EDITION (15/12/2026)
What it is: the same V1.6 compiler, with every message of the compiler (COBOL.COM, COBOL.OVL)
and of the runtime (COBRT.LIB, COBFIL.LIB) in English. Files in bin/EN; guide in
bin/COBOL80_TKDOS4_guide_EN.pdf (generator ferramentas/guia_pdf_en.py).
How it is built: LANG_CB=EN TKDOS=<TK-DOS 4 folder> python3 cbuild.py. cbuild.py passes every source
through cobol/lang_en_cb.py, which swaps the text only on .asc lines (73 pairs); the build stops if any
pair is not found. Output goes to cobol/en/. Without LANG_CB=EN the build gives the Portuguese files,
byte-identical to V1.6 (compared on 15/12/2026).
Differences: a program compiled by the English compiler needs the English COBRT.LIB, and a program
compiled by the Portuguese compiler needs the Portuguese one; mixing them gives
"ERROR: COBRT.LIB FROM ANOTHER VERSION" (compile again). The example programs (OLA, CALC, TABUADA,
TELA, AGENDA, ESTOQUE, CLIENTES, RELAT, NOTAS, DATAS, TEXTO, MODERNO, NOVOS16) still show their own
texts in Portuguese. The English disk is built with LANG_TK=EN on the TK-DOS 4 side as well.
Fits: COBOL.COM 3,822 bytes, COBRT.LIB 5,374 bytes still at $AB00 (measured by the assembler).
Tested in the simulator (15/12/2026): English disk with TK-DOS 4 version l in English: COBOL OLA shows
"COBOL-80 FOR TK-DOS 4 V1.6", "COMPILING OLA.CBL", "SAVED: OLA.COM", "608 BYTES, 21 LINES"; OLA runs;
COBOL ERRO1 shows "ERROR IN LINE 9: UNDEFINED NAME (NADA)".
Not tested: the other messages one by one, programs with files, a real TK2000.

V1.2 (14/12/2026):
- cb1.asm: columns 1 to 6 accept digits or blanks; * or / in column 7 is a comment;
  in fixed format anything past column 72 is ignored (sources from the internet compile).
- cb3.asm: an error while writing the .COM shows in parentheses the DOS code, track, sector,
  headers read, read counter (high and low) and drive, in hexadecimal.
- cbmsg.asm: V1.2 banner. Built with the TK-DOS 4 version l sources.
- Regression: 31 simulator programs with the same screens as V1.1 (only the free space changes).

V1.3 (14/12/2026):
- cb2f.asm: SELECT ... ASSIGN TO 'name' (file name in quotes); FILE-ID accepted the same
  way; LABEL RECORD may be missing in the FD.
- kwgen.py and cb4.asm: EVALUATE (TRUE or a variable, WHEN, WHEN OTHER, END-EVALUATE),
  CONTINUE, END-IF, >= and <=, inline PERFORM (UNTIL, VARYING, TIMES) with END-PERFORM.
  Fixed in cb4: the SECTION level was lost when the next item was read.
- cb6.asm: END-READ.
- crt_ctl.asm: PERFORM accepts 63 levels; the 64th stops with "ERRO: PERFORM ANINHADO DEMAIS".
  Temporary stack moved to $1080 (crt_head.asm).
- ldr.asm, cbuild.py and cb5.asm: file, date and ACCEPT modules run at $6800-$6FFF;
  the loader copies them there when the program starts. Programs of up to 6,592 bytes of code
  and data (before, PROG023A, 7,811 bytes, gave PROGRAMA GRANDE DEMAIS).
- crt_head/crt_pos/mod_acp: a line longer than 40 columns on the last screen line wraps
  to the next line, as on the other lines (before, whatever passed column 40 was lost).
- cbmsg.asm: V1.3 banner. COBRT.LIB changed: V1.2 programs must be compiled again.
- cobol/testes_v13: T1 to T5, V1.3 test programs (deftest_v13.py builds the disk).
- Regression: 31 simulator programs with the same text as V1.2 (only version and
  sizes change); CANTO and CANTO2 screens identical pixel by pixel. Tested only in the simulator.

V1.4 (14/12/2026):
- New compiler phase 2b (cb6+cb7 at $AB00, the COBRT.LIB area during compilation).
- cb6.asm: NOT AT END and NOT INVALID KEY; END-WRITE.
- cb1.asm: *> comments, accented letters become plain letters, continuation line (-),
  COPY of a file on disk (copybook).
- cb2/cb2f: OCCURS at level 01, RECORD CONTAINS, DECIMAL-POINT IS COMMA.
- cb4/cb7: IF ... THEN; INITIALIZE (with REPLACING); reference modification NAME(start:length);
  arithmetic inside conditions and subscripts (IF A + B > C, N(I) > N(I + 1));
  INSPECT LEADING and INSPECT over several lines; LENGTH OF; FUNCTION LENGTH and REVERSE;
  SEARCH and SEARCH ALL (AT END, WHEN, END-SEARCH); SET condition TO TRUE;
  EXIT PERFORM and EXIT PARAGRAPH; ACCEPT FROM DATE YYYYMMDD and DAY YYYYDDD.
- mod_fn.asm (new module): FUNCTION MOD, INTEGER, ORD, INTEGER-OF-DATE and RANDOM.
- crt_calc.asm: comparison of expressions (operation 10) and call to the functions module.
  COBRT.LIB changed: V1.3 programs must be compiled again.
- Limits: a condition starting with an expression in parentheses ((A + B) * 2 = 26) gives
  CONDICAO INVALIDA; SEARCH ALL searches sequentially; SEARCH without VARYING; SET condition
  TO TRUE without subscript; FUNCTION REVERSE only on a field without OCCURS up to 255 bytes;
  numeric FUNCTIONs only inside an expression; RANDOM is seeded from the TK-DOS clock.
- cobol/testes_v14: V1.4 test programs (N1 N2W X1 X2 D1 L1 C1 CP1 I1 DC1 R1 R2
  E1 E2 IN1 FN1 S1).
- Regression: 31 simulator programs and T1-T5 with the same text as V1.3 (only version
  and sizes change). Programs from the Coboldicas repository (83): 14 compile in V1.3 and 47 in V1.4
  (simulator; measures only whether they compile, not whether they run correctly). Tested only in the simulator.

V1.4 ON THREE DISKS (14/12/2026)
Each disk: complete TK-DOS 4 + compiler + part of the examples.
 DISCO1_BASICO   OLA, CALC, TABUADA, TELA          43,008 bytes free
 DISCO2_ARQUIVOS AGENDA, ESTOQUE, CLIENTES, RELAT  39,424 bytes free
 DISCO3_V14      NOTAS, DATAS, TEXTO (new)         43,520 bytes free
New examples in cobol/exemplos_v14. Build: cobol/deftest_3d.py (env EXS).
Tested only in the simulator.

V1.5 (15/12/2026): modern syntax of the internet examples
- cb1.asm: >> lines (>>SOURCE FORMAT FREE and others) are skipped; GOBACK works as
  STOP RUN; rule for columns 1-6: digits only = sequence number (fixed format),
  letters and digits mixed = free format. Fix: in free format, a level number
  in columns 5-6 (e.g. "    10 COD") is no longer taken as a sequence number.
- cb2.asm: IDENTIFICATION DIVISION optional (a program may start at PROGRAM-ID); period after
  the program name optional; LOCAL-STORAGE SECTION accepted as WORKING-STORAGE.
- cbmsg.asm: V1.5 banner. COBRT.LIB and COBFIL.LIB are the same as V1.4: V1.4 programs
  do NOT need to be compiled again. COBOL.OVL grew 256 bytes (29,184).
- cobol/exemplos_v15/MODERNO.CBL: example with the new syntax.
- Three disks: DISCO1 42,752, DISCO2 39,168, DISCO3_V15 (NOTAS, DATAS, TEXTO, MODERNO)
  42,752 bytes free.
- Regression: V1.4 tests, T1-T5 and the 31 simulator programs with the same text (only the
  OVL size changes). Coboldicas: 47 of 83 compile (same as V1.4). 576 sources from the internet
  (Rosetta Code and 2 repositories): 91 compile in V1.5, 69 in V1.4, none lost
  (measures only whether they compile). Tested only in the simulator.

V1.6 (15/12/2026):
- bank.asm, cb8.asm, cb9.asm, cbuild.py: file statements, INITIALIZE, SEARCH, INSPECT, STRING and
  UNSTRING leave the resident phase 2b and become 2 banks read from COBOL.OVL into a window below $C000.
- cb4.asm: END PROGRAM, PERFORM WITH TEST BEFORE/AFTER, DIVIDE ... REMAINDER, EVALUATE with ALSO and ANY,
  the same paragraph name in different sections, END-ADD/END-DISPLAY and the other statement END-s.
- cb2.asm: VALUE "text" without PICTURE (also in a group with fields inside), USAGE BINARY/COMP-4/COMP-5,
  ID DIVISION, REMARKS. cb7.asm: FUNCTION UPPER-CASE, LOWER-CASE, TRIM [LEADING|TRAILING].
- mod_dat.asm: ACCEPT FROM DAY-OF-WEEK. crt_parts.py: the embedded sign is only undone in a signed
  numeric field (before, lowercase p to z and { | } ~ became digits or signs in DISPLAY and MOVE).
- V1.5 programs must be compiled again (COBRT.LIB changed). Tested only in the simulator.

V1.7 (15/12/2026): what was missing from Microsoft COBOL-80
Compared with the 1978 Microsoft COBOL-80 manual, read only up to page 67.
- cb10.asm (new bank 3) and mod_dcl.asm: CALL "NAME" USING [BY REFERENCE | BY CONTENT],
  LINKAGE SECTION, PROCEDURE DIVISION USING, EXIT PROGRAM and GOBACK in the subprogram.
  "COBOL MAIN" compiles MAIN.CBL and then each called NAME.CBL (same disk) into a single
  MAIN.COM (the compiler does the job of L80). Up to 8 subprograms.
  Parameters are copied in and, for BY REFERENCE, copied back (the smaller of the two
  lengths). The subprogram's WORKING-STORAGE keeps its values between calls.
  ON EXCEPTION never happens; NOT ON EXCEPTION always runs. Not supported: CALL with the
  name in a field, CANCEL, RETURN-CODE, several programs in one .CBL. A subprogram compiled
  alone gives an error at USING. Example: cobol/exemplos_v17/CHAMADA.CBL and SOMAR.CBL.
- DECLARATIVES with USE AFTER ERROR (mod_dcl.asm), SIGN LEADING/TRAILING SEPARATE (mod_sgn.asm),
  COMP-3 as a module (mod_pk3.asm): only a program that uses one carries the module.
- PICTURE P, ALTER, SEARCH ... VARYING, SPECIAL-NAMES CURRENCY SIGN, D lines (only with
  WITH DEBUGGING MODE), numeric paragraph names, STOP "text", CODE-SET (accepted, no effect).
- cobfil.asm: fixed READ after OPEN OUTPUT and CLOSE in the same program (it gave end of file).
- bank.asm and cb10.asm: the reader keeps the last track it read and decoding spoils that copy;
  bank 3 is on the same track as bank 2, and going back to bank 2 gave DISK READ ERROR.
  Now every new bank reads the track again.
- Programs from V1.6 must be compiled again (COBRT.LIB changed).
- Limits: PICTURE P in an edited field is not accepted. EXHIBIT, READY/RESET TRACE and SORT are still out.
- English edition: new message TOO MANY SUBPROGRAMS (74 pairs in lang_en_cb.py).
- Three disks: DISCO1 28,416, DISCO2 24,832, DISCO3_V17 (NOTAS, DATAS, TEXTO, MODERNO, NOVOS16,
  NOVOS17, CHAMADA, SOMAR) 23,808 free bytes (free-sector map).
- Regression: 576 internet sources: 133 compile (same as V1.7 without CALL;
  V1.6 129); Coboldicas: 48 of 80 tested (V1.6 47); 69 Microsoft COBOL-80 tests with the same
  output; CALLT with SUBA and SUBB gives the expected output; M43 with M18 gives 02; PROG033A with
  PROG034A and PROG035A compiles (360 lines, 5,003 bytes); examples and PROG023A show the same
  screen text. Each compiled program is 24 bytes larger than in V1.6 (the loader at the start of
  the .COM went from 320 to 344 bytes). Simulator only.
- Tested only in the simulator.

V1.8 (15 Dec 2026): programs from elsewhere and COBOL.OVL split
- 41 outside programs never used before: 36 compile and run (V1.7: 21). What was missing:
  AUTHOR before PROGRAM-ID; CONSTANT; free-format line with TAB or a letter in columns 1 to 6;
  GREATER/LESS THAN OR EQUAL TO; WHEN a THRU b in EVALUATE with a subject; FUNCTION TRIM of a
  quoted literal; FUNCTION CURRENT-DATE; DISPLAY and ACCEPT with AT, LINE and COLUMN, BELL,
  BLANK LINE, ERASE EOL and ERASE EOS; ACCEPT ... SECURE (shows *); colors, HIGHLIGHT,
  REVERSE-VIDEO, UNDERLINE and BLINK accepted with no effect; CLASS in SPECIAL-NAMES;
  ALPHABETIC-UPPER and ALPHABETIC-LOWER.
  New example: cobol/exemplos_v18/NOVOS18.CBL. New compiler part: cb11.asm.
- Differences: a CONSTANT with decimals (3.14) shows without the point (314). The date in the
  simulator is 01/01/1980 (the simulator has no clock). Not there: EVALUATE TRUE with WHEN a
  THRU b, COMP-2, SORT, SCREEN SECTION.
- COBOL.OVL (147 sectors) became 4 files: COBOL.OV1 (phase 1, 9,984 B), COBOL.OV2 (phase 2,
  9,984 B), COBOL.OV3 (modules, 7,424 B) and COBOL.OV4 (phase 3 and banks, 10,240 B, 40 sectors).
  Reason: TK-DOS 4 writes each file in one piece, and track 17 (catalog) splits the disk into
  156 + 272 sectors. A 147-sector file only fit if it was copied first. With 4 files of at most
  40 sectors they fit in any copy order. cb1.asm reads the 4 (routine ovsec finds the file and
  sector); the deftest_*.py and cbuild.py write the 4.
- Compiled programs: only those using positioned ACCEPT are 20 bytes larger (ACCEPT SECURE code
  in module mod_acp; e.g. TELA 1,854 -> 1,874). OLA, CALC and TABUADA keep their size.
- V1.7 programs must be compiled again (COBRT.LIB changed: 5,361 B).
- Three disks: DISK1 25,856, DISK2 22,272, DISK3_V18 20,224 bytes free.
- Regression (measures: how many compile with no error; does not measure: whether every result
  is right; where: simulator, test disk with at most 16,000 bytes of sources per batch):
  internet: 138 of 576 compile (V1.7: 133, none lost); Coboldicas: 46 of 72, same as V1.7;
  69 Microsoft COBOL-80 tests plus 1 new (70) with the same output as V1.7; examples, PROG023A
  and TESTE5 with the same screen text; the 3 disks with the files copied in reverse order
  compile and run the same.
- Tested only in the simulator.

V1.9 (16 Dec 2026): TK-DOS 4 version o allocation table
- Uses the allocation table (track 17, sectors 12-15): a file may be in several pieces;
  DISK FULL only when the disk is really full. An old disk is converted on its first write.
- The compiler is a single file again: COBOL.OVL (37,888 bytes). COBFIL.LIB reads and writes
  through the table. Programs from V1.8 or earlier must be compiled again.
- Slowness fixed: the compiler builds the list of COBOL.OVL runs once (cb1, cb2, cb2c)
  instead of walking the chain from the start for each piece.
- Three disks: DISCO1 23,552, DISCO2 19,968, DISCO3_V19 17,920 free bytes.
- Regression (where: simulator): internet 138 of 576 (same as V1.8); Coboldicas 48, only
  PROG045A changed, it now compiles; 70 Microsoft COBOL-80 tests same as V1.8; PROG045A on
  DISCO1 leaves 4,352 bytes. Time (cycles, 4 groups): +12% to +27% over V1.8; the rest of
  the slowness is in the DOS (track 17 rereads). Details in README_3DISKS_EN.txt.
- Tested only in the simulator.

V2.0 (16 Dec 2026): SORT, MERGE and syntax of other compilers (TK-DOS 4 version p)
- SORT and MERGE: up to 2 SD files and 6 keys (up to 40 bytes together); file USING/GIVING;
  INPUT and OUTPUT PROCEDURE with RELEASE and RETURN; about 250 to 300 records per sort.
- ACCEPT ... FROM ENVIRONMENT (gets spaces); IDENTIFICATION DIVISION optional; * outside
  column 7; $SET; RECORDING MODE, RECORD VARYING, LINAGE, SIGNED/UNSIGNED accepted and ignored;
  level 78; BINARY-CHAR/SHORT/LONG; PACKED-DECIMAL; ORGANISATION and INITIALISE; READ INTO.
- A subprogram on its own (PROCEDURE DIVISION USING) is checked and not saved.
- COBOL.OVL 42,496 bytes (+4,608). COBRT.LIB is the same as in V1.9: V1.9 programs do not
  need to be compiled again. New sources: cb12.asm, cb2m.asm, cb3m.asm, inj.asm.
- Four disks: DISCO1 19,200, DISCO2 15,616, DISCO3_V20 16,640, DISCO4_V20 17,152 free bytes.
- Fixed: the V1.9 COBFIL.LIB in the bin folder was built with the DOS version o addresses.
- Regression (where: simulator): 687 programs from 16 large projects, 239 compile (V1.9 112);
  internet 152 of 576 (V1.9 138); Coboldicas 51 (V1.9 48); 70 Microsoft COBOL-80 tests same
  as V1.9; no program lost. Details in README_4DISKS_EN.txt.
- Not in it: FUNCTION-ID, SORT of a table, TYPEDEF. Tested only in the simulator.
