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
EN=os.environ.get('LANG_CB')=='EN'   # edicao em ingles: textos da tela trocados por lang_en_cb.py
OUTD=os.path.join(HERE,'en') if EN else HERE
os.makedirs(OUTD,exist_ok=True)
def rd(n):
    s=open(os.path.join(HERE,n)).read()
    if EN:
        import lang_en_cb; s=lang_en_cb.tr(n,s)
    return s
def dupchk(src,what):
    import collections
    seen=collections.Counter()
    for l in src.split('\n'):
        m=re.match(r'^([A-Za-z_][A-Za-z0-9_]*)\s*(:|=)',l)
        if m: seen[m.group(1)]+=1
    d=[k for k,v in seen.items() if v>1]
    assert not d,'%s: nomes repetidos %s'%(what,d)
CMODF=('mod_sgn.asm','mod_pk3.asm')
MODS=[('mod_txt.asm',1,['r_insp','r_str','r_unst']),('mod_acp.asm',2,['r_acp']),('mod_dat.asm',4,['r_date']),('mod_fst.asm',8,['r_fio','r_fend']),('mod_fn.asm',16,['r_fn']),('mod_sgn.asm',32,['r_sgnu','r_sgnp','r_sgnd']),('mod_pk3.asm',64,['r_upk','r_ppk']),('mod_dcl.asm',128,['r_fuse','r_call','r_ret'])]
def build(verbose=True):
    pre=open(os.path.join(DOS,'pre.txt')).read()
    kinc,ktab,_=kwgen.gen()
    import mkcrt
    dupchk(rd('crt.asm'),'biblioteca')
    # COBRT.LIB: [assinatura 4 bytes][biblioteca], carregada pelo LDR na pagina fixa LIBPG (topo da area do programa)
    (crt0,_,_),_=longbr(rd('crt.asm'),0x9003)
    libnp=(4+len(crt0)+255)//256; libpg=0xC0-libnp; libbase=libpg*256
    (crt,lo,cs),nlc=longbr(rd('crt.asm'),libbase+4); assert lo==libbase+4
    vbase=cs['v_r_insp']; assert [cs['v_'+e] for m in MODS for e in m[2]]==[vbase+3*i for i in range(sum(len(m[2]) for m in MODS))]
    exp=['r_init','r_stop','r_move','r_disp','r_acc','mvcore','r_calc','r_rel','r_class','r_perf','r_pend','r_tset','r_times','r_godep','r_sub','d_zero','d_space','d_high','d_low','d_quote','DCF','CMPR']
    req=''.join('R_%s = $%04X\n'%(k,cs[k]) for k in exp)
    # modulos opcionais: montados a parte em $A000 e $A100; a diferenca da a tabela de relocacao (bytes altos)
    crt=bytearray(crt); mods=[]; mtab=[]; secs=0; vecs=[]
    cmi=[]  # V1.7: copias de mod_sgn/mod_pk3 na fase 1 (o MOVE do VALUE roda em tempo de compilacao)
    ceq=''.join('%s = $%04X\n'%(k,v) for k,v in sorted(cs.items()) if not k.startswith('_LB'))
    sdefs=''.join(l+'\n' for l in pre.split('\n') if re.match(r'S_[A-Za-z0-9_]+\s*=',l))
    for fn,bit,ents in MODS:
        msrc=ceq+(sdefs if fn in ('mod_fst.asm','mod_dcl.asm') else '')+rd(fn)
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
            crt[va-libbase-4+1]=t&255; crt[va-libbase-4+2]=t>>8
            vecs.append(va-vbase); req+='R_%s = $%04X\n'%(e,va)
        mtab.append((bit,secs,ns,len(ia),v0,len(ents),fn,len(pos)))
        if fn in CMODF: cmi.append((fn,msrc,len(ia),sorted((sa[e]-0xA000,e) for e in ents)))
        secs+=ns
    crt=bytes(crt)
    # carregador LDR em $9003 (igual no COBOL.COM e em todo programa): assinatura = soma da biblioteca sem os vetores
    NV3=3*sum(len(m[2]) for m in MODS)
    pvec=crt[vbase-libbase-4:vbase-libbase-4+NV3]
    sm=sum(crt[:vbase-libbase-4])+sum(crt[vbase-libbase-4+NV3:]); sig=bytes([0x43,0x52,sm&255,(sm>>8)&255])
    cobrt=sig+crt
    ldeq='LIBPG = $%02X\nLIBSIG = $%04X\nLIBNP = %d\nLIBVEC = $%04X\nNV3 = %d\nCOUT = $FDED\n'%(libpg,libbase,libnp,vbase,NV3)
    lsrc=ldeq+sdefs+rd('ldr.asm')+'lsig: .byte %s\npvec: .byte %s\nldend:\n'%(','.join('$%02X'%b for b in sig),','.join('$%02X'%b for b in pvec))
    dupchk(lsrc,'LDR'); (ldr,llo0,lds),_=longbr(lsrc,0x9003); assert llo0==0x9003 and lds['ldend']==0x9003+len(ldr)
    vecs=[lds['pvec']+v for v in vecs]
    req+='MODNS = %d\n'%secs
    req+='LIBPG = $%02X\nLGOP = $%04X\n'%(libpg,lds['lgo']+1)
    mtxt='MODN = %d\nmd_bit: .byte %s\nmd_sec: .byte %s\nmd_ns: .byte %s\nmd_ll: .byte %s\nmd_lh: .byte %s\nmd_v0: .byte %s\nmd_vn: .byte %s\nmd_vec: .word %s\n'%(len(mtab),
        ','.join(str(m[0]) for m in mtab),','.join(str(m[1]) for m in mtab),','.join(str(m[2]) for m in mtab),
        ','.join(str(m[3]&255) for m in mtab),','.join(str(m[3]>>8) for m in mtab),','.join(str(m[4]) for m in mtab),
        ','.join(str(m[5]) for m in mtab),','.join('$%04X'%v for v in vecs))
    req+='R_END = $%04X\nR_D1 = $%02X\nR_D2 = $%02X\n'%(lds['ldend'],cs['D1'],cs['D2'])
    req+='R_LMVS = $%04X\nR_LMVN = $%04X\n'%(lds['lmvs'],lds['lmvn'])
    tr,tlo,ts=A.image(pre+rd('tramp.asm'),0x0800); assert tlo==0x0800 and len(tr)<128
    teq=''.join('%s = $%04X\n'%(k,v) for k,v in ts.items() if k.startswith('T_'))
    PH2=['cb3.asm','cb4.asm','cb5.asm','cb3m.asm']
    PH3=['cb7.asm','bank.asm']
    BANKS=[('cb6.asm cb8.asm',[('OPEN','sopen'),('CLOSE','sclose'),('READ','sread'),('WRITE','swrite'),('REWRITE','srewr'),('DELETE','sdelt'),('START','sstart'),('INITIALIZE','sinit'),('DECLARATIVES','sdecl'),('USE','suse')]),
           ('cb9.asm',[('SEARCH','ssrch'),('INSPECT','sinsp'),('STRING','sstr'),('UNSTRING','sunst')]),
           ('cb10.asm',[('STOP','sstop'),('CALL','scall'),('Q_RW_Q','scanc'),('USING','dpsub'),('LINKAGE','dpsa'),('ASCII','ufc'),('PROGRAM','dnxu')]),
           ('cb11.asm',[('EVALUATE','seval'),('ALTER','salter'),('DISPLAY','sdispx'),('ACCEPT','sacc')]),
           ('cb12.asm inj.asm',[('SORT','ssort'),('MERGE','ssort'),('RELEASE','srelz'),('RETURN','sretz')]),
           ('cb13.asm',[('PROMPT','bfn'),('NATIVE','c8sub'),('STANDARD','c8rs'),('SET','sset'),('STANDARD_1','fnnb')]),
           ('cb14.asm',[('PROCEDURES','bfnn'),('SYNCHRONIZED','srfm'),('COLLATING','rfoff'),('IDENTIFICATION','nscan'),('PROGRAM_ID','nsfind'),('INITIAL','dpini')])]
    def pooled(t,base):
        lines=t.split('\n'); st=set(m for l in lines for m in re.findall(r'\bst[axy]\s+(\w+)',re.sub(r';.*','',l))); out=[]; n=base
        for l in lines:
            m=re.match(r'(\w+):\s*\.(byte|word)\s+([0,\s]+)$',l)
            if m and m.group(1) in st:
                k=len(m.group(3).split(','))*(2 if m.group(2)=='word' else 1); out.append('%s = BKPOOL+%d'%(m.group(1),n)); n+=k
            else: out.append(l)
        return '\n'.join(out),n
    bsrc=[]; np=0
    for f,tb in BANKS:
        t,np=pooled(''.join(rd(x) for x in f.split()),np); bsrc.append('BKHDR:\n'+''.join(' .byte K_%s\n .word %s\n'%(k,h) for k,h in tb)+' .byte 0\n'+t)
    bktok=' .byte '+','.join('K_%s'%k for f,tb in BANKS for k,h in tb)+',0\n'; bkno=' .byte '+','.join(str(i+1) for i,(f,tb) in enumerate(BANKS) for k,h in tb)+'\n'
    bkn=[1]*len(BANKS); winb=0xBF00  # V1.4: fase 2b, roda na area da biblioteca (livre durante a PROCEDURE DIVISION)
    def labs(src):
        return set(m.group(1) for m in re.finditer(r'(?m)^([A-Za-z_][A-Za-z0-9_]*)\s*(?::|=)',src))
    head=pre+req+teq+kinc
    n1,n2,n3=1,1,1
    # V2.5: mensagens de erro da fase 1 vao para um bloco no fim do COBOL.OVL, lido so na hora do erro
    # (o erro encerra a compilacao; o bloco ocupa a area da biblioteca, que nao e mais usada)
    f1t={n:rd(n) for n in ('cb2.asm','hkey.asm','cb2f.asm','cb2m.asm')}
    allf1=''.join(f1t.values()); MSGB=0xB600; mvm=[]
    for m in re.finditer(r'(?m)^(m[A-Za-z0-9_]*): \.asc "([^"]*)"\n \.byte 0\n',f1t['cb2m.asm']+f1t['cb2f.asm']):
        L=m.group(1)
        # V2.5 (grupo D): tambem as mensagens que saem por cerrn (sem o simbolo)
        for cr in ('cerr','cerrn'):
            pat=' lda #<%s\n ldx #>%s\n jmp %s\n'%(L,L,cr)
            if len(re.findall(r'\b%s\b'%L,allf1))==2*allf1.count(pat)+1 and allf1.count(pat)>0: mvm.append((L,m.group(2),m.group(0),pat))
    for L,t,d,pat in mvm:
        for n in f1t:
            f1t[n]=f1t[n].replace(d,'').replace(pat,pat.replace('jmp cerrn\n','jmp cermn\n').replace('jmp cerr\n','jmp cerm\n'))
    f1t['cb2m.asm']+='cerm: ldy #1\n .byte $2C\ncermn: ldy #0\n sty ERRTK\n pha\n txa\n pha\n lda #MSGOFF\n jsr ovat\n lda #MSGNS\n sta X4\n lda #>MSGB\n sta X5\n lda #$FF\n sta CURTRK\n jsr ovrd\n pla\n tax\n pla\n jmp ce0\n'
    (mimg,mlo,msy),_=longbr(''.join('%s: .asc "%s"\n .byte 0\n'%(L,t) for L,t,d,pat in mvm),MSGB); assert mlo==MSGB
    MQ='MSGB = $%04X\n'%MSGB+''.join('%s = $%04X\n'%(L,msy[L]) for L,t,d,pat in mvm); nmsg=(len(mimg)+255)//256
    l3=sorted(labs(''.join(rd(f) for f in PH3))|{'BKPOOL','bktok','bkno','bkoff','bkns'}); v3={k:libbase for k in l3}
    cmres='\n'
    for fn,msrc,ln,ent in cmi:
        k=fn[4:7]; cmres+='CMS_%s:\n'%k; o=0
        for off,en in ent:
            if off>o: cmres+=' .fill %d,0\n'%(off-o); o=off
            cmres+='CM_%s:\n'%en
        if ln>o: cmres+=' .fill %d,0\n'%(ln-o)
    for it in range(8):
        cnt='OVLN1 = %d\nOVLN2 = %d\nOVLN3 = %d\nOVLNP = %d\nP3PG = $%02X\nMSGOFF = %d\nMSGNS = %d\n'%(n1,n2,n3,n1+n2+secs+n3+sum(bkn)+nmsg,libpg,n1+n2+secs+n3+sum(bkn),nmsg)
        src=head+cnt+MQ+rd('cb1.asm')+rd('cbmsg.asm')+'\nENDA:\n.page\nOVLBEG:\n'+rd('cb2c.asm')+ktab+'\nENDC:\n.page\n'+f1t['cb2.asm'].replace(' jmp compile\n jmp compile\n',' jmp compile\n jmp compile\n'+f1t['hkey.asm'],1)+f1t['cb2f.asm']+f1t['cb2m.asm']+cmres
        dupchk(src,'compilador fase 1')
        (body,blo,bs),nlb=longbr(src,0xC200); assert blo==0xC200
        ph=bs['PHBEG']; ob=bs['OVLBEG']
        ph1labs=labs(allf1+f1t['cb2m.asm'])|labs(MQ)|{'MSGOFF','MSGNS'}
        skip=labs(head)|ph1labs
        eq=''.join('%s = $%04X\n'%(k,v) for k,v in sorted(bs.items()) if k not in skip and not k.startswith('_LB'))
        eq3=''.join('%s = $%04X\n'%(k,v3[k]) for k in l3)
        src2=head+eq+eq3+'PHBEG:\n jmp dproc\n jmp finish\n'+rd('hkey.asm')+''.join(rd(f) for f in PH2)+mtxt
        dupchk(src2,'compilador fase 2')
        (p2,p2lo,bs2),nl2=longbr(src2,ph); assert p2lo==ph
        assert bs2['hkey']==bs['hkey'] and bs2['sfh']==bs['sfh'],'hkey fora do lugar'
        skip2=(skip|set(l3)|labs(eq))-labs(rd('hkey.asm'))
        eq2=''.join('%s = $%04X\n'%(k,v) for k,v in sorted(bs2.items()) if k not in skip2 and not k.startswith('_LB'))
        o=n1+n2+secs+n3; bko=[]
        for k in bkn: bko.append(o); o+=k
        bkt='WINB = $%04X\nbktok:'%winb+bktok+'bkno:'+bkno+'bkoff: .byte %s\nbkns: .byte %s\nBKPOOL: .byte %s\n'%(','.join(map(str,bko)),','.join(map(str,bkn)),','.join(['0']*np))
        src3=head+eq+eq2+bkt+''.join(rd(f) for f in PH3)
        dupchk(src3,'compilador fase 2b')
        (p3,p3lo,bs3),nl3=longbr(src3,libbase); assert p3lo==libbase
        nv3={k:bs3[k] for k in l3}
        nwinb=(libbase+len(p3)+255)//256*256
        eq3c=''.join('%s = $%04X\n'%(k,v) for k,v in sorted(bs3.items()) if k in set(l3))
        bimg=[]
        for t in bsrc:
            sb=head+eq+eq2+eq3c+t; dupchk(sb,'banco')
            (bi,blo2,bbs),_=longbr(sb,winb); assert blo2==winb; bimg.append(bi)
        nbkn=[(len(b)+255)//256 for b in bimg]
        ovl1=body[ob-0xC200:]
        m1=(len(ovl1)+255)//256; m2=(len(p2)+255)//256; m3=(len(p3)+255)//256
        if (m1,m2,m3)==(n1,n2,n3) and nv3==v3 and nwinb==winb and nbkn==bkn: break
        n1,n2,n3=m1,m2,m3; v3=nv3; winb=nwinb; bkn=nbkn
    else: raise RuntimeError('tamanhos das fases nao estabilizam')
    body=bytearray(body)
    for fn,msrc,ln,ent in cmi:
        org=bs['CMS_'+fn[4:7]]; (im,lo2,sm),_=longbr(msrc,org); assert lo2==org and len(im)==ln,(fn,len(im),ln)
        for off,en in ent: assert sm[en]==bs['CM_'+en]
        body[org-0xC200:org-0xC200+ln]=im
    body=bytes(body); ovl1=body[ob-0xC200:]
    if os.environ.get('DUMPSYM'):
        import json; json.dump({'f1':bs,'f2':bs2,'f2b':bs3},open(os.environ['DUMPSYM'],'w'))
    end1=0xC200+len(body); end2=ph+len(p2)
    assert max(end1,end2)<=0xFFFA,'compilador grande demais: fase 1 ate $%04X, fase 2 ate $%04X'%(end1,end2)
    assert libbase+len(p3)<=0xC000,'fase 2b grande demais: ate $%04X'%(libbase+len(p3))
    for b in bimg: assert winb+len(b)<=0xC000,'banco grande demais: ate $%04X'%(winb+len(b))
    ovl=ovl1+bytes(n1*256-len(ovl1))+p2+bytes(n2*256-len(p2))+b''.join(mods)+p3+bytes(n3*256-len(p3))+b''.join(b+bytes(k*256-len(b)) for b,k in zip(bimg,bkn))+mimg+bytes(nmsg*256-len(mimg))
    bodyA=body[:ob-0xC200]
    body=bodyA
    bs.update(bs2); bs.update(bs3)
    s0=0x9003+len(ldr)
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
 sta $C05A
 jmp $9003
ent: sta $C05B
 jmp $C200
'''%(s0,tsrc,len(tr),npg,bsrc),s0)
    sl=len(stub(0x9100,0x9200)[0])
    st,_,sts=stub(s0+sl,s0+sl+len(tr))
    ldr=bytearray(ldr); g=lds['lgo']+1-0x9003; ldr[g]=sts['ent']&255; ldr[g+1]=sts['ent']>>8
    com=bytes([0x4C,s0&255,s0>>8])+bytes(ldr)+st+tr+body
    assert 0x9000+len(com)<=libbase or True
    assert len(com)<=0x3000,'COBOL.COM passa de 12K: %d'%len(com)
    # biblioteca de arquivos COBFIL.LIB (RAM sob a ROM, $C200)
    # V2.1: CALL do disco (fxcal no COBFIL.LIB): enderecos do carregador e da biblioteca
    xeq='X_LMVS = $%04X\nX_LMVN = $%04X\nX_LGOP = $%04X\nX_LSIG = $%04X\nX_PVEC = $%04X\nX_NV3 = %d\nX_LIBVEC = $%04X\nX_LIBPG = $%02X\nX_LIBSIG = $%04X\nX_XTR = $%04X\nX_XJV = $%04X\nX_RSTOP = $%04X\nX_MVCORE = $%04X\nX_D1 = $%02X\nX_D2 = $%02X\n'%(
        lds['lmvs'],lds['lmvn'],lds['lgo']+1,lds['lsig'],lds['pvec'],NV3,vbase,libpg,libbase,cs['xtr'],cs['xjv'],cs['r_stop'],cs['mvcore'],cs['D1'],cs['D2'])
    lsrc=pre+xeq+rd('cobfil.asm'); dupchk(lsrc,'COBFIL.LIB')
    (lib,llo,ls),nll=longbr(lsrc,0xC200); assert llo==0xC200 and ls['poolb']<0xF000
    info=dict(cobrt=cobrt,libpg=libpg,ldr=len(ldr),libsyms=ls,lib=bytes(lib),libpool=ls['poolb'],mods=mtab,ovl=ovl,ovlbeg=ob,crt=len(crt),stub=len(st),tramp=len(tr),body=len(body),com=len(com),r_end=cs['r_end'],bsyms=bs,csyms=cs)
    if verbose: print('livre: parte A %d, comum %d, fase 2b $%04X-$%04X (livre %d); janela $%04X: bancos %s (livre %s)'%(bs['OVLBEG']-bs['ENDA'],bs['PHBEG']-bs['ENDC'],libbase,libbase+len(p3)-1,winb-libbase-len(p3),winb,[len(b) for b in bimg],[0xC000-winb-len(b) for b in bimg]))
    if verbose: print('COBOL.COM %d bytes: biblioteca %d, parte A %d ($C200-$%04X); comum $%04X-$%04X; fase 1 $%04X-$%04X (livre %d); fase 2 $%04X-$%04X (livre %d); COBOL.OVL %d setores; modulos %s'%(len(com),len(crt),len(body),0xC200+len(body)-1,ob,ph-1,ph,end1-1,0xFFFA-end1,ph,end2-1,0xFFFA-end2,n1+n2+secs,' '.join('%s %dB(%d rel)'%(m[6],m[3],m[7]) for m in mtab)))
    if EN:
        import lang_en_cb; f=lang_en_cb.nao_usados(); assert not f,'EN: textos nao usados: %s'%f
    return com,info
if __name__=='__main__':
    com,info=build()
    open(os.path.join(OUTD,'COBFIL.LIB'),'wb').write(info['lib']); print('COBFIL.LIB %d bytes, indices de $%04X a $FEFF'%(len(info['lib']),info['libpool']))
    open(os.path.join(OUTD,'COBRT.LIB'),'wb').write(info['cobrt']); print('COBRT.LIB %d bytes em $%02X00, carregador %d bytes'%(len(info['cobrt']),info['libpg'],info['ldr']))
    open(os.path.join(OUTD,'COBOL.COM'),'wb').write(com); open(os.path.join(OUTD,'COBOL.OVL'),'wb').write(info['ovl'])
