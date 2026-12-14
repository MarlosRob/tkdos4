import sys,os,subprocess
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import sim, test_defrag as TD
tag,cobdir,cbls,script,tmax=sys.argv[1:6]
D='/tmp/reg_'+tag; os.makedirs(D,exist_ok=True)
env=dict(os.environ,BOOT='1',SYS='sys_shell.asm',OUT=D+'/d.dsk',DEFTEST='/home/user/reg/deft.py',COBDIR=cobdir,CBLS=cbls,TKDOS='/mnt/project-files/cobol80/trabalho/tkdos4h')
r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True)
if r.returncode: print(r.stderr[-1500:]); sys.exit(1)
res=TD.run(D+'/d.dsk',script.encode().decode('unicode_escape'),tmax=int(tmax))
open(D+'/text.txt','w').write(res['text']); print(tag,'seg',round(res['secs']),'ciclos',res['cycles'])
import pickle; pickle.dump(bytes(res['mem'][0x2000:0x4000]),open(D+'/hgr.pkl','wb'))
