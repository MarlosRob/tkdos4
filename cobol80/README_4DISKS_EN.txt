COBOL-80 V2.0 FOR TK-DOS 4 - FOUR DISKS (with TK-DOS 4 version p, 16 Dec 2026)
Tested only in the simulator, not on a real TK2000. Needs a 64K TK2000.

Each disk has the full TK-DOS 4, the compiler (COBOL.COM, COBOL.OVL,
COBFIL.LIB, COBRT.LIB) and some of the examples. All of them boot by themselves.

DISCO1_BASICO   : OLA, CALC, TABUADA, TELA                19,200 free bytes
DISCO2_ARQUIVOS : AGENDA, ESTOQUE, CLIENTES, RELAT        15,616 free bytes
DISCO3_V20      : NOTAS, DATAS, TEXTO, MODERNO, NOVOS16,  16,640 free bytes
                  CHAMADA and SOMAR
DISCO4_V20      : NOVOS17, NOVOS18 and NOVOS20             17,152 free bytes

Free space on a new disk, before compiling. COBOL.OVL is 42,496 bytes,
4,608 more than in V1.9 (the new features below). That is why the examples of
the old DISK3 were split into two disks: on a V2.0 DISK3 with all of them,
NOVOS17, NOVOS18 and NOVOS20 gave DISK FULL.
The disks and their examples are in Portuguese.

New in V2.0:
- SORT and MERGE: up to 2 SD files and 6 keys (up to 40 bytes together);
  file USING and GIVING; INPUT and OUTPUT PROCEDURE with RELEASE and RETURN.
  DESCENDING only on a DISPLAY numeric field of up to 9 digits. About 250 to
  300 records per sort. A COMP or signed key compares byte by byte.
- ACCEPT ... FROM ENVIRONMENT: the field gets spaces (TK-DOS 4 has no
  environment variables).
- Syntax of other compilers: IDENTIFICATION DIVISION may be missing;
  * comment outside column 7; $SET lines; RECORDING MODE, RECORD VARYING,
  LINAGE, SIGNED and UNSIGNED accepted and ignored; SELECT without
  FILE-CONTROL; level 78; BINARY-CHAR, BINARY-SHORT, BINARY-LONG,
  PACKED-DECIMAL; LABEL RECORDS OMITTED; ORGANISATION and INITIALISE.
- Subprogram on its own (PROCEDURE DIVISION USING): the compiler checks it
  and does not save it ("NOT SAVED: IT GOES IN THE CALLER .COM").
- New example NOVOS20 (SORT with INPUT and OUTPUT PROCEDURE).
- .COM programs built with V1.9 do not need to be compiled again.
- Defects found and fixed during testing: the text generated for SORT went
  past its 1 KB area and gave a false PROGRAM TOO BIG (the area is now 2 KB
  and the generated code can no longer write over it); MERGE with a FILLER
  record read garbage (it now reads straight into the SD record).
- Fixed on GitHub: the V1.9 COBFIL.LIB in the bin folder had been built with
  the TK-DOS 4 version o addresses; with version p it would call the sector
  routine 16 bytes before the right place. The V1.9 disks were correct. The
  V2.0 bin files were built with version p.

Not in V2.0: FUNCTION-ID (defining your own function), SORT of a table,
Micro Focus TYPEDEF and names with #. UNSIGNED still shows the + sign.

Simulator tests (measures: screen text and files written; does not measure:
the real TK):
- Large internet projects (16 projects, 687 programs; measures only whether
  it compiles): 239 compile (V1.9 112), none lost. That is 165 saved and 74
  subprograms checked without saving. 16 were not measured (the test disk
  failed to build). kofbank: 68 of 258 (V1.9 0).
- Internet: 152 of 576 compile (V1.9 138), none lost.
- Coboldicas: 51 compile (V1.9 48), none lost. PROG045A on DISK1 compiles
  (8,331 bytes) but leaves 0 free bytes (V1.9 left 4,352).
- Microsoft COBOL-80: 70 of 70 tests with the same output as V1.9.
- Examples on the 4 disks: compile and run with the same screen as V1.9 (only
  the V2.0 banner changes). NOVOS20 sorts correctly by name and by value.
- English edition: OLA, CALC and AGENDA compile and run.
- Compiling from B: (COBOL B:NAME) does not work: the compiler looks for the
  source and COBOL.OVL on the current drive. Compile on the drive that holds
  the source and the compiler.

Not tested: real TK2000, MiSTer.
