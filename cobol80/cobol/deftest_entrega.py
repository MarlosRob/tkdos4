# disco de entrega: TK-DOS 4 + COBOL-80 (compilador, overlay, biblioteca de arquivos e os 8 exemplos)
import sys,os
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import cbuild
_com,_inf=cbuild.build(False)
_D='/mnt/project-files/cobol80/trabalho/cobol/exemplos_m5/'
def _txt(n):
    t=open(_D+n).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
_ORD=['OLA','CALC','TABUADA','TELA','AGENDA','ESTOQUE','CLIENTES','RELAT']
TESTFILES=[('COBOL.COM',_com,0x9000,2),*[(_n,_b,0x0800,1) for _n,_b in _inf['ovls']],('COBFIL.LIB',_inf['lib'],0xC200,1),('COBRT.LIB',_inf['cobrt'],_inf['libpg']*256,1)]+[(n+'.CBL',_txt(n+'.CBL'),0x0800,1) for n in _ORD]
