# Montador 6502 minimo de duas passagens (TK-DOS 4). Usa a tabela de opcodes do py65.
# Sintaxe: rotulo:  | NOME = expr | .org expr | .byte e,e | .word e,e | .asc "txt" (bit 7 ligado) | .fill n,v | ; comentario
# Operandos: #e  e  e,x  e,y  (e,x)  (e),y  (e)  A.   Expressoes: numeros ($hex, dec), rotulos, + - , < (byte baixo), > (byte alto).
import re
from py65.devices.mpu6502 import MPU
OP={}
for code,(n,m) in enumerate(MPU.disassemble):
    if n!='???': OP.setdefault((n,m),code)
BR={'BPL','BMI','BVC','BVS','BCC','BCS','BNE','BEQ'}
def num(t,sym):
    t=t.strip()
    if t.startswith('<'): return num(t[1:],sym)&255
    if t.startswith('>'): return (num(t[1:],sym)>>8)&255
    m=re.match(r'^(.*?)([+-])([^+-]+)$',t)
    if m and m.group(1).strip():
        a=num(m.group(1),sym); b=num(m.group(3),sym); return a+b if m.group(2)=='+' else a-b
    if t.startswith('$'): return int(t[1:],16)
    if t.startswith("'") and len(t)==3: return ord(t[1])
    if re.match(r'^\d+$',t): return int(t)
    if t in sym: return sym[t]
    raise KeyError(t)
def strip(l):
    out=''; q=False
    for ch in l:
        if ch=='"': q=not q
        if ch==';' and not q: break
        out+=ch
    return out.strip()
def parse_op(opnd):
    o=opnd.strip()
    if o=='' : return 'imp',''
    if o.upper()=='A': return 'acc',''
    if o.startswith('#'): return 'imm',o[1:]
    m=re.match(r'^\((.*),\s*[xX]\)$',o)
    if m: return 'inx',m.group(1)
    m=re.match(r'^\((.*)\),\s*[yY]$',o)
    if m: return 'iny',m.group(1)
    m=re.match(r'^\((.*)\)$',o)
    if m: return 'ind',m.group(1)
    m=re.match(r'^(.*),\s*([xXyY])$',o)
    if m: return ('abx' if m.group(2).lower()=='x' else 'aby'),m.group(1)
    return 'abs',o
def assemble(src,org0=0):
    lines=[strip(l) for l in src.split('\n')]
    sym={}; labelset=set()
    for ps in (1,2):
        pc=org0; out={};
        for ln,l in enumerate(lines,1):
            if not l: continue
            try:
                m=re.match(r'^([A-Za-z_][A-Za-z_0-9]*)\s*=\s*(.+)$',l)
                if m: sym[m.group(1)]=num(m.group(2),sym) if ps==2 or True else 0; continue
                m=re.match(r'^([A-Za-z_][A-Za-z_0-9.]*):\s*(.*)$',l)
                if m: sym[m.group(1)]=pc; l=m.group(2).strip()
                if not l: continue
                parts=l.split(None,1); op=parts[0]; opnd=parts[1] if len(parts)>1 else ''
                if op=='.org': pc=num(opnd,sym); continue
                if op=='.page': pc=(pc+255)&~255; continue
                if op=='.pad':
                    t=num(opnd,sym)
                    if ps==2 and pc>t: raise ValueError('.pad: passou de $%04X em %d bytes'%(t,pc-t))
                    while pc<t: out[pc]=0; pc+=1
                    continue
                if op=='.fit':
                    if (pc&255)+num(opnd,sym)>256: pc=(pc+255)&~255
                    continue
                if op=='.byte':
                    for e in opnd.split(','):
                        v=num(e,sym) if ps==2 else 0
                        out[pc]=v&255; pc+=1
                    continue
                if op=='.word':
                    for e in opnd.split(','):
                        v=num(e,sym) if ps==2 else 0
                        out[pc]=v&255; out[pc+1]=(v>>8)&255; pc+=2
                    continue
                if op=='.asc':
                    s=re.match(r'^"(.*)"$',opnd.strip()).group(1)
                    for ch in s: out[pc]=ord(ch)|0x80; pc+=1
                    continue
                if op=='.fill':
                    n,v=opnd.split(',');
                    for _ in range(num(n,sym)): out[pc]=num(v,sym)&255; pc+=1
                    continue
                name=op.upper(); mode,expr=parse_op(opnd)
                if name in BR:
                    code=OP[(name,'rel')]; tgt=num(expr,sym) if ps==2 else pc
                    off=tgt-(pc+2)
                    if ps==2 and not -128<=off<=127: raise ValueError('desvio fora de alcance %d'%off)
                    out[pc]=code; out[pc+1]=off&255; pc+=2; continue
                if mode in('imp','acc'):
                    code=OP[(name,mode)]; out[pc]=code; pc+=1; continue
                if mode=='abs' and (name,'abs') not in OP: raise ValueError('modo')
                try: v=num(expr,sym)
                except KeyError:
                    if ps==2: raise
                    v=0xFFFF
                # zero page automatico so para literais/equates conhecidos < 256
                if mode in('abs','abx','aby'):
                    zm={'abs':'zpg','abx':'zpx','aby':'zpy'}[mode]
                    known=(expr.strip() in sym and sym[expr.strip()]<256 and expr.strip() not in labelset) or re.match(r'^\$[0-9A-Fa-f]{1,2}$',expr.strip()) or re.match(r'^\d{1,3}$',expr.strip())
                    if known and v<256 and (name,zm) in OP: mode=zm
                if mode=='ind' and (name,'ind') not in OP: raise ValueError('ind')
                if mode=='imm': code=OP[(name,'imm')]; out[pc]=code; out[pc+1]=v&255; pc+=2; continue
                if mode in('inx','iny'): code=OP[(name,mode)]; out[pc]=code; out[pc+1]=v&255; pc+=2; continue
                if mode in('zpg','zpx','zpy'): code=OP[(name,mode)]; out[pc]=code; out[pc+1]=v&255; pc+=2; continue
                code=OP[(name,mode)]; out[pc]=code; out[pc+1]=v&255; out[pc+2]=(v>>8)&255; pc+=3
            except Exception as e:
                raise RuntimeError('linha %d: %s  (%s)'%(ln,l,e))
    return out,sym
labelset=set()
def image(src,org):
    out,sym=assemble(src,org)
    lo=min(out); hi=max(out)
    return bytes(out.get(a,0) for a in range(lo,hi+1)),lo,sym
