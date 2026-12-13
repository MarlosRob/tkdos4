import sys; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import asm6502 as A
pre=open('pre.txt').read()
r=lambda f:open(''+f).read()
ns={}
exec(r('extras.py').split('def ytab')[0].split('t=b"OLA')[0],ns)
exec('def ytab():\n'+r('extras.py').split('def ytab():\n')[1].split('scn=prog')[0],ns)
y=ns['ytab']()
cases={'FORMAT':r('format.asm')+r('blk.inc')+r('fmt.inc')+y,
 'XCOPY':r('xcopy.asm')+r('wild.inc')+r('blk.inc')+r('fmt.inc')+y,
 'DISKCOPY':r('diskcopy.asm')+r('blk.inc')+r('fmt.inc')+y}
for n,s in cases.items():
    out,sym=A.assemble(pre+s,0x9000)
    a=sym['wsy']; b=sym['llfmt']-1
    print(n,'wsy=%04X fim fmttrk=%04X'%(a,b),'MESMA PAGINA' if a>>8==b>>8 else 'CRUZA PAGINA')
