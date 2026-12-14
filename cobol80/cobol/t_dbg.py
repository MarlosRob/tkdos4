# roda o roteiro com ganchos em rotinas do compilador (nomes em DBG=a,b,c)
import sys,os,subprocess
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import sim, test_defrag as TD, cbuild
D='/tmp/cob'; os.makedirs(D,exist_ok=True)
env=dict(os.environ,BOOT='1',SYS='sys_shell.asm',OUT=D+'/m1.dsk',DEFTEST='/mnt/project-files/cobol80/trabalho/cobol/deftest_m1.py')
r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True)
com,inf=cbuild.build(False); bs=inf['bsyms']; cs=inf['csyms']
names=os.environ.get('DBG','').split(',')
log=[]
def mk(n):
    def h(m,mem,disk):
        if mem.st['ram'] or n in cs:
            if len(log)<400: log.append('%s A=%02X X=%02X Y=%02X TT=%d TK=%d TB=%s OP=%04X'%(n,m.a,m.x,m.y,mem[bs['TT']],mem[bs['TK']],bytes(mem[bs['TB']+i]&127 for i in range(mem[bs['TL']])).decode(),mem[0xD2]|mem[0xD3]<<8))
    return h
hooks={}
for n in names:
    if n in bs: hooks[bs[n]]=mk(n)
    elif n in cs: hooks[cs[n]]=mk(n)
script=sys.argv[1]
res=TD.run(D+'/m1.dsk',script.replace('\\r','\r'),tmax=int(os.environ.get('TMAX','900')),hooks=hooks)
print('\n'.join(log[-int(os.environ.get('NLOG','60')):]))
print(res['text'][-1200:])
