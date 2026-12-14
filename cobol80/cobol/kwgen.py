# Gera a tabela de palavras reservadas do COBOL-80 V3.0 (228, tiradas do COBOL.COM original)
# kw.inc: K_NOME = codigo (1..228, ordem alfabetica); kwtab: indice por letra + nomes (bit7 no ultimo) + codigo
import os
here=os.path.dirname(os.path.abspath(__file__))
def words():
    f=os.path.join(here,'..','..','ferramentas','palavras_cobol80.txt')
    if not os.path.exists(f): f=os.path.join(here,'..','ferramentas','palavras_cobol80.txt')
    w=[l.split()[0] for l in open(f) if l.strip()]
    return sorted(set(w))
def gen():
    w=words(); code={x:i+1 for i,x in enumerate(w)}
    inc=''.join('K_%s = %d\n'%(x.replace('-','_'),code[x]) for x in w)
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
