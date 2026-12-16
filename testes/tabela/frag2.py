# fragmenta arquivos/pastas de um disco TK4FS $D4 pela tabela. Uso: frag2.py ent.dsk sai.dsk NOME=s1,s2,... [PASTA/NOME=...]
import sys; sys.path.insert(0,'/tmp/ot'); sys.path.insert(0,'/tmp/ot/m')
import diskmodel as D
INV={D.SKEW[L]:L for L in range(16)}
d=bytearray(open(sys.argv[1],'rb').read())
def off(s): t,p=divmod(s,16); return (t*16+INV[p])*256
def get(s): return bytes(d[off(s):off(s)+256])
def put(s,b): d[off(s):off(s)+256]=bytes(b).ljust(256,b'\0')
assert get(272)[0]==0xD4
tsec=[bytearray(get(284+w)) for w in range(4)]
def tg(K):
    s=tsec[K//170]; j=K%170; o=j+j//2
    return s[o]|((s[o+1]&15)<<8) if j%2==0 else (s[o]>>4)|(s[o+1]<<4)
def ts(K,v):
    s=tsec[K//170]; j=K%170; o=j+j//2
    if j%2==0: s[o]=v&255; s[o+1]=(s[o+1]&0xF0)|(v>>8)
    else: s[o]=(s[o]&15)|((v&15)<<4); s[o+1]=v>>4
def chain(st):
    c=[st]
    while tg(c[-1])!=0xFFF: c.append(tg(c[-1]))
    return c
def rdchain(ch): return b''.join(get(x) for x in ch)
reqs=dict(a.split('=') for a in sys.argv[3:])
reqs={k:[int(x) for x in v.split(',')] for k,v in reqs.items()}
# (nome, setor do dir onde esta a entrada, deslocamento)
def entries(dch,pref):
    blk=rdchain(dch)
    for k in range(64):
        e=blk[32*k:32*k+32]
        if e[0]: yield pref+bytes(b&0x7F for b in e[:20]).decode().strip(),dch[k//8],(k%8)*32,e
def move(name,dsec,do,e,new):
    st=e[22]|e[23]<<8; old=chain(st); assert len(old)==len(new),(name,len(old))
    data=[get(x) for x in old]
    for x in old: ts(x,0)
    for x in new: assert tg(x)==0 and x>=16 and not 272<=x<288,(name,x)
    for i,x in enumerate(new): put(x,data[i]); ts(x,new[i+1] if i+1<len(new) else 0xFFF)
    b=bytearray(get(dsec)); b[do+22]=new[0]&255; b[do+23]=new[0]>>8; put(dsec,b)
    print(name,'->',new)
root=list(range(274,282))
for n,ds,do,e in list(entries(root,'')):
    if e[20]==4:
        if n in reqs: move(n,ds,do,e,reqs.pop(n)); e=bytes(get(ds)[do:do+32])
        fch=chain(e[22]|e[23]<<8)
        for n2,ds2,do2,e2 in list(entries(fch,n+'/')):
            if n2 in reqs: move(n2,ds2,do2,e2,reqs.pop(n2))
    elif n in reqs: move(n,ds,do,e,reqs.pop(n))
assert not reqs,reqs
for w in range(4): put(284+w,tsec[w])
open(sys.argv[2],'wb').write(d)
print('livres',sum(1 for K in range(560) if tg(K)==0))
