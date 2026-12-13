import sys; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T
path=sys.argv[1]; script=sys.argv[2].encode().decode('unicode_escape')
r=T.run(path,script,tmax=int(sys.argv[3]) if len(sys.argv)>3 else 300,snaps={'ed':sys.argv[4] if len(sys.argv)>4 else 'zzzz'})
print('ciclos %.1fM  tempo %.0fs  wr %d'%(r['cycles']/1e6,r['secs'],r['wcount']))
print(r['text'][-500:])
import pickle; pickle.dump(r['tracks'],open('ed_out.pkl','wb'))
open('snap_end.bin','wb').write(bytes(r['mem'][0x2000:0x4000])); open('mem_end.bin','wb').write(bytes(r['mem'][0:0x10000]))
