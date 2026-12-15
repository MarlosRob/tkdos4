; ---- modulo SGN (V1.7): SIGN LEADING / SEPARATE, so entra no programa que usa
; r_sgnu: jmp do unpack com A = flags & $18 (P1/LN do campo, T0 = escala)
r_sgnu: cmp #$08
 bne su1
 ldy #0
 lda (P1),y
 and #$F0
 cmp #$70
 bne su9
 jmp upneg
su1: and #$08
 beq su2
 ldy #0
 lda (P1),y
 jsr susg
 jsr ip1
 jsr dln
 jmp up2
su2: ldy LN
 dey
 lda (P1),y
 jsr susg
 jsr dln
su9: jmp up2
susg: cmp #$2D
 bne sus9
 lda #$FF
 sta ASGN
sus9: rts
; r_sgnp: jmp do pack (depois do ld2), numerico DISPLAY com sinal e LEADING/SEPARATE
r_sgnp: ldy #4
 lda (D2),y
 and #$58
 sta PSF
 and #$50
 cmp #$50
 bne sg0
 dec T2
 lda PSF
 and #$08
 beq sg0
 jsr ip2
sg0: ldy #5
 lda (D2),y
 sta T0
 lda T2
 sec
 sbc T0
 sta T1
 lda #18
 sec
 sbc T1
 tax
 lda #0
 sta T1
 ldy #0
sg1: cpy T2
 beq sg2
 lda ACC,x
 ora T1
 sta T1
 lda ACC,x
 ora #$30
 sta (P2),y
 inx
 iny
 jmp sg1
sg2: lda PSF
 and #$50
 cmp #$50
 beq sgsep
 ; LEADING embutido: sinal no primeiro digito
 lda ASGN
 beq sg3
 lda T1
 beq sg3
 ldy #0
 lda (P2),y
 ora #$40
 sta (P2),y
sg3: rts
sgsep: lda #$2B
 ldx ASGN
 beq sgs1
 ldx T1
 beq sgs1
 lda #$2D
sgs1: ldy T2
 tax
 lda PSF
 and #$08
 beq sgs2
 lda P2
 bne sgs3
 dec P2+1
sgs3: dec P2
 ldy #0
sgs2: txa
 sta (P2),y
 rts
; r_sgnd: jmp do DISPLAY com A = flags & $18: SEPARATE ja tem o sinal no campo; LEADING mostra o sinal do primeiro digito
r_sgnd: and #$10
 bne sd9
 jsr ld1
 ldy #0
 lda (P1),y
 and #$F0
 ldx #$2B
 cmp #$70
 bne sd5
 ldx #$2D
sd5: txa
 ora #$80
 jmp scout
sd9: rts
