; CHKDSK.COM - confere o volume TKDOS4 (somente leitura; /F corrige o mapa de livres)
CBM = $7F00
FBM = $7F50
LBUF = $0200
ARGV = $0364
COUT = $FDED
NF = $0394
NB0 = $0395
NB1 = $0396
NB2 = $0397
CBAD = $0398
LOSTN = $0399
FRMN = $039A
OVLN = $039B
FIXF = $039C
KI = $039D
DUPF = $039E
REMC = $039F
USEDC = $03A0
USEDH = $03A1
FRMH = $03A2
LOSH = $03A3
LL = $03A4
LH = $03A5
ELO = $03A6
EHI = $03A7
PI = $03A8
EL = $03AA
EH = $03AB
FI = $03AC
.org $9000
 jmp dsrun
dsbody:
 ldx #20
 lda #0
cl0: sta NF-1,x
 dex
 bne cl0
 ldx ARGV
op1: lda LBUF,x
 cmp #$8D
 beq op3
 cmp #$AF
 bne op2
 lda LBUF+1,x
 cmp #$C6
 bne op2
 lda #1
 sta FIXF
op2: inx
 jmp op1
op3: jsr S_fsmount
 beq vok
 lda #<mvi
 ldx #>mvi
 jmp pm
vok: ldx #69
 lda #0
ci: sta CBM,x
 dex
 bpl ci
 lda #$FF
 sta CBM
 sta CBM+1
 sta CBM+34
 sta CBM+35
 lda #<S_DIRB
 sta EL
 lda #>S_DIRB
 sta EH
 lda #0
 sta KI
 sta FI
el: jsr rest
 ldy #0
 lda (S_ENTL),y
 bne ent
 jmp nextent
ent: inc NF
 lda #0
 sta DUPF
 ldy #19
nc: lda (S_ENTL),y
 cmp #$A0
 bcc badname
 dey
 bpl nc
 jmp nameok
badname: inc CBAD
 jsr pname
 lda #<mbn
 ldx #>mbn
 jsr pm
nameok: jsr rest
 ldy #22
 lda (S_ENTL),y
 sta S_SLO
 iny
 lda (S_ENTL),y
 sta S_SHI
 ldy #24
 lda (S_ENTL),y
 sta S_NSEC
 ldy #26
 lda (S_ENTL),y
 sta LL
 iny
 lda (S_ENTL),y
 sta LH
 lda LH
 ldx LL
 beq e1
 clc
 adc #1
e1: cmp S_NSEC
 beq sizeok
 inc CBAD
 jsr pname
 lda #<mtam
 ldx #>mtam
 jsr pm
sizeok: lda S_SLO
 sta S_TNL
 lda S_SHI
 sta S_TNH
 lda S_NSEC
 bne sz1
 jmp sumb
sz1: sta REMC
; marca cada setor do arquivo seguindo a cadeia (disco antigo: setores seguidos; novo: tabela de alocacao)
mk: lda S_TNH
 cmp #2
 bcc mk0
 bne outrange
 lda S_TNL
 cmp #$30
 bcc mk0
outrange: inc CBAD
 jsr pname
 lda #<mfora
 ldx #>mfora
 jsr pm
 jmp sumb
mk0: jsr bpos
 sta MSK
 and CBM,x
 bne dup
 lda MSK
 ora CBM,x
 sta CBM,x
 jmp nxt
dup: lda DUPF
 bne nxt
 lda #1
 sta DUPF
 inc OVLN
 jsr pname
 lda #<mdup
 ldx #>mdup
 jsr pm
nxt: dec REMC
 beq mkf
 jsr cnx
 bcc mk
brk: inc CBAD
 jsr pname
 lda #<mcad
 ldx #>mcad
 jsr pm
 jmp sumb
; disco novo: o ultimo setor tem de marcar fim de arquivo ($FFF)
mkf: lda S_TFMT
 cmp #$D4
 bne mkx
 jsr S_tget
 bne brk
 lda S_TVH
 cmp #$0F
 bne brk
 lda S_TVL
 cmp #$FF
 bne brk
