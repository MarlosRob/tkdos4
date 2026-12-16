import sys,os,time,shutil
sys.path.insert(0,'/home/user/tab'); import simo; sys.path.insert(0,'.')
import test_defrag as TD
from PIL import Image
def scr(mem,png):
    h=bytes(mem[0x2000:0x4000]); im=Image.new('L',(280,192),0); px=im.load()
    for y in range(192):
        base=(y&7)*0x400+((y>>3)&7)*0x80+(y>>6)*0x28
        for x in range(40):
            b=h[base+x]
            for k in range(7):
                if b>>k&1: px[x*7+k,y]=255
    im.resize((560,384),Image.NEAREST).save(png)
def go(dsk,script,png=None,tmax=900,maxcyc=900_000_000,dsk2=None,hooks=None,copy=True):
    if copy: shutil.copy(dsk,'/tmp/tb_a.dsk'); dsk='/tmp/tb_a.dsk'
    out=[]
    h={0xFDF0:lambda m,mem,d: out.append(m.a)}
    if hooks: h.update(hooks)
    t=time.time()
    r=TD.run(dsk,script,tmax=tmax,maxcyc=maxcyc,hooks=h,path2=dsk2)
    txt=''.join('\n' if (c&0x7F)==13 else chr(c&0x7F) if 32<=(c&0x7F)<127 else '<%02X>'%c for c in out)
    if png: scr(r['mem'],png)
    r['out']=txt; r['secs']=time.time()-t
    return r
if __name__=='__main__':
    r=go(sys.argv[1],sys.argv[2].encode().decode('unicode_escape'),sys.argv[3] if len(sys.argv)>3 else None)
    print(r['out'][-int(os.environ.get('N','1500')):]); print('cyc',r['cycles'],'secs',round(r['secs']))
