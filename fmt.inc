; ---- fmt.inc: formatacao de baixo nivel (35 trilhas x 16 setores, campos de endereco + dados zerados) e volume TK-DOS 4 vazio
; Tabelas em $0900 (campos de endereco, 16 bytes por setor) e $0A00 (D5 AA AD DE AA EB). Gravacao: 32 ciclos por byte, 40 nos sincronismos.
FT2 = $03E4
FT3 = $03E5
FEY = $03E6
FSC = $03E7
FPC = $03E8
FPV = $03E9
FTK = $03EB
GAP1 = 200
GAPT = 138
GAP3 = 9
; A = trilha: monta as tabelas
mkadr: sta FT2
 ldx #0
 ldy #0
ma1: lda #$D5
 sta $0900,y
 iny
 lda #$AA
 sta $0900,y
 iny
 lda #$96
 sta $0900,y
 iny
 lda #$FE
 jsr e44
 lda FT2
 jsr e44
 txa
 jsr e44
 lda FT2
 eor #$FE
 sta FT3
 txa
 eor FT3
 jsr e44
 lda #$DE
 sta $0900,y
 iny
 lda #$AA
 sta $0900,y
 iny
 lda #$EB
 sta $0900,y
 iny
 iny
 iny
 inx
 cpx #16
 bne ma1
 ldx #5
ma2: lda ptab,x
 sta $0A00,x
 dex
 bpl ma2
 rts
e44: pha
 lsr a
 ora #$AA
 sta $0900,y
 iny
 pla
 ora #$AA
 sta $0900,y
 iny
 rts
ptab: .byte $D5,$AA,$AD,$DE,$AA,$EB
; --- rotinas de gravacao (todas na mesma pagina: nenhum desvio cruza pagina)
.page
wsy: lda #$FF
ws1: sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 nop
 cmp $00
 dey
 bne ws1
 rts
wla: lda $0900,y
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 cmp $00
 iny
 cpy FEY
 bne wla
 rts
wlp: lda $0A00,y
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 cmp $00
 iny
 cpy FEY
 bne wlp
 rts
wz: lda #$96
wz1: sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 nop
 nop
 dey
 bne wz1
 rts
; grava a trilha atual (cabecote ja posicionado; tabelas montadas). A=0 ok, $55 disco protegido
fmttrk: lda $C09D
 lda $C09E
 bpl fw1
 lda $C09C
 lda #$55
 rts
fw1: ldx #$10
 lda #$FF
 sta $C08F,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 pha
 pla
 cmp $00
 ldy #GAP1
 jsr wsy
 ldy #GAP1
 jsr wsy
 lda #0
 sta FSC
fs1: lda FSC
 asl a
 asl a
 asl a
 asl a
 tay
 clc
 adc #14
 sta FEY
 jsr wla
 ldy #5
 jsr wsy
 ldy #0
 lda #3
 sta FEY
 jsr wlp
 ldy #0
 jsr wz
 ldy #87
 jsr wz
 ldy #3
 lda #6
 sta FEY
 jsr wlp
 ldy #GAP3
 jsr wsy
 inc FSC
 lda FSC
 cmp #16
 bne fs1
 ldy #GAPT
 jsr wsy
 pha
 pla
 pha
 pla
 nop
 nop
 lda $C09E
 lda $C09C
 lda #0
 rts
; formata as 35 trilhas do drive atual (desenha a barra). C=1 se protegido
llfmt: lda #0
 sta FTK
lf1: lda FTK
 sta S_TRKW
 jsr S_seek
 lda FTK
 jsr mkadr
 jsr fmttrk
 bne lfe
 inc FTK
 lda FTK
 jsr fbar
 lda FTK
 cmp #35
 bne lf1
 clc
 rts
lfe: sec
 rts
; barra: A = trilhas concluidas (1..35): celula na coluna A, linha 8; porcentagem na linha 10
fbar: sta FPC
 tax
 ldy #8
 jsr at
 lda #$A3
 jsr COUT
 ldx FPC
 lda pcttab-1,x
 sta FPV
 ldx #4
 ldy #10
 jsr at
 lda FPV
 cmp #100
 bcs fb3
 lda #$A0
 jsr COUT
 lda FPV
 cmp #10
 bcs fb3
 lda #$A0
 jsr COUT
fb3: lda FPV
 jsr pnum
 lda #$A5
 jmp COUT
; moldura da barra
frame: ldx #0
 ldy #8
 jsr at
 lda #$A8
 jsr COUT
 ldx #36
 ldy #8
 jsr at
 lda #$A9
 jmp COUT
; A=drive: pergunta se formata (tela inteira). C=0 sim, C=1 nao
askfmt: sta IDRV
 jsr HOME
 ldx #0
 ldy #4
 jsr at
 lda #<mnf1
 ldx #>mnf1
 jsr pm
 lda IDRV
 clc
 adc #$C1
 jsr COUT
 lda #$BA
 jsr COUT
 ldx #0
 ldy #6
 jsr at
 lda #<mnf2
 ldx #>mnf2
 jsr pm
 ldx #0
 ldy #8
 jsr at
 lda #<mnf3
 ldx #>mnf3
 jsr pm
af1: jsr WAITREL
af2: jsr SCAN
 bcc af2
 cmp #$D3
 beq afy
 cmp #$CE
 beq afn
 cmp #$83
 bne af1
afn: sec
 rts
afy: clc
 rts
; volume TK-DOS 4 vazio no drive atual. A=0 ok
mkvol: ldx #0
 txa
mv1: sta $7400,x
 sta $7500,x
 sta $7600,x
 sta $7700,x
 sta $7800,x
 sta $7900,x
 sta $7A00,x
 sta $7B00,x
 sta $7C00,x
 sta $7D00,x
 sta $7E00,x
 sta $7F00,x
 inx
 bne mv1
 ldx #8
mv2: lda sbd,x
 sta $7400,x
 dex
 bpl mv2
 ldx #5
mv3: lda vlab,x
 sta $7410,x
 dex
 bpl mv3
 ldx #69
 lda #$FF
mv4: sta $7500,x
 dex
 bpl mv4
 lda #0
 sta $7500
 sta $7501
 sta $7522
 sta $7523
 lda #$74
mv5: pha
 jsr S_flushpg
 beq mv6
 pla
 lda #1
 rts
mv6: pla
 clc
 adc #1
 cmp #$80
 bne mv5
 lda #0
 rts
sbd: .byte $54,$4B,$34,1,$30,2,1,2,8
vlab: .byte $D4,$CB,$C4,$CF,$D3,$B4
mnf1: .asc "DISCO NAO FORMATADO NO DRIVE "
 .byte 0
mnf2: .asc "FORMATAR APAGA TUDO NESSE DISCO"
 .byte 0
mnf3: .asc "FORMATAR AGORA? (S/N)"
 .byte 0
