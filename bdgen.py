# BASICDOS: gera o nucleo de disco (stage2 de producao) relocado para morar em $8000-$9FFF
# com os buffers na RAM sob a ROM ($C200-$FFFF) e as variaveis em $7800. Usado pelo build.py.
import re,sys,os
sys.path.insert(0,'.'); sys.path.insert(0,'m')
import asm6502 as A, diskmodel as D
from lang_en import rd

def prodsrc():
    src=rd('stage2.asm')
    a=src.index('; ---- teste do sistema de arquivos'); z=src.index('p24: lda #0'); src=src[:a]+src[z:]
    src=src.replace('jsr fstest','nop\n nop\n nop')
    a=src.index('; ---- confere o setor decodificado'); z=src.index('msg1: '); src=src[:a]+src[z:]
    a=src.index('msg1: '); z=src.index('rdchk: '); src=src[:a]+src[z:]
    a=src.index('rdchk: '); z=src.index('encode: '); src=src[:a]+src[z:]
    return src

def rep(s,old,new,n=1):
    c=s.count(old); assert c==n,(old,c); return s.replace(old,new)

def core():
    s=prodsrc()
    # tira o inicio (teste do RWTS e entrada de boot) e a entrada de producao: o residente so usa as rotinas
    a=s.index('.org $1100'); z=s.index('phx: '); s=s[:a]+s[z:]
    a=s.index('; ---- entrada de producao'); s=s[:a]
    # variaveis $0300-$035C -> $7800-$785C
    s=re.sub(r'^([A-Z0-9_]+) = \$03([0-9A-F]{2})$',r'\1 = $78\2',s,flags=re.M)
    assert not re.search(r'\$03[0-9A-F]{2}',s)
    # paginas de buffer $40-$7D -> $C2-$FF (RAM sob a ROM)
    s=rep(s,'DIRB = $7600','DIRB = $F800'); s=rep(s,'BMAP = $7500','BMAP = $F700')
    # versao o: superbloco $F600; setores 10-11 (diario do DEFRAG, lido para a conversao) em $E200/$E300 (paginas livres depois do buffer cru)
    s=rep(s,'SUPB = $7400','SUPB = $F600'); s=rep(s,'TB0 = $7E00','TB0 = $E200'); s=rep(s,'TB1 = $7F00','TB1 = $E300')
    s=re.sub(r'^ \.pad \$[0-9A-F]{4}\n','',s,flags=re.M)
    s=rep(s,'WSRC = $7000','WSRC = $F200'); s=rep(s,'WTW = $7100','WTW = $F300'); s=rep(s,'WBUF = $7200','WBUF = $F400')
    s=rep(s,' adc #$40\n',' adc #$C2\n',2)
    s=rep(s,' lda #$59\n sta D2L\n lda #$72\n',' lda #$59\n sta D2L\n lda #$F4\n')
    for k in ('59','5A','5B','5C'): s=rep(s,' sta $73%s\n'%k,' sta $F5%s\n'%k)
    for k in ('00','01','02'): s=rep(s,' sta $72%s\n'%k,' sta $F4%s\n'%k)
    s=rep(s,' lda #$73\n sta D3H\n',' lda #$F5\n sta D3H\n')
    # versao o: o fsinit (unico ' lda #$70 / sta ESH') saiu do estagio 2 de producao
    s=rep(s,' clc\n adc #$74\n sta DSTH\n',' jsr Qfmpg\n sta DSTH\n')
    s=rep(s,'fj2: lda $7400\n','fj2: lda $F600\n')
    s=rep(s,' cmp #$76\n bcc fpr\n cmp #$7E\n bcs fpr\n',' cmp #$F8\n bcc fpr\n')
    s=rep(s,' sbc #$76\n',' sbc #$F8\n'); s=rep(s,' sbc #$74\n',' sbc #$F6\n')
    s=rep(s,' lda #$76\n sta DPG\n',' lda #$F8\n sta DPG\n')
    # ganchos para BSAVE/BLOAD em endereco qualquer (passam por $7A00)
    s=rep(s,'fl2: lda DPG\n sta DSTH\n jsr decode\n','fl2: jsr Qflhk\n')
    s=rep(s,' jsr seek\n jsr encode\n jsr wrsec\n beq fc3\n',' jsr seek\n jsr Qfchk\n jsr wrsec\n beq fc3\n')
    left=[l for l in s.split('\n') if not re.match(r'^[A-Z0-9_]+ = ',l) and re.search(r'#\$[4-7][0-9A-F]\b|\$[4-7][0-9A-F]{3}\b',l.split(';')[0])]
    return s,left

