from lang_en import rd, tr
import lang_en, os
import asm6502 as A
t=b"OLA DO TK-DOS 4\rESTE ARQUIVO FOI GRAVADO PELO CONSTRUTOR DO DISCO.\rTERCEIRA LINHA.\r"
def prog(src):
    img,lo,_=A.image(PRE+src,0x9000); assert lo==0x9000; return img
h1=prog(tr("""
.org $9000
 lda #<m
 sta $1C
 lda #>m
 sta $1D
 ldy #0
l1: lda ($1C),y
 beq d
 jsr $FDED
 iny
 jmp l1
d: rts
m: .asc "OLA, SOU UM PROGRAMA CARREGADO PELO NOME"
 .byte $8D,0
"""))
h2=prog(tr("""
.org $9000
 lda #<m
 sta $1C
 lda #>m
 sta $1D
 ldy #0
l1: lda ($1C),y
 beq d
 jsr $FDED
 iny
 jmp l1
d: rts
 .fill 700,$EA
m: .asc "PROGRAMA DE 3 SETORES, FIM DO ARQUIVO LIDO"
 .byte $8D,0
"""))
bat=b"@ECHO OFF\rPATH DOS\rECHO BEM-VINDO AO NOVO TK-DOS PARA TK2000\rECHO \rPAUSE\rDATE\rTIME\r"
bat_old=b"@ECHO OFF\rPATH DOS\rREM TESTE DE LOTE\rECHO INICIANDO LOTE\r@ECHO ARROBA\rECHO ON\rECHO COM ECO\rECHO OFF\rPAUSE\rif exist leia.txt type leia.txt\rIF EXIST NAOEXISTE ECHO NAO DEVE APARECER\rHELLO\rGOTO FIM\rECHO NAO DEVE APARECER 2\r:FIM\rECHO FIM DO AUTOEXEC\r"
bat2=b"ECHO LOTE CHAMADO PELO NOME\rGOTO NADA\rECHO NAO DEVE APARECER\r"
if os.environ.get('LANG_TK')=='EN':
    bat,bat_old,bat2,t=[lang_en.SAMPLES[x] for x in ('bat','bat_old','bat2','t')]

def ytab():
    lo=[];hi=[]
    for y in range(192):
        a=0x2000+(y&7)*0x400+((y>>3)&7)*0x80+(y>>6)*0x28
        lo.append(a&255); hi.append(a>>8)
    pct=[((t+1)*100)//35 for t in range(35)]
    s='yl: .byte '+','.join(map(str,lo))+'\nyh: .byte '+','.join(map(str,hi))+'\npcttab: .byte '+','.join(map(str,pct))+'\n'
    return s
scn=prog(rd("scandisk.asm")+rd("dsel.inc")+ytab())
assert 0x9000+len(scn)<=0xA400,"SCANDISK invade as tabelas em $A400"
chk=prog(rd("chkdsk.asm")+rd("dsel.inc"))
# FORMAT so usa pcttab (as tabelas yl/yh de 384 bytes nao sao usadas e o FORMAT tem de caber abaixo de $A000)
def ptab():
    return 'pcttab: .byte '+','.join(str(((t+1)*100)//35) for t in range(35))+'\n'
# o FORMAT nao usa askfmt (pergunta de formatar o destino, so do XCOPY e do DISKCOPY): fica fora para caber antes de $A000
def fmtsem():
    t=rd("fmt.inc")
    t=t[:t.index('askfmt:')]+t[t.index('mkvol:'):]
    return t[:t.index('mnf1:')]
fmt=prog(rd("format.asm")+rd("blk.inc")+fmtsem()+ptab())
assert 0x9000+len(fmt)<=0xA000,'FORMAT invade $A000'

lbl=prog(rd("label.asm"))
xcp=prog(rd("xcopy.asm")+rd("wild.inc")+rd("blk.inc")+rd("fmt.inc")+ytab())
dcp=prog(rd("diskcopy.asm")+rd("blk.inc")+rd("fmt.inc")+ytab())
wld=prog(rd("wild.asm")+rd("wild.inc"))
fre=prog(rd("free.asm"))
mem=prog(rd("mem.asm"))
edt=prog(rd("edit.asm")+ytab())
dat=prog("MODE = 0\n"+rd("dt.asm"))
tim=prog("MODE = 1\n"+rd("dt.asm"))
EXTRAS=[("DATE.COM",dat,0x9000,2),("TIME.COM",tim,0x9000,2),("LOTE.BAT",bat_old,0x0800,3),("LABEL.COM",lbl,0x9000,2),("FREE.COM",fre,0x9000,2),("MEM.COM",mem,0x9000,2),("XCOPY.COM",xcp,0x9000,2),("WILD.COM",wld,0x9000,2),("DISKCOPY.COM",dcp,0x9000,2),("CHKDSK.COM",chk,0x9000,2),("EDIT.COM",edt,0x9000,2),("FORMAT.COM",fmt,0x9000,2),("SCANDISK.COM",scn,0x9000,2),("TESTE.BAT",bat2,0x0800,3),("AUTOEXEC.BAT",bat,0x0800,3),("LEIA.TXT",t,0x0800),("DADOS.BIN",bytes((i*7+3)&255 for i in range(3000)),0x0800),("HELLO.COM",h1,0x9000,2),("LONGO.COM",h2,0x9000,2)]
if os.environ.get('LANG_TK')=='EN':
    _ren={"LOTE.BAT":"BATCH.BAT","TESTE.BAT":"TEST.BAT","LEIA.TXT":"README.TXT","DADOS.BIN":"DATA.BIN","LONGO.COM":"LONG.COM"}
    EXTRAS=[(_ren.get(e[0],e[0]),)+tuple(e[1:]) for e in EXTRAS]
