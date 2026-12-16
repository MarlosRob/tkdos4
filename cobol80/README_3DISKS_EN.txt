COBOL-80 V1.9 FOR TK-DOS 4 - THREE DISKS (with TK-DOS 4 version o, 16 Dec 2026)
Tested only in the simulator, not on a real TK2000. Needs a 64K TK2000.

Each disk has the full TK-DOS 4, the compiler (COBOL.COM, COBOL.OVL,
COBFIL.LIB, COBRT.LIB) and some of the examples. All of them boot by themselves.

DISCO1_BASICO   : OLA, CALC, TABUADA, TELA                23,552 free bytes
DISCO2_ARQUIVOS : AGENDA, ESTOQUE, CLIENTES, RELAT        19,968 free bytes
DISCO3_V19      : NOTAS, DATAS, TEXTO, MODERNO, NOVOS16,  17,920 free bytes
                  NOVOS17, CHAMADA, SOMAR and NOVOS18

Free space on a new disk, before compiling (from the disk's allocation table).
That is 2,048 bytes less than V1.8: the TK-DOS 4 version o programs
(BASICDOS.SYS, CHKDSK, FORMAT, FREE, SCANDISK, WILD) grew.
The disks and their examples are in Portuguese.

New in V1.9:
- TK-DOS 4 version o has an allocation table in TK4FS: a file can be in
  several pieces and DISK FULL only appears when the disk is really full.
  An old disk is converted on its first write.
- The compiler is a single file again: COBOL.OVL (37,888 bytes). There is no
  COBOL.OV1 to OV4 any more. To take the compiler to another disk, copy
  COBOL.COM, COBOL.OVL, COBFIL.LIB and COBRT.LIB, in any order.
- The compiler and COBFIL.LIB (data files) read and write through the table.
- .COM programs built with V1.8 or earlier must be compiled again (they call
  the DOS at addresses that changed).
- Defect found and fixed during testing: NOVOS17 on DISK3 gave "DISK READ
  ERROR" at line 53. Cause: the compiler keeps the last track it read and,
  while finding a piece of COBOL.OVL, the table was read twice and that kept
  track became wrong. The track is now read again in those cases (cb1.asm
  and cobfil.asm).
- Slowness found and fixed: the compiler found each piece of COBOL.OVL by
  walking the chain from the start and read track 17 again for each piece.
  It now builds the list of COBOL.OVL runs once (cb1.asm, cb2.asm, cb2c.asm).
  .COM programs do not change because of this.

Simulator tests (measures: screen text and files written; does not measure:
the real TK):
- Internet: 138 of 576 compile, the same 138 as V1.8.
- Coboldicas: 48 compile; versus V1.8 only PROG045A changed, it now compiles
  (it gave DISK FULL before).
- Microsoft COBOL-80: 70 tests with the same output as V1.8.
- PROG045A on DISK1: compiles (8,331 bytes) with 4,352 bytes left free.
- Examples on the 3 disks: compile and run with the same screen text.
- Old disk (no table): converted on its first write, CHKDSK with no errors.
- English edition: OLA, CALC and AGENDA compile and run.
- Time (measures: processor cycles to compile and run 4 groups of programs;
  does not measure: the real TK or the time you feel; where: simulator):
  group 1: V1.8 270 million, V1.9 343 (+27%)
  group 2: V1.8 228 million, V1.9 273 (+20%; before the fix 386)
  group 3: V1.8 146 million, V1.9 163 (+12%)
  group 4: V1.8 283 million, V1.9 350 (+24%; before the fix 490)
  V1.9 is still slower than V1.8: the DOS reads the table on track 17 again
  when writing and loading files. That was not changed in this version.

Not tested: real TK2000, MiSTer.
