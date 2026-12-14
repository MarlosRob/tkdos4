import sys,os,subprocess
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import sim, test_defrag as TD
D='/tmp/reg_fresh'; os.makedirs(D,exist_ok=True)
env=dict(os.environ,BOOT='1',SYS='sys_shell.asm',OUT=D+'/COBOL80_TKDOS4.dsk',DEFTEST='/mnt/project-files/cobol80/trabalho/cobol/deftest_entrega.py')
r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True); assert not r.returncode,r.stderr[-1000:]
import shutil; shutil.copy(D+'/COBOL80_TKDOS4.dsk',D+'/t.dsk')
res=TD.run(D+'/t.dsk','x\r\r\rCOBOL OLA\rOLA\rMARLOS\r55\r',tmax=800)
print(res['text'].replace('\x00','')[-700:])
