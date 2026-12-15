COBOL-80 V1.6 FOR TK-DOS 4 - THREE DISKS (with TK-DOS 4 version n, 2026-12-15)
(English version of LEIA-ME_3DISCOS.txt)

Each disk has the complete TK-DOS 4, the compiler (COBOL.COM, COBOL.OVL,
COBFIL.LIB, COBRT.LIB) and part of the examples. All of them boot by themselves.

DISCO1_BASICO   : OLA, CALC, TABUADA, TELA                32,768 bytes free
DISCO2_ARQUIVOS : AGENDA, ESTOQUE, CLIENTES, RELAT        29,184 bytes free
DISCO3_V16      : NOTAS, DATAS, TEXTO, MODERNO, NOVOS16   31,488 bytes free

Free space on a new disk, before compiling (disk free-sector map).
TK-DOS 4 version n: the disks carry TKDOS4.SYS, FORMAT.COM and BASICDOS.SYS
from version n (disk commands in BASIC). BASICDOS.SYS takes 7,780 bytes, so
each disk has about 8 KB less free space than the V1.6 disks with version l.
The compiler, libraries and examples are the same as V1.6, byte for byte.
FORMAT writes the disk with the same routine as version k (the one that
formatted B: on the real TK), with the motor switching off at the end
(version l), and also copies BASICDOS.SYS.
New in V1.6: END PROGRAM, ID DIVISION, REMARKS, PERFORM WITH TEST,
DIVIDE ... REMAINDER, EVALUATE ... ALSO / ANY, VALUE "text" without PICTURE
(also in a group), USAGE BINARY / COMP-4 / COMP-5, FUNCTION UPPER-CASE,
LOWER-CASE and TRIM, END-ADD, END-DISPLAY and the other statement END-s,
ACCEPT FROM DAY-OF-WEEK, the same paragraph name in different sections.
Fix: lowercase letters p to z and the signs { | } ~ in text no longer
become digits or other signs in DISPLAY and MOVE.
V1.5 programs must be compiled again (COBRT.LIB changed).
Tested only in the simulator, including FORMAT B: on a disk formatted by DOS 3.3.
