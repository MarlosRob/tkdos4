import sys, time
sys.path.insert(0,'m')
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
import diskmodel as D
SLOT=1
def make(dskpath,dsk2path=None):
    rom=open('rom/tk2000.rom','rb').read()
    prom=open('rom/diskii_p5.bin','rb').read()
    sub=[0]*0x10000
    for i,b in enumerate(rom): sub[0xC000+i]=b
    for i in range(0x100): sub[0xC100+i]=prom[i]
    mem=ObservableMemory(subject=sub)
    m=MPU(memory=mem)
    dsk=open(dskpath,'rb').read()
    disk=D.Disk(dsk,lambda: m.processorCycles) if dsk2path is None else D.Dual(dsk,open(dsk2path,'rb').read(),lambda: m.processorCycles)
    base=0xC080+SLOT*16
    mem.subscribe_to_read(range(base,base+16),lambda a: disk.access(a-base))
    mem.subscribe_to_write(range(base,base+16),lambda a,v: disk.store(a-base,v))
    mem.subscribe_to_read(range(0xC000,0xC100) if False else range(0xC000,0xC001),lambda a:0)
    mem.subscribe_to_write(range(0xC100,0x10000),lambda a,v: None)   # ROM somente leitura
    return m,mem,disk

def rts(m):
    lo=m.memory[0x100+((m.sp+1)&0xFF)]; hi=m.memory[0x100+((m.sp+2)&0xFF)]
    m.sp=(m.sp+2)&0xFF; m.pc=((hi<<8)|lo)+1
