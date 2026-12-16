import sys; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import asm6502 as A, diskmodel as D
import os
from lang_en import rd
BOOT=os.environ.get('BOOT')=='1'
src=rd('stage2.asm')
if BOOT:
    a=src.index('; ---- teste do sistema de arquivos'); z=src.index('p24: lda #0')
    src=src[:a]+src[z:]
    src=src.replace('jsr fstest','nop\n nop\n nop')
    src=src.replace('start: cld\n jsr HOME','start: cld\n jmp bootmain\n jsr HOME',1)
    # versao l: tira do disco de producao o teste do RWTS que nunca roda (start salta para bootmain) e as rotinas so dele
    a=src.index(' jmp bootmain\n')+len(' jmp bootmain\n'); z=src.index('phx: ')
    src=src[:a]+src[z:]
    a=src.index('; ---- confere o setor decodificado'); z=src.index('msg1: ')
    src=src[:a]+src[z:]
    a=src.index('msg1: '); z=src.index('rdchk: ')
    src=src[:a]+src[z:]
    a=src.index('rdchk: '); z=src.index('encode: ')
    src=src[:a]+src[z:]
den=[0x80]*128
for i,n in enumerate(D.TR): den[n-0x80]=i
tab='TRT:\n'+' .byte '+','.join(str(x) for x in D.TR[:32])+'\n'+' .byte '+','.join(str(x) for x in D.TR[32:])+'\n'
tab+='DEN:\n'+''.join(' .byte '+','.join(str(x) for x in den[i:i+16])+'\n' for i in range(0,128,16))
if ';@TABELAS@' in src and BOOT: src=src.replace(';@TABELAS@',tab,1)
else: src=src.replace(' .pad $1E3F\n','')+tab
img,lo,sym=A.image(src,0x1100)
assert lo==0x1100 and len(img)<=15*256, len(img)
dsk=bytearray(143360)
boot=bytearray(open('tk33.dsk','rb').read()[:256])
assert boot[0xFE]==0xB6 and boot[0xFF]==9 and boot[0x45:0x48]==bytes([0x20,0x2F,0xFB]) and boot[0x4A:0x4D]==bytes([0x4C,0x00,0xB7])
boot[0xFE]=0x10; boot[0xFF]=15                      # paginas $10..$16 = setores logicos 0..6
boot[0x45:0x48]=bytes([0xEA,0xEA,0xEA])           # sem JSR $FB2F (dado nesta ROM)
boot[0x4A:0x4D]=bytes([0x4C,0x00,0x11])           # salta para o estagio 2
dsk[0:256]=boot
pad=img+bytes(15*256-len(img))
for L in range(1,16): dsk[L*256:(L+1)*256]=pad[(L-1)*256:L*256]
INV={D.SKEW[L]:L for L in range(16)}
for t in range(1,4):
    for p in range(16):
        L=INV[p]; off=(t*16+L)*256
        dsk[off:off+256]=bytes((((t*37+p*11+7*i)&255)^i) for i in range(256))
