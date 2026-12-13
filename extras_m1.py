def mk(n,s):
    return bytes(((i*s+(i>>8)*13+7)&255) for i in range(n))
def bt(*l): return ("\r".join(l)+"\r").encode()
TESTFILES=[("GRANDE.BIN",mk(10240,3),0x0800,1,0),("ENORME.BIN",mk(25600,5),0x0800,1,0),
 ("PAR.BAT",bt("@ECHO OFF","ECHO ARG1=%1 ARG2=%2 ARG3=%3","SHIFT","ECHO SHIFT %1 %2 [%9]"),0x0800,3,0),
 ("CHAM.BAT",bt("@ECHO OFF","ECHO ANTES %1","CALL PAR.BAT AA BB CC","ECHO DEPOIS %1 %2","CALL CHAM2.BAT","ECHO FIM"),0x0800,3,0),
 ("CHAM2.BAT",bt("ECHO C2 ENTRA","CALL PAR.BAT Z","ECHO C2 SAI"),0x0800,3,0),
 ("BIG.BAT",bt(*(["ECHO LINHA %03d XXXXXXXXXXXXXXXXXXXXXXXXXXXX"%i for i in range(24)])),0x0800,3,0),
 ("MAX.BAT",bt(*(["REM %d"%i for i in range(10)]*0+["ECHO LINHA %03d XXXXXXXXXXXXXXXX"%i for i in range(14)]+["ECHO OK-FIM"])),0x0800,3,0),
]+[("ARQ%02d.TXT"%i,b"x",0x0800,1,0) for i in range(30)]
