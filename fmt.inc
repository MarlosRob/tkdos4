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
; --- gravacao como o DOS 3.3 (INIT): cada setor em DUAS gravacoes separadas.
; Gravacao 1: sincronismos + campo de endereco (14 bytes) + FF, desliga. Gravacao 2: 5 sincronismos + campo de dados
; (D5 AA AD, 343 nibbles $96, DE AA EB) + FF, desliga. O SDisk II guarda um campo por gravacao: endereco e dados
; separados como no DOS 3.3. Tempo contado instrucao por instrucao: 40 ciclos de um byte ao seguinte nos
; sincronismos, 32 nos demais, inclusive nas passagens entre lacos e nas chamadas de wb.
; O build confere que nenhum dos quatro lacos (fa1, fa2, fd1, fd2) cruza pagina (extras.py: lacos_na_pagina).
FIDX = FT3
F0SY = 250
FNSY = 8
; grava A (o tempo e contado por quem chama: 9 ciclos de pausa entre um wb e o lda seguinte)
wb: sta $C08D,x
 cmp $C08C,x
d12: rts
; espera o ultimo byte sair (32 ciclos ou mais) e desliga a gravacao
foff: pha
 pla
 pha
 pla
 pha
 pla
 nop
 nop
 lda $C08E,x
 lda $C08C,x
 rts
; gravacao 1. Y = sincronismos, FIDX/FEY = inicio/fim do campo de endereco em $0900
.fit 66
fwa: lda $C08D,x
 lda #$FF
 sta $C08F,x
fa1: pha
 pla
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 nop
 cmp $00
 dey
 bne fa1
fa1e:
 ldy FIDX
fa2: lda $0900,y
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 cmp $00
 iny
 cpy FEY
 bne fa2
fa2e:
 cmp $00
 lda #$FF
 sta $C08D,x
 cmp $C08C,x
 jmp foff
; gravacao 2: campo de dados zerado
.fit 100
fwd: lda $C08D,x
 ldy #5
 lda #$FF
 sta $C08F,x
fd1: pha
 pla
 nop
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 cmp $00
 dey
 bne fd1
fd1e:
 lda $0A00
 jsr wb
 pha
 pla
 nop
 lda #$AA
 jsr wb
 pha
 pla
 nop
 lda #$AD
 jsr wb
 pha
 pla
 cmp $00
 lda #$96
 ldy #171
fd2: cmp $00
 sta $C08D,x
 cmp $C08C,x
 jsr d12
 pha
 pla
 nop
 nop
 sta $C08D,x
 cmp $C08C,x
 jsr d12
 cmp $00
 dey
 bne fd2
fd2e:
 nop
 nop
 sta $C08D,x
 cmp $C08C,x
 jsr d12
 cmp $00
 lda #$DE
 jsr wb
 pha
 pla
 nop
 lda #$AA
 jsr wb
 pha
 pla
 nop
 lda #$EB
 jsr wb
 pha
 pla
 nop
 lda #$FF
 jsr wb
 jmp foff
; grava a trilha atual (cabecote ja posicionado; tabelas montadas). A=0 ok, $55 disco protegido
fmttrk: ldx #$10
 lda $C08D,x
 lda $C08E,x
 bpl fw1
 lda $C08C,x
 lda #$55
 rts
; apaga a trilha inteira numa gravacao so de FF (27 x 256 bytes de 32 ciclos, mais de uma volta; 36 ciclos a cada 256), como faz o INIT do DOS 3.3: nada do disco
; antigo fica nas janelas entre as gravacoes. Sem D5, o SDisk II nao guarda nada dessa gravacao.
fw1: ldx #27
 lda #$FF
 sta $C09F
fe1: sta $C09D
 cmp $C09C
 jsr d12
 pha
 pla
 dey
 bne fe1
 dex
 bne fe1
fe1e:
 ldx #$10
 jsr foff
 lda #0
 sta FSC
 ldy #F0SY
fs1: sty FPV
 lda FSC
 asl a
 asl a
 asl a
 asl a
 sta FIDX
 clc
 adc #14
 sta FEY
 ldy FPV
 jsr fwa
 jsr fwd
 ldy #FNSY
 inc FSC
 lda FSC
 cmp #16
 bne fs1
 lda #0
 rts
; (mkadr fica depois de fmttrk para fwa e fwd caberem na mesma pagina sem preenchimento)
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
; formata as 35 trilhas do drive atual (desenha a barra). C=1 se protegido
; Versao k: depois de gravar cada trilha, regrava o campo de dados dos 16 setores com a rotina normal de gravacao (wrsec, que liga
; a gravacao como o WRITE16 do DOS 3.3). No TK real com drive mecanico, os campos de dados gravados so por fwd nao foram lidos e os
; regravados por wrsec foram (versao j: 12 de 16 na trilha 17). Dados zerados (pagina $7000 codificada uma vez). Ordem 0,2..14,1..15.
llfmt: jsr S_zfill
 lda #$70
 sta S_ESH
 jsr S_encode
 lda #0
 sta FTK
lf1: lda FTK
 sta S_TRKW
 jsr S_seek
 lda FTK
 jsr mkadr
 jsr fmttrk
 bne lfe
 lda #0
lw1: sta S_SECT
 jsr S_wrsec
 bne lfe
 lda S_SECT
 cmp #15
 beq lw2
 adc #2
 and #15
 bne lw1
 lda #1
 bne lw1
lw2: inc FTK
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
