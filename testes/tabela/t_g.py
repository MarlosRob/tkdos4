import sys,os,pickle
sys.path.insert(0,'/home/user/tab')
import simo, tgate as T
a,b,script=sys.argv[1],sys.argv[2],sys.argv[3].encode().decode('unicode_escape')
tm=int(sys.argv[4]) if len(sys.argv)>4 else 300
sn=dict(x.split('=',1) for x in os.environ['SNAP'].split(';')) if os.environ.get('SNAP') else None
r=T.runw(a,script,tmax=tm,maxcyc=3_000_000_000,path2=b,snaps=sn)
print('ciclos %.0fM tempo %.0fs'%(r['cycles']/1e6,r['secs']))
print(r['text'][-int(os.environ.get('TL','1500')):])
pickle.dump((r['tracks'],r['tracks2']),open(os.environ.get('OUTP','/tmp/t_g.pkl'),'wb'))
open(os.environ.get('HGR','/tmp/t_g_hgr.bin'),'wb').write(bytes(r['mem'][0x2000:0x4000]))
