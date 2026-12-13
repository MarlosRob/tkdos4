; ---- DSEL.INC (CHKDSK e SCANDISK): [A:|B:] no comeco dos argumentos escolhe o disco a verificar.
; Outro drive: troca de drive e volta no fim. Mesmo drive: pede o disco a verificar e, no fim,
; o disco do sistema de volta. A letra e apagada de LBUF (as opcoes seguem iguais).
; Uso: o programa comeca com "jsr dsel / bcs dsx ... (corpo) ... jmp dsfim" ou chama dsrun.
; dsrun: chama dsbody (rotina do programa, termina em rts) entre a escolha e a volta.
dsrun: lda S_DRV
 sta DSC
 sta DST
 lda #0
 sta DSW
 ldx $0364
ds1: lda $0200,x
 cmp #$A0
 bne ds2
 inx
 bne ds1
ds2: cmp #$8D
 beq dsgo
 lda $0201,x
 cmp #$BA
 bne dsgo
 lda $0200,x
 sec
 sbc #$C1
 cmp #2
 bcs dsgo
 sta DST
 lda #$A0
 sta $0200,x
 sta $0201,x
 lda DST
 cmp DSC
 beq dssame
 jsr S_chdrv
 beq dsgo
 lda DSC
 jsr S_chdrv
 lda #<dsm3
 ldx #>dsm3
 jmp dspm
dssame: lda #<dsm1
 ldx #>dsm1
 jsr dsask
 bcs dsx
 inc DSW
dsgo: jsr dsbody
 lda DSW
 beq ds8
 lda #<dsm2
 ldx #>dsm2
 jsr dsask
ds8: lda DST
 cmp DSC
 beq ds9
 lda DSC
 jmp S_chdrv
ds9: lda DSW
 beq dsx
 jmp S_fsmount
dsx: rts
; mensagem A/X + letra do drive, espera tecla. C=1 se CTRL-C
dsask: jsr dspm
 lda DST
 clc
 adc #$C1
 jsr S_COUT
 lda #$BA
 jsr S_COUT
 lda #$8D
 jsr S_COUT
 lda #<dsm4
 ldx #>dsm4
 jsr dspm
 jsr $F01B
dsk1: jsr $F043
 bcc dsk1
 pha
 lda #$8D
 jsr S_COUT
 pla
 cmp #$83
 beq dsk2
 clc
 rts
dsk2: sec
 rts
dspm: sta S_D2L
 stx S_D2H
 jmp S_prt
dsm1: .asc "COLOQUE O DISCO A VERIFICAR EM "
 .byte 0
dsm2: .asc "COLOQUE O DISCO DO SISTEMA EM "
 .byte 0
dsm3: .asc "DRIVE SEM DISCO OU NAO EXISTE"
 .byte $8D,0
dsm4: .asc "TECLE PARA CONTINUAR (CTRL-C CANCELA)"
 .byte 0
DSC: .byte 0
DST: .byte 0
DSW: .byte 0
