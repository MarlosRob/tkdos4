; TKDOS4.SYS - interpretador de comandos (marco 2). Carregado em $8000 pelo estagio 2.
LBUF = $0200
LN = $0360
TOK = $0361
JL = $0362
JH = $0363
ARG = $0364
N1 = $0365
N2 = $0379
BPL = $038D
BPH = $038E
BEL = $038F
BEH = $0390
BATON = $0391
TMPC = $0392
IDX = $0393
RDKEY = $FD35
WAITREL = $F01B
COUT = $FDED
.org $8000
 jmp sstart
 jmp rdline
CLK = $8006
PBUF = $8D00
CPB = $8D40
BNAME = $8D80
CBN = $8D94
CBP = $8DA8
CDEP = $8DAA
CPEND = $8DAB
 .byte 0,0,0,1,1,0,0,0,0,0
sstart: cld
 lda $7E00
 cmp #$4A
 beq jwa
 lda $7F00
 cmp #$4A
 bne jwb
jwa: lda #<mjw
 sta S_D2L
 lda #>mjw
 sta S_D2H
 jsr S_prt
jwb: lda #0
 sta BATON
 sta CDEP
 sta CPEND
 sta ARG
 lda #$8D
 sta LBUF
 sta PBUF
; FORMAT pedido pelo BASIC (BASICDOS.SYS deixa "TKBF" e a linha em $C200 da RAM de 16K)
 lda $C05B
 ldx #3
fs1: lda $C200,x
 cmp fsig,x
 bne nfb
 dex
 bpl fs1
 lda #$D2
 sta $C203
 ldx #19
fb1: lda $C204,x
 sta LBUF,x
 lda $C218,x
 sta S_FNAME,x
 dex
 bpl fb1
 lda $C05A
 lda #1
 jsr S_fchdir
 jsr dispatch
 jmp cexit
nfb: lda $C05A
 lda #<aut
 sta S_D2L
 lda #>aut
 sta S_D2H
 jsr S_cpname
 jsr S_ffind
 bcs main
 jsr un1
main: lda BATON
 beq kb
 jsr batline
 bcc bm1
 jsr cret
 jmp main
bm1: jsr dispatch
 jmp main
kb: lda S_DRV
 clc
 adc #$C1
 jsr COUT
 lda S_CWL
 ora S_CWH
 beq kbp
 lda #$AF
 jsr COUT
 ldy #0
kbn: lda S_CWN,y
 cmp #$A0
 beq kbp
 jsr COUT
 iny
 cpy #20
 bne kbn
kbp: lda #$BE
 jsr COUT
 jsr rdline
 jsr dispatch
 jmp main
rdline: lda #0
 sta LN
rl1: lda #$DF
 jsr COUT
 lda #$88
 jsr COUT
 jsr getkey
 pha
 lda #$A0
 jsr COUT
 lda #$88
 jsr COUT
 pla
 cmp #$8D
 beq rld
 cmp #$88
 beq rlb
 cmp #$E1
 bcc rl2
 cmp #$FB
 bcs rl2
 and #$DF
; barra invertida (teclado de PC/emulador) vale como barra normal
rl2: cmp #$DC
 bne rl2a
 lda #$AF
rl2a: cmp #$A0
 bcc rl1
 ldx LN
 cpx #60
 bcs rl1
 sta LBUF,x
 inc LN
 jsr COUT
 jmp rl1
rlb: lda LN
 beq rl1
 dec LN
 lda #$88
 jsr COUT
 lda #$A0
 jsr COUT
 lda #$88
 jsr COUT
 jmp rl1
rld: ldx LN
 lda #$8D
 sta LBUF,x
 jsr COUT
 rts
dispatch: lda S_DRV
 sta SDRV
 jsr dispatch0
 jsr rdrv
rest: lda S_CWL
 cmp S_DESL
 bne rs1
 lda S_CWH
 cmp S_DESH
 beq rsx
rs1: lda S_DESL
 ora S_DESH
 beq rs2
 ldy #19
rs3: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl rs3
 lda #1
 jsr S_fchdir
 beq rsx
rs2: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
rsx: rts
toroot: lda S_CWL
 ora S_CWH
 beq tr9
 lda #0
 jsr S_fchdir
