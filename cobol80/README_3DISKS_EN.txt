COBOL-80 V1.8 FOR TK-DOS 4 - THREE DISKS (with TK-DOS 4 version n, 15 Dec 2026)

Each disk has the full TK-DOS 4, the compiler (COBOL.COM, COBOL.OV1 to
COBOL.OV4, COBFIL.LIB, COBRT.LIB) and some of the examples. All of them boot by themselves.

DISCO1_BASICO   : OLA, CALC, TABUADA, TELA                25,856 free bytes
DISCO2_ARQUIVOS : AGENDA, ESTOQUE, CLIENTES, RELAT        22,272 free bytes
DISCO3_V18      : NOTAS, DATAS, TEXTO, MODERNO, NOVOS16,  20,224 free bytes
                  NOVOS17, CHAMADA, SOMAR and NOVOS18

Free space on a new disk, before compiling (from the disk's free-sector map).
The rest of the compiler, a single file on V1.7 (COBOL.OVL, 35,328 bytes), is
4 files on V1.8: COBOL.OV1 to COBOL.OV4, 37,632 bytes in all, the largest
10,240 bytes (40 sectors). TK-DOS 4 writes each file in one piece and the
catalog track splits the disk in two; with 4 smaller files the compiler fits
whatever order the files are copied in. To take the compiler to another disk,
copy all 4 files.
TK-DOS 4 version n, the same as on the V1.7 disks (same TKDOS4.SYS, FORMAT.COM
and BASICDOS.SYS). The disks and their examples are in Portuguese.

New in V1.8 (what made programs from other places fail on V1.7):
AUTHOR before PROGRAM-ID; CONSTANT; free-format lines with a TAB or a letter in
columns 1 to 6; GREATER/LESS THAN OR EQUAL TO; WHEN a THRU b in an EVALUATE with
a subject; FUNCTION TRIM of a quoted text; FUNCTION CURRENT-DATE;
DISPLAY and ACCEPT with AT (AT 1010 = line 10, column 10), LINE and COLUMN,
BELL, BLANK LINE, ERASE EOL and ERASE EOS; ACCEPT ... SECURE (shows *); colors,
HIGHLIGHT, REVERSE-VIDEO, UNDERLINE and BLINK accepted with no effect (black and
white screen); CLASS in SPECIAL-NAMES; ALPHABETIC-UPPER and ALPHABETIC-LOWER.
Difference: a CONSTANT with decimals (3.14) shows without the point (314).
Not there: EVALUATE TRUE with WHEN a THRU b, COMP-2, SORT, SCREEN SECTION.
New example: NOVOS18 (type a letter and a password).
Programs compiled with V1.7 must be compiled again (COBRT.LIB changed).
Tested only in the simulator.
