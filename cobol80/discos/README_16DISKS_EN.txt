COBOL-80 V2.5 FOR TK-DOS 4 - 16 DISKS (21 Dec 2026)
==================================================
- V2.5 COBOL.COM, COBOL.OVL, COBFIL.LIB and COBRT.LIB on the compiler
  disks. On disk 12 BANCO only the two LIB files were replaced (the bank
  programs ran the same as with V2.4).
- The compiler grew 15 sectors per disk (COBOL.OVL +11, COBFIL.LIB +4).
  The disk layout is the same as V2.4.
- New disk 16 (V25): a copy of disk 13 TRABALHO with NOVOS25.CBL, the V2.5
  example (alternate key, reference modification after a subscript, MEAN,
  SQRT and a nested program with IS INITIAL). Nothing was removed.
- Free bytes before compiling: disks 01-11, 15 and 16 between 37,120 and
  38,912; 12 BANCO 51,456; 13 TRABALHO 41,216; 14 UTILITARIOS 79,616.
- Tested only in the simulator (boot, EDIT, compile and run, DIR): every
  disk gave the same screen as the V2.4 disk (version, file sizes and free bytes
  aside). Not tested on a real TK2000. Needs a 64K TK.
- The disks are Portuguese. English edition of the compiler: bin/EN.
