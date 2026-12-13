# confere arquivos (raiz e pasta DOS) e o nome do disco de cada conjunto de um .pkl contra um .dsk de referencia
import sys,pickle; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T, diskmodel as D
def fs(tr):
    s,bad=T.read_disk(tr)
    def sec(n): return bytes(s[n]) if n in s else bytes(256)
    def rdir(first):
        d=b''.join(sec(first+i) for i in range(8)); r={}
        for k in range(64):
            e=d[32*k:32*k+32]
            if e[0]==0: continue
            nm=bytes(c&127 for c in e[:20]).decode().strip()
            st=e[22]|e[23]<<8; ns=e[24]; ln=e[26]|e[27]<<8|e[28]<<16
            if e[20]==4: r[nm+'/']=rdir(st)
            else: r[nm]=b''.join(sec(st+i) for i in range(ns))[:ln]
        return r
    hdr=sec(272); lab=bytes(c&127 for c in hdr[16:27]).split(b'\0')[0].decode()
    bm=sec(273); free=sum(bin(b).count('1') for b in bm[:70])
    return len(bad),lab,free,rdir(274)
ref=fs(D.Disk(open(sys.argv[1],'rb').read(),lambda:0).tracks)[3]
flat={}
for k,v in ref.items():
    if isinstance(v,dict): flat.update(v)
    else: flat[k]=v
for p in sys.argv[2:]:
    tr,sets=pickle.load(open(p,'rb'))
    lst=[('drive',tr)]+[('conj%d'%i,x) for i,x in enumerate(sets or []) if x is not tr]
    for nm,t in lst:
        bad,lab,free,r=fs(t)
        print(p,nm,'ilegiveis',bad,'nome',repr(lab),'livres',free,'setores')
        for k,v in r.items():
            if isinstance(v,dict):
                print('   pasta',k,len(v),'arquivos:',' '.join('%s=%s'%(a,'ok' if flat.get(a)==b else 'DIF') for a,b in v.items())); continue
            print('   %-14s %5d B %s'%(k,len(v),'igual' if flat.get(k)==v else ('DIFERENTE' if k in flat else 'novo')))
