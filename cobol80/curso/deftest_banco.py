# discos do curso/banco (V2.0): como deftest_3d, mas .BAT entra como lote (tipo 3)
# EXS = textos (.CBL/.TXT/.BAT); NOCOB=1 tira COBOL.COM/OVL (deixa COBRT/COBFIL para rodar os .COM)
import sys,os
sys.path.insert(0,os.environ.get('COBDIR','/mnt/project-files/cobol80/trabalho/cobol_v20'))
import cbuild
_com,_inf=cbuild.build(False)
def _txt(p):
    t=open(p).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
_X=[p for p in os.environ.get('EXS','').split(',') if p]
_C=[('COBOL.COM',_com,0x9000,2),('COBOL.OVL',_inf['ovl'],0x0800,1)]
if os.environ.get('NOCOB')=='1': _C=[]
TESTFILES=_C+[('COBFIL.LIB',_inf['lib'],0xC200,1),('COBRT.LIB',_inf['cobrt'],_inf['libpg']*256,1)]+[(os.path.basename(p),_txt(p),0x0800,3 if p.upper().endswith('.BAT') else 1) for p in _X]