tr9: rts
dispatch0: lda #0
 sta CPEND
 ldy #0
dsk: lda LBUF,y
 cmp #$C0
 beq dsk2
 cmp #$A0
 bne dp1
dsk2: iny
 jmp dsk
dp1: cmp #$8D
 bne dp2
 rts
dp2: cmp #$BA
 bne dp3
 rts
dp3: cmp #$C1
 beq dd0
 cmp #$C2
 bne dd9
dd0: sta TMPC
 lda LBUF+1,y
 cmp #$BA
 bne dd9
 lda LBUF+2,y
 cmp #$A0
 beq dd1
 cmp #$8D
 bne dd9
dd1: lda #0
 sta S_DESL
 sta S_DESH
 lda TMPC
 sec
 sbc #$C1
 jsr S_chdrv
 beq dd2
 pha
 lda #0
 jsr S_chdrv
 pla
 cmp #$11
 bne dd3
 lda #<mnd
 ldx #>mnd
 jmp pm
dd3: lda #<mdv
 ldx #>mdv
 jmp pm
dd2: lda S_DRV
 sta SDRV
 rts
; volta ao drive em que o comando comecou (se getname trocou)
rdrv: lda S_DRV
 cmp SDRV
 beq rdx
 lda SDRV
 jsr S_chdrv
rdx: rts
SDRV: .byte 0
dd9: sty TOK
 lda #<ctab
 sta S_ENTL
 lda #>ctab
 sta S_ENTH
tl: ldy #0
 lda (S_ENTL),y
 beq unk
 ldx TOK
tc: lda (S_ENTL),y
 beq tend
 cmp LBUF,x
 bne tnext
 iny
 inx
 jmp tc
; verbo termina em espaco, ENTER ou sinal (CD.. CD/ DIR/W)
tend: lda LBUF,x
 cmp #$B0
 bcc tgo
tnext: lda (S_ENTL),y
 beq tn2
 iny
 jmp tnext
tn2: iny
 iny
 iny
 tya
 clc
 adc S_ENTL
 sta S_ENTL
 bcc tl
 inc S_ENTH
 jmp tl
tgo: stx ARG
 iny
 lda (S_ENTL),y
 sta JL
 iny
 lda (S_ENTL),y
 sta JH
 jmp (JL)
unk: lda TOK
 sta ARG
 jsr getname
 jsr f2n1
 lda #0
 sta S_PIX
uk1: jsr S_fpent
 bmi ukx
 bne uk1
 jsr try3
 bcs uk1
 jmp un1
ukx: lda #<minv
 ldx #>minv
 jmp pm
try3: jsr n12f
 jsr S_ffind
 bcc t3r
 jsr n12f
 ldx #0
 jsr addext
 jsr S_ffind
 bcc t3r
 jsr n12f
 ldx #3
 jsr addext
 jmp S_ffind
t3r: rts
un1: ldy #20
 lda (S_ENTL),y
 cmp #3
 bne un1b
 jmp bst
un1b: cmp #2
 beq un2
 lda #<mnp
 ldx #>mnp
 jmp pm
un2: ldy #30
 lda (S_ENTL),y
 cmp #$90
 bcc un3
 ldy #24
 clc
 adc (S_ENTL),y
 cmp #$C1
 bcc un4
un3: lda #<mea
 ldx #>mea
 jmp pm
un4: ldy #29
 lda (S_ENTL),y
 sta JL
 iny
 lda (S_ENTL),y
 sta JH
 sta S_DPG
 jsr S_fload
 beq un5
 jmp diskerr
un5: jsr rest
 jmp (JL)
addext: ldy #0
ad1: lda S_FNAME,y
 cmp #$A0
 beq ad2
 iny
 cpy #20
 bcc ad1
 rts
ad2: cpy #16
 bcs ad3
 lda #$AE
 sta S_FNAME,y
 lda extt,x
 sta S_FNAME+1,y
 lda extt+1,x
 sta S_FNAME+2,y
 lda extt+2,x
 sta S_FNAME+3,y
ad3: rts
extt: .asc "COMBAT"
; ---- lote
bst: ldy #19
bnm: lda (S_ENTL),y
 sta BNAME,y
 dey
 bpl bnm
 ldx ARG
 ldy #0
