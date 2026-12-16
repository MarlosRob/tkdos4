; WILD.COM - DIR [d:][padrao] [/W] [/P] [/S]  e  DEL [d:]padrao (curinga * e ?). Chamado pelo shell. Verbo em $03EF: 1=DIR 2=DEL
LBUF = $0200
ARG = $0364
COUT = $FDED
WAITREL = $F01B
SCAN = $F043
CUR = $03D2
NL = $03D4
TMPD = $03D5
TGT = $03D6
WIDE = $03D7
HASP = $03D8
EXPL = $03D9
TLEN = $03DA
TMPA = $03DB
BI = $03DC
NF = $03DD
COL = $03DE
WC = $03DF
PNX = $03E0
ND = $03E1
SKP = $03E2
TOTL = $03E3
TOTM = $03E4
TOTH = $03E5
PGF = $03E8
PLN = $03E9
VERB = $03EF
S_DIRB = $7600
LAB = $7410
.org $9000
 lda S_DRV
 sta CUR
 sta TGT
 lda #0
 sta WIDE
 sta HASP
 sta PGF
 sta PLN
 sta SUBF
 ldx ARG
 lda VERB
 cmp #6
 bne pv1
 jmp ppath
pv1: cmp #7
 bne pv2
 jmp rn7p
pv2: cmp #3
 bcc tk
 jmp pasta
tk: lda LBUF,x
 cmp #$A0
 bne tka
 inx
 jmp tk
tka: ldy #0
 lda LBUF+1,x
 cmp #$BA
 bne tkb
 iny
tkb: sty EXPL
 jsr pn
 bcc tkc
 jmp tkd
tkc: sta TMPA
 sty TLEN
 ldy EXPL
 beq tke
 lda TMPA
 sta TGT
tke: lda S_FNAME
 cmp #$AF
 bne tkf
 lda S_FNAME+1
 cmp #$D7
 bne tkf2
 lda S_FNAME+2
 cmp #$A0
 beq tkw
tkf2: lda S_FNAME
 cmp #$AF
 bne tkf3
 lda S_FNAME+1
 cmp #$D0
 bne tkf3
 lda S_FNAME+2
 cmp #$A0
 bne tkf3
 inc PGF
 jmp tkg
; /S: lista tambem cada pasta da raiz
tkf3: lda S_FNAME
 cmp #$AF
 bne tkf4
 lda S_FNAME+1
 cmp #$D3
 bne tkf4
 lda S_FNAME+2
 cmp #$A0
 bne tkf4
 inc SUBF
 jmp tkg
tkf4: jmp tkf
tkw: inc WIDE
 jmp tkg
tkf: lda TLEN
 beq tkg
 ldy #19
tkh: lda S_FNAME,y
 sta PAT,y
 dey
 bpl tkh
 inc HASP
tkg: ldx PNX
 jmp tk
tkd: lda HASP
 bne tkp
 lda #$AA
 sta PAT
 lda #$AE
 sta PAT+1
 lda #$AA
 sta PAT+2
tkp: jsr wnorm
 lda VERB
 cmp #2
 bne tq
 jsr wany
 bcs tq
 jmp usage
tq: lda TGT
 cmp CUR
 beq tr
 jsr S_chdrv
 beq tr
 lda #<mdv
 ldx #>mdv
 jsr pm
 jmp sair
tr: ldx #0
tp1: lda PAT,x
 cmp #$AF
 beq tp2
 inx
 cpx #20
 bne tp1
 jmp tp9
tp2: ldy #19
tp3: lda PAT,y
 sta S_FNAME,y
 dey
 bpl tp3
 jsr npath
 beq tp4
 jsr perr
 jmp sair
tp4: ldy #19
tp5: lda S_FNAME,y
 sta PAT,y
 dey
 bpl tp5
 lda PAT
 cmp #$A0
 bne tp6
 lda #$AA
 sta PAT
 lda #$AE
 sta PAT+1
 lda #$AA
 sta PAT+2
tp6: jsr wnorm
tp9: lda VERB
 cmp #7
 bne tp9b
 jmp cren7
tp9b: cmp #2
 bne tdir
 jmp cdel
tdir: jmp cdir
sair: lda CUR
 jsr S_chdrv
 rts
