# arquivos de teste do marco 1 para o build.py do TK-DOS 4
import sys,os
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import cbuild
_com,_inf=cbuild.build(False)
def _txt(n):
    t=open('/mnt/project-files/cobol80/trabalho/cobol/exemplos/'+n).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
def _txt2(n):
    t=open('/mnt/project-files/cobol80/trabalho/cobol/exemplos_m4/'+n).read().replace('\r','')
    return bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in t)
TESTFILES=[('COBOL.COM',_com,0x9000,2),*[(_n,_b,0x0800,1) for _n,_b in _inf['ovls']],('COBFIL.LIB',_inf['lib'],0xC200,1),('COBRT.LIB',_inf['cobrt'],_inf['libpg']*256,1)]+[(n,_txt(n),0x0800,1) for n in sorted(os.listdir('/mnt/project-files/cobol80/trabalho/cobol/exemplos')) if n.endswith('.CBL') and not os.environ.get('ONLYX')]+[(n,_txt2(n),0x0800,1) for n in sorted(os.listdir('/mnt/project-files/cobol80/trabalho/cobol/exemplos_m4')) if n.endswith('.CBL') and not os.environ.get('ONLYX')]+[(n,bytes((ord(c)|0x80) if c!='\n' else 0x8D for c in open(os.environ['XCBL']+'/'+n).read().replace('\r','')),0x0800,1) for n in (sorted(os.listdir(os.environ['XCBL'])) if os.environ.get('XCBL') else []) if n.endswith('.CBL')]