bpa: lda LBUF,x
 sta PBUF,y
 cmp #$8D
 beq bpb
 inx
 iny
 cpy #62
 bcc bpa
 lda #$8D
 sta PBUF,y
bpb: lda CPEND
 sta CDEP
 lda #0
 sta CPEND
bload: ldy #24
 lda (S_ENTL),y
 cmp #3
 bcc bs1
 lda #0
 sta CDEP
 lda #<mbg
 ldx #>mbg
 jmp pm
bs1: ldy #26
 lda (S_ENTL),y
 sta BEL
 iny
 lda (S_ENTL),y
 clc
 adc #$8E
 sta BEH
 lda #$8E
 sta S_DPG
 jsr S_fload
 beq bs2
 jmp diskerr
bs2: lda #0
 sta BPL
 lda #$8E
 sta BPH
 lda BATON
 and #$80
 ora #1
 sta BATON
 rts
bend: lda S_CMPH
 cmp BEH
 bcc bnot
 bne byes
 lda S_CMPL
 cmp BEL
 bcc bnot
byes: sec
 rts
bnot: clc
 rts
binc: inc S_CMPL
 bne bi1
 inc S_CMPH
bi1: rts
skipline: jsr bend
 bcs skr
 ldy #0
 lda (S_CMPL),y
 and #$7F
 sta TMPC
 jsr binc
 lda TMPC
 cmp #$0D
 beq skr
 cmp #$0A
 bne skipline
skr: rts
batline: lda BPL
 sta S_CMPL
 lda BPH
 sta S_CMPH
 lda #0
 sta LN
bl0: jsr bend
 bcc bl0a
 jmp blend
bl0a: ldy #0
 lda (S_CMPL),y
 and #$7F
 cmp #$0A
 bne bl2
 jsr binc
 jmp bl0
bl2: jsr bend
 bcs bl4
 ldy #0
 lda (S_CMPL),y
 and #$7F
 sta TMPC
 jsr binc
 lda TMPC
 cmp #$0D
 beq bl4
 cmp #$0A
 beq bl4
 cmp #$25
 bne bl6
 ldy #0
 lda (S_CMPL),y
 and #$7F
 sec
 sbc #$30
 cmp #10
 bcs bl6
 pha
 jsr binc
 pla
 jsr subst
 jmp bl2
bl6: lda TMPC
 cmp #$20
 bcc bl2
 cmp #$61
 bcc bl5
 cmp #$7B
 bcs bl5
 and #$5F
bl5: ora #$80
 ldx LN
 cpx #60
 bcs bl2
 sta LBUF,x
 inc LN
 jmp bl2
bl4: ldx LN
 lda #$8D
 sta LBUF,x
 lda S_CMPL
 sta BPL
 lda S_CMPH
 sta BPH
 lda BATON
 bmi be3
 lda LBUF
 cmp #$C0
 beq be3
 lda #<mprm
 sta S_D2L
 lda #>mprm
 sta S_D2H
 jsr S_prt
 lda #0
 sta IDX
be1: ldx IDX
 lda LBUF,x
 pha
 jsr COUT
 pla
 inc IDX
 cmp #$8D
 bne be1
be3: clc
 rts
blend: sec
 rts
up: cmp #$61
 bcc upr
 cmp #$7B
 bcs upr
 and #$5F
upr: rts
crem: rts
cpause: lda #<mpa
 ldx #>mpa
 jsr pm
 jsr getkey
 lda #$8D
 jmp COUT
cecho: ldx ARG
 lda LBUF,x
 cmp #$A0
 bne ec1
 inx
ec1: stx IDX
 lda LBUF,x
 cmp #$CF
 bne ec2
 lda LBUF+1,x
 cmp #$C6
 bne ecn
 lda LBUF+2,x
 cmp #$C6
 bne ec2
 lda LBUF+3,x
 cmp #$8D
 bne ec2
 lda BATON
 beq ecr
 ora #$80
 sta BATON
ecr: rts
ecn: cmp #$CE
 bne ec2
 lda LBUF+2,x
 cmp #$8D
 bne ec2
 lda BATON
 beq ecr
 and #$7F
 sta BATON
 rts
