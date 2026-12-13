def mk(n,s):
    return bytes(((i*s+(i>>8)*13+7)&255) for i in range(n))
TESTFILES=[("GRANDE.BIN",mk(10240,3),0x0800,1,0),("ENORME.BIN",mk(25600,5),0x0800,1,0)]
