# Teste com UM drive fisico (como o TK do Marlos): drive 2 selecionado = sem dados (bit 7 nunca liga), como o nucleo MiSTer sem imagem e o TK sem 2o drive.
import sys,pickle,os; sys.path.insert(0,'/tmp/w1/tkdos4'); sys.path.insert(0,'/tmp/w1/m')
import test_defrag as T, runner, diskmodel as D, sdiskmodel as SD
DK=SD.SDisk if os.environ.get('SDISK') else D.Disk
class Single:
    def __init__(self,d): self.d=d; self.sel=0; self.b_reads=0
    tracks=property(lambda s:s.d.tracks, lambda s,v:setattr(s.d,'tracks',v))
    wcount=property(lambda s:s.d.wcount)
    def access(self,off):
        if off==0xA: self.sel=0; return 0
        if off==0xB: self.sel=1; return 0
        if self.sel==1 and off>=0xC: self.b_reads+=1; return 0      # sem drive 2: nada chega
        if self.sel==1 and off<8: return 0
        return self.d.access(off)
    def store(self,off,v):
        if off in (0xA,0xB): return self.access(off)
        if self.sel==1: return 0
        return self.d.store(off,v)
_mk=runner.make
def make1(p,p2=None):
    from py65.devices.mpu6502 import MPU
    from py65.memory import ObservableMemory
    rom=open('/tmp/w1/rom.bin','rb').read()
    prom=open('/tmp/w1/mister/TK2000_MiSTer-main/ROMs/TK2000/Disk II 16 Sector P5.bin','rb').read()
    sub=[0]*0x10000
    for i,b in enumerate(rom): sub[0xC000+i]=b
    for i in range(0x100): sub[0xC100+i]=prom[i]
    mem=ObservableMemory(subject=sub); m=MPU(memory=mem)
    s=Single(DK(open(p,'rb').read(),lambda: m.processorCycles))
    base=0xC080+runner.SLOT*16
    mem.subscribe_to_read(range(0xC000,0xC001),lambda a:0)
    mem.subscribe_to_write(range(0xC100,0x10000),lambda a,v: None)
    mem.subscribe_to_read(range(base,base+16),lambda a: s.access(a-base))
    mem.subscribe_to_write(range(base,base+16),lambda a,v: s.store(a-base,v))
    return m,mem,s
runner.make=make1
dsk=sys.argv[1]; script=sys.argv[2].encode().decode('unicode_escape'); tm=int(sys.argv[3]); out=sys.argv[4]
order=sys.argv[5] if len(sys.argv)>5 else ''
sets=None
swaps=[]
if order:
    other=sys.argv[6]
    S0=D.Disk(open(dsk,'rb').read(),lambda:0).tracks; S1=D.Disk(open(other,'rb').read(),lambda:0).tracks
    sets=[S0,S1]
    def mk(i):
        def f(d): d.tracks=sets[i]
        return f
    swaps=[mk(int(c)) for c in order]
    if os.environ.get('SDISK'):
        SS=[None,[bytearray(open(other,'rb').read()),None]]; SS[1][1]=[D.build_track(SS[1][0],t) for t in range(35)]; cur=[0]
        def mks(i):
            def f(d):
                dd=d.d
                if SS[0] is None: SS[0]=[dd.img,dd.tracks]
                SS[cur[0]]=[dd.img,dd.tracks]; dd.img,dd.tracks=SS[i]; cur[0]=i
            return f
        swaps=[mks(int(c)) for c in order]; sets=None
r=T.run(dsk,script,tmax=tm,maxcyc=int(os.environ.get('MAXC','3000000000')),disk_in=sets[0] if sets else None,swaps=swaps)
print('ciclos %.0fM tempo %.0fs leituras_drive2_sem_dado %d pc %04X'%(r['cycles']/1e6,r['secs'],r['disk'].b_reads,0))
print(r['text'][-int(os.environ.get('TL','600')):])
open(out+'.hgr','wb').write(bytes(r['mem'][0x2000:0x4000]))
pickle.dump((r['disk'].tracks,sets if sets else None),open(out+'.pkl','wb'))
if os.environ.get('SDISK'):
    dd=r['disk'].d; print('SDISK gravados',dd.stored,'descartados',dd.dropped,'campos de endereco',dd.fmtfields,'log',dd.log[:6]); open(out+'.img.dsk','wb').write(bytes(dd.img))
if os.environ.get('WIV'):
    import collections; W=r['disk'].d.wintervals; print('intervalos',sorted(collections.Counter((w[0],'FF' if w[1]==0xFF else 'outro') for w in W).items()))
