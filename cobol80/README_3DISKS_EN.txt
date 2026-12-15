COBOL-80 V1.6 FOR TK-DOS 4 - THREE DISKS
(English version of LEIA-ME_3DISCOS.txt)

Each disk has the complete TK-DOS 4, the compiler (COBOL.COM, COBOL.OVL,
COBFIL.LIB, COBRT.LIB) and part of the examples. All of them boot by themselves.

DISCO1_BASICO   : OLA, CALC, TABUADA, TELA                40,704 bytes free
DISCO2_ARQUIVOS : AGENDA, ESTOQUE, CLIENTES, RELAT        37,120 bytes free
DISCO3_V16      : NOTAS, DATAS, TEXTO, MODERNO, NOVOS16   39,168 bytes free

Free space on a new disk, before compiling (simulator).
New in V1.6: END PROGRAM, ID DIVISION, REMARKS, PERFORM WITH TEST,
DIVIDE ... REMAINDER, EVALUATE ... ALSO / ANY, VALUE "text" without PICTURE
(also in a group), USAGE BINARY / COMP-4 / COMP-5, FUNCTION UPPER-CASE,
LOWER-CASE and TRIM, END-ADD, END-DISPLAY and the other statement END-s,
ACCEPT FROM DAY-OF-WEEK, the same paragraph name in different sections.
Fix: lowercase letters p to z and the signs { | } ~ in text no longer
become digits or other signs in DISPLAY and MOVE.
V1.5 programs must be compiled again (COBRT.LIB changed).
Tested only in the simulator.
