; DISKCOPY.COM - copia o disco inteiro (560 setores, bloco a bloco) entre os drives A: e B:
; Serve para qualquer disco de 16 setores (TK-DOS 3.3, TK-DOS 4): nao usa o sistema de arquivos.
COUT = $FDED
HOME = $FC58
SCAN = $F043
WAITREL = $F01B
ARG = $0364
LBUF = $0200
SRC = $03D0
DST = $03D1
CUR = $03D2
TT = $03D3
PRV = $03D4
TMPX = $03D5
PCV = $03D6
PASS = $03D7
SWP = $03D8
KK = $03D9
NP = $03DA
FIRST = $03DB
.org $9000
 lda S_DRV
 sta CUR
 ldx ARG
dc1: lda LBUF,x
 cmp #$A0
 bne dc2
 inx
 jmp dc1
dc2: cmp #$C1
 beq dc3
 cmp #$C2
 bne dcu
dc3: sec
 sbc #$C1
 sta SRC
 lda LBUF+1,x
 cmp #$BA
 bne dcu
 inx
 inx
dc4: lda LBUF,x
 cmp #$A0
 bne dc5
 inx
 jmp dc4
dc5: cmp #$C1
 beq dc6
 cmp #$C2
 bne dcu
dc6: sec
 sbc #$C1
 sta DST
 lda LBUF+1,x
 cmp #$BA
 bne dcu
 jmp dgo
dcu: lda #<mus
 ldx #>mus
 jmp pm
dgo: lda #0
 sta SWP
 lda SRC
 cmp DST
 bne dg1
 inc SWP
dg1: jsr HOME
 ldx #12
 ldy #1
 jsr at
 lda #<mtit
 ldx #>mtit
 jsr pm
 ldx #0
 ldy #4
 jsr at
 lda #<mw1
 ldx #>mw1
 jsr pm
 lda SRC
 clc
 adc #$C1
 jsr COUT
 lda #<mw2
 ldx #>mw2
 jsr pm
 lda DST
 clc
 adc #$C1
 jsr COUT
 lda #$BA
 jsr COUT
 ldx #0
 ldy #6
 jsr at
 lda #<mw3
 ldx #>mw3
 jsr pm
 ldx #0
 ldy #8
 jsr at
 lda #<mw4
 ldx #>mw4
 jsr pm

 ldx #0
 ldy #10
 jsr at
 lda SWP
 bne dg2
 lda #<mi1
 ldx #>mi1
 jsr pm
 lda SRC
 clc
 adc #$C1
 jsr COUT
 lda #<mi2
 ldx #>mi2
 jsr pm
 lda DST
 clc
 adc #$C1
 jsr COUT
 lda #$BA
 jsr COUT
 jmp fk1
dg2: lda #<mi3
 ldx #>mi3
 jsr pm
fk1: jsr WAITREL
fk2: jsr SCAN
 bcc fk2
 cmp #$D3
 beq go
 cmp #$CE
 beq fcan
 cmp #$83
 bne fk1
fcan: ldx #0
 ldy #12
 jsr at
 lda #<mcan
 ldx #>mcan
 jmp pm
go: jsr drawcp
 lda #0
 sta ERRS
 sta ERRH
 sta TT
 sta PRV
 lda #1
 sta FIRST
dl: lda #35
 sec
 sbc TT
 cmp #4
 bcc dn1
 lda #3
dn1: sta NP
 lda SWP
 beq r1
 lda #0
 ldx SRC
 jsr insk
 bcc r1s
 jmp ccan
r1s: lda SRC
 jsr S_drvsel
 jmp r2
r1: lda SRC
 jsr sel
r2: lda #0
 sta KK
r3: jsr trkset
 jsr rdr
 inc KK
 lda KK
 cmp NP
 bne r3
 lda SWP
 beq w1
 lda #1
 ldx DST
 jsr insk
 bcc w1s
 jmp ccan
w1s: lda DST
 jsr S_drvsel
 jmp w2
w1: lda DST
 jsr sel
w2: lda FIRST
 beq w3
 lda #0
 sta FIRST
 jsr chkdst
 bcc w3
 jmp ccan
w3: lda #0
 sta KK
w4: jsr trkset
 jsr wrr
 beq w5
 jmp ferr
w5: inc KK
 lda KK
 cmp NP
 bne w4
 lda TT
 clc
 adc NP
 sta TT
 jsr bar
 lda TT
 cmp #35
 beq dend
 jmp dl
dend: jsr sysk
 lda CUR
 jsr S_chdrv
 ldx #0
 ldy #14
 jsr at
 lda #<mbl
 ldx #>mbl
 jsr pm
 ldx #0
 ldy #12
 jsr at
 lda ERRS
 ora ERRH
 beq dok
 lda ERRS
 ldx ERRH
 jsr pn16
 lda #<mil
 ldx #>mil
 jmp pm
