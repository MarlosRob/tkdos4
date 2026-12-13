# regressao com 2 drives (modelo Dual): copia de testes/t_2d.py com saida propria por nome
import sys,pickle; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T
n=sys.argv[1]; a=sys.argv[2]; b=sys.argv[3]; script=sys.argv[4].encode().decode('unicode_escape'); tm=int(sys.argv[5])
r=T.run(a,script,tmax=tm,maxcyc=3_000_000_000,path2=b)
print('ciclos %.0fM wr %d tempo %.0fs'%(r['cycles']/1e6,r['wcount'],r['secs']))
print(r['text'][-3000:])
pickle.dump((r['tracks'],r['tracks2']),open('/tmp/w1/reg/%s.pkl'%n,'wb'))
open('/tmp/w1/reg/%s.hgr'%n,'wb').write(bytes(r['mem'][0x2000:0x4000]))
