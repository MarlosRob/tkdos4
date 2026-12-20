; ================= V2.4: FUNCTION SUM/MAX/MIN(a b ... | tabela(ALL)), CHAR(n), DATE-OF-INTEGER(n)
; campo de trabalho como no bfnx; cada argumento: 1 desc (ou 11 16 tabela inteira); entre eles soma/MAX/MIN
BNE2: .byte 0
BNI: .byte 0
BNY: .byte 0
BNM: .byte 0
BNA: .word 0
BNB: .word 0
BNT: .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
bnbit: .byte 1,2,4,8,16,32,64,128
bfnn: lda #16
 jsr usem
 lda NOPS
 sta BNE2
 lda #0
 sta BNM
 jsr next
 lda TT
 cmp #T_LP
 bne bner
bn1: jsr next
 lda TT
 cmp #T_RP
 beq bn5
 cmp #T_OTH
 beq bn1
 cmp #T_ID
 bne bn3
 jsr isall
 bcs bn3
 jsr symfind
 bcs bner
 lda NOPS
 sec
 sbc BNE2
 cmp #8
 bcs bner
 tax
 asl a
 tay
 lda SP_
 sta BNT,y
 lda SP_+1
 sta BNT+1,y
 lda bnbit,x
 ora BNM
 sta BNM
 lda #0
 ldx SP_
 ldy SP_+1
 jsr addop
 jsr next
 jsr next
 jsr next
 jmp bn1
bn3: jsr operand
 bcc bn1
bner: jmp opinv
bn5: jsr fixops
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta BNA
 lda OP+1
 sta BNA+1
 lda UFNC
 cmp #23
 beq bnc
 ldx #27
bn6: lda #$30
 jsr emit
 dex
 bne bn6
 lda OP
 sta FNDL
 sta BNB
 lda OP+1
 sta FNDH
 sta BNB+1
 lda BNA
 ldx BNA+1
 jsr emitw
 lda #27
 ldx #0
 jsr emitw
 lda #C_NUM+$40
 jsr emit
 lda #9
 jmp bn7
; CHAR: COMP de 2 bytes (codigo no 1o byte) e o resultado e 1 letra nesse byte
bnc: lda #0
 tax
 jsr emitw
 lda OP
 sta BNB
 lda OP+1
 sta BNB+1
 lda BNA
 ldx BNA+1
 jsr emitw
 lda #2
 ldx #0
 jsr emitw
 lda #C_NUM+$80
 jsr emit
 lda #0
 jsr emit
 lda #0
 tax
 jsr emitw
 lda OP
 sta FNDL
 lda OP+1
 sta FNDH
 lda BNA
 ldx BNA+1
 jsr emitw
 lda #1
 ldx #0
 jsr emitw
 lda #C_ALN
 jsr emit
 lda #0
bn7: jsr emit
 lda #0
 tax
 jsr emitw
 jsr rfclo
 lda #$20
 jsr emit
 lda #<R_r_calc
 ldx #>R_r_calc
 jsr emitw
 ldx BNE2
bn8: cpx NOPS
 beq bn9
 stx BNI
 txa
 sec
 sbc BNE2
 tay
 lda bnbit,y
 and BNM
 bne bnall
 lda #1
 jsr emit
 ldx BNI
 jsr opw
 jmp bnop
bnall: tya
 asl a
 tay
 lda BNT,y
 sta W2
 lda BNT+1,y
 sta W2+1
 lda #11
 ldx #16
 jsr emitw
 ldx BNI
 jsr opw
 ; registro do 1o indice: [dono][qtd]; passo = tamanho do dono
 jsr gext
 asl a
 asl a
 sta X0
 tya
 sec
 sbc X0
 sta BNY
 tay
 iny
 iny
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr emitw
 ldy BNY
 lda (W2),y
 pha
 iny
 lda (W2),y
 sta W2+1
 pla
 sta W2
 ldy #6
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr emitw
 jsr bnopc
 jsr emit
bnop: lda BNI
 cmp BNE2
 beq bnnx
 jsr bnopc
 cmp #2
 beq bnop2
 pha
 lda #11
 jsr emit
 pla
bnop2: jsr emit
bnnx: ldx BNI
 inx
 jmp bn8
bn9: lda UFNC
 cmp #23
 bcc bn10
 lda #11
 ldx UFNC
 jsr emitw
bn10: lda #8
 jsr emit
 lda BNB
 ldx BNB+1
 jsr emitw
 lda #0
 tax
 jsr emitw
 lda BNE2
 sta NOPS
 lda #2
 sta FNRC
 rts
; conta entre os argumentos: SUM 2 (soma), MAX 14, MIN 15
bnopc: lda UFNC
 cmp #21
 bcc bnoa
 beq bnob
 lda #15
 rts
bnob: lda #14
 rts
bnoa: lda #2
 rts
; C=0 se depois do nome vem ( ALL ) na linha
isall: ldx LPOS
 jsr isasp
 cmp #$28
 bne isan
 inx
 jsr isasp
 and #$DF
 cmp #$41
 bne isan
 lda LB+1,x
 and #$DF
 cmp #$4C
 bne isan
 lda LB+2,x
 and #$DF
 cmp #$4C
 bne isan
 inx
 inx
 inx
 jsr isasp
 cmp #$29
 bne isan
 clc
 rts
isan: sec
 rts
isasp: lda LB,x
 cmp #$20
 bne isa9
 inx
 cpx LLEN
 bcc isasp
isa9: rts
; ================= V2.4: pedaco de campo com inicio nome + n / nome - n: RFOL/RFOH = n com sinal
RFNG: .byte 0
rfoff: lda #0
 sta RFOL
 sta RFOH
 sta RFNG
 jsr next
 lda TT
 cmp #T_PLUS
 beq rfo1
 cmp #T_MIN
 beq rfo0
 cmp #T_NUM
 bne rfo8
 ldx #1
 lda TB
 cmp #$2B
 beq rfo2
 cmp #$2D
 bne rfo8
 inc RFNG
 bne rfo2
rfo0: inc RFNG
rfo1: jsr next
 lda TT
 cmp #T_NUM
 bne rfoe
 ldx #0
rfo2: jsr numv16x
 bcs rfoe
 lda RFNG
 beq rfo3
 lda #0
 sec
 sbc X0
 sta X0
 lda #0
 sbc X1
 sta X1
rfo3: lda X0
 sta RFOL
 lda X1
 sta RFOH
 rts
rfo8: jmp unget
rfoe: jmp opinv
