# discos de entrega V1.4 em 3 partes: TK-DOS 4 + COBOL-80 em cada disco, exemplos divididos (env EXS = caminhos separados por virgula)
import sys,os
sys.path.insert(0,os.environ.get('COBDIR','/mnt/project-files/cobol80/trabalho/cobol_v19'))
import cbuild
_com,_inf=cbuild.build(False)
def _txt(p):
    t=open(p).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
_X=[p for p in os.environ.get('EXS','').split(',') if p]
TESTFILES=[('COBOL.COM',_com,0x9000,2),('COBOL.OVL',_inf['ovl'],0x0800,1),('COBFIL.LIB',_inf['lib'],0xC200,1),('COBRT.LIB',_inf['cobrt'],_inf['libpg']*256,1)]+[(os.path.basename(p),_txt(p),0x0800,1) for p in _X]

# V1.9: TK-DOS 4 versao o (tabela de alocacao): a ordem dos arquivos no disco nao importa mais; nenhuma arrumacao.
