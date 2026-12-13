# reinicia o simulador (um drive) a partir das trilhas gravadas por um teste anterior (.pkl)
import sys,pickle,os
sys.argv=[sys.argv[0]]+sys.argv[1:]
pk=sys.argv[1]; script=sys.argv[2].encode().decode('unicode_escape'); tm=int(sys.argv[3]); out=sys.argv[4]
sys.argv=[sys.argv[0],'/tmp/w1/t/n1.dsk','',str(tm),out]
exec(open('/tmp/w1/t/t_1d.py').read().split("dsk=sys.argv[1]")[0])
tracks,_=pickle.load(open(pk,'rb'))
r=T.run('/tmp/w1/t/n1.dsk',script,tmax=tm,maxcyc=3000000000,disk_in=tracks,swaps=[])
print('ciclos %.0fM'%(r['cycles']/1e6)); print(r['text'][-600:])
open(out+'.hgr','wb').write(bytes(r['mem'][0x2000:0x4000]))