ec2: ldx IDX
 lda LBUF,x
 pha
 jsr COUT
 pla
 inc IDX
 cmp #$8D
 bne ec2
 rts
cgoto: jsr getname
 bcc gt1
 jmp missing
gt1: lda #0
 sta S_CMPL
 lda #$8E
 sta S_CMPH
gl0: jsr bend
 bcc gl1
 jmp gnf
gl1: ldy #0
 lda (S_CMPL),y
 and #$7F
 cmp #$3A
 bne gnx
 ldy #1
 ldx #0
gc: lda S_FNAME,x
 and #$7F
 cmp #$20
 beq gend
 sta TMPC
 lda (S_CMPL),y
 and #$7F
 jsr up
 cmp TMPC
 bne gnx
 iny
 inx
 cpx #20
 bcc gc
gend: lda (S_CMPL),y
 and #$7F
 cmp #$0D
 beq gfound
 cmp #$0A
 beq gfound
 cmp #$20
 beq gfound
gnx: jsr skipline
 jmp gl0
gfound: jsr skipline
 lda S_CMPL
 sta BPL
 lda S_CMPH
 sta BPH
 rts
gnf: lda #0
 sta BATON
 lda #<mrot
 ldx #>mrot
 jmp pmn
cif: jsr getname
 bcc if0
 jmp missing
if0: ldy #4
ifc: lda S_FNAME,y
 cmp existw,y
 bne ifbad
 dey
 bpl ifc
 lda S_FNAME+5
 cmp #$A0
 bne ifbad
 jsr getname
 bcc if1
 jmp missing
if1: jsr S_ffind
 bcs ifno
 ldx ARG
ifs: lda LBUF,x
 cmp #$A0
 bne ifd
 inx
 jmp ifs
ifd: ldy #0
ifm: lda LBUF,x
 sta LBUF,y
 inx
 iny
 cmp #$8D
 bne ifm
 jsr rdrv
 jmp dispatch
ifno: rts
ifbad: lda #<msin
 ldx #>msin
 jmp pm
existw: .asc "EXIST"
aut: .asc "AUTOEXEC.BAT        "
mbg: .asc "LOTE GRANDE DEMAIS"
 .byte $8D,0
mrot: .asc "ROTULO"
 .byte 0
mpa: .asc "PRESSIONE UMA TECLA..."
 .byte 0
msin: .asc "SINTAXE INVALIDA"
 .byte $8D,0
mnp: .asc "NAO E UM PROGRAMA"
 .byte $8D,0
mea: .asc "ENDERECO DE CARGA INVALIDO"
 .byte $8D,0
cdir: ldx ARG
cd1: lda LBUF,x
 cmp #$A0
 bne cd2
 inx
 bne cd1
cd2: lda #1
 sta $03EF
 jmp cwild
hasw: ldx ARG
hw1: lda LBUF,x
 cmp #$8D
 beq hw9
 cmp #$AA
 beq hw8
 cmp #$BF
 beq hw8
 inx
 bne hw1
hw9: clc
 rts
hw8: sec
 rts
cwild: jsr toroot
 lda #<wnm
 sta S_D2L
 lda #>wnm
 sta S_D2H
 jsr S_cpname
 jsr S_ffind
 bcs cwn
 jmp un1
cmd: lda #3
 bne cvb
crd: lda #4
 bne cvb
ccd: lda #5
 bne cvb
cpath: lda #6
cvb: sta $03EF
 jmp cwild
cwn: lda #<mwn
 ldx #>mwn
 jmp pmn
wnm: .asc "WILD.COM            "
mwn: .asc "WILD.COM"
 .byte 0
cver: lda #<mver
 sta S_D2L
 lda #>mver
 sta S_D2H
 jmp S_prt
xcn: .asc "XCOPY.COM           "
mxn: .asc "XCOPY.COM"
 .byte 0
mdv: .asc "DISCO ILEGIVEL NESTE DRIVE"
 .byte $8D,0
mnd: .asc "DRIVE SEM DISCO OU NAO EXISTE"
 .byte $8D,0
mprm: .asc "A>"
 .byte 0