usage: lda #<mus
 ldx #>mus
 jmp pm
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
pnum: sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jmp S_p24
; ---- DIR
cdir: lda #<msgv
 ldx #>msgv
 jsr pm
 lda #<LAB
 ldx #>LAB
 jsr pm
 lda #<msgv2
 ldx #>msgv2
 jsr pm
 jsr cfree
 lda #0
 sta S_V0
 lda S_FREEL
 sta S_V1
 lda S_FREEH
 sta S_V2
 jsr S_p24
 lda #<msgl
 ldx #>msgl
 jsr pm
 tsx
 stx SSP
 lda #0
 sta INSUB
 jsr dlist
 lda SUBF
 beq dsx
 lda S_CWL
 ora S_CWH
 bne dsx
 inc INSUB
 lda #0
 sta SBI
ds1: lda SBI
 sta BI
 jsr eptr
 ldy #0
 lda (S_CMPL),y
 beq ds8
 ldy #20
 lda (S_CMPL),y
 cmp #4
 bne ds8
 ldy #19
ds2: lda (S_CMPL),y
 sta S_FNAME,y
 dey
 bpl ds2
 lda #$8D
 jsr COUT
 lda #$AF
 jsr COUT
 ldy #0
ds3: lda S_FNAME,y
 cmp #$A0
 beq ds4
 jsr COUT
 iny
 cpy #20
 bne ds3
ds4: lda #$8D
 jsr COUT
 lda #1
 jsr S_fchdir
 bne ds7
 jsr dlist
ds7: lda #0
 jsr S_fchdir
ds8: inc SBI
 lda SBI
 cmp #64
 bcc ds1
dsx: jmp sair
; CTRL-C no meio da lista (pode estar dentro de dlist)
sabt: ldx SSP
 txs
 jmp sair
SUBF: .byte 0
INSUB: .byte 0
SBI: .byte 0
SSP: .byte 0
; lista a pasta montada (raiz ou pasta) com PAT
dlist: lda #0
 sta NF
 sta BI
 sta COL
 sta TOTL
 sta TOTM
 sta TOTH
dl1: jsr eptr
 ldy #0
 lda (S_CMPL),y
 beq dlz
 jsr wmatch
 bcc dlz
 inc NF
 lda WIDE
 bne dw
 jsr dnam
 ldy #20
 lda (S_CMPL),y
 cmp #4
 bne dl3
 lda #<mpa
 ldx #>mpa
 jsr pm
 jmp dlp
dl3: ldy #26
 lda (S_CMPL),y
 sta S_V0
 iny
 lda (S_CMPL),y
 sta S_V1
 iny
 lda (S_CMPL),y
 sta S_V2
 jsr S_p24
 lda #<msgs
 ldx #>msgs
 jsr pm
 jmp dlp
dw: jsr wide1
dlz: jmp dl9
dlp: lda PGF
 beq dl9
 inc PLN
 lda PLN
 cmp #20
 bcc dl9
 lda #0
 sta PLN
 lda #<mpp
 ldx #>mpp
 jsr pm
 jsr WAITREL
dlk: jsr SCAN
 bcc dlk
 cmp #$83
 bne dlq
 jmp sabt
dlq: lda #$8D
 jsr COUT
dl9: inc BI
 lda BI
 cmp #64
 bcs dl8
 jmp dl1
dl8: lda WIDE
 beq df1
 lda COL
 beq df1
 lda #$8D
 jsr COUT
df1: lda NF
 bne df2
 lda INSUB
 bne df2
 lda #<mnf
 ldx #>mnf
 jmp pm
df2: lda NF
 jsr pnum
 lda #<mnq
 ldx #>mnq
 jmp pm
; dnam: nome em colunas como no MS-DOS: nome (16 colunas) e extensao (5 colunas), 21 no total como antes.
; nome com mais de 15 letras antes do ponto ou extensao com mais de 4: escreve os 20 caracteres como antes
dnam: ldy #19
dn1: lda (S_CMPL),y
 cmp #$A0
 bne dn2
 dey
 bpl dn1
dn2: sty NL
 iny
 sty TMPA
 ldy NL
dn3: lda (S_CMPL),y
 cmp #$AE
 beq dn3a
 dey
 bpl dn3
 bmi dn4
