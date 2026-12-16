COBOL-80 V2.0 ON TK-DOS 4 - DISKS 1 TO 6 WITH TK-DOS 4 VERSION q (2026-12-16)
Tested only in the simulator, not on a real TK2000 nor on MiSTer. Needs a 64K TK2000.

WHAT CHANGED
  Only EDIT.COM (TK-DOS 4 version q): EDIT B:FILE now opens the file on drive B: and CTRL-S saves it there.
  On exit the prompt goes back to the previous drive. Before, EDIT B:FILE opened an empty editor.
  The rest of each disk is the same as the previous delivery, file by file. Free space is the same.

BANK (disk 6 in B:)
  You can now edit straight from A>:   EDIT B:LANCA.CBL   (the old way still works).

TESTS (simulator): EDIT B:LANCA.CBL shows the source from disk 6; EDIT B:NOVO.TXT saves only on B: and the prompt
  goes back to A>; EDIT T.TXT on A: saves as before; EDIT LEIA.TXT opens the A: file; EDIT with no name opens
  an unnamed file; the English edition saves on B:.

SOURCES: /tkdos4/TKDOS4_2drives_FONTES_20261216q.zip (and _EN_FONTES_); COBOL80_TKDOS4_EDITq_fontes.zip.
