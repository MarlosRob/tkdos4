import sys,os
C=os.environ['COBDIR']; sys.path.insert(0,C)
import cbuild
_com,_inf=cbuild.build(False)
def _txt(p):
    t=open(p).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
TESTFILES=[('COBOL.COM',_com,0x9000,2),*[(_n,_b,0x0800,1) for _n,_b in _inf['ovls']],('COBFIL.LIB',_inf['lib'],0xC200,1)]
if 'cobrt' in _inf and not os.environ.get('NOCOBRT'):
    lb=bytearray(_inf['cobrt'])
    if os.environ.get('BADSIG'): lb[2]^=1
    TESTFILES.append(('COBRT.LIB',bytes(lb),_inf['libpg']*256,1))
TESTFILES+=[(os.path.basename(p),_txt(p),0x0800,1) for p in os.environ['CBLS'].split(',')]
