# cmpdisks.py: le t2d_out.pkl (trilhas de A e B) com o decodificador independente; lista os arquivos de cada disco e compara
import sys,pickle; sys.path.insert(0,'m')
import diskmodel as D
DEN={n:i for i,n in enumerate(D.TR)}
s=open('check_write.py').read()
exec(s[s.index('def dec44'):s.index('bad=0;')])
def files(tracks):
    img={}
    for t in range(35):
        r=decode_track(tracks[t])
        for sc,(tt,d) in r.items(): img[t*16+sc]=d
    bad=[k for k in range(560) if k not in img]
    dire=b''.join(img[17*16+s] for s in range(2,10))
    out={}
    for k in range(64):
        e=dire[32*k:32*k+32]
        if e[0]:
            n=bytes(b&0x7F for b in e[:20]).decode().strip(); st=e[22]|e[23]<<8; ns=e[24]; ln=e[26]|e[27]<<8|e[28]<<16
            out[n]=b''.join(img[st+i] for i in range(ns))[:ln]
            if e[20]==4:
                sub=b''.join(img[st+i] for i in range(8))
                for j in range(64):
                    f=sub[32*j:32*j+32]
                    if f[0]:
                        m=bytes(b&0x7F for b in f[:20]).decode().strip(); s2=f[22]|f[23]<<8; n2=f[24]; l2=f[26]|f[27]<<8|f[28]<<16
                        out[n+'/'+m]=b''.join(img[s2+i] for i in range(n2))[:l2]
    return out,bad
if __name__=='__main__':
    ta,tb=pickle.load(open('t2d_out.pkl','rb'))
    fa,ba=files(ta); fb,bb=files(tb)
    print('A: %d arquivos, setores ilegiveis %d | B: %d arquivos, ilegiveis %d'%(len(fa),len(ba),len(fb),len(bb)))
    for n in sorted(set(fa)|set(fb)):
        print('%-14s A=%s B=%s %s'%(n,len(fa[n]) if n in fa else '-',len(fb[n]) if n in fb else '-', 'IGUAL' if fa.get(n)==fb.get(n) and n in fa else ('so em um' if (n in fa)!=(n in fb) else 'DIFERE')))