mkx:
sumb: clc
 lda NB0
 adc LL
 sta NB0
 lda NB1
 adc LH
 sta NB1
 lda NB2
 adc #0
 sta NB2
nextent: lda EL
 clc
 adc #32
 sta EL
 bcc ne1
 inc EH
ne1: inc KI
 lda KI
 cmp #64
 beq nd
 jmp el
nd: lda FI
 cmp #64
 bcc nd0
 jmp cmpb
nd0: lsr a
 lsr a
 lsr a
 clc
 adc #>S_DIRB
 sta S_CMPL+1
 lda FI
 and #7
 asl a
 asl a
 asl a
 asl a
 asl a
 sta S_CMPL
 inc FI
 ldy #0
 lda (S_CMPL),y
 beq nd
 ldy #20
 lda (S_CMPL),y
 cmp #4
 bne nd
 ldy #19
nd2: lda (S_CMPL),y
 sta S_FNAME,y
 dey
 bpl nd2
 lda #$A0
 sta S_DPG
 jsr S_fload
 beq nd3
 inc CBAD
 lda #<mpi
 ldx #>mpi
 jsr pm
 jmp nd
nd3: lda #0
 sta EL
 sta KI
 lda #$A0
 sta EH
 jmp el
cmpb: jsr mkfbm
 ldx #0
cb1: stx PI
 lda FBM,x
 and CBM,x
 jsr pcf
 ldx PI
 lda FBM,x
 ora CBM,x
 eor #$FF
 jsr pcl
 ldx PI
 lda CBM,x
 jsr pcu
 ldx PI
 inx
 cpx #70
 bne cb1
 lda NF
 jsr pcount
 lda #<marq
 ldx #>marq
 jsr pm
 lda NB0
 sta S_V0
 lda NB1
 sta S_V1
 lda NB2
 sta S_V2
 jsr S_p24
 lda #<mbf
 ldx #>mbf
 jsr pm
 lda #$30
 sec
 sbc USEDC
 sta S_V1
 lda #2
 sbc USEDH
 sta S_V2
 lda #0
 sta S_V0
 jsr S_p24
 lda #<mbl
 ldx #>mbl
 jsr pm
 lda LOSTN
 ora LOSH
 beq r1
 lda LOSTN
 ldx LOSH
 jsr pcount16
 lda #<mlost
 ldx #>mlost
 jsr pm
r1: lda FRMN
 ora FRMH
 beq r2
 lda FRMN
 ldx FRMH
 jsr pcount16
 lda #<mfrm
 ldx #>mfrm
 jsr pm
r2: lda OVLN
 beq r3
 jsr pcount
 lda #<movl
 ldx #>movl
 jsr pm
r3: lda CBAD
 beq r4
 jsr pcount
 lda #<mbad
 ldx #>mbad
 jsr pm
r4: lda LOSTN
 ora LOSH
 ora FRMN
 ora FRMH
 ora OVLN
 ora CBAD
 bne r5
 lda #<mok
 ldx #>mok
 jmp pm
r5: lda LOSTN
 ora LOSH
 ora FRMN
 ora FRMH
 beq r7
 lda FIXF
 bne fix
 lda #<mdica
 ldx #>mdica
 jmp pm
; disco antigo: converte para a tabela (refeita pelos diretorios); so sem entrada invalida ou sobreposta
fix: lda S_TFMT
 cmp #$D4
 beq fxn
 lda OVLN
 ora CBAD
 beq fxa
 lda #<mscd
 ldx #>mscd
 jmp pm
fxa: jsr S_fsmount
 bne fxe
 jsr S_tcvt
 jmp fxe
; disco novo: setor em uso na tabela sem arquivo volta a ser livre
fxn: lda #0
 sta S_TNL
 sta S_TNH