minv: .asc "COMANDO INVALIDO"
 .byte $8D,0
mver: .asc "TK-DOS 4 V0.5"
 .byte $8D,0
subst: tax
 beq su9
 ldy #0
su1: lda PBUF,y
 cmp #$A0
 bne su2
 iny
 bne su1
su2: cmp #$8D
 beq su9
 dex
 beq su5
su3: lda PBUF,y
 cmp #$A0
 beq su1
 cmp #$8D
 beq su9
 iny
 bne su3
su5: lda PBUF,y
 cmp #$A0
 beq su9
 cmp #$8D
 beq su9
 ldx LN
 cpx #60
 bcs su9
 sta LBUF,x
 inc LN
 iny
 bne su5
su9: rts
cshift: ldy #0
sh1: lda PBUF,y
 cmp #$A0
 bne sh2
 iny
 bne sh1
sh2: cmp #$8D
 beq sh9
sh3: lda PBUF,y
 cmp #$8D
 beq sh4
 cmp #$A0
 beq sh4
 iny
 bne sh3
sh4: ldx #0
sh5: lda PBUF,y
 sta PBUF,x
 cmp #$8D
 beq sh9
 iny
 inx
 bne sh5
sh9: rts
ccall: lda BATON
 beq cl1
 lda CDEP
 bne clerr
 ldy #19
cl2: lda BNAME,y
 sta CBN,y
 dey
 bpl cl2
 lda BPL
 sta CBP
 lda BPH
 sta CBP+1
 ldy #62
cl3: lda PBUF,y
 sta CPB,y
 dey
 bpl cl3
 lda #1
 sta CPEND
cl1: lda ARG
 sta TOK
 jmp unk
clerr: lda #<mcf
 ldx #>mcf
 jmp pm
cret: lda CDEP
 bne cr1
 lda #0
 sta BATON
 rts
cr1: lda #0
 sta CDEP
 ldy #19
cr2: lda CBN,y
 sta S_FNAME,y
 sta BNAME,y
 dey
 bpl cr2
 jsr S_ffind
 bcs cr8
 ldy #62
cr3: lda CPB,y
 sta PBUF,y
 dey
 bpl cr3
 jsr bload
 lda CBP
 sta BPL
 lda CBP+1
 sta BPH
 rts
cr8: lda #0
 sta BATON
 lda #<mcr
 ldx #>mcr
 jmp pm
cexit: lda #0
 jsr S_drvsel
 jsr S_fsmount
 bne cxo
 lda #<bdn
 sta S_D2L
 lda #>bdn
 sta S_D2H
 jsr S_cpname
 lda #$A0
 sta S_DPG
 jsr S_fload
 bne cxo
 jmp $A000
cxo: ldx #7
cx1: lda stub,x
 sta $03D0,x
 dex
 bpl cx1
 lda #$4C
 sta $03F5
 lda #$D0
 sta $03F6
 lda #3
 sta $03F7
 jmp ($03F2)
bdn: .asc "BASICDOS.SYS        "
fsig: .byte $D4,$CB,$C2,$C6
stub: lda #0
 sta $03F4
 jmp $FA62
mcf: .asc "CALL MUITO FUNDO"
 .byte $8D,0
mcr: .asc "LOTE CHAMADOR NAO ACHADO"
 .byte $8D,0
ctab: .asc "DIR"
 .byte 0
 .word cdir
 .asc "VER"
 .byte 0
 .word cver
 .asc "TYPE"
 .byte 0
 .word ctype
 .asc "DELETE"
 .byte 0
 .word cdel
 .asc "DEL"
 .byte 0
 .word cdel
 .asc "MD"
 .byte 0
 .word cmd
 .asc "RD"
 .byte 0
 .word crd
 .asc "CD"
 .byte 0
 .word ccd
 .asc "PATH"
 .byte 0
 .word cpath
 .asc "CATALOG"
 .byte 0
 .word cdir
 .asc "RENAME"
 .byte 0
 .word cren
 .asc "HOME"
 .byte 0
 .word chome
 .asc "REN"
 .byte 0
 .word cren
 .asc "COPY"
 .byte 0
 .word ccopy
 .asc "MOVE"
 .byte 0
 .word cmove
 .asc "REM"
 .byte 0
 .word crem
 .asc "ECHO"
 .byte 0
 .word cecho
 .asc "PAUSE"
 .byte 0
 .word cpause
 .asc "GOTO"
 .byte 0
 .word cgoto
 .asc "IF"
 .byte 0
 .word cif
 .asc "CLS"
 .byte 0
 .word chome
 .asc "EXIT"
 .byte 0
 .word cexit
 .asc "SHIFT"
 .byte 0
 .word cshift
 .asc "CALL"
 .byte 0
 .word ccall
 .byte 0
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
; escreve o inicio (A/X) e depois " NAO ENCONTRADO"
pmn: jsr pm
 lda #<mnen
 ldx #>mnen
 jmp pm
