# cmp24.py: compara a regressao da V2.4 com a V2.3 (687, Apress, internet, Coboldicas, MS, PROG023A/PROG40)
import json,glob,os,re
ok=lambda r:'GRAVADO' in r or 'SEM ERROS' in r
def ld(p): return json.load(open(p))
a=ld('/home/user/w33/r687_v23.json'); b=ld('/home/user/w36/r687_v24.json')
A={k for k,v in a.items() if ok(v)}; B={k for k,v in b.items() if ok(v)}
print('687: V2.3',len(A),'V2.4',len(B),'de',len(b),'ganhou',len(B-A),'perdeu',len(A-B))
for k in sorted(A-B): print('  PERDEU',k,b.get(k,'')[:120])
ap=[k for k in b if 'Apress' in k]; print('Apress: V2.3',len([k for k in ap if k in A]),'V2.4',len([k for k in ap if k in B]),'de',len(ap))
def suite(pat):
    r={}
    for f in sorted(glob.glob(pat)): r.update(ld(f))
    return r
for nm,p3,p4 in [('Coboldicas','/home/user/cdtool/cd_p26c.json','/home/user/cdtool/cd_p28c.json'),('internet','/home/user/cdtool/cw_p26s*.json','/home/user/cdtool/cw_p28s*.json')]:
    x=suite(p3); y=suite(p4); X={k for k,v in x.items() if ok(v)}; Y={k for k,v in y.items() if ok(v)}
    print(nm,'V2.3',len(X),'V2.4',len(Y),'de',len(y),'perdeu',sorted(X-Y)[:8])
x=suite('/home/user/mscmp/p26_*.json'); y=suite('/home/user/mscmp/p28_*.json')
dif=[k for k in x if x.get(k)!=y.get(k)]; print('MS telas',len(y),'iguais',len(y)-len(dif),'diferentes',dif)
for p in ['PROG023A','PROG40']:
    L=[]
    for v in ['26','28']:
        f='/tmp/r14_%s_v%s/text.txt'%(p,v)
        t=open(f).read() if os.path.exists(f) else ''
        t=re.sub(r'V2\.[0-9]','V2.x',t); t=re.sub(r'\d+ BYTES, \d+ LINHAS','N',t)
        L.append([l for l in t.splitlines() if ' seg ' not in l and 'LIVRE' not in l and 'COBOL ' not in l])
    print(p,'linhas',len(L[0]),len(L[1]),'IGUAL' if L[0]==L[1] else 'DIFERE', [ (x,y) for x,y in zip(*L) if x!=y][:3])
