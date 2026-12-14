# simulador do COBOL: usa o harness do TK-DOS 4 com a RAM sob a ROM ($C05A ROM / $C05B RAM) modelada
import sys,os
os.chdir('/mnt/project-files/cobol80/trabalho/tkdos4h'); sys.path.insert(0,'.'); sys.path.insert(0,'m')
import runner, test_defrag as TD
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
import diskmodel as D
def make(dskpath,dsk2path=None):
    rom=open('rom/tk2000.rom','rb').read(); prom=open('rom/diskii_p5.bin','rb').read()
    ram=[0]*0x10000; romm=[0]*0x10000
    for i,b in enumerate(rom): romm[0xC000+i]=b
    for i in range(0x100): romm[0xC100+i]=prom[i]
    sub=[0]*0x10000
    for a in range(0xC000,0x10000): sub[a]=romm[a]
    mem=ObservableMemory(subject=sub); m=MPU(memory=mem)
    disk=D.Disk(open(dskpath,'rb').read(),lambda: m.processorCycles) if dsk2path is None else D.Dual(open(dskpath,'rb').read(),open(dsk2path,'rb').read(),lambda: m.processorCycles)
    base=0xC080+runner.SLOT*16
    mem.subscribe_to_read(range(base,base+16),lambda a: disk.access(a-base))
    mem.subscribe_to_write(range(base,base+16),lambda a,v: disk.store(a-base,v))
    mem.subscribe_to_read(range(0xC000,0xC001),lambda a:0)
    st={'ram':False}
    def sw(a,v=None):
        newram=(a==0xC05B)
        if newram!=st['ram']:
            st['ram']=newram
            for x in range(0xC200,0x10000):
                if newram: sub[x]=ram[x]
                else: ram[x]=sub[x]; sub[x]=romm[x]
        return 0
    mem.subscribe_to_read([0xC05A,0xC05B],sw)
    mem.subscribe_to_write([0xC05A,0xC05B],lambda a,v: sw(a))
    def wr(a,v):
        if a<0xC200 or not st['ram']: return romm[a]   # ROM selecionada: escrita ignorada
    mem.subscribe_to_write(range(0xC100,0x10000),wr)
    mem.st=st
    return m,mem,disk
runner.make=make
