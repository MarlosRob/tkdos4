# Le as trilhas do drive B gravadas por t_dosb.py e, para cada setor, procura o campo de dados como o leitor do
# estagio 2: versao i (D5 que nao fecha D5 AA AD volta a ser testado) e versao h (desiste no primeiro D5).
import pickle,sys
def oe(a,b): return ((a<<1)|1)&b
def scan(trk,lim=40):
    n=len(trk); tt=trk+trk[:800]; res={}; i=0
    while i<n:
        if tt[i]==0xD5 and tt[i+1]==0xAA and tt[i+2]==0x96:
            T=oe(tt[i+5],tt[i+6]); S=oe(tt[i+7],tt[i+8])
            if oe(tt[i+3],tt[i+4])^T^S==oe(tt[i+9],tt[i+10]):
                k=i+11; cnt=lim; ok=False
                while cnt>0 and not ok:
                    x=tt[k]; k+=1
                    while x==0xD5:
                        y=tt[k]; k+=1
                        if y!=0xAA: x=y; continue
                        z=tt[k]; k+=1
                        ok=(z==0xAD); x=z; break
                    cnt-=1
                k=i+11; cnt=lim; old=False
                while cnt>0:
                    x=tt[k]; k+=1
                    if x==0xD5: old=tt[k]==0xAA and tt[k+1]==0xAD; break
                    cnt-=1
                res.setdefault(S,[]).append((T,ok,old))
            i+=11
        else: i+=1
    return res
trs=pickle.load(open(sys.argv[1] if len(sys.argv)>1 else 'dosb_trilhas.pkl','rb'))
for t,trk in enumerate(trs):
    r=scan(list(trk))
    print(t,'falha_leitor_i',[S for S in range(16) if not any(x[1] and x[0]==t for x in r.get(S,[]))],
          'falha_leitor_h',[S for S in range(16) if not any(x[2] and x[0]==t for x in r.get(S,[]))])
