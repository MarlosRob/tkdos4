COBOL-80 V1.7 FOR TK-DOS 4 - THREE DISKS (with TK-DOS 4 version n, 2026-12-15)
(English version of LEIA-ME_3DISCOS.txt)

Each disk has the complete TK-DOS 4, the compiler (COBOL.COM, COBOL.OVL,
COBFIL.LIB, COBRT.LIB) and part of the examples. All of them boot by themselves.

DISCO1_BASICO   : OLA, CALC, TABUADA, TELA                28,416 bytes free
DISCO2_ARQUIVOS : AGENDA, ESTOQUE, CLIENTES, RELAT        24,832 bytes free
DISCO3_V17      : NOTAS, DATAS, TEXTO, MODERNO, NOVOS16,  23,808 bytes free
                  NOVOS17, CHAMADA and SOMAR

Free space on a new disk, before compiling (disk free-sector map).
The V1.7 COBOL.OVL is 35,328 bytes (V1.6: 31,232; the new items and the CALL bank), so there is less
free space than on the V1.6 disks.
TK-DOS 4 version n: the disks carry TKDOS4.SYS, FORMAT.COM and BASICDOS.SYS
from version n (disk commands in BASIC, 7,780 bytes).
FORMAT writes the disk with the same routine as version k (the one that
formatted B: on the real TK), with the motor switching off at the end
(version l), and also copies BASICDOS.SYS.

New in V1.7 (what was missing from the 1978 Microsoft COBOL-80; manual read up to p. 67):
CALL "NAME" USING with LINKAGE SECTION, PROCEDURE DIVISION USING, EXIT PROGRAM
and GOBACK. "COBOL CHAMADA" compiles CHAMADA.CBL and then SOMAR.CBL (the called
subprogram, on the same disk) and saves it all as one CHAMADA.COM. Up to 8 subprograms.
DECLARATIVES (USE AFTER ERROR), SIGN LEADING/TRAILING SEPARATE, PICTURE with P,
ALTER, SEARCH ... VARYING, CURRENCY SIGN, D lines (WITH DEBUGGING MODE),
paragraph names made only of digits, STOP "text", CODE-SET (accepted, no effect).
Fix: READ after OPEN OUTPUT and CLOSE in the same program gave end of file.
Not supported: CALL with the name in a field, CANCEL, RETURN-CODE, several programs
in one .CBL, PICTURE P in an edited field, EXHIBIT, READY/RESET TRACE, SORT.
V1.6 programs must be compiled again (COBRT.LIB changed).
Tested only in the simulator.
