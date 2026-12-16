COBOL-80 FOR TK-DOS 4 - COURSE (DISK 5) AND SIMPLE BANK (DISK 6) - 2026-12-16
=========================================================================
The lessons and the bank programs are in Portuguese (like the other examples).

DISK 5 - COBOL80_TKDOS4_DISCO5_CURSO.dsk
  Full TK-DOS 4 (bootable, with BASICDOS.SYS and the demo files) + COBOL-80 V2.0 (Portuguese edition) + course.
  CURSO.TXT (index: TYPE CURSO.TXT), LICAO1..8.TXT (one screen each), EX1..8.CBL (example of each lesson:
  COBOL EX1, then EX1), TARIFA.CBL (subprogram used by EX8), CB.BAT (compiles a program of the bank disk).
  Lessons: 1 structure and DISPLAY, 2 variables and PICTURE, 3 arithmetic, 4 decisions, 5 loops and tables,
  6 sequential file, 7 indexed file, 8 CALL. Each lesson points to the bank program that uses the topic and
  ends with an exercise. Final exercise: charge a 1.50 fee per withdrawal in the bank (SALDOK + LANCA).

DISK 6 - COBOL80_TKDOS4_DISCO6_BANCO.dsk
  Full TK-DOS 4 (bootable) + the bank, without the compiler (room for data).
  BANCO.BAT (type BANCO), MENU, CLIENTES, CONTAS, LANCA, EXTRATO (.CBL commented source and ready .COM),
  SALDOK.CBL (subprogram of LANCA), sample data CLIENTES.DAT CONTAS.DAT LANCAM.DAT CONTROLE.DAT
  (3 clients, 3 accounts, 7 entries), COBRT.LIB COBFIL.LIB (runtime), BANCO.TXT (summary).

CHANGING A BANK PROGRAM (2 drives)
  Disk 5 in A:, disk 6 in B:. To edit: B:  EDIT LANCA.CBL  A: (see FINDING). At A>: CB LANCA SALDOK (LANCA needs SALDOK), CB MENU, CB CLIENTES, CB CONTAS,
  CB EXTRATO. CB copies the source from B: to A:, compiles on A: and puts the .COM on B:.
  The TK-DOS COPY shows "COLOQUE O DISCO DE ORIGEM/DESTINO" (insert source/target disk) and waits for a key
  on every copy between drives: with 2 drives just press a key (4 times; 6 with SALDOK). On a compile error
  it shows the error and "NAO COMPILOU" and the old .COM on B: is kept.
  Why CB.BAT: COBOL-80 V2.0 looks for the source and COBOL.OVL on the current drive, so "COBOL B:NAME" does not work.

WHAT THE BANK DOES
  Clients: add, look up, change, list. Accounts: open (checking or savings), look up, list, close (zero balance only).
  Entries: deposit, withdrawal (SALDOK refuses more than the balance), transfer. Statement: entries with date and
  value (- for money out), 15 lines per page, current balance. Indexed files, counters in CONTROLE.DAT.

CREDIT
  Inspired by kofbank (melmonfre on GitHub, GPL-3 license). This bank was written from scratch, much smaller,
  for our compiler and the 40-column screen.

TESTED (simulator only; NOT tested on a real TK)
  1. The 5 bank programs compile first time (MENU 2,699 B, CLIENTES 3,467, CONTAS 4,235, LANCA+SALDOK 6,027,
     EXTRATO 3,979).
  2. CB.BAT with the course in A: and the bank in B:: all 5 compiled and the .COM files landed on B:.
  3. Bank run from B:: 3 clients, 3 accounts (account for an unknown client refused), deposits, withdrawal of
     1000 refused (SALDO INSUFICIENTE), withdrawal, 2 transfers, deposit to an unknown account refused, statements
     of accounts 1, 2 and 3 (280.00 / 150.00 / 50.50). The batch returns to the menu after each program.
  4. Disk 6 saved to .dsk and booted again from the file: BANCO, statement and exit correct.
  5. Course: the 8 examples compile and run; each lesson fits one screen.
  6. Free space: disk 5 = 11,008 bytes; disk 6 with data = 29,696 bytes.
  NOT tested: real TK; bank near the ~250-300 records per file limit; CB with 1 drive.

FINDING (TK-DOS 4, not changed): EDIT B:FILE opens an EMPTY editor as a new file named "B:FILE". Cause
  (edit.asm, parsearg): EDIT copies the whole argument as the name, with no drive handling, and searches the
  current drive. Fix: handle "B:" in parsearg (switch drive, drop the prefix) and switch back at exit.