if BOOT:
    pre=''.join('S_%s = $%04X\n'%(k,v) for k,v in sym.items())
    open('pre.txt','w').write(pre)
    sysimg,_,_=A.image(pre+rd(''+os.environ.get('SYS','sys_stub.asm')),0x8000)
    def put(s,data):
        t,p=divmod(s,16); off=(t*16+INV[p])*256; dsk[off:off+256]=data.ljust(256,b'\0')
    for t in range(1,4):
        for L in range(16): dsk[(t*16+L)*256:(t*16+L+1)*256]=bytes(256)
    print('shell bytes',len(sysimg)); assert len(sysimg)<=0xD00,'shell invade o buffer de lote'
    files=[('TKDOS4.SYS',sysimg,0x8000)]
    if os.path.exists('bdos.asm') and os.environ.get('NOBDOS')!='1':
        import bdgen; bdimg=bdgen.image()[0]; files.append(('BASICDOS.SYS',bdimg,0xA000,1)); print('BASICDOS.SYS',len(bdimg),'B')
    if os.path.exists('extras.py'):
        ns={'PRE':pre}; exec(open('extras.py').read(),ns); files+=ns['EXTRAS']
    if os.environ.get('DROPX'): files=[e for e in files if e[0] not in os.environ['DROPX'].split(',')]
    if os.environ.get('DEFTEST'):
        ns2={}; exec(open(''+os.environ['DEFTEST']).read(),ns2); files+=ns2['TESTFILES']
    sb=bytearray(256); sb[:8]=bytes([0x54,0x4B,0x34,1,0x30,2,1,2]); sb[8]=8
    for i,c in enumerate(b'TKDOS4'): sb[16+i]=c|0x80
    put(17*16,bytes(sb))
    bm=bytearray(256); bm[:70]=b'\xFF'*70; bm[0]=bm[1]=0; bm[34]=bm[35]=0
    de=bytearray(2048); nxt=16
    # versao o: tabela de alocacao (12 bits, trilha 17 setores 12-15); OLDFS=1 monta disco antigo ($54) para testar a conversao
    tb=[0]*560
    for s_ in list(range(16))+list(range(272,288)): tb[s_]=0xFFE
    def cadeia(st,n):
        for i in range(n): tb[st+i]=st+i+1 if i<n-1 else 0xFFF
    NOVO=os.environ.get('OLDFS')!='1'
    def setores(n):
        # disco novo: os setores seguem em ordem e pulam a trilha 17 (o arquivo continua depois dela, pela tabela)
        global nxt
        if not NOVO or not (nxt<288 and nxt+n>272):
            if nxt<288 and nxt+n>272: nxt=288
            assert nxt+n<=560,'volume cheio'
            r=list(range(nxt,nxt+n)); nxt+=n; return r
        r=[]; s=nxt
        while len(r)<n:
            if 272<=s<288: s=288
            assert s<560,'volume cheio'
            r.append(s); s+=1
        nxt=s; return r
    def grava(r,data):
        for i,s in enumerate(r):
            bm[s>>3]&=~(1<<(s&7)); put(s,bytes(data[i*256:(i+1)*256]))
            tb[s]=r[i+1] if i<len(r)-1 else 0xFFF
    DOSSET=set(os.environ.get('DOSFILES','FORMAT.COM,LABEL.COM,FREE.COM,MEM.COM,DISKCOPY.COM,CHKDSK.COM,EDIT.COM,SCANDISK.COM,DATE.COM,TIME.COM').split(',')) if os.environ.get('DOSFILES','x')!='' else set()
    rootf=[e for e in files if e[0] not in DOSSET]; dosf=[e for e in files if e[0] in DOSSET]
    def alloc(ent,dirbuf,k):
        global nxt
        fn,data,la=ent[:3]; ty=ent[3] if len(ent)>3 else 1
        ns_=(len(data)+255)//256
        nxt+=ent[4] if len(ent)>4 else 0
        r=setores(ns_); grava(r,data); st=r[0]
        e=bytearray(32); e[:20]=bytes(c|0x80 for c in fn.encode().ljust(20,b' ')); e[20]=ty; e[22]=st&255; e[23]=st>>8; e[24]=ns_
        e[26:29]=bytes([len(data)&255,(len(data)>>8)&255,0]); e[29]=la&255; e[30]=la>>8
        dirbuf[32*k:32*k+32]=e; print('  ',fn,len(data),'B setores',ns_,'inicio',st,'' if r[-1]-r[0]==ns_-1 else '(continua depois da trilha 17)')
    for k,ent in enumerate(rootf): alloc(ent,de,k)
    if dosf:
        fd=bytearray(2048)
        for k,ent in enumerate(dosf): alloc(ent,fd,k)
        r=setores(8); grava(r,fd); st=r[0]
        e=bytearray(32); e[:20]=bytes(c|0x80 for c in b'DOS'.ljust(20,b' ')); e[20]=4; e[22]=st&255; e[23]=st>>8; e[24]=8; e[26:29]=bytes([0,8,0])
        k=len(rootf); de[32*k:32*k+32]=e; print('   PASTA DOS',len(dosf),'arquivos, setor',st)
    files=rootf+([None] if dosf else [])
    put(17*16+1,bytes(bm))
    if os.environ.get('OLDFS')!='1':
        for w in range(4):
            ts=bytearray(256)
            for j in range(170):
                K=170*w+j
                if K>=560: break
                v=tb[K]; o=j+j//2
                if j%2==0: ts[o]=v&255; ts[o+1]=(ts[o+1]&0xF0)|(v>>8)
                else: ts[o]=(ts[o]&0x0F)|((v&15)<<4); ts[o+1]=v>>4
            put(17*16+12+w,bytes(ts))
        sb[0]=0xD4; put(17*16,bytes(sb))
    assert len(files)<=64
    for i in range(8): put(17*16+2+i,bytes(de[i*256:(i+1)*256]))
open(os.environ.get('OUT','tkdos4_2b.dsk'),'wb').write(dsk)
open('syms.txt','w').write('\n'.join('%s=%04X'%(k,v) for k,v in sorted(sym.items())))
print('estagio 2: %d bytes ($1100-$%04X)'%(len(img),0x1100+len(img)-1))
if os.environ.get('LANG_TK')=='EN':
    import lang_en; nu=[k for k in lang_en.T if k not in lang_en.USED]; print('EN: textos nao usados:',nu)
