; ---- modulo ACP: ACCEPT com linha e coluna
; ---- ACCEPT (lin, col) campo [WITH opcoes]: JSR r_acp / .word 1 / 2 x 3 bytes / .word campo / .byte opcoes
; opcoes: 1 PROMPT, 2 UPDATE, 4 AUTO-SKIP, 8 BEEP, 16 LENGTH-CHECK, 32 SECURE (V1.8)
r_acp: jsr getp
 jsr nxw
 jsr rpos
 jsr nxw
 sta AD2
 stx AD2+1
 jsr nxb
 sta AOPT
 lda AD2
 sta D2
 lda AD2+1
 sta D2+1
 ; largura do campo
 ldy #4
 lda (D2),y
 sta IX3
 and #7
 cmp #C_NUM
 bne ap1
 jsr ndig
 tax
 lda IX3
 and #$40
 beq ap0
 inx
ap0: ldy #5
 lda (D2),y
 beq ap0b
 inx
ap0b: txa
 jmp ap2
ap1: ldy #3
 lda (D2),y
 bne ap1b
 dey
 lda (D2),y
 jmp ap2
ap1b: lda #IMAX
ap2: cmp #IMAX
 bcc ap3
 lda #IMAX
ap3: sta AFW
 lda $24
 sta AC0
 lda $25
 sta AR0
 lda #40
 sec
 sbc AC0
 cmp AFW
 bcs ap3b
 sta AFW
ap3b: lda #$A0
 sta AFIL
 lda AOPT
 and #1
 beq ap4
 lda #$AE
 sta AFIL
ap4: lda AOPT
 and #8
 beq ap5
 jsr beep
ap5: lda #0
 sta T0
 lda AOPT
 and #2
 beq ap6
 jsr apupd
ap6: jsr apdraw
ap7: jsr apcur
 jsr $F01B
ap8: jsr $F043
 bcc ap8
 cmp #$8D
 beq ap20
 cmp #$88
 beq ap30
 cmp #$A0
 bcc ap7
 ldx T0
 cpx AFW
 bcs ap7
 pha
 jsr apos
 pla
 ldx T0
 pha
 and #$7F
 sta IBUF,x
 pla
 jsr apsc
 jsr scout
 inc T0
 lda AOPT
 and #4
 beq ap7
 lda T0
 cmp AFW
 bcc ap7
 jmp ap40
ap20: lda AOPT
 and #16
 beq ap40
 lda T0
 cmp AFW
 bcs ap40
 jsr beep
 jmp ap7
ap30: lda T0
 beq ap7
 dec T0
 jsr apos
 lda AFIL
 jsr scout
 jmp ap7
ap40: lda #$A0
 sta AFIL
 jsr apdraw
ap41: lda AD2
 sta D2
 lda AD2+1
 sta D2+1
 jmp racc2
apos: lsr scf
 lda AC0
 clc
 adc T0
 sta $24
 lda AR0
 sta $25
 rts
apcur: lda T0
 cmp AFW
 bcs apc9
 jsr apos
 lda #$DF
 jsr scout
 jsr apos
apc9: rts
apdraw: lsr scf
 lda AC0
 sta $24
 lda AR0
 sta $25
 ldx #0
apd1: cpx AFW
 beq apd9
 lda AFIL
 cpx T0
 bcs apd2
 lda IBUF,x
 ora #$80
 jsr apsc
apd2: stx IX2
 jsr scout
 ldx IX2
 inx
 jmp apd1
apd9: rts
; V1.8: SECURE (opcao 32) mostra * no lugar das letras
apsc: pha
 lda AOPT
 and #32
 beq aps1
 pla
 lda #$AA
 rts
aps1: pla
 rts
; UPDATE: valor atual do campo -> IBUF/T0
apupd: ldy #4
 lda (D2),y
 and #7
 cmp #C_NUM
 beq apu5
 jsr ld2
 ldy #0
apu1: cpy AFW
 beq apu3
 lda T3
 bne apu2
 cpy T2
 beq apu3
apu2: lda (P2),y
 and #$7F
 sta IBUF,y
 iny
 jmp apu1
apu3: sty T0
apu4: ldy T0
 beq apu9
 dey
 lda IBUF,y
 cmp #$20
 bne apu9
 sty T0
 jmp apu4
apu9: rts
apu5: lda D2
 sta D1
 lda D2+1
 sta D1+1
 jsr unpack
 ldx #0
 lda ASGN
 beq apu6
 lda #$2D
 sta IBUF
 inx
apu6: jsr ndig
 sec
 ldy #5
 sbc (D2),y
 sta IX1
 lda (D2),y
 sta IX2
 lda #18
 sec
 sbc IX1
 tay
apu7: cpy #18
 beq apu8
 lda ACC,y
 ora #$30
 sta IBUF,x
 inx
 iny
 jmp apu7
apu8: lda IX2
 beq apu10
 lda #$2E
 sta IBUF,x
 inx
 ldy #18
apu8b: lda IX2
 beq apu10
 lda ACC,y
 ora #$30
 sta IBUF,x
 inx
 iny
 dec IX2
 jmp apu8b
apu10: stx T0
 cpx AFW
 bcc apu11
 lda AFW
 sta T0
apu11: rts
beep: ldx #60
bp1: lda $C030
 ldy #90
bp2: dey
 bne bp2
 dex
 bne bp1
 rts

; digitos do campo numerico D2: COMP e COMP-3 pelo descritor, DISPLAY pelo tamanho
ndig: ldy #4
 lda (D2),y
 and #$A0
 beq ndg1
 ldy #6
 lda (D2),y
 rts
ndg1: ldy #2
 lda (D2),y
 rts
