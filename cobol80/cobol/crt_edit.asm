; ---- edicao numerica: ACC/ASGN -> item editado D2 (mascara em aux: [simbolo flutuante][codigos...])
; codigos: 9 Z * f(digito flutuante) F(inicio flutuante) . , B 0 / $ + - c r (CR) d b (DB)
edit: jsr ld2
 ldy #6
 lda (D2),y
 sta Q1
 iny
 lda (D2),y
 sta Q1+1
 ldy #0
 lda (Q1),y
 sta EFLT
 inc Q1
 bne ed0
 inc Q1+1
ed0: ; conta digitos, procura '9' e '*'
 lda #0
 sta NDIG
 sta U0
 lda #$20
 sta EFIL
 ldy #0
ed1: cpy T2
 beq ed3
 lda (Q1),y
 cmp #$39
 bne ed1a
 sta U0
ed1a: cmp #$2A
 bne ed1b
 sta EFIL
ed1b: jsr isdig
 bcs ed2
 inc NDIG
ed2: iny
 jmp ed1
ed3: ; primeiro digito em ACC: 18 - (NDIG - escala)
 ldy #5
 lda (D2),y
 clc
 adc #18
 sec
 sbc NDIG
 sta EDI
 ; zero?
 tax
 ldy NDIG
 lda #0
ed4: dey
 bmi ed5
 cpx #36
 bcs ed4b
 ora ACC,x
ed4b: inx
 jmp ed4
ed5: sta EZER
 lda #0
 sta ENEG
 lda EZER
 beq ed6
 lda ASGN
 sta ENEG
ed6: ; BLANK WHEN ZERO
 lda EZER
 bne ed8
 lda T1
 and #$08
 bne edsp
 lda U0
 bne ed8
 ; zero sem '9': tudo espaco (ou '*', menos o ponto)
 lda EFIL
 cmp #$2A
 beq edst
edsp: lda #$20
 ldy #0
eds1: cpy T2
 beq eds2
 sta (P2),y
 iny
 jmp eds1
eds2: rts
edst: ldy #0
edt1: cpy T2
 beq eds2
 lda (Q1),y
 cmp #$2E
 beq edt2
 lda #$2A
edt2: jsr edtr
 sta (P2),y
 iny
 jmp edt1
ed8: lda #0
 sta ESIG
 sta EFLA
 sta EP
edlp: ldy EP
 cpy T2
 bne edl1
 rts
edl1: lda (Q1),y
 cmp #$39
 bne edl2
 jsr edig
 pha
 jsr sigon
 pla
 jmp edout
edl2: cmp #$5A
 beq edz
 cmp #$2A
 bne edl3
edz: jsr edig
 pha
 beq edz1
 jsr sigon
edz1: pla
 ldx ESIG
 bne edout
 lda EFIL
 jmp edout
edl3: cmp #$66
 bne edl4
 jsr edig
 pha
 beq edf1
 jsr sigon
edf1: pla
 ldx ESIG
 bne edout
 lda #$20
 jmp edout
edl4: cmp #$46
 bne edl5
 lda #1
 sta EFLA
 lda #$20
 jmp edout
edl5: cmp #$2E
 bne edl6
 jsr sigon
 lda #$2E
 jmp edout
edl6: ldx #3
edl6a: cmp edins,x
 beq edl7
 dex
 bpl edl6a
 jmp edl8
edl7: ldx ESIG
 bne edl7b
 lda EFLA
 bne edl7a
 lda EFIL
 jmp edout
edl7a: lda #$20
 jmp edout
edl7b: cmp #$42
 bne edout
 lda #$20
 jmp edout
edl8: cmp #$2B
 bne edl9
 lda ENEG
 beq edl8p
 lda #$2D
 jmp edout
edl8p: lda #$2B
 jmp edout
edl9: cmp #$2D
 bne edl10
 lda ENEG
 bne edl9m
 lda #$20
 jmp edout
edl9m: lda #$2D
 jmp edout
edl10: ldx #3
edl10a: cmp edcr,x
 beq edl11
 dex
 bpl edl10a
 jmp edout
edl11: lda ENEG
 bne edl12
 lda #$20
 jmp edout
edl12: lda edcr2,x
edout: jsr edtr
 ldy EP
 sta (P2),y
 inc EP
 jmp edlp
edins: .byte $2C,$42,$30,$2F
; V1.4: DECIMAL-POINT IS COMMA (DCF<>0): troca . e , na saida
edtr: ldx DCF
 beq et9
 cmp #$2E
 beq et1
 cmp #$2C
 bne et9
 lda #$2E
 rts
et1: lda #$2C
et9: rts
edcr: .byte $63,$72,$64,$62
edcr2: .byte $43,$52,$44,$42
; C=0 se o codigo A e posicao de digito (9 Z * f)
isdig: cmp #$39
 beq id1
 cmp #$5A
 beq id1
 cmp #$2A
 beq id1
 cmp #$66
 beq id1
 sec
 rts
id1: clc
 rts
; proximo digito -> A (caractere '0'-'9'), Z conforme o digito
edig: ldx EDI
 inc EDI
 lda #0
 cpx #36
 bcs eg1
 lda ACC,x
eg1: ora #$30
 cmp #$30
 rts
; liga a significancia; com cadeia flutuante, poe o simbolo na posicao anterior
sigon: lda ESIG
 bne so9
 lda #1
 sta ESIG
 lda EFLA
 beq so9
 ldy EP
 beq so9
 dey
 lda EFLT
 cmp #$24
 beq so2
 cmp #$2B
 bne so1
 lda ENEG
 beq so2b
 lda #$2D
 jmp so2
so1: lda ENEG
 beq so9
 lda #$2D
 jmp so2
so2b: lda #$2B
so2: sta (P2),y
so9: rts