dn3a: sty TMPA
dn4: ldy TMPA
 cpy #16
 bcs dnold
 lda NL
 sec
 sbc TMPA
 bcc dnok
 cmp #5
 bcs dnold
dnok: ldy #0
dn5: cpy TMPA
 bcs dn6
 lda (S_CMPL),y
 jsr COUT
 iny
 bne dn5
dn6: lda #$A0
 jsr COUT
 iny
 cpy #16
 bcc dn6
 lda #0
 sta TLEN
 ldy TMPA
dn7: iny
 cpy NL
 beq dn7a
 bcs dn8
dn7a: lda (S_CMPL),y
 jsr COUT
 inc TLEN
 jmp dn7
dn8: lda #$A0
 jsr COUT
 inc TLEN
 lda TLEN
 cmp #5
 bcc dn8
 rts
dnold: ldy #0
do1: lda (S_CMPL),y
 jsr COUT
 iny
 cpy #20
 bne do1
 lda #$A0
 jmp COUT
; imprime o nome sem os brancos finais em celulas de 13 colunas (3 por linha)
wide1: ldy #0
w1a: cpy #20
 bcs w1b
 lda (S_CMPL),y
 cmp #$A0
 beq w1b
 iny
 jmp w1a
w1b: sty NL
 lda #0
 sta TMPA
 tya
w1c: cmp #13
 bcc w1d
 sec
 sbc #13
 inc TMPA
 jmp w1c
w1d: inc TMPA
 lda TMPA
 sta TLEN
 lda COL
 beq w1f
 lda TLEN
 clc
 adc COL
 cmp #4
 bcc w1f
 lda #$8D
 jsr COUT
 lda #0
 sta COL
w1f: ldy #0
w1g: cpy NL
 bcs w1h
 lda (S_CMPL),y
 jsr COUT
 iny
 jmp w1g
w1h: lda TLEN
 sta TMPA
 lda #0
 sta WC
w1i: lda WC
 clc
 adc #13
 sta WC
 dec TMPA
 bne w1i
w1j: cpy WC
 bcs w1k
 lda #$A0
 jsr COUT
 iny
 jmp w1j
w1k: lda COL
 clc
 adc TLEN
 sta COL
 cmp #3
 bcc w1l
 lda #$8D
 jsr COUT
 lda #0
 sta COL
w1l: rts
; ponteiro da entrada BI do diretorio em S_CMPL
eptr: lda BI
 lsr a
 lsr a
 lsr a
 clc
 adc #>S_DIRB
 sta S_CMPL+1
 lda BI
 and #7
 asl a
 asl a
 asl a
 asl a
 asl a
 sta S_CMPL
 rts
; ---- DEL
cdel: jsr wall
 bcc dd0
 lda #<mal
 ldx #>mal
 jsr pm
 jsr WAITREL
dk: jsr SCAN
 bcc dk
 pha
 lda #$8D
 jsr COUT
 pla
 cmp #$D3
 beq dd0
 lda #<mcn
 ldx #>mcn
 jsr pm
 jmp sair
dd0: lda #0
 sta BI
 sta ND
 sta SKP
dd1: jsr eptr
 ldy #0
 lda (S_CMPL),y
 beq dd9
 jsr wmatch
 bcc dd9
 ldy #20
 lda (S_CMPL),y
 cmp #4
 beq dd9
 jsr issys
 bcs dd2
 inc SKP
 jmp dd9
dd2: ldy #19
dd3: lda (S_CMPL),y
 sta S_FNAME,y
 dey
 bpl dd3
 jsr S_fdel
 beq dd4
 jsr S_pnum
 lda #<mde
 ldx #>mde
 jsr pm
 jmp sair
dd4: inc ND
dd9: inc BI
 lda BI
 cmp #64
 bcc dd1
 lda SKP
 beq de1
 lda #<msy
 ldx #>msy
 jsr pm
de1: lda ND
 bne de2
 lda SKP
 bne de3
 lda #<mnf
 ldx #>mnf
 jsr pm
de3: jmp sair
de2: jsr pnum
 lda #<mnd
 ldx #>mnd
 jsr pm
 jmp sair
; C=1 se a entrada em (S_CMPL) nao e o TKDOS4.SYS
issys: ldy #0
is1: lda (S_CMPL),y
 cmp sysn,y
 bne is2
 iny
 cpy #10
 bne is1
 clc
 rts
