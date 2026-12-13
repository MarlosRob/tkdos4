import sys,pickle; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T, runner
src,dst=sys.argv[1],sys.argv[2]; script=sys.argv[3].encode().decode('unicode_escape'); order=sys.argv[4]  # ex: 0101010 (0=origem,1=dest)
m0,mem0,d0=runner.make(src); S0=d0.tracks
m1,mem1,d1=runner.make(dst)
blank=len(sys.argv)>6 and sys.argv[6]=='blank'
S1=d1.tracks
if blank: S1=[type(t)([255]*len(t)) for t in S1]
sets=[S0,S1]
def mk(i):
    def f(d): d.tracks=sets[i]
    return f
r=T.run(src,script,tmax=int(sys.argv[5]),maxcyc=3_000_000_000,swaps=[mk(int(c)) for c in order])
print('ciclos %.0fM tempo %.0fs'%(r['cycles']/1e6,r['secs'])); print(r['text'][-500:].replace('\n','|'))
pickle.dump((sets[0],sets[1]),open('t_swap.pkl','wb'))
open('hgr1.bin','wb').write(bytes(r['mem'][0x2000:0x4000]))
