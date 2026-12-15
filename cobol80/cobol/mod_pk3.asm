; ---- modulo PK3 (V1.7): COMP-3 (decimal compactado), so entra no programa que usa COMP-3
; r_upk: chamado (jmp) pelo unpack; r_ppk: chamado (jmp) pelo pack
; COMP-3: digitos em meio-byte, ultimo meio-byte = sinal (D = negativo)
r_upk: ldy LN
 dey
 lda (P1),y
 and #$0F
 cmp #$0D
 bne k3u0
 lda #$FF
 sta ASGN
k3u0: lda #17
 clc
 adc T0
 tax
 lda (P1),y
 lsr a
 lsr a
 lsr a
 lsr a
 sta ACC,x
 dex
 bmi k3u9
k3u1: dey
 bmi k3u9
 lda (P1),y
 and #$0F
 sta ACC,x
 dex
 bmi k3u9
 lda (P1),y
 lsr a
 lsr a
 lsr a
 lsr a
 sta ACC,x
 dex
 bpl k3u1
k3u9: rts
r_ppk: jsr ld2
 ; sinal
 lda #$0F
 sta U6
 lda T1
 and #$40
 beq k3p00
 lda #$0C
 sta U6
 lda ASGN
 beq k3p00
 jsr k3zr
 beq k3p00
 lda #$0D
 sta U6
k3p00: jsr pkfirst
 stx U5
 ; ultimo indice = 17 + escala
 ldy #5
 lda (D2),y
 clc
 adc #17
 tax
k3p0: ldy T2
 dey
 jsr k3dig
 asl a
 asl a
 asl a
 asl a
 ora U6
 sta (P2),y
k3p1: dey
 bmi k3p9
 jsr k3dig
 sta U6
 jsr k3dig
 asl a
 asl a
 asl a
 asl a
 ora U6
 sta (P2),y
 jmp k3p1
k3p9: rts
; digito ACC[X] (0 se X < primeiro), X--
k3dig: cpx #36
 bcs k3z
 cpx U5
 bcc k3z
 lda ACC,x
 dex
 rts
k3z: lda #0
 dex
 rts
; Z=1 se ACC todo zero
k3zr: ldx #35
 lda #0
k3a1: ora ACC,x
 dex
 bpl k3a1
 tax
 rts
