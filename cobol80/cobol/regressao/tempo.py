import sys,os,subprocess
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import sim, test_defrag as TD
tag,cobdir,rinit=sys.argv[1],sys.argv[2],int(sys.argv[3],16)
D='/tmp/reg_'+tag; os.makedirs(D,exist_ok=True)
C='/mnt/project-files/cobol80/trabalho/cobol/exemplos_m5/'
env=dict(os.environ,BOOT='1',SYS='sys_shell.asm',OUT=D+'/d.dsk',DEFTEST='/home/user/reg/deft.py',COBDIR=cobdir,CBLS=C+'OLA.CBL,'+C+'TABUADA.CBL',TKDOS='/mnt/project-files/cobol80/trabalho/tkdos4h')
r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True); assert not r.returncode,r.stderr[-800:]
ev=[]
def mk(n): return lambda m,mem,d: ev.append((n,m.processorCycles))
res=TD.run(D+'/d.dsk','x\r\r\rCOBOL OLA\rCOBOL TABUADA\rOLA\rMARLOS\r55\rTABUADA\r7\r',tmax=3000,hooks={0x1BF9:mk('fload'),0x9000:mk('9000'),rinit:mk('rinit')})
# para cada rinit: tempo desde o fload que carregou o .COM (o fload anterior ao ultimo 9000 antes do rinit)
out=[]
for i,(n,c) in enumerate(ev):
    if n!='rinit': continue
    j=max(k for k in range(i) if ev[k][0]=='9000'); f=max(k for k in range(j) if ev[k][0]=='fload')
    out.append(round((c-ev[f][1])/1022000,2))
print(tag,'segundos do carregamento do .COM ate r_init:',out)