mnen: .asc " NAO ENCONTRADO"
 .byte $8D,0
nofile: lda #<mnf
 ldx #>mnf
 jmp pmn
big: lda #<mbig
 ldx #>mbig
 jmp pm
diskerr: pha
 lda #<mde
 ldx #>mde
 jsr pm
 pla
 jsr S_pnum
 lda #$8D
 jmp COUT
getname: ldx ARG
gn1: lda LBUF,x
 cmp #$A0
 bne gn2
 inx
 jmp gn1
gn2: cmp #$8D
 bne gn3
 stx ARG
 sec
 rts
gn3: lda LBUF+1,x
 cmp #$BA
 bne gn4
; "X:" antes do nome: se for outro drive, troca para ele so durante este comando (dispatch volta ao drive de antes)
 lda LBUF,x
 sec
 sbc #$C1
 cmp S_DRV
 beq gn3a
 tay
 txa
 pha
 tya
 jsr S_chdrv
 pla
 tax
gn3a: inx
 inx
gn4: ldy #0
gn5: lda LBUF,x
 cmp #$A0
 beq gn6
 cmp #$8D
 beq gn6
 cpy #20
 bcs gn7
 sta S_FNAME,y
 iny
gn7: inx
 jmp gn5
gn6: stx ARG
 lda #$A0
gn8: cpy #20
 bcs gn9
 sta S_FNAME,y
 iny
 jmp gn8
gn9: clc
 rts
f2n1: ldy #19
f21: lda S_FNAME,y
 sta N1,y
 dey
 bpl f21
 rts
f2n2: ldy #19
f22: lda S_FNAME,y
 sta N2,y
 dey
 bpl f22
 rts
n12f: ldy #19
n11: lda N1,y
 sta S_FNAME,y
 dey
 bpl n11
 rts
n22f: ldy #19
n21: lda N2,y
 sta S_FNAME,y
 dey
 bpl n21
 rts
missing: lda #<mnom
 ldx #>mnom
 jmp pm
exists: lda #<mex
 ldx #>mex
 jmp pm
ctype: jsr getname
 bcc ty1
 jmp missing
ty1: jsr npath
 beq ty1a
 jmp nofile
ty1a: jsr S_ffind
 bcc ty2
 jmp nofile
ty2: ldy #24
 lda (S_ENTL),y
 cmp #49
 bcc ty3
 jmp big
ty3: ldy #26
 lda (S_ENTL),y
 sta S_CN0
 iny
 lda (S_ENTL),y
 sta S_CN1
 lda #$90
 sta S_DPG
 jsr S_fload
 beq ty4
 jmp diskerr
ty4: lda #0
 sta S_CMPL
 lda #$90
 sta S_CMPH
tyl: lda S_CN0
 ora S_CN1
 beq tyd
 ldy #0
 lda (S_CMPL),y
 and #$7F
 cmp #$0D
 bne ty5
 lda #$8D
 jmp tyo
ty5: cmp #$20
 bcc tyn
 ora #$80
tyo: jsr COUT
tyn: inc S_CMPL
 bne ty6
 inc S_CMPH
ty6: lda S_CN0
 bne ty7
 dec S_CN1
ty7: dec S_CN0
 jmp tyl
tyd: rts
cdel: jsr hasw
 bcc cdl0
 lda #2
 sta $03EF
 jmp cwild
cdl0: jsr getname
 bcc dl1
 jmp missing
