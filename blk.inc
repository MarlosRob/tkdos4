IDRV = $03EA
; ---- rotinas de bloco compartilhadas (XCOPY / DISKCOPY): setor absoluto = trilha*16 + setor
ASL = $03C0
ASH = $03C1
CNT = $03C2
DPG = $03C3
ERRS = $03C4
ERRH = $03C5
RDOK = $03C6
; A=trilha do setor absoluto ASH:ASL -> S_TRKW
a2t: lda ASL
 lsr a
 lsr a
 lsr a
 lsr a
 sta RDOK
 lda ASH
 asl a
 asl a
 asl a
 asl a
 ora RDOK
 sta S_TRKW
 rts
; le CNT setores a partir de ASH:ASL para as paginas DPG..; ilegiveis viram zeros e contam em ERRS/ERRH
rdr: lda CNT
 beq rdrx
 jsr a2t
 jsr S_seek
 lda #0
 sta S_NIBL
 sta S_NIBH
 jsr S_rdtrack
 sta RDOK
rd1: lda ASL
 and #15
 sta S_SECT
 lda DPG
 sta S_DSTH
 lda RDOK
 bne rd2
 jsr S_decode
 beq rd3
rd2: lda DPG
 sta S_CMPL+1
 lda #0
 sta S_CMPL
 tay
rz: sta (S_CMPL),y
 iny
 bne rz
 inc ERRS
 bne rd3
 inc ERRH
rd3: inc DPG
 inc ASL
 bne rd4
 inc ASH
rd4: dec CNT
 beq rdrx
 lda ASL
 and #15
 bne rd1
 jmp rdr
rdrx: rts
; grava CNT setores a partir de ASH:ASL das paginas DPG..; A=0 ok
wrr: lda CNT
 beq wrx
 jsr a2t
 jsr S_seek
 lda ASL
 and #15
 sta S_SECT
 lda DPG
 sta S_ESH
 jsr S_encode
 jsr S_wrsec
 beq wr1
 rts
wr1: inc DPG
 inc ASL
 bne wr2
 inc ASH
wr2: dec CNT
 jmp wrr
wrx: lda #0
 rts
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
at: stx $24
 sty $25
 rts
pnum: sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jmp S_p24
HOME = $FC58
SCAN = $F043
WAITREL = $F01B
COUT = $FDED
; troca de disco: A=0 origem / 1 destino, X=drive. Espera tecla. C=1 se CTRL-C
; A = 0 origem / 1 destino / 2 sistema; bit 7 = 1: escreve logo abaixo do prompt (tela do shell),
; bit 7 = 0: linhas 12 e 13 (tela inteira ja desenhada). X = drive.
insk: stx IDRV
 ldx #12
 cmp #$80
 bcc ik0
 and #$7F
 pha
 lda #$8D
 jsr COUT
 lda #$8D
 jsr COUT
 lda $25
 sec
 sbc #2
 tax
 pla
ik0: stx IROW
 cmp #0
 bne ik1
 lda #<mco
 sta S_D2L
 lda #>mco
 jmp ik2
ik1: cmp #2
 beq ik5
 lda #<mcd
 sta S_D2L
 lda #>mcd
 jmp ik2
ik5: lda #<mcs
 sta S_D2L
 lda #>mcs
ik2: sta S_D2H
 ldx #0
 ldy IROW
 jsr at
 jsr S_prt
 lda IDRV
 clc
 adc #$C1
 jsr COUT
 lda #$BA
 jsr COUT
 ldx #0
 ldy IROW
 iny
 jsr at
 lda #<mtc
 ldx #>mtc
 jsr pm
 jsr WAITREL
ik3: jsr SCAN
 bcc ik3
 pha
 ldx #0
 ldy IROW
 jsr at
 lda #<mbk
 ldx #>mbk
 jsr pm
 ldx #0
 ldy IROW
 iny
 jsr at
 lda #<mbk
 ldx #>mbk
 jsr pm
 ldx #0
 ldy IROW
 jsr at
 pla
 cmp #$83
 beq ik4
 clc
 rts
ik4: sec
 rts
; testa se a trilha A do drive atual tem campos de endereco legiveis (setor 0). A=0 ok
probe: sta S_TRKW
 jsr S_seek
 lda #0
 sta S_NIBL
 sta S_NIBH
 jsr S_rdtrack
 bne pbx
 lda #0
 sta S_SECT
 lda #$0B
 sta S_DSTH
 jsr S_decode
 bne pb1
 lda #0
 rts
pb1: lda #1
pbx: rts
mco: .asc "COLOQUE O DISCO DE ORIGEM EM "
 .byte 0
mcs: .asc "COLOQUE O DISCO DO SISTEMA EM "
 .byte 0
mcd: .asc "COLOQUE O DISCO DE DESTINO EM "
 .byte 0
mtc: .asc "TECLE PARA CONTINUAR (CTRL-C CANCELA)"
 .byte 0
IROW: .byte 0
mnd1: .asc "DRIVE SEM DISCO OU NAO EXISTE"
 .byte $8D,0
mbk: .asc "                                       "
 .byte 0
