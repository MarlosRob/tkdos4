# graf24.py: grafico da regressao dos 687 programas (V2.0 a V2.4) e motivos que sobram na V2.4
import json,re,collections,sys
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
new=json.load(open('/home/user/w36/r687_v24.json'))
ok=lambda r:'GRAVADO' in r or 'SEM ERROS' in r
c=collections.Counter()
for r in new.values():
    if ok(r): continue
    m=re.search(r'ERRO NA LINHA \d+: ([^(|]*)',r)
    k=m.group(1).strip() if m else ('TESTE NAO RODOU' if 'BUILD FAIL' in r or 'SEM SAIDA' in r else r[:25])
    c[k]+=1
fig,(a,b)=plt.subplots(1,2,figsize=(13,5.5),gridspec_kw={'width_ratios':[1,1.6]})
v=[239,335,399,sum(map(ok,new.values()))]
bars=a.bar(['V2.0','V2.2','V2.3','V2.4'],v,color=['#9aa','#79a','#6a8','#2a6'])
for x,y in zip(bars,v): a.text(x.get_x()+x.get_width()/2,y+5,str(y),ha='center',fontsize=13)
a.set_ylim(0,687); a.set_title('Compilam, de 687 programas de projetos grandes\n(simulador do TK-DOS 4)')
top=c.most_common(12)
b.barh([k for k,_ in top][::-1],[n for _,n in top][::-1],color='#c74')
for i,(k,n) in enumerate(top[::-1]): b.text(n+0.5,i,str(n),va='center')
b.set_title('V2.4: primeiro erro dos %d que nao compilam'%sum(c.values()))
plt.tight_layout(); plt.savefig(sys.argv[1],dpi=90)
print(v,sum(c.values()),top)
