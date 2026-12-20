# lev.py: primeiro erro dos que nao compilam na V2.3, com a linha do fonte, agrupado por causa
import json,re,collections
new=json.load(open('/home/user/w33/r687_v23.json'))
ok=lambda r:'GRAVADO' in r or 'SEM ERROS' in r
def cls(f,r):
    src=open(f,encoding='latin-1').read().upper()
    if 'BUILD FAIL' in r or 'SEM SAIDA' in r: return 'FORA: fonte maior que o disco do TK'
    if re.search(r'EXEC\s+(SQL|CICS|DLI)',src): return 'FORA: SQL/CICS/DLI'
    if re.search(r'CLASS-ID|OBJECT\s+SECTION|INVOKE\s',src) or re.search(r'\bOBJECT\b',r): return 'FORA: COBOL orientado a objeto'
    if 'COPY: ARQUIVO NAO ACHADO' in r: return 'FORA: copybook nao veio com o projeto'
    m=re.search(r'ERRO NA LINHA (\d+): ([^(|]*)(\(([^)]*)\))?',r)
    if not m: return 'OUTRO '+r[:40]
    k=m.group(2).strip(); tok=(m.group(4) or '').strip()
    L=src.splitlines(); n=int(m.group(1)); line=L[n-1] if n<=len(L) else ''
    if k in('PROGRAMA GRANDE DEMAIS','TABELA DE NOMES CHEIA','COMANDO GRANDE DEMAIS','SUBPROGRAMAS DEMAIS'): return 'MEM: '+k
    if 'ALTERNATE' in tok or 'ALTERNATE' in line: return 'ALTERNATE RECORD KEY'
    if tok=='IDENTIFICATION' or 'PROGRAM-ID' in line and k=='COMANDO ESPERADO': return 'Programa dentro de programa'
    if k=='FUNCTION INVALIDA': return 'Funcao '+tok
    if 'FUNCTION' in line and k in('NOME NAO DEFINIDO','OPERANDO INVALIDO','EXPRESSAO INVALIDA'): return 'Funcao em lugar novo'
    return k+' | '+tok
G=collections.defaultdict(list)
for f,r in new.items():
    if ok(r): continue
    G[cls(f,r)].append(f)
out=[]
for k,v in sorted(G.items(),key=lambda x:-len(x[1])):
    ap=sum('Apress' in f for f in v)
    out.append('%3d (Apress %d) %s'%(len(v),ap,k))
    for f in v[:4]:
        r=new[f]; m=re.search(r'ERRO NA LINHA (\d+)',r)
        ln=''
        if m:
            L=open(f,encoding='latin-1').read().splitlines(); n=int(m.group(1)); ln=L[n-1].strip()[:70] if n<=len(L) else ''
        out.append('       %s :: %s'%(f.split('/')[-1][:45],ln))
open('lev.txt','w').write('\n'.join(out)); print('\n'.join(out))
