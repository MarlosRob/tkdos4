import sys,os,time
sys.path.insert(0,'/tmp/ot'); sys.path.insert(0,'/tmp/ot/m')
from test_defrag import *
import test_defrag as _T
WAITPATS=os.environ.get('WAITPAT','PRESSIONE UMA TECLA').split('|')
def runw(path,script,crash_wcount=None,hold=6,gap=20,maxcyc=900_000_000,tmax=3000,snaps=None,disk_in=None,watch=None,path2=None,disk2_in=None,hooks=None,swaps=None):
    inv=load_keymap()
    m,mem,disk=runner.make(path,path2)
    if disk2_in is not None: disk.tracks2=disk2_in
    if disk_in is not None: disk.tracks=disk_in
    m.pc=mem[0xFFFC]|mem[0xFFFD]<<8; m.sp=0xFF
    ev=[]
    for c in script:
        if c=='~': ev.append(('u',0,1500)); continue
        if c=='@': ev.append(('s',0,1)); continue
        if c=='{': ev.append(('w',0,1)); continue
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
            while st[0]<len(ev) and ev[st[0]][0]=='w':
                if WAITPATS[0] in ''.join(txt)[-400:]: st[0]+=1; st[1]=0; txt.append('\x00'); (WAITPATS.pop(0) if len(WAITPATS)>1 else None)
                else: break
            if st[0]<len(ev) and ev[st[0]][0]=='w': m.a=0; m.p&=~1; lo=mem[0x100+((m.sp+1)&255)]; hi=mem[0x100+((m.sp+2)&255)]; m.pc=((hi<<8|lo)+1)&0xFFFF; m.sp=(m.sp+2)&255; continue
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