is2: sec
 rts
; ---- MD / RD / CD
PI = $03E6
PY = $03E7
; ---- PATH [pasta[;pasta...]] : sem argumento mostra; ate 3 pastas separadas por ; ou espaco
ppath: ldx ARG
qa0: lda LBUF,x
 cmp #$A0
 bne qa1
 inx
 bne qa0
qa1: cmp #$8D
 beq qshow
 lda #$A0
 ldy #59
qa2: sta S_PTHN,y
 dey
 bpl qa2
 lda #0
 sta PI
 sta PY
qa3: lda LBUF,x
 cmp #$8D
 beq qax
 cmp #$BB
 beq qa6
 cmp #$A0
 beq qa6
 ldy PY
 cpy #20
 bcs qa5
 pha
 tya
 clc
 adc PI
 tay
 pla
 sta S_PTHN,y
 inc PY
qa5: inx
 bne qa3
qa6: lda PY
 beq qa5
 lda #0
 sta PY
 lda PI
 clc
 adc #20
 sta PI
 cmp #60
 bcc qa5
qax: lda PY
 beq qae
 lda PI
 clc
 adc #20
 sta PI
qae: ldy PI
 cpy #60
 bcs qar
qa7: lda #0
 sta S_PTHN,y
 tya
 clc
 adc #20
 tay
 cmp #60
 bcc qa7
qar: rts
qshow: lda S_PTHN
 beq qnone
 lda #0
 sta PI
qsl: lda PI
 cmp #60
 bcs qsd
 tax
 lda S_PTHN,x
 beq qsd
 lda PI
 beq qs1
 lda #$BB
 jsr COUT
qs1: lda #0
 sta PY
qs2: lda PI
 clc
 adc PY
 tax
 lda S_PTHN,x
 cmp #$A0
 beq qs3
 jsr COUT
 inc PY
 lda PY
 cmp #20
 bne qs2
qs3: lda PI
 clc
 adc #20
 sta PI
 jmp qsl
qsd: lda #$8D
 jmp COUT
qnone: lda #<mnop
 ldx #>mnop
 jmp pm
mnop: .asc "SEM PATH"
 .byte $8D,0
pasta: jsr pn
 bcs pnone
; MD e RD com drive (MD B:NOVA): troca de drive, faz e volta ao drive atual
 sta TGT
 lda VERB
 cmp #5
 bcs pa0
 lda TGT
 cmp CUR
 beq pa0
 jsr S_chdrv
 beq pa3
 lda #<mdv
 ldx #>mdv
 jsr pm
 jmp sair
pa3: jsr pa0
 jmp sair
pa0: lda VERB
 cmp #3
 bne pa1
 jmp pmd
pa1: cmp #4
 bne pa2
 jmp prd
pa2: jmp pcd
pnone: lda VERB
 cmp #5
 beq pshow
 jmp usage
pshow: lda #$AF
 jsr COUT
 lda S_CWN
 cmp #$A0
 beq psh9
 ldy #0
psh1: lda S_CWN,y
 cmp #$A0
 beq psh9
 jsr COUT
 iny
 cpy #20
 bne psh1
psh9: lda #$8D
 jmp COUT
pcd: lda S_FNAME
 cmp #$AF
 bne pcd0
; "/" sozinho = raiz; "/NOME" = pasta NOME da raiz
 lda S_FNAME+1
 cmp #$A0
 beq pcr
 ldy #0
pcs: lda S_FNAME+1,y
 sta S_FNAME,y
 iny
 cpy #19
 bne pcs
 lda #$A0
 sta S_FNAME+19
 lda #0
 jsr S_fchdir
 jmp pc1
pcd0: cmp #$AE
 bne pc1
 lda S_FNAME+1
 cmp #$AE
 bne pc1
pcr: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
 rts
pc1: lda #1
 jsr S_fchdir
 beq pc2
 jmp perr
pc2: ldy #19
pc3: lda S_FNAME,y
 sta S_CWN,y
 dey
 bpl pc3
 lda S_CWL
 sta S_DESL
 lda S_CWH
 sta S_DESH
 rts
perr: cmp #$88
 bne pe1
 lda #<mpn
 ldx #>mpn
 jmp pm
