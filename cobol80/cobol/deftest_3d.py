# discos de entrega V1.4 em 3 partes: TK-DOS 4 + COBOL-80 em cada disco, exemplos divididos (env EXS = caminhos separados por virgula)
import sys,os
sys.path.insert(0,os.environ['COBDIR'])   # COBDIR = pasta destas fontes (cobol/)
import cbuild
_com,_inf=cbuild.build(False)
def _txt(p):
    t=open(p).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
_X=[p for p in os.environ.get('EXS','').split(',') if p]
TESTFILES=[('COBOL.COM',_com,0x9000,2),*[(_n,_b,0x0800,1) for _n,_b in _inf['ovls']],('COBFIL.LIB',_inf['lib'],0xC200,1),('COBRT.LIB',_inf['cobrt'],_inf['libpg']*256,1)]+[(os.path.basename(p),_txt(p),0x0800,1) for p in _X]

