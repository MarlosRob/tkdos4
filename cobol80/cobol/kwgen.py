# Gera a tabela de palavras reservadas do COBOL-80 V3.0 (228, tiradas do COBOL.COM original)
# kw.inc: K_NOME = codigo (1..228, ordem alfabetica); kwtab: indice por letra + nomes (bit7 no ultimo) + codigo
import os
here=os.path.dirname(os.path.abspath(__file__))
def words():
    f=os.path.join(here,'..','..','ferramentas','palavras_cobol80.txt')
    if not os.path.exists(f): f=os.path.join(here,'..','ferramentas','palavras_cobol80.txt')
    w=[l.split()[0] for l in open(f) if l.strip()]
    return sorted(set(w))
# V1.3: palavras do COBOL-85 aceitas a mais (codigos depois das 228 originais, que nao mudam)
# V1.4: END-SEARCH e END-WRITE ficam antes de EVALUATE (faixa K_END_EVALUATE..K_EVALUATE-1 termina listas de comandos)
EXTRA=['CONTINUE','END-EVALUATE','END-IF','END-PERFORM','END-READ','END-SEARCH','END-WRITE','EVALUATE','OTHER','TRUE','THEN','LENGTH','INITIALIZE']
EXTRA2=['SORT','MERGE','RELEASE','RETURN']
def gen():
    w0=words(); code={x:i+1 for i,x in enumerate(w0)}
    for x in EXTRA:
        assert x not in code; code[x]=len(code)+1
    w=sorted(code)
    inc=''.join('K_%s = %d\n'%(x.replace('-','_'),code[x]) for x in w)
    # V2.0: comandos que nao entram na tabela (o lexico os acha numa lista propria, cb1 wdid): so o codigo
    for x in EXTRA2: inc+='K_%s = %d\n'%(x.replace('-','_'),len(code)+1+EXTRA2.index(x))
    tab='KWIDX:\n'
    body=''; off=0; idx=[]
    for L in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ[':
        idx.append(off)
        for x in [y for y in w if y[0]==L]:
            b=[ord(c) for c in x[1:]]
            if b: b[-1]|=0x80
            else: b=[0x80]          # palavra de 1 letra (nao ha)
            body+=' .byte %s\n'%','.join(str(v) for v in b+[code[x]]); off+=len(b)+1
    tab+=''.join(' .word KWTAB+%d\n'%o for o in idx)+'KWTAB:\n'+body
    return inc,tab,w
if __name__=='__main__':
    i,t,w=gen(); print(len(w),'palavras', len(t))
