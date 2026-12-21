# roda EX8 (CALL TARIFA) no disco 10 da V2.4 com 50 e 150
import sys,os,shutil
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol_v19'); sys.path.insert(0,'/home/user/reg'); sys.path.insert(0,'/tmp/pdel')
import sim; os.chdir('/tmp/pdel'); import test_defrag as TD, groups
src=sys.argv[1]; t='/tmp/ex8_%s.dsk'%sys.argv[2]; shutil.copy(src,t)
s=groups.B.encode().decode('unicode_escape')+'COBOL EX8\rEX8\r50\rEX8\r150\r'
res=TD.run(t,s,tmax=9000)
print(res['text'][-700:])
