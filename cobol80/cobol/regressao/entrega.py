import sys,os,subprocess
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol'); sys.path.insert(0,'/home/user/reg')
import sim, test_defrag as TD, groups, shutil
D='/tmp/reg_ent'; os.makedirs(D,exist_ok=True)
env=dict(os.environ,BOOT='1',SYS='sys_shell.asm',OUT=D+'/COBOL80_TKDOS4.dsk',DEFTEST='/mnt/project-files/cobol80/trabalho/cobol/deftest_entrega.py')
r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True); assert not r.returncode,r.stderr[-1000:]
shutil.copy(D+'/COBOL80_TKDOS4.dsk',D+'/teste.dsk')
s=groups.B+''.join(groups.run1(n,groups.ins[n],False) for n in groups.ins)+'DIR\\r'
buf=[];pend={'relat':'TOTAL GERAL','dir':'34 ARQUIVO(S)'};arm=[]
def hc(m,mem,d):
    if mem.st.get('ram'): return
    c=m.a&0x7F; buf.append(chr(c))
    t=''.join(buf[-40:])
    for k,p in list(pend.items()):
        if p in t: arm.append(k); del pend[k]
    if c==ord('>') and arm:
        for k in arm: open(D+'/snap_%s.bin'%k,'wb').write(bytes(mem[0x2000:0x4000]))
        arm.clear()
res=TD.run(D+'/teste.dsk',s.encode().decode('unicode_escape'),tmax=6000,hooks={0xFDED:hc})
open(D+'/text.txt','w').write(res['text']); print('seg',round(res['secs']))
pass
