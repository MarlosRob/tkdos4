import re
# Monta o COBOL.COM (compilador COBOL nativo 6502 para TK-DOS 4)
# COBOL.COM = [$9000 JMP stub][biblioteca CRT][stub][trampolins -> $0800][corpo -> $C200 sob a ROM]
import os, sys
HERE=os.path.dirname(os.path.abspath(__file__))
DOS=os.environ.get('TKDOS',os.path.join(HERE,'..','tkdos4h'))
sys.path.insert(0,DOS); sys.path.insert(0,HERE)
import asm6502 as A
import kwgen, re
INV={'BEQ':'bne','BNE':'beq','BCC':'bcs','BCS':'bcc','BPL':'bmi','BMI':'bpl','BVC':'bvs','BVS':'bvc'}
def longbr(src,org):
    # desvio longo automatico: troca bxx alvo fora de alcance por b(inverso) +jmp alvo
    n=0
    while True:
        try: return A.image(src,org),n
        except RuntimeError as e:
            m=re.match(r'linha (\d+): .*desvio fora de alcance',str(e))
            if not m: raise
            ln=int(m.group(1)); L=src.split('\n'); l=L[ln-1]
            mm=re.match(r'^(\s*(?:[A-Za-z_][A-Za-z_0-9.]*:)?\s*)([A-Za-z]{3})\s+([A-Za-z_][A-Za-z_0-9]*)(.*)$',l)
            assert mm and mm.group(2).upper() in INV, l
            n+=1; lb='_LB%d'%n
            L[ln-1]='%s%s %s\n jmp %s\n%s:'%(mm.group(1),INV[mm.group(2).upper()],lb,mm.group(3),lb)
            src='\n'.join(L)
def rd(n): return open(os.path.join(HERE,n)).read()
def dupchk(src,what):
    import collections
    seen=collections.Counter()
    for l in src.split('\n'):
        m=re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*(:|=)',l)
        if m: seen[m.group(1)]+=1
    d=[k for k,v in seen.items() if v>1]
    assert not d,'%s: nomes repetidos %s'%(what,d)
