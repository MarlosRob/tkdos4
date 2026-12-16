import sys,os,pickle
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import simo, test_defrag as T
a,b,script=sys.argv[1],sys.argv[2],sys.argv[3].encode().decode('unicode_escape')
tm=int(sys.argv[4]) if len(sys.argv)>4 else 300
r=T.run(a,script,tmax=tm,maxcyc=3_000_000_000,path2=b)
print('ciclos %.0fM gravacoes %d tempo %.0fs'%(r['cycles']/1e6,r['wcount'],r['secs']))
print(r['text'][-int(os.environ.get('TL','1500')):])
out=os.environ.get('OUTP','/tmp/t_o_out.pkl'); pickle.dump((r['tracks'],r['tracks2']),open(out,'wb'))
open('/tmp/t_o_hgr.bin','wb').write(bytes(r['mem'][0x2000:0x4000]))
