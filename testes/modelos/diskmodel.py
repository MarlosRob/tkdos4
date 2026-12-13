# Modelo de Disk II (nivel de nibble, com tempo): 1 nibble a cada 32 ciclos, 6392 nibbles por trilha (~200 ms)
TR=[0x96,0x97,0x9A,0x9B,0x9D,0x9E,0x9F,0xA6,0xA7,0xAB,0xAC,0xAD,0xAE,0xAF,0xB2,0xB3,0xB4,0xB5,0xB6,0xB7,0xB9,0xBA,0xBB,0xBC,0xBD,0xBE,0xBF,0xCB,0xCD,0xCE,0xCF,0xD3,0xD6,0xD7,0xD9,0xDA,0xDB,0xDC,0xDD,0xDE,0xDF,0xE5,0xE6,0xE7,0xE9,0xEA,0xEB,0xEC,0xED,0xEE,0xEF,0xF2,0xF3,0xF4,0xF5,0xF6,0xF7,0xF9,0xFA,0xFB,0xFC,0xFD,0xFE,0xFF]
assert len(TR)==64
SKEW=[0,13,11,9,7,5,3,1,14,12,10,8,6,4,2,15]   # logico DOS -> fisico (tabela do boot1)
TRACKLEN=6392
def odd_even(v): return [(v>>1)|0xAA, v|0xAA]
OPT=dict(swap=1,rev=0,grp=0)
def enc_sector(data):
    twos=[0]*86
    for i in range(86):
        v=0
        for k in range(3):
            j=i+86*k
            if j<256:
                b=data[j]; bb=(((b&1)<<1)|((b>>1)&1)) if OPT['swap'] else (b&3); v|=bb<<(2*(2-k) if OPT['grp'] else 2*k)
        twos[i]=v
    seq=(twos[::-1] if OPT['rev'] else twos)+[d>>2 for d in data]    # 86 aux (do ultimo ao primeiro) + 256 principais
    out=[]; prev=0
    for v in seq:
        out.append(TR[prev^v]); prev=v
    out.append(TR[prev])
    return out
def build_track(dsk,t,vol=254):
    phys={}
    for L in range(16): phys[SKEW[L]]=L
    trk=[0xFF]*48
    for p in range(16):
        data=list(dsk[(t*16+phys[p])*256:(t*16+phys[p]+1)*256])
        chk=vol^t^p
        trk+=[0xD5,0xAA,0x96]+odd_even(vol)+odd_even(t)+odd_even(p)+odd_even(chk)+[0xDE,0xAA,0xEB]
        trk+=[0xFF]*6
        trk+=[0xD5,0xAA,0xAD]+enc_sector(data)+[0xDE,0xAA,0xEB]
        trk+=[0xFF]*27
    trk=trk[:TRACKLEN]+[0xFF]*max(0,TRACKLEN-len(trk))
    return trk
import os
TEMPO=bool(os.environ.get('DTEMPO'))
OFF_DELAY=1_000_000   # atraso de desligamento do motor (suposicao ~1 s, NAO medida neste projeto)
class Disk:
    def __init__(self,dsk,cyc):
        self.tracks=[build_track(dsk,t) for t in range(35)]
        self.cyc=cyc; self.motor=False; self.half=0; self.q=0; self.q6=0; self.q7=0
        self.last=-1; self.seeks=0; self.reads=0; self.off_at=None
        self.wlatch=None; self.wcur=None; self.wlast=None; self.wintervals=[]; self.wcount=0; self.wprev=None
    def phase(self,p,on):
        if not on: return
        if p==(self.q+1)&3 and self.half<68: self.half+=1; self.q=p; self.seeks+=1
        elif p==(self.q-1)&3 and self.half>0: self.half-=1; self.q=p; self.seeks+=1
    def store(self,off,v):
        # escrita da CPU (STA) num endereco do Disk II: carrega o registrador de escrita se Q6=1 e Q7=1
        self.access(off)
        if off in (0xD,0xF) and self.q6 and self.q7: self.wlatch=v&255
    def access(self,off):
        if off<8: self.phase(off>>1,off&1); return 0
        if off==8: self.off_at=self.cyc()+OFF_DELAY; return 0
        if off==9: self.motor=True; self.off_at=None; return 0
        if off==0xD: self.q6=1; return 0
        if off==0xE: self.q7=0; self.wcur=None; self.wlatch=None; self.wlast=None; return 0
        if off==0xF: self.q7=1; return 0
        if off==0xC:
            self.q6=0
            if self.q7:
                if self.wlatch is not None and self.motor:
                    now=self.cyc()
                    if self.wcur is None: self.wcur=(now//32)%TRACKLEN; self.wt0=now; self.ws0=self.wcur
                    elif TEMPO:
                        # posicao pelo tempo (como no disco de verdade): sincronismo de 40 ciclos ocupa 1,25 nibble;
                        # os nibbles pulados ficam FF (bits zero a mais, que o leitor ignora como sincronismo)
                        alvo=self.ws0+(now-self.wt0)//32
                        tr=self.tracks[min(34,self.half//2)]
                        while self.wcur<alvo: tr[self.wcur%TRACKLEN]=0xFF; self.wcur+=1
                    if self.wlast is not None: self.wintervals.append((now-self.wlast,self.wprev,self.wlatch))
                    self.wprev=self.wlatch
                    self.wlast=now
                    self.tracks[min(34,self.half//2)][self.wcur%TRACKLEN]=self.wlatch
                    self.wcur+=1; self.wcount+=1; self.wlatch=None
                return 0
            if self.off_at is not None and self.cyc()>=self.off_at: self.motor=False; self.off_at=None
            if not self.motor: return 0
            tr=self.tracks[min(34,self.half//2)]
            pos=(self.cyc()//32)%TRACKLEN
            b=tr[pos]
            if pos!=self.last: self.last=pos; self.reads+=1; return b
            return b&0x7F
        return 0

class Dual:
    """Controlador com 2 drives (selecao em $C08A/$C08B + slot). O motor segue o drive selecionado."""
    def __init__(self,dsk1,dsk2,cyc):
        self.d=[Disk(dsk1,cyc),Disk(dsk2,cyc)]; self.sel=0; self.switches=0
    @property
    def tracks(self): return self.d[0].tracks
    @tracks.setter
    def tracks(self,v): self.d[0].tracks=v
    @property
    def tracks2(self): return self.d[1].tracks
    @tracks2.setter
    def tracks2(self,v): self.d[1].tracks=v
    @property
    def wcount(self): return self.d[0].wcount+self.d[1].wcount
    def _sel(self,n):
        if n!=self.sel:
            o,nw=self.d[self.sel],self.d[n]
            nw.motor=o.motor; nw.off_at=o.off_at; o.motor=False; o.off_at=None
            self.sel=n; self.switches+=1
    def access(self,off):
        if off==0xA: self._sel(0); return 0
        if off==0xB: self._sel(1); return 0
        return self.d[self.sel].access(off)
    def store(self,off,v):
        if off in (0xA,0xB): return self.access(off)
        return self.d[self.sel].store(off,v)
