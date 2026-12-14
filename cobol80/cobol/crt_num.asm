; ---- unpack: descritor D1 -> ACC (18 digitos inteiros + 18 decimais, 1 por byte) e ASGN
unpack: ldx #35
 lda #0
 sta ASGN
up0: sta ACC,x
 dex
 bpl up0
 ldy #4
 lda (D1),y
 sta T1
 and #7
 cmp #C_FIG
 bne up1
 rts
up1: jsr ld1
 lda #0
 sta T0
 lda T1
 and #7
 cmp #C_NUM
 beq up1b
 jmp up2
up1b: ldy #5
 lda (D1),y
 sta T0
 lda T1
 bmi upbin
 and #$20
 beq up1c
 jmp uppk
up1c: lda T1
 ; sinal: ultimo byte com bit 6 ($70-$79)
 and #$40
 beq up2
 lda P1
 clc
 adc LN
 sta P2
 lda P1+1
 adc LN+1
 sta P2+1
 lda P2
 bne up3
 dec P2+1
up3: dec P2
 ldy #0
 lda (P2),y
 and #$F0
 cmp #$70
 bne up2
 lda #$FF
 sta ASGN
 jmp up2
; COMP: 2 ou 4 bytes binarios (little-endian)
upbin: lda #0
 sta BIN+2
 sta BIN+3
 ldy LN
 dey
upb1: lda (P1),y
 sta BIN,y
 dey
 bpl upb1
 lda T1
 and #$40
 beq upb3
 ldy LN
 dey
 lda (P1),y
 bpl upb3
 cpy #1
 bne upb2
 lda #$FF
 sta BIN+2
 sta BIN+3
upb2: jsr negbin
 lda #$FF
 sta ASGN
upb3: jsr bin2d
 ; 10 digitos DGT terminam em ACC[17+escala]
 lda #17
 clc
 adc T0
 tax
 ldy #9
upb4: lda DGT,y
 sta ACC,x
 dex
 bmi upb5
 dey
 bpl upb4
upb5: rts
; COMP-3: digitos em meio-byte, ultimo meio-byte = sinal (D = negativo)
uppk: ldy LN
 dey
 lda (P1),y
 and #$0F
 cmp #$0D
 bne upk0
 lda #$FF
 sta ASGN
upk0: lda #17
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
 bmi upk9
upk1: dey
 bmi upk9
 lda (P1),y
 and #$0F
 sta ACC,x
 dex
 bmi upk9
 lda (P1),y
 lsr a
 lsr a
 lsr a
 lsr a
 sta ACC,x
 dex
 bpl upk1
upk9: rts
; inteiros = LN - escala ; se > 18, pula os excedentes (perde a parte alta)
up2: lda LN
 sec
 sbc T0
 sta T2
 lda LN+1
 sbc #0
 sta T3
 bne upsk
 lda T2
 cmp #19
 bcc up4
upsk: lda T2
 sec
 sbc #18
 sta U0
 lda T3
 sbc #0
 sta U1
 lda P1
 clc
 adc U0
 sta P1
 lda P1+1
 adc U1
 sta P1+1
 lda LN
 sec
 sbc U0
 sta LN
 lda LN+1
 sbc U1
 sta LN+1
 lda #18
 sta T2
up4: lda #18
 sec
 sbc T2
 tax
up5: lda LN
 ora LN+1
 beq up6
 cpx #36
 bcs up6
 ldy #0
 lda (P1),y
 and #$0F
 cmp #10
 bcc up7
 lda #0
up7: sta ACC,x
 inx
 jsr ip1
 jsr dln
 jmp up5
up6: rts
; BIN (32 bits) -> DGT (10 digitos), metodo de dobrar e somar
bin2d: ldx #9
 lda #0
bd0: sta DGT,x
 dex
 bpl bd0
 ldy #32
bd1: asl BIN
 rol BIN+1
 rol BIN+2
 rol BIN+3
 ldx #9
bd2: lda DGT,x
 rol a
 cmp #10
 bcc bd3
 sbc #10
