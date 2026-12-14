import sys,os
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol')
import sim, test_defrag as TD
D='/tmp/cob'
cy={}
def h0(m,mem,d): cy.__setitem__('ini',m.processorCycles)
def h1(m,mem,d): cy['fim']=m.processorCycles
res=TD.run(D+'/m1.dsk','x\r\r\r'+sys.argv[1].replace('\\r','\r'),tmax=600,hooks={0x9000:h0,0x0855:h1})
print(cy, 'segundos a 1,022 MHz:', round((cy['fim']-cy['ini'])/1022000,1))
