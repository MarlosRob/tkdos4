import sys,os,subprocess,re,json
os.chdir('/mnt/project-files/cobol80/trabalho/tkdos4h'); sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol'); sys.path.insert(0,'.')
import sim, test_defrag as TD
R=os.environ.get('RDIR','/home/user/ext_web/flat/')
tag,cobdir=sys.argv[1:3]
fs=sorted(f for f in os.listdir(R) if os.path.getsize(R+f)<28000)
M=dict((f,'W%04d'%i) for i,f in enumerate(fs))
k,nn=map(int,os.environ.get('SHARD','0/1').split('/')); fs=fs[k::nn]
res={}
def run(b):
    files=','.join('%s.CBL=%s'%(M[f],R+f) for f in b)
    env=dict(os.environ,TKDOS=os.getcwd(),BOOT='1',SYS='sys_shell.asm',OUT='/tmp/cw_%s.dsk'%tag,DEFTEST='/home/user/cdtool/deftest_cd.py',CDFILES=files,COBDIR=cobdir)
    r=subprocess.run(['python3','-I','build.py'],env=env,capture_output=True,text=True)
    if r.returncode:
        for f in b: res[f]='BUILD FAIL'
        print('BUILD FAIL',r.stderr[-200:]); return
    sc=' \r\r\r'+''.join('COBOL %s\rDEL %s.COM\r'%(M[f],M[f]) for f in b)
    t=TD.run('/tmp/cw_%s.dsk'%tag,sc,tmax=600*len(b))['text'].replace('_\x08 \x08','')
    parts=t.split('COMPILANDO ')
    for f in b:
        n=M[f]; seg=[p for p in parts if p.startswith(n+'.CBL')]
        res[f]=seg[0].split('A>')[0].strip().replace('\n',' | ')[:160] if seg else 'SEM SAIDA'
batch=[];size=0
for f in fs:
    s=os.path.getsize(R+f)
    if batch and (size+s>28000 or len(batch)>=12): run(batch); batch=[];size=0; print(len(res),flush=True)
    batch.append(f); size+=s
if batch: run(batch)
json.dump(res,open('/home/user/cdtool/cw_%s.json'%tag,'w'),indent=0)
