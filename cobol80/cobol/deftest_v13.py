# disco de teste da V1.3: compilador + PROG023A.CBL (convertido como o TK4DISCO) + ESTOQUE.DAT
import sys,os
sys.path.insert(0,os.environ.get('COBDIR','/mnt/project-files/cobol80/trabalho/cobol'))
import cbuild
_com,_inf=cbuild.build(False)
_D='/mnt/project-files/cobol80/trabalho/cobol/testes_v13/'
def _txt(n):
    t=open(_D+n).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
_X=os.environ.get('V13FILES','PROG023A.CBL,ESTOQUE.DAT').split(',')
TESTFILES=[('COBOL.COM',_com,0x9000,2),*[(_n,_b,0x0800,1) for _n,_b in _inf['ovls']],('COBFIL.LIB',_inf['lib'],0xC200,1),('COBRT.LIB',_inf['cobrt'],_inf['libpg']*256,1)]+[(n,_txt(n),0x0800,1) for n in _X if n]