MODS=[('mod_txt.asm',1,['r_insp','r_str','r_unst']),('mod_acp.asm',2,['r_acp']),('mod_dat.asm',4,['r_date']),('mod_fst.asm',8,['r_fio','r_fend'])]
def build(verbose=True):
    pre=open(os.path.join(DOS,'pre.txt')).read()
    kinc,ktab,_=kwgen.gen()
    import mkcrt
    dupchk(rd('crt.asm'),'biblioteca')
    (crt,lo,cs),nlc=longbr(rd('crt.asm'),0x9003); assert lo==0x9003
    exp=['r_init','r_stop','r_move','r_disp','r_acc','mvcore','r_calc','r_rel','r_class','r_perf','r_pend','r_tset','r_times','r_godep','r_sub','d_zero','d_space','d_high','d_low','d_quote']
    req=''.join('R_%s = $%04X\n'%(k,cs[k]) for k in exp)
    # modulos opcionais: montados a parte em $A000 e $A100; a diferenca da a tabela de relocacao (bytes altos)
    crt=bytearray(crt); mods=[]; mtab=[]; secs=0; vecs=[]
    ceq=''.join('%s = $%04X\n'%(k,v) for k,v in sorted(cs.items()) if not k.startswith('_LB'))
    sdefs=''.join(l+'\n' for l in pre.split('\n') if re.match(r'S_[A-Za-z0-9_]+\s*=',l))
    for fn,bit,ents in MODS:
        msrc=ceq+(sdefs if fn=='mod_fst.asm' else '')+rd(fn)
        dupchk(msrc,fn)
        (ia,la,sa),_=longbr(msrc,0xA000); (ib,lb_,sb),_=longbr(msrc,0xA100)
        assert len(ia)==len(ib)
        pos=[]
        for i,(x,y) in enumerate(zip(ia,ib)):
            if x!=y:
                assert (y-x)&255==1,(fn,i); pos.append(i)
        st=bytearray(); cur=-1
        for p in pos:
            d=p-cur
            while d>=255: st.append(255); cur+=255; d=p-cur
            st.append(d); cur=p
        st.append(0)
        blob=bytes(ia)+bytes(st); ns=(len(blob)+255)//256
        mods.append(blob+bytes(ns*256-len(blob)))
        v0=len(vecs)
        for e in ents:
            va=cs['v_'+e]; t=sa[e]
            crt[va-0x9003+1]=t&255; crt[va-0x9003+2]=t>>8
            vecs.append(va); req+='R_%s = $%04X\n'%(e,va)
        mtab.append((bit,secs,ns,len(ia),v0,len(ents),fn,len(pos)))
        secs+=ns
    crt=bytes(crt)
    req+='MODNS = %d\n'%secs
    mtxt='MODN = %d\nmd_bit: .byte %s\nmd_sec: .byte %s\nmd_ns: .byte %s\nmd_ll: .byte %s\nmd_lh: .byte %s\nmd_v0: .byte %s\nmd_vn: .byte %s\nmd_vec: .word %s\n'%(len(mtab),
        ','.join(str(m[0]) for m in mtab),','.join(str(m[1]) for m in mtab),','.join(str(m[2]) for m in mtab),
        ','.join(str(m[3]&255) for m in mtab),','.join(str(m[3]>>8) for m in mtab),','.join(str(m[4]) for m in mtab),
        ','.join(str(m[5]) for m in mtab),','.join('$%04X'%v for v in vecs))
    req+='R_END = $%04X\nR_D1 = $%02X\nR_D2 = $%02X\n'%(cs['r_end'],cs['D1'],cs['D2'])
    tr,tlo,ts=A.image(pre+rd('tramp.asm'),0x0800); assert tlo==0x0800 and len(tr)<128
    teq=''.join('%s = $%04X\n'%(k,v) for k,v in ts.items() if k.startswith('T_'))
    PH2=['cb3.asm','cb4.asm','cb5.asm','cb6.asm']
    def labs(src):
        return set(m.group(1) for m in re.finditer(r'(?m)^([A-Za-z_][A-Za-z0-9_]*)\s*(?::|=)',src))
    head=pre+req+teq+kinc
    n1,n2=1,1
    for it in range(4):
        cnt='OVLN1 = %d\nOVLN2 = %d\nOVLNP = %d\n'%(n1,n2,n1+n2+secs)
        src=head+cnt+rd('cb1.asm')+rd('cbmsg.asm')+'\n.page\nOVLBEG:\n'+rd('cb2c.asm')+ktab+'\n.page\n'+rd('cb2.asm')+rd('cb2f.asm')
        dupchk(src,'compilador fase 1')
        (body,blo,bs),nlb=longbr(src,0xC200); assert blo==0xC200
        ph=bs['PHBEG']; ob=bs['OVLBEG']
        ph1labs=labs(rd('cb2.asm')+rd('cb2f.asm'))
        skip=labs(head)|ph1labs
        eq=''.join('%s = $%04X\n'%(k,v) for k,v in sorted(bs.items()) if k not in skip and not k.startswith('_LB'))
        src2=head+eq+'PHBEG:\n jmp dproc\n jmp finish\n'+''.join(rd(f) for f in PH2)+mtxt
        dupchk(src2,'compilador fase 2')
        (p2,p2lo,bs2),nl2=longbr(src2,ph); assert p2lo==ph
        ovl1=body[ob-0xC200:]
        m1=(len(ovl1)+255)//256; m2=(len(p2)+255)//256
        if (m1,m2)==(n1,n2): break
        n1,n2=m1,m2
    else: raise RuntimeError('tamanhos das fases nao estabilizam')
    end1=0xC200+len(body); end2=ph+len(p2)
    assert max(end1,end2)<=0xFFFA,'compilador grande demais: fase 1 ate $%04X, fase 2 ate $%04X'%(end1,end2)
    ovl=ovl1+bytes(n1*256-len(ovl1))+p2+bytes(n2*256-len(p2))+b''.join(mods)
    bodyA=body[:ob-0xC200]
    body=bodyA
    bs.update(bs2)
    s0=0x9003+len(crt)
    def stub(tsrc,bsrc):
        npg=(len(body)+255)//256
        return A.image('''.org $%04X
 ldx #0
s1: lda $%04X,x
 sta $0800,x
 inx
 cpx #%d
 bne s1
 sta $C05B
 ldy #%d
s2: ldx #0
s3: lda $%04X,x
 sta $C200,x
 inx
 bne s3
 inc s3+2
 inc s3+5
 dey
 bne s2
 jmp $C200
'''%(s0,tsrc,len(tr),npg,bsrc),s0)[0]
    sl=len(stub(0x9100,0x9200))
    st=stub(s0+sl,s0+sl+len(tr))
    com=bytes([0x4C,s0&255,s0>>8])+crt+st+tr+body
    assert len(com)<=0x3000,'COBOL.COM passa de 12K: %d'%len(com)
    # biblioteca de arquivos COBFIL.LIB (RAM sob a ROM, $C200)
    lsrc=pre+rd('cobfil.asm'); dupchk(lsrc,'COBFIL.LIB')
    (lib,llo,ls),nll=longbr(lsrc,0xC200); assert llo==0xC200 and ls['poolb']<0xF000
    info=dict(libsyms=ls,lib=bytes(lib),libpool=ls['poolb'],mods=mtab,ovl=ovl,ovlbeg=ob,crt=len(crt),stub=len(st),tramp=len(tr),body=len(body),com=len(com),r_end=cs['r_end'],bsyms=bs,csyms=cs)
    if verbose: print('COBOL.COM %d bytes: biblioteca %d, parte A %d ($C200-$%04X); comum $%04X-$%04X; fase 1 $%04X-$%04X (livre %d); fase 2 $%04X-$%04X (livre %d); COBOL.OVL %d setores; modulos %s'%(len(com),len(crt),len(body),0xC200+len(body)-1,ob,ph-1,ph,end1-1,0xFFFA-end1,ph,end2-1,0xFFFA-end2,n1+n2+secs,' '.join('%s %dB(%d rel)'%(m[6],m[3],m[7]) for m in mtab)))
    return com,info
if __name__=='__main__':
    com,info=build()
    open(os.path.join(HERE,'COBFIL.LIB'),'wb').write(info['lib']); print('COBFIL.LIB %d bytes, indices de $%04X a $FEFF'%(len(info['lib']),info['libpool']))
    open(os.path.join(HERE,'COBOL.COM'),'wb').write(com); open(os.path.join(HERE,'COBOL.OVL'),'wb').write(info['ovl'])
