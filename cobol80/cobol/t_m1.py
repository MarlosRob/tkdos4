import sys,os,subprocess
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import sim, test_defrag as TD
D='/tmp/cob'; os.makedirs(D,exist_ok=True)
env=dict(os.environ,BOOT='1',SYS='sys_shell.asm',OUT=D+'/m1.dsk',DEFTEST='/mnt/project-files/cobol80/trabalho/cobol/'+os.environ.get('DEFT','deftest_m1.py')+'')
r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True); print(r.stdout[-300:],r.stderr[-1500:])
script=sys.argv[1] if len(sys.argv)>1 else 'COBOL HELLO\r'
res=TD.run(D+'/m1.dsk',script.replace('\\r','\r'),tmax=int(os.environ.get('TMAX','600')))
print(res['text'][-int(os.environ.get('TAIL','1500')):]); print('ciclos',res['cycles'],'seg',round(res['secs']))
open(D+'/hgr1.bin','wb').write(bytes(res['mem'][0x2000:0x4000]))
import pickle; pickle.dump(res['tracks'],open(D+'/tracks.pkl','wb'))
