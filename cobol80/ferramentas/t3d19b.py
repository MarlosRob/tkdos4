import sys,os,shutil
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol_v19'); sys.path.insert(0,'/home/user/reg')
sys.path.insert(0,'/tmp/odel')
import sim; os.chdir('/tmp/odel'); import test_defrag as TD, groups
ins=dict(groups.ins); ins.update({'NOTAS':'30\\r40\\r99\\r0\\r','DATAS':'20261214\\r20270101\\r','TEXTO':'CASA AMARELA\\r','MODERNO':'','NOVOS16':'','NOVOS17':'\\r','CHAMADA':'12\\r30\\r','NOVOS18':'A\\rSEGRED\\r'})
L={'D1':['OLA','CALC','TABUADA','TELA'],'D2':['AGENDA','ESTOQUE','CLIENTES','RELAT'],'E3':['NOVOS17','CHAMADA'],'D3':['NOTAS','DATAS','TEXTO','MODERNO','NOVOS16','NOVOS17','CHAMADA','NOVOS18']}
d=sys.argv[1]; shutil.copy('/tmp/d19b/%s.dsk'%d,'/tmp/d19b/%s_t.dsk'%d)
s=groups.B+''.join(groups.run1(n,ins[n],False) for n in L[d])+'DIR\\r'
snap={}; buf=[]; arm=[]
key=os.environ.get('SNAPKEY','')
def hc(m,mem,dd):
    if mem.st.get('ram'): return
    c=m.a&0x7F; buf.append(chr(c))
    if key and key in ''.join(buf[-60:]) and 'k' not in snap: arm.append(1)
    if c==ord('>') and arm and 'k' not in snap: snap['k']=bytes(mem[0x2000:0x4000]); arm.clear()
    snap['v']=bytes(mem[0x2000:0x4000])
res=TD.run('/tmp/d19b/%s_t.dsk'%d,s.encode().decode('unicode_escape'),tmax=9000,hooks={0xFDED:hc})
open('/tmp/d19b/%s_text.txt'%d,'w').write(res['text']); open('/tmp/d19b/%s_scr.bin'%d,'wb').write(snap.get('v',b''))
if 'k' in snap: open('/tmp/d19b/%s_key.bin'%d,'wb').write(snap['k'])
print(d,'seg',round(res['secs']))