def dead(c,w):
    # versao o: tira do residente os blocos (; ----) cujos rotulos ninguem usa (nem o nucleo nem o bdos.asm),
    # desde que o bloco anterior termine em rts/jmp (sem cair dentro dele). Repete ate nao sobrar nada.
    tira=[]
    while True:
        L=c.split('\n'); idx=[i for i,l in enumerate(L) if l.startswith('; ----') or l.startswith('; ====')]+[len(L)]
        blocks=[(idx[k],idx[k+1]) for k in range(len(idx)-1)]
        feito=False
        for bi,(a,b) in enumerate(blocks):
            labs=[m.group(1) for l in L[a:b] for m in [re.match(r'^([A-Za-z_][A-Za-z_0-9]*):',l)] if m]
            if not labs: continue
            rest='\n'.join(L[:a]+L[b:])+'\n'+w
            if any(re.search(r'\b%s\b'%x,rest) for x in labs): continue
            if bi>0:
                pa,pb=blocks[bi-1]
                ins=[l.split(';')[0].strip() for l in L[pa:pb] if l.split(';')[0].strip()]
                last=ins[-1].split(':')[-1].strip() if ins else ''
                if not (last.startswith('rts') or last.startswith('jmp')): continue
            tira.append(labs[0]); c='\n'.join(L[:a]+L[b:]); feito=True; break
        if not feito: return c,tira

def build(k87=0):
    c,left=core()
    w=rd('bdos.asm')
    c,tirados=dead(c,w)
    eq=[l for l in c.split('\n') if re.match(r'^[A-Za-z_][A-Za-z_0-9]* = ',l)]
    c='\n'.join(l for l in c.split('\n') if not re.match(r'^[A-Za-z_][A-Za-z_0-9]* = ',l))
    src='\n'.join(eq)+'\n'+w.replace(';@CORE@',c)+'\nTRT:\n .byte '+','.join(str(x) for x in D.TR[:32])+'\n .byte '+','.join(str(x) for x in D.TR[32:])+'\n'
    den=[0x80]*128
    for i,n in enumerate(D.TR): den[n-0x80]=i
    src+='DEN:\n'+''.join(' .byte '+','.join(str(x) for x in den[i:i+16])+'\n' for i in range(0,128,16))
    src=src.replace('K87 = 0','K87 = %d'%k87)
    labs=re.findall(r'^([A-Za-z_][A-Za-z_0-9]*):',src,flags=re.M)
    dup=sorted({x for x in labs if labs.count(x)>1}); assert not dup,dup
    inv={'beq':'bne','bne':'beq','bcc':'bcs','bcs':'bcc','bpl':'bmi','bmi':'bpl','bvc':'bvs','bvs':'bvc'}
    nr=0
    while True:
        try:
            img,lo,sym=A.image(src,0x8000); break
        except RuntimeError as e:
            m=re.match(r'linha (\d+): ',str(e))
            if not m or 'alcance' not in str(e): raise
            L=src.split('\n'); i=int(m.group(1))-1
            t=L[i]; lab=''
            if ':' in t.split(';')[0]: lab,t=t.split(':',1); lab+=':'
            op,tg=t.split()[:2]
            assert op in inv,(op,L[i])
            nr+=1
            L[i]='%s %s Zr%d\n jmp %s\nZr%d:'%(lab,inv[op],nr,tg,nr)
            src='\n'.join(L)
    return img,sym,left

def image():
    img,sym,left=build(0)
    k=img[0x7FF] if len(img)>0x7FF else 0
    img2,sym2,_=build(k)
    assert img2[0x7FF]==k and len(img2)==len(img)
    assert lo_ok(sym2,len(img2)), 'residente passa de $9FFF'
    return img2,sym2,left

def lo_ok(sym,n): return 0x8000+n<=0xA000

if __name__=='__main__':
    img,sym,left=image()
    print('BASICDOS bytes',len(img),'fim $%04X'%(0x8000+len(img)))
    print('blocos tirados do residente:',dead(core()[0],rd('bdos.asm'))[1])
    for l in left: print('  sobra:',l)
