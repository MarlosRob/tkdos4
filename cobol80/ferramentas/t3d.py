import sys,os,shutil
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol'); sys.path.insert(0,'/home/user/reg')
os.chdir('/mnt/project-files/cobol80/trabalho/tkdos4h'); sys.path.insert(0,'.')
import sim, test_defrag as TD, groups
ins=dict(groups.ins); ins.update({'NOTAS':'30\\r40\\r99\\r0\\r','DATAS':'20261214\\r20270101\\r','TEXTO':'CASA AMARELA\\r','M1':'','MODERNO':''})
L={'M15':['M1'],'IMG':['NOTAS','DATAS'],'D1':['OLA','CALC','TABUADA','TELA'],'D2':['AGENDA','ESTOQUE','CLIENTES','RELAT'],'D3':['NOTAS','DATAS','TEXTO','MODERNO']}
d=sys.argv[1]; shutil.copy('/tmp/d3/%s.dsk'%d,'/tmp/d3/%s_t.dsk'%d)
s=groups.B+os.environ.get('PRE','')+''.join(groups.run1(n,ins[n],False) for n in L[d])+('' if os.environ.get('NODIR') else 'DIR\\r')
snap={}
def hc(m,mem,dd):
    if mem.st.get('ram'): return
    snap['v']=bytes(mem[0x2000:0x4000])
res=TD.run('/tmp/d3/%s_t.dsk'%d,s.encode().decode('unicode_escape'),tmax=6000,hooks={0xFDED:hc})
open('/tmp/d3/%s_text.txt'%d,'w').write(res['text']); open('/tmp/d3/%s_scr.bin'%d,'wb').write(snap.get('v',b''))
print(d,'seg',round(res['secs']))