pe1: cmp #$89
 bne pe2
 lda #<mnp2
 ldx #>mnp2
 jmp pm
pe2: jsr S_pnum
 lda #<mde
 ldx #>mde
 jmp pm
pmd: lda S_CWL
 ora S_CWH
 beq pm1
 lda #<mum
 ldx #>mum
 jmp pm
pm1: jsr S_ffind
 bcs pm2
 lda #<mja
 ldx #>mja
 jmp pm
pm2: lda #0
 sta S_CMPL
 ldx #$A0
 stx S_CMPH
 tay
 ldx #8
pm3: sta (S_CMPL),y
 iny
 bne pm3
 inc S_CMPH
 dex
 bne pm3
 lda #4
 sta S_FTYPE
 lda #0
 sta S_FLD0
 sta S_FLD1
 sta S_FLN0
 lda #8
 sta S_FLN1
 lda #$A0
 sta S_ESH
 jsr S_fcreate
 beq pm4
 cmp #$77
 bne pm5
 lda #<mfu
 ldx #>mfu
 jmp pm
pm5: jmp pe2
pm4: rts
prd: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
 jsr S_ffind
 bcc pr1
 lda #$88
 jmp perr
pr1: ldy #20
 lda (S_ENTL),y
 cmp #4
 beq pr2
 lda #$89
 jmp perr
pr2: lda #1
 jsr S_fchdir
 beq pr3
 jmp perr
pr3: lda #0
 sta BI
pr4: jsr eptr
 ldy #0
 lda (S_CMPL),y
 bne pr6
 inc BI
 lda BI
 cmp #64
 bcc pr4
 lda #0
 jsr S_fchdir
 jsr S_fdel
 beq pr5
 jmp pe2
pr5: rts
pr6: lda #0
 jsr S_fchdir
 lda #<mpv
 ldx #>mpv
 jmp pm
mpp: .asc "PRESSIONE UMA TECLA..."
 .byte 0
mpa: .asc " <PASTA>"
 .byte $8D,0
mpn: .asc "PASTA NAO ENCONTRADA"
 .byte $8D,0
mnp2: .asc "NAO E UMA PASTA"
 .byte $8D,0
mum: .asc "SO UM NIVEL DE PASTAS"
 .byte $8D,0
mja: .asc "JA EXISTE"
 .byte $8D,0
mfu: .asc "SEM ESPACO OU DIRETORIO CHEIO"
 .byte $8D,0
mpv: .asc "PASTA NAO ESTA VAZIA"
 .byte $8D,0
; ---- REN com curinga (verbo 7): REN [d:][PASTA/]PADRAO NOVOPADRAO, como no MS-DOS
; o novo padrao nao tem drive nem pasta; ? copia a letra do nome antigo, * copia o resto da parte (nome ou extensao)
rn7p: ldx ARG
 jsr pn
 bcs r7u
 sta TGT
 ldy #19
r71: lda S_FNAME,y
 sta NPAT,y
 dey
 bpl r71
 ldx PNX
r72: lda LBUF,x
 cmp #$A0
 bne r73
 inx
 bne r72
r73: lda LBUF+1,x
 cmp #$BA
 beq r7u
 jsr pn
 bcs r7u
 ldy #19
r74: lda S_FNAME,y
 cmp #$AF
 beq r7u
 sta PAT,y
 dey
 bpl r74
 jsr wnorm
 ldy #19
r75: lda PAT,y
 tax
 lda NPAT,y
 sta PAT,y
 txa
 sta NPAT,y
 dey
 bpl r75
 jmp tkp
r7u: jmp usage
cren7: lda #0
 sta BI
 sta ND
 sta SKP
 sta NDUP
r7a: jsr eptr
 ldy #0
 lda (S_CMPL),y
 beq r7n
 jsr wmatch
 bcc r7n
 ldy #20
 lda (S_CMPL),y
 cmp #4
 beq r7n
 jsr issys
 bcs r7b
 inc SKP
 jmp r7n
r7b: jsr wren
 jsr S_ffind
 bcs r7c
 inc NDUP
 jmp r7n
r7c: jsr eptr
 ldy #19
r7d: lda S_FNAME,y
 sta (S_CMPL),y
 dey
 bpl r7d
 lda S_CMPL+1
 jsr S_flushpg
 beq r7e
 jsr S_pnum
 lda #<mde
 ldx #>mde
 jsr pm
 jmp sair