dl1: jsr npath
 beq dl1a
 jmp nofile
dl1a: jsr S_fdel
 beq dl2
 cmp #$88
 bne dl3
 jmp nofile
dl3: jmp diskerr
dl2: rts
cren: jsr hasw
 bcc crn0
 lda #7
 sta $03EF
 jmp cwild
crn0: jsr getname
 bcc rn1
 jmp missing
rn1: jsr npath
 beq rn1a
 jmp nofile
rn1a: jsr f2n1
; novo nome sem drive e sem pasta, como no MS-DOS
 lda S_DRV
 pha
 jsr getname
 pla
 bcc rn2
 jmp missing
rn2: cmp S_DRV
 bne rnb
 ldy #19
rnq: lda S_FNAME,y
 cmp #$AF
 beq rnb
 dey
 bpl rnq
 jsr f2n2
 jsr S_ffind
 bcs rn3
 jmp exists
rn3: jsr n12f
 jsr S_ffind
 bcc rn4
 jmp nofile
rn4: ldy #19
rn5: lda N2,y
 sta (S_ENTL),y
 dey
 bpl rn5
 lda S_ENTH
 jsr S_flushpg
 beq rn6
 jmp diskerr
rn6: rts
rnb: jmp ifbad
cmove: lda #1
 bne cmv2
; npath: como S_fpath, aceitando "/PASTA/NOME" (barra no inicio = raiz)
npath: lda S_FNAME
 cmp #$AF
 bne npx
 ldx #1
np1: lda S_FNAME,x
 cmp #$AF
 beq np2
 inx
 cpx #20
 bne np1
 beq npx
np2: ldx #0
np3: lda S_FNAME+1,x
 sta S_FNAME,x
 inx
 cpx #19
 bne np3
 lda #$A0
 sta S_FNAME+19
npx: jmp S_fpath
; todo COPY vai ao XCOPY.COM (pasta, drive, curinga, nome de pasta no destino)
ccopy: lda #0
cmv2: sta $03EF
cxx: jsr toroot
 lda #<xcn
 sta S_D2L
 lda #>xcn
 sta S_D2H
 jsr S_cpname
 jsr S_ffind
 bcs cxn
 jmp un1
cxn: lda #<mxn
 ldx #>mxn
 jmp pmn
mnf: .asc "ARQUIVO"
 .byte 0
mbig: .asc "ARQUIVO GRANDE DEMAIS"
 .byte $8D,0
mde: .asc "ERRO DE DISCO "
 .byte 0
mnom: .asc "FALTA O NOME"
 .byte $8D,0
mex: .asc "O ARQUIVO JA EXISTE"
 .byte $8D,0
getkey: jsr WAITREL
gkp: jsr $F043
 bcs gkr
 jsr tick
 jmp gkp
gkr: rts
; relogio: conta passadas de espera de tecla; PL/PH = valor inicial do contador (65536-K passadas = 1 s)
PL = 1
PH = $FC
tick: inc CLK+6
 bne tkx
 inc CLK+7
 bne tkx
 lda #PL
 sta CLK+6
 lda #PH
 sta CLK+7
 inc CLK
 lda CLK
 cmp #60
 bcc tkx
 lda #0
 sta CLK
 inc CLK+1
 lda CLK+1
 cmp #60
 bcc tkx
 lda #0
 sta CLK+1
 inc CLK+2
 lda CLK+2
 cmp #24
 bcc tkx
 lda #0
 sta CLK+2
 inc CLK+3
 ldx CLK+4
 lda dim-1,x
 cpx #2
 bne tkd
 ldy CLK+5
 pha
 tya
 and #3
 bne tkn
 pla
 lda #29
 pha
tkn: pla
tkd: cmp CLK+3
 bcs tkx
 lda #1
 sta CLK+3
 inc CLK+4
 lda CLK+4
 cmp #13
 bcc tkx
 lda #1
 sta CLK+4
 inc CLK+5
tkx: rts
dim: .byte 31,28,31,30,31,30,31,31,30,31,30,31
chome: jmp $FC58

mjw: .asc "AVISO: DEFRAG INTERROMPIDO. EXECUTE SCANDISK"
 .byte $8D,0