dok: lda #<mok
 ldx #>mok
 jmp pm
ccan: jsr sysk
 lda CUR
 jsr S_chdrv
 ldx #0
 ldy #15
 jsr at
 lda #<mcan
 ldx #>mcan
 jmp pm
sysk: lda SWP
 beq syk1
 lda #2
 ldx CUR
 jsr insk
syk1: rts
trkset: lda TT
 clc
 adc KK
 pha
 asl a
 asl a
 asl a
 asl a
 sta ASL
 pla
 lsr a
 lsr a
 lsr a
 lsr a
 sta ASH
 lda #16
 sta CNT
 ldx KK
 lda dpt,x
 sta DPG
 rts
dpt: .byte $60,$A0,$B0
drawcp: jsr HOME
 ldx #12
 ldy #1
 jsr at
 lda #<mtit
 ldx #>mtit
 jsr pm
 ldx #0
 ldy #4
 jsr at
 lda #<mcp
 ldx #>mcp
 jsr pm
 ldx #0
 ldy #14
 jsr at
 lda #<mnd
 ldx #>mnd
 jsr pm
 jmp frame
; confere se o destino esta formatado; se nao, pergunta e formata. C=1 cancela
chkdst: lda #1
 jsr probe
 bne cd0
 lda #34
 jsr probe
 bne cd0
 clc
 rts
; sem dados no drive (drive ausente ou sem disco): nao oferece formatar
cd0: cmp #$11
 bne cd1
 ldx #0
 ldy #14
 jsr at
 lda #<mnd1
 ldx #>mnd1
 jsr pm
 sec
 rts
cd1: lda DST
 jsr askfmt
 bcc cd2
 rts
cd2: jsr HOME
 ldx #0
 ldy #4
 jsr at
 lda #<mfo
 ldx #>mfo
 jsr pm
 jsr frame
 jsr llfmt
 bcc cd3
 sec
 rts
cd3: jsr drawcp
 clc
 rts
ferr: jsr sysk
 lda CUR
 jsr S_chdrv
 ldx #0
 ldy #12
 jsr at
 lda #<mer
 ldx #>mer
 jmp pm
pn16: sta S_V0
 stx S_V1
 lda #0
 sta S_V2
 jmp S_p24
; barra: TT = trilhas concluidas (1..35), PRV = anterior
bar: lda PRV
 sta TMPX
bl1: lda TMPX
 cmp TT
 bcs bl9
 clc
 adc #1
 tax
 ldy #8
 jsr at
 lda #$A3
 jsr COUT
 inc TMPX
 jmp bl1
bl9: lda TT
 sta PRV
 tax
 lda pcttab-1,x
 sta PCV
 ldx #4
 ldy #10
 jsr at
 lda PCV
 cmp #100
 bcs b3
 lda #$A0
 jsr COUT
 lda PCV
 cmp #10
 bcs b3
 lda #$A0
 jsr COUT
b3: lda PCV
 jsr pnum
 lda #$A5
 jmp COUT
sel: cmp S_DRV
 beq selx
 jmp S_drvsel
selx: rts
mtit: .asc "TK-DOS 4 DISKCOPY"
 .byte 0
mw1: .asc "COPIA O DISCO "
 .byte 0
mw2: .asc ": PARA "
 .byte 0
mw3: .asc "O CONTEUDO DO DESTINO SERA PERDIDO"
 .byte 0
mw4: .asc "CONFIRMA? (S/N)"
 .byte 0
mi1: .asc "COLOQUE A ORIGEM EM "
 .byte 0
mi2: .asc " E O DESTINO EM "
 .byte 0
mi3: .asc "(TROCA DE DISCO A CADA PASSADA)"
 .byte 0
mfo: .asc "FORMATANDO O DISCO"
 .byte 0
mcan: .asc "DISKCOPY CANCELADO"
 .byte $8D,0
mcp: .asc "COPIANDO O DISCO"
 .byte 0
mnd: .asc "NAO DESLIGUE ATE TERMINAR"
 .byte 0
mbl: .asc "                         "
 .byte 0
mok: .asc "COPIA CONCLUIDA SEM ERROS     "
 .byte $8D,0
mil: .asc " SETORES ILEGIVEIS (ZERADOS)    "
 .byte $8D,0
mer: .asc "ERRO DE GRAVACAO NO DESTINO     "
 .byte $8D,0
mus: .asc "USO: DISKCOPY A: B:  (ORIGEM DESTINO)"
 .byte $8D,0
