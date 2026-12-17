# monta crt.asm a partir das partes
import os
H=os.path.dirname(os.path.abspath(__file__))
def rd(n): return open(os.path.join(H,n)).read()
d=eval(rd('crt_parts.py'))
dsp1=d['dsp1'].replace('dsp1: jsr ld1','dsp1: jsr cvdsp\n jsr ld1',1)
dsp1=dsp1.replace(' ora #$80\n jsr COUT\n jsr ip1',' ora #$80\n jsr scout\n jsr ip1',1).replace(' ora #$80\n jmp COUT\nds4',' ora #$80\n jmp scout\nds4',1)
assert dsp1.count('scout')==2
acc=d['acc'].replace(' jsr rdln\n',' jsr rdln\nracc2:',1)
disp=d['disp'].replace(' jsr dsp1\n',' jsr dspx\n',1)
# V2.1: CALL do disco: o COBFIL.LIB (RAM sob a ROM) entra no subprograma por aqui, com a ROM ligada
XTR='xtr: sta $C05A\n jsr xjv\n sta $C05B\n rts\nxjv: jmp $0000\n'
parts=[rd('crt_head.asm'),rd('crt_num.asm'),rd('crt_edit.asm'),rd('crt_calc.asm'),rd('crt_ctl.asm'),rd('crt_tab.asm'),rd('crt_pos.asm'),
 d['mvaln'],d['unovld'],disp,dsp1,acc,d['fig'],XTR,'r_end:\n']
open(os.path.join(H,'crt.asm'),'w').write('\n'.join(parts))