bd3: sta DGT,x
 dex
 bpl bd2
 dey
 bne bd1
 rts
negbin: ldx #0
 sec
nb2: lda #0
 sbc BIN,x
 sta BIN,x
 inx
 cpx #4
 bne nb2
 rts
; BIN = BIN*10 + A
bmul10: pha
 lda BIN
 sta U0
 lda BIN+1
 sta U1
 lda BIN+2
 sta U2
 lda BIN+3
 sta U3
 jsr bsh
 jsr bsh
 lda BIN
 clc
 adc U0
 sta BIN
 lda BIN+1
 adc U1
 sta BIN+1
 lda BIN+2
 adc U2
 sta BIN+2
 lda BIN+3
 adc U3
 sta BIN+3
 jsr bsh
 pla
 clc
 adc BIN
 sta BIN
 bcc bm1
 inc BIN+1
 bne bm1
 inc BIN+2
 bne bm1
 inc BIN+3
bm1: rts
bsh: asl BIN
 rol BIN+1
 rol BIN+2
 rol BIN+3
 rts
; ---- pack: ACC/ASGN -> descritor D2 (numerico DISPLAY, COMP, COMP-3 ou editado)
pack: ldy #4
 lda (D2),y
 sta T1
 and #7
 cmp #C_NED
 bne pk0
 jmp edit
pk0: lda T1
 bmi pkbin
 and #$20
 beq pkd
 jmp pkpk
pkd: jsr ld2
 ldy #5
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
pk1: cpy T2
 beq pk2
 lda ACC,x
 ora T1
 sta T1
 lda ACC,x
 ora #$30
 sta (P2),y
 inx
 iny
 jmp pk1
pk2: ldy #4
 lda (D2),y
 and #$40
 beq pk3
 lda ASGN
 beq pk3
 lda T1
 beq pk3
 ldy T2
 dey
 lda (P2),y
 ora #$40
 sta (P2),y
pk3: rts
; primeiro indice em ACC dos n digitos (aux) com escala: X = 18 + escala - n ; U4 = n
pkfirst: ldy #6
 lda (D2),y
 sta U4
 ldy #5
 lda (D2),y
 clc
 adc #18
 sec
 sbc U4
 tax
 rts
pkbin: jsr ld2
 lda #0
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 sta U5
 jsr pkfirst
pb1: lda ACC,x
 ora U5
 sta U5
 lda ACC,x
 stx U6
 jsr bmul10
 ldx U6
 inx
 dec U4
 bne pb1
 lda T1
 and #$40
 beq pb2
 lda ASGN
 beq pb2
 lda U5
 beq pb2
 jsr negbin
pb2: ldy T2
 dey
pb3: lda BIN,y
 sta (P2),y
 dey
 bpl pb3
 rts
pkpk: jsr ld2
 ; sinal
 lda #$0F
 sta U6
 lda T1
 and #$40
 beq pp00
 lda #$0C
 sta U6
 lda ASGN
 beq pp00
 jsr acczr
 beq pp00
 lda #$0D
 sta U6
pp00: jsr pkfirst
 stx U5
 ; ultimo indice = 17 + escala
 ldy #5
 lda (D2),y
 clc
 adc #17
 tax
pp0: ldy T2
 dey
 jsr ppdig
 asl a
 asl a
 asl a
 asl a
 ora U6
 sta (P2),y
pp1: dey
 bmi pp9
 jsr ppdig
 sta U6
 jsr ppdig
 asl a
 asl a
 asl a
 asl a
 ora U6
 sta (P2),y
 jmp pp1
pp9: rts
; digito ACC[X] (0 se X < primeiro), X--
ppdig: cpx #36
 bcs pz
 cpx U5
 bcc pz
 lda ACC,x
 dex
 rts
pz: lda #0
 dex
 rts
; Z=1 se ACC todo zero
acczr: ldx #35
 lda #0
az1: ora ACC,x
 dex
 bpl az1
 tax
 rts
