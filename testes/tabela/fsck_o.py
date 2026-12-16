# conferencia independente do TK4FS versao o (tabela de 12 bits). Uso: fsck_o.py pkl [A|B]  ou import
import sys,os,pickle
sys.path.insert(0,os.environ.get('TKDIR','/tmp/ot')); sys.path.insert(0,os.environ.get('TKDIR','/tmp/ot')+'/m')
import test_defrag as T
def table(sec):
    t=b''.join(sec[272+12+w][:255] for w in range(4))  # 170 entradas = 255 bytes por setor
    v=[]
    for w in range(4):
        s=sec[272+12+w]
        for j in range(170):
            K=j; o=K+K//2
            if K%2==0: x=s[o]|((s[o+1]&15)<<8)
            else: x=(s[o]>>4)|(s[o+1]<<4)
            v.append(x)
    return v[:560]
def dirents(blk):
    for k in range(64):
        e=blk[32*k:32*k+32]
        if e[0]==0: continue
        yield bytes(b&0x7F for b in e[:20]).decode().strip(),e
def check(tracks,verbose=True):
    sec,bad=T.read_disk(tracks)
    sig=sec[272][0]; out={'sig':'%02X'%sig,'ilegiveis':len(bad)}
    if sig!=0xD4:
        out['formato']='antigo'; return out
    tb=table(sec); erros=[]; usados={}
    for s in list(range(16))+list(range(272,288)):
        if tb[s]!=0xFFE: erros.append('sistema %d=%03X'%(s,tb[s]))
    files={}
    def walk(name,e,tipo):
        st=e[22]|e[23]<<8; ns=e[24]; ln=e[26]|e[27]<<8|e[28]<<16
        ch=[]; c=st
        while True:
            if c<16 or c>=560 or (272<=c<288): erros.append('%s: setor invalido %d'%(name,c)); break
            if c in usados: erros.append('%s: setor %d tambem de %s'%(name,c,usados[c])); break
            usados[c]=name; ch.append(c)
            n=tb[c]
            if n==0xFFF: break
            if n in (0,0xFFE): erros.append('%s: cadeia em %d vale %03X'%(name,c,n)); break
            c=n
        if len(ch)!=ns: erros.append('%s: cadeia %d setores, entrada diz %d'%(name,len(ch),ns))
        data=b''.join(sec.get(x,b'\0'*256) for x in ch)
        files[name]=(ch,ln,data[:ln] if tipo!=4 else data)
        return ch
    root=b''.join(sec[272+2+i] for i in range(8))
    for name,e in dirents(root):
        ch=walk(name,e,e[20])
        if e[20]==4:
            blk=b''.join(sec.get(x,b'\0'*256) for x in ch)
            for n2,e2 in dirents(blk): walk(name+'/'+n2,e2,e2[20])
    perdidos=[s for s in range(16,560) if not (272<=s<288) and tb[s] not in (0,) and s not in usados]
    livres=sum(1 for s in range(560) if tb[s]==0)
    out.update(formato='tabela',arquivos=len(files),livres_setores=livres,livres_bytes=livres*256,perdidos=perdidos,erros=erros)
    out['_files']=files; out['_tb']=tb
    return out
if __name__=='__main__':
    tA,tB=pickle.load(open(sys.argv[1],'rb'))
    r=check(tA if (len(sys.argv)<3 or sys.argv[2]=='A') else tB)
    for k,v in r.items():
        if not k.startswith('_'): print(k,v)
    if '_files' in r:
        for n,(ch,ln,d) in r['_files'].items(): print('  %-24s %6d B  setores %3d  1o %d'%(n,ln,len(ch),ch[0] if ch else -1))
