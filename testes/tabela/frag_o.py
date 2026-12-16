# conta trechos (pedacos) de cada arquivo. Uso: frag_o.py pkl [A|B]
import sys,pickle
sys.path.insert(0,'/home/user/tab'); import fsck_o
tA,tB=pickle.load(open(sys.argv[1],'rb'))
r=fsck_o.check(tA if (len(sys.argv)<3 or sys.argv[2]=='A') else tB)
tot=0
for n,(ch,ln,_) in r['_files'].items():
    p=1+sum(1 for a,b in zip(ch,ch[1:]) if b!=a+1); tot+=p-1
    if p>1: print(n,'pedacos',p,ch)
print('arquivos fragmentados: ' + str(sum(1 for n,(ch,_,_) in r['_files'].items() if any(b!=a+1 for a,b in zip(ch,ch[1:])))))
