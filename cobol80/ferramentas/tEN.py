import sys,os,shutil
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol_v19'); sys.path.insert(0,'/home/user/reg'); sys.path.insert(0,'/tmp/pdel')
import sim; os.chdir('/tmp/pdel'); import test_defrag as TD, groups
ins=dict(groups.ins)
shutil.copy('/tmp/d20/E1.dsk','/tmp/d20/E1_t.dsk')
s=groups.B+''.join(groups.run1(n,ins[n],False) for n in ['OLA','CALC','AGENDA'])+'DIR\\r'
snap={}
def hc(m,mem,dd):
    if mem.st.get('ram'): return
    snap['v']=bytes(mem[0x2000:0x4000])
res=TD.run('/tmp/d20/E1_t.dsk',s.encode().decode('unicode_escape'),tmax=9000,hooks={0xFDED:hc})
open('/tmp/d20/E1_text.txt','w').write(res['text']); open('/tmp/d20/E1_scr.bin','wb').write(snap.get('v',b''))
print('seg',round(res['secs']))
