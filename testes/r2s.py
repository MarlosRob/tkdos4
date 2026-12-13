# 2 drives com o modelo do SDisk II (pausa SDSTALL no ambiente): copia de r2d.py
import sys,pickle; sys.path.insert(0,'/tmp/w1/tkdos4'); sys.path.insert(0,'/tmp/w1/m')
import diskmodel as D, sdiskmodel as SD
D.Disk=SD.SDisk
import test_defrag as T
n=sys.argv[1]; a=sys.argv[2]; b=sys.argv[3]; script=sys.argv[4].encode().decode('unicode_escape'); tm=int(sys.argv[5])
r=T.run(a,script,tmax=tm,maxcyc=3_000_000_000,path2=b)
dd=r['disk'].d
print('ciclos %.0fM tempo %.0fs pausas A %d B %d gravados B %d'%(r['cycles']/1e6,r['secs'],dd[0].stalls,dd[1].stalls,dd[1].stored))
print(r['text'][-3000:])
open('/tmp/w1/reg/%s.hgr'%n,'wb').write(bytes(r['mem'][0x2000:0x4000]))
open('/tmp/w1/reg/%s.B.img.dsk'%n,'wb').write(bytes(dd[1].img))