r7e: inc ND
r7n: inc BI
 lda BI
 cmp #64
 bcc r7a
 lda SKP
 beq r7f
 lda #<msy
 ldx #>msy
 jsr pm
r7f: lda NDUP
 beq r7g
 jsr pnum
 lda #<mrj
 ldx #>mrj
 jsr pm
r7g: lda ND
 bne r7h
 lda SKP
 ora NDUP
 bne r7i
 lda #<mnf
 ldx #>mnf
 jsr pm
r7i: jmp sair
r7h: jsr pnum
 lda #<mrn
 ldx #>mrn
 jsr pm
 jmp sair
; wren: nome novo em S_FNAME a partir do antigo em (S_CMPL) e do padrao NPAT
wren: ldy #0
wr1: lda (S_CMPL),y
 cmp #$AE
 beq wr2
 cmp #$A0
 beq wr2
 iny
 cpy #20
 bcc wr1
wr2: sty OBE
 ldy #19
wr3: lda (S_CMPL),y
 cmp #$A0
 bne wr4
 dey
 bpl wr3
wr4: iny
 sty OEND
 lda #0
 sta OI
 tax
 tay
 lda OBE
 sta OLIM
 jsr wrp
 lda NPAT,x
 cmp #$AE
 bne wr9
 jsr wput
 inx
 ldy OBE
 cpy OEND
 bcs wr5
 iny
wr5: lda OEND
 sta OLIM
 jsr wrp
wr9: ldy OI
 lda #$A0
wra: cpy #20
 bcs wrb
 sta S_FNAME,y
 iny
 bne wra
wrb: rts
; wrp: uma parte do padrao (ate '.' ou fim); Y = posicao no nome antigo, OLIM = fim da parte antiga
wrp: cpx #20
 bcs wrq
 lda NPAT,x
 cmp #$AE
 beq wrq
 cmp #$A0
 beq wrq
 cmp #$AA
 bne wrs
wrt: cpy OLIM
 bcs wru
 lda (S_CMPL),y
 jsr wput
 iny
 bne wrt
wru: inx
 cpx #20
 bcs wrq
 lda NPAT,x
 cmp #$AE
 bne wru
wrq: rts
wrs: cmp #$BF
 bne wrv
 cpy OLIM
 bcs wrw
 lda (S_CMPL),y
wrv: jsr wput
wrw: inx
 iny
 jmp wrp
wput: sty OY
 ldy OI
 cpy #20
 bcs wp9
 sta S_FNAME,y
 inc OI
wp9: ldy OY
 rts
NPAT: .fill 20,$A0
NDUP: .byte 0
OBE: .byte 0
OEND: .byte 0
OLIM: .byte 0
OI: .byte 0
OY: .byte 0
mrn: .asc " ARQUIVO(S) RENOMEADO(S)"
 .byte $8D,0
mrj: .asc " NAO RENOMEADO(S): NOME JA EXISTE"
 .byte $8D,0
sysn: .asc "TKDOS4.SYS"
PAT: .fill 20,$A0
PSX: .byte 0
msgv: .asc "VOLUME "
 .byte 0
msgv2: .asc " - "
 .byte 0
msgl: .asc " BYTES LIVRES"
 .byte $8D,0
msgs: .asc " BYTES"
 .byte $8D,0
mnf: .asc "ARQUIVO NAO ENCONTRADO"
 .byte $8D,0
mnq: .asc " ARQUIVO(S)"
 .byte $8D,0
mnd: .asc " ARQUIVO(S) APAGADO(S)"
 .byte $8D,0
msy: .asc "TKDOS4.SYS PRESERVADO"
 .byte $8D,0
mal: .asc "APAGAR TODOS OS ARQUIVOS? (S/N)"
 .byte 0
mcn: .asc "CANCELADO"
 .byte $8D,0
mde: .asc " = ERRO DE DISCO"
 .byte $8D,0
mdv: .asc "DISCO ILEGIVEL NESTE DRIVE"
 .byte $8D,0
mus: .asc "USO: DIR [A:|B:][PADRAO] [/W] [/P]  DEL PADRAO  REN PADRAO NOVO"
 .byte $8D,0
