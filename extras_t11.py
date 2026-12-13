# lotes de teste de 11/12/2026: %1 e %2 em comando interno (ECHO) e em comando externo (COPY, TYPE)
exec(open('extras_m1.py').read())
TESTFILES=TESTFILES+[
 ("CP.BAT",bt("@ECHO OFF","ECHO COPIANDO %1 PARA %2","COPY A:%1 A:%2","ECHO FEITO %2"),0x0800,3,0),
 ("VER.BAT",bt("TYPE %1"),0x0800,3,0),
]
