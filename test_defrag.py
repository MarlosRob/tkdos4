# Harness do DEFRAG: roda o disco no simulador com teclas, opcionalmente corta a energia, salva o disco e confere por decodificador independente.
import sys,time,pickle; sys.path.insert(0,'m')
import runner, diskmodel as D
def load_keymap():
    rom=open('rom/tk2000.rom','rb').read()
    def idx(v27):
        a=v27; c2=(a>>6)&1; a=(a<<2)&255; a=(a+c2)&255
        if v27&0x80: a=(a+2)&255
        return a
    inv={}
    for v in range(256): inv.setdefault(rom[0xF59D+idx(v)-0xC000],v)
    return inv
def run(path,script,crash_wcount=None,hold=6,gap=20,maxcyc=900_000_000,tmax=3000,snaps=None,disk_in=None,watch=None,path2=None,disk2_in=None,hooks=None,swaps=None):
    inv=load_keymap()
    m,mem,disk=runner.make(path,path2)
    if disk2_in is not None: disk.tracks2=disk2_in
    if disk_in is not None: disk.tracks=disk_in
    m.pc=mem[0xFFFC]|mem[0xFFFD]<<8; m.sp=0xFF
    ev=[]
    for c in script:
        if c=='~': ev.append(('u',0,1500)); continue
        if c=='@': ev.append(('s',0,1)); continue
        ch=0x8D if c=='\r' else (0x83 if c=='^' else ord(c)|0x80)
        ev+=[('d',ch,hold),('u',0,gap)]
    idle=0; st=[0,0]; txt=[]; started=False; t0=time.time(); crashed=False; snapdone=set()
    while time.time()-t0<tmax and m.processorCycles<maxcyc:
        pc=m.pc
        if watch is not None and pc in watch: watch[pc]+=1; (watch.setdefault('log',[]).append((pc,m.processorCycles,mem[0x813])) if len(watch.get('log',[]))<2000 else None)
        if hooks is not None and pc in hooks: hooks[pc](m,mem,disk)
        if pc==0x8000: started=True
        if pc==0xFDED and not mem.st.get('ram'): txt.append(chr(m.a&0x7F) if m.a!=0x8D else '\n')
        if crash_wcount is not None and disk.wcount>=crash_wcount: crashed=True; break
        if pc==0xF043 and started and not mem.st.get('ram'):
            if snaps is not None:
                s=''.join(txt)
                for key,pat in snaps.items():
                    if key not in snapdone and pat in s: snapdone.add(key); open('snap_%s.bin'%key,'wb').write(bytes(mem[0x2000:0x4000]))
            if st[0]<len(ev) and ev[st[0]][0]=='s':
                swaps.pop(0)(disk); st[0]+=1; st[1]=0
            if st[0]>=len(ev):
                idle+=1
                if idle>3000: break
                k,ch,n='u',0,10**9
            else: k,ch,n=ev[st[0]]
            if k=='d': mem[0x27]=inv.get(ch,0); m.a=ch; m.p|=1
            else: m.a=0; m.p&=~1
            st[1]+=1
            if st[1]>=n: st[0]+=1; st[1]=0
            lo=mem[0x100+((m.sp+1)&255)]; hi=mem[0x100+((m.sp+2)&255)]
            m.pc=((hi<<8|lo)+1)&0xFFFF; m.sp=(m.sp+2)&255
            continue
        m.step()
    return dict(text=''.join(txt),tracks=disk.tracks,tracks2=getattr(disk,'tracks2',None),wcount=disk.wcount,cycles=m.processorCycles,secs=time.time()-t0,crashed=crashed,mem=mem,disk=disk)
DEN={n:i for i,n in enumerate(D.TR)}
def dec44(a,b): return ((a<<1)|1)&b
def decode_track(tr):
    t=list(tr)+list(tr); res={}; i=0
    while i<len(tr)+4000:
        if t[i:i+3]==[0xD5,0xAA,0x96]:
            vol=dec44(t[i+3],t[i+4]); trk=dec44(t[i+5],t[i+6]); sec=dec44(t[i+7],t[i+8]); chk=dec44(t[i+9],t[i+10])
            j=i+14
            while j<i+80 and t[j:j+3]!=[0xD5,0xAA,0xAD]: j+=1
            if t[j:j+3]==[0xD5,0xAA,0xAD] and chk==vol^trk^sec:
                nib=t[j+3:j+3+343]; prev=0; v=[]; ok=True
                for n in nib[:342]:
                    if n not in DEN: ok=False;break
                    prev^=DEN[n]; v.append(prev)
                if ok and DEN.get(nib[342],-1)==prev and t[j+346:j+349]==[0xDE,0xAA,0xEB]:
                    aux=v[:86]; main=v[86:]; sw=[0,2,1,3]; data=[]
                    for k in range(256):
                        g=k//86; ix=k%86
                        data.append((main[k]<<2)|sw[(aux[ix]>>(2*g))&3])
                    res[sec]=(trk,bytes(data))
                i=j+349; continue
        i+=1
    return res
def read_disk(tracks):
    """devolve (setores {abs: bytes}, setores_ilegiveis [abs])"""
    sec={}; bad=[]
    for t in range(35):
        r=decode_track(tracks[t])
        for p in range(16):
            if p in r and r[p][0]==t: sec[t*16+p]=r[p][1]
            else: bad.append(t*16+p)
    return sec,bad
def read_fs(sec):
    """le diretorio e bitmap do FS; devolve {nome:(inicio,nsec,len,bytes)}, bitmap, diarios"""
    d=b''.join(sec[272+i] for i in range(2,10)); bm=sec[273]
    files={}
    for k in range(64):
        e=d[32*k:32*k+32]
        if e[0]==0: continue
        name=bytes(b&0x7F for b in e[:20]).decode().strip()
        st=e[22]|e[23]<<8; ns=e[24]; ln=e[26]|e[27]<<8
        data=b''.join(sec.get(st+i,b'\0'*256) for i in range(ns))[:ln]
        files[name]=(st,ns,ln,data)
    return files,bm
