import sys,pickle; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T
a=sys.argv[1]; b=sys.argv[2]; script=sys.argv[3].encode().decode('unicode_escape')
tm=int(sys.argv[4]) if len(sys.argv)>4 else 280
r=T.run(a,script,tmax=tm,maxcyc=3_000_000_000,path2=b)
print('ciclos %.0fM wr %d tempo %.0fs'%(r['cycles']/1e6,r['wcount'],r['secs']))
print(r['text'][-int(__import__('os').environ.get('TL','900')):].replace('\n','|'))
pickle.dump((r['tracks'],r['tracks2']),open('t2d_out.pkl','wb'))
open('hgr1.bin','wb').write(bytes(r['mem'][0x2000:0x4000]))