fxl: jsr bpos
 sta MSK
 and CBM,x
 bne fxk
 lda MSK
 and FBM,x
 bne fxk
 lda #0
 sta S_TVL
 sta S_TVH
 jsr S_tset
 bne fxe
fxk: jsr tnnx
 bcc fxl
 jsr S_tflush
fxe: beq fx2
 lda #<mde
 ldx #>mde
 jmp pm
fx2: lda #<mfix
 ldx #>mfix
 jmp pm
r7: rts
pcount: sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jmp S_p24
pcount16: sta S_V0
 stx S_V1
 lda #0
 sta S_V2
 jmp S_p24
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
rest: lda EL
 sta S_ENTL
 lda EH
 sta S_ENTH
 rts
pname: ldy #0
pn1: sty IDXP
 jsr rest
 lda (S_ENTL),y
 cmp #$A0
 bcs pn2
 lda #$BF
pn2: cmp #$A0
 beq pn3
 jsr COUT
 ldy IDXP
 iny
 cpy #20
 bcc pn1
pn3: lda #$A0
 jmp COUT
IDXP = $03A9
MSK = $03AD
; mkfbm: FBM = mapa de bits dos setores livres (bit 1 = livre), lido do mapa antigo ou da tabela
mkfbm: ldx #69
 lda #0
mf0: sta FBM,x
 dex
 bpl mf0
 sta S_TNL
 sta S_TNH
mf1: jsr isfr
 bcc mf2
 jsr bpos
 ora FBM,x
 sta FBM,x
mf2: jsr tnnx
 bcc mf1
 rts
pcf: ldy #8
pf1: lsr a
 bcc pf2
 inc FRMN
 bne pf2
 inc FRMH
pf2: dey
 bne pf1
 rts
pcl: ldy #8
pl1: lsr a
 bcc pl2
 inc LOSTN
 bne pl2
 inc LOSH
pl2: dey
 bne pl1
 rts
pcu: ldy #8
pu1: lsr a
 bcc pu2
 inc USEDC
 bne pu2
 inc USEDH
pu2: dey
 bne pu1
 rts
mpi: .asc "PASTA ILEGIVEL"
 .byte $8D,0
mvi: .asc "VOLUME INVALIDO OU ILEGIVEL"
 .byte $8D,0
mbn: .asc "NOME INVALIDO"
 .byte $8D,0
mtam: .asc "TAMANHO DIFERENTE DOS SETORES"
 .byte $8D,0
mfora: .asc "FORA DO DISCO"
 .byte $8D,0
mdup: .asc "SETOR USADO POR OUTRO ARQUIVO OU PELO SISTEMA"
 .byte $8D,0
marq: .asc " ARQUIVOS, "
 .byte 0
mbf: .asc " BYTES EM ARQUIVOS"
 .byte $8D,0
mbl: .asc " BYTES LIVRES"
 .byte $8D,0
mlost: .asc " SETORES PERDIDOS (EM USO, SEM ARQUIVO)"
 .byte $8D,0
mfrm: .asc " SETORES DE ARQUIVO MARCADOS COMO LIVRES"
 .byte $8D,0
movl: .asc " ARQUIVOS COM SETOR SOBREPOSTO"
 .byte $8D,0
mbad: .asc " ENTRADAS INVALIDAS"
 .byte $8D,0
mok: .asc "NENHUM ERRO ENCONTRADO"
 .byte $8D,0
mcad: .asc "CADEIA DE SETORES QUEBRADA"
 .byte $8D,0
mscd: .asc "USE SCANDISK PARA CORRIGIR"
 .byte $8D,0
mdica: .asc "USE CHKDSK /F PARA CORRIGIR O MAPA DE LIVRES"
 .byte $8D,0
mfix: .asc "MAPA DE LIVRES CORRIGIDO"
 .byte $8D,0
mde: .asc "ERRO DE DISCO AO GRAVAR"
 .byte $8D,0
