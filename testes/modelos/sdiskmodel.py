# Modelo do SDisk II (firmware original do Nishida, sub.S + sdisk2.c lidos em 13/12/2026):
# - a leitura sai sempre de trilhas montadas a partir dos setores da imagem .dsk;
# - cada sessao de gravacao (Q7 ligado) captura UM campo: do primeiro D5 ate 349 bytes (ou o fim da gravacao);
# - campo D5 AA 96: so guarda o setor (sec) e marca formatting=1;
# - campo D5 AA AD: com formatting=0 grava os dados no setor que estava passando; com formatting=1 nao grava, so zera a marca.
# - (13/12 tarde) writeBack guarda os setores em 5 buffers (BUF_NUM=5); na 5a gravacao salva os 5 no cartao SD
#   dentro da interrupcao (writeBackSub, cmd24 + waitFinish por setor), sem mandar nibble ao TK nesse tempo.
#   Aqui: depois de cada 5 setores gravados, a leitura fica muda por SDSTALL ciclos (env, padrao 0).
import diskmodel as D, os
STALL=int(os.environ.get('SDSTALL','0'))
INV={v:i for i,v in enumerate(D.TR)}
def dec_sector(nib):
    vals=[]; prev=0
    for n in nib[:342]:
        if n not in INV: return None
        v=INV[n]^prev; vals.append(v); prev=v
    if nib[342] not in INV or INV[nib[342]]!=prev: return None
    twos=vals[:86]; main=vals[86:]
    data=[]
    for j in range(256):
        i=j%86; k=j//86; bb=(twos[i]>>(2*k))&3
        b=((bb&1)<<1)|((bb>>1)&1) if D.OPT['swap'] else bb
        data.append(((main[j]<<2)|b)&255)
    return data
class SDisk(D.Disk):
    def __init__(self,dsk,cyc):
        self.img=bytearray(dsk); super().__init__(dsk,cyc)
        self.formatting=0; self.sec=0; self.sess=None; self.stored=0; self.dropped=0; self.fmtfields=0; self.log=[]; self.nbuf=0; self.stall_until=0; self.stalls=0
    def _under(self,t,pos):
        tr=self.tracks[t]
        for k in range(1,D.TRACKLEN):
            p=(pos-k)%D.TRACKLEN
            if tr[p]==0xD5 and tr[(p+1)%D.TRACKLEN]==0xAA and tr[(p+2)%D.TRACKLEN]==0x96:
                a=[tr[(p+3+i)%D.TRACKLEN] for i in range(8)]
                return ((a[4]<<1)|1)&a[5]
        return None
    def _end(self):
        s=self.sess; self.sess=None
        if s is None: return
        t,pos,nib=s
        try: i=nib.index(0xD5)
        except ValueError: return
        f=nib[i:i+349]
        if len(f)<3: return
        if f[2]==0xAD:
            if not self.formatting:
                data=dec_sector(f[3:3+343]) if len(f)>=346 else None
                ps=self._under(t,pos)
                if data is None or ps is None: self.log.append(('ruim',t,ps)); return
                L=D.SKEW.index(ps); o=(t*16+L)*256
                self.img[o:o+256]=bytes(data); self.tracks[t]=D.build_track(self.img,t); self.stored+=1
                self.nbuf+=1
                if self.nbuf==5: self.nbuf=0; self.stall_until=self.cyc()+STALL; self.stalls+=1
            else:
                self.formatting=0; self.dropped+=1; self.log.append(('descartado',t,self.sec))
        elif f[2]==0x96 and len(f)>=9:
            self.sec=((f[7]<<1)|1)&f[8]; self.formatting=1; self.fmtfields+=1
    def store(self,off,v):
        self.access(off)
        if off in (0xD,0xF) and self.q6 and self.q7: self.wlatch=v&255
    def access(self,off):
        if off==0xF:
            if not self.q7 and self.motor: self.sess=(min(34,self.half//2),(self.cyc()//32)%D.TRACKLEN,[])
            self.q7=1; return 0
        if off==0xE:
            self.q7=0; self.wlatch=None; self.wlast=None; self._end(); return 0
        if off==0xC and self.q7:
            self.q6=0
            if self.wlatch is not None and self.sess is not None:
                now=self.cyc()
                if self.wlast is not None: self.wintervals.append(now-self.wlast)
                self.wlast=now; self.sess[2].append(self.wlatch); self.wcount+=1; self.wlatch=None
            return 0
        if off==0xC and not self.q7 and self.cyc()<self.stall_until: return 0
        return super().access(off)
