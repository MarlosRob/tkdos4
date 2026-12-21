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
 sta BNRG
 lda UFNC
 cmp #27
 bne bfn0
 inc BNRG
bfn0:
 ; V2.5: SECONDS-PAST-MIDNIGHT (26) nao tem argumentos
 lda UFNC
 cmp #26
 beq bn5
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
bner2: jmp opinv
BNRG: .byte 0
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
 ; V2.5: RANGE (27) = MAX - MIN: depois da passada do MAX faz a do MIN e subtrai
 cmp #27
 bne bn9a
 lda #22
 sta UFNC
 ldx BNE2
 jmp bn8
bn9a: cmp #22
 bne bn9b
 lda BNRG
 beq bn9b
 lda #0
 sta BNRG
 lda #3
 jsr emit
 jmp bn10
bn9b: lda UFNC
 cmp #23
 bcc bn10
 lda #11
 ldx UFNC
 jsr emitw
 ; V2.5: MEAN (25): a soma e dividida pela quantidade de argumentos (tabela(ALL) nao vale)
 lda UFNC
 cmp #25
 bne bn10
 lda BNM
 bne bner2
 lda NOPS
 sec
 sbc BNE2
 jsr emit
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
 cmp #27
 beq bnob
 cmp #25
 beq bnoa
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

; V2.5: nome(indice)(inicio:tamanho) com numeros: guarda inicio-1 e tamanho nos bytes +2/+3 do registro
srfm: lda RFW0
 sta W
 lda RFW1
 sta W+1
 ; olha a linha sem ler o simbolo (quem chamou pode ter guardado o simbolo atual)
 ldx LPOS
srfp: cpx LLEN
 bcs srf9
 lda LB,x
 inx
 cmp #$20
 beq srfp
 cmp #$28
 bne srf9
 jsr next
 lda W
 pha
 lda W+1
 pha
 jsr next
 jsr numv16
 bcs srfe
 lda X0
 beq srfe
 pha
 jsr next
 ldx LPOS
 lda LB-1,x
 cmp #$3A
 bne srfe
 jsr next
 jsr numv16
 bcs srfe
 jsr next
 lda TT
 cmp #T_RP
 bne srfe
 pla
 tax
 dex
 pla
 sta W+1
 pla
 sta W
 ; copia a entrada inteira para depois do registro (LSTASH), com endereco + inicio-1, tamanho novo e
 ; tipo alfanumerico; o registro passa a apontar a copia (descritor e conta do indice usam a copia)
 stx RFTS
 lda X0
 sta RFTL
 ldy #0
 lda (W),y
 sta W2
 iny
 lda (W),y
 sta W2+1
 lda LSTL
 sta (W),y
 dey
 lda LSTL
 sta (W),y
 lda LSTH
 iny
 sta (W),y
 lda LSTL
 sta W
 lda LSTH
 sta W+1
 ldy #0
 lda (W2),y
 sta RFTE
 tay
 dey
rfc1: lda (W2),y
 sta (W),y
 dey
 bpl rfc1
 ldy #4
 lda (W),y
 clc
 adc RFTS
 sta (W),y
 iny
 lda (W),y
 adc #0
 sta (W),y
 iny
 lda RFTL
 sta (W),y
 iny
 lda #0
 sta (W),y
 iny
 sta (W),y
 iny
 sta (W),y
 ldy #2
 lda #C_ALN
 sta (W),y
 lda LSTL
 clc
 adc RFTE
 sta LSTL
 bcc rfc2
 inc LSTH
rfc2: lda LSTH
 cmp #>LVST
 bcc rfc3
 lda #<mgrd
 ldx #>mgrd
 jmp cerrn
rfc3: lda RFW0
 sta W
 lda RFW1
 sta W+1
 rts
srf9: rts
srfe: lda #<mrfm
 ldx #>mrfm
 jmp cerr

; ================= V2.5: programas aninhados e IS INITIAL (chamados dos bancos 3 e da fase 2)
NCI: .byte 0
NCO: .byte 0
NBUF: .fill 11,0
ntab: .byte 0,11,22,33
; fim de uma unidade num IDENTIFICATION/PROGRAM-ID: le o resto do fonte e guarda os nomes dos PROGRAM-ID
nscan: lda W2
 pha
 lda W2+1
 pha
nsc0: jsr next
nsc1: lda TT
 beq nsc9
 cmp #T_KW
 bne nsc0
 lda TK
 cmp #K_PROGRAM_ID
 bne nsc0
 jsr next
 lda TT
 cmp #T_PER
 bne nsc3
 jsr next
nsc3: jsr nsadd
 jmp nsc0
nsc9: pla
 sta W2+1
 pla
 sta W2
 rts
nsadd: ldx #0
na1: lda #$A0
 cpx TL
 bcs na2
 lda TB,x
 ora #$80
 cmp #$E1
 bcc na2
 and #$DF
na2: sta NBUF,x
 inx
 cpx #11
 bne na1
 lda #<NBUF
 sta W2
 lda #>NBUF
 sta W2+1
 jsr nsfind
 bcc na9
 lda NESTP
 cmp #4
 bcs na9
 tax
 lda ntab,x
 tax
 ldy #0
na3: lda NBUF,y
 sta NSLN,x
 inx
 iny
 cpy #11
 bne na3
 inc NESTP
na9: rts
; C=0 se o nome de 11 letras em (W2) e de um programa aninhado do fonte
nsfind: lda #0
 sta NCI
nf1: lda NCI
 cmp NESTP
 bcs nf8
 tax
 lda ntab,x
 sta NCO
 ldy #0
nf2: ldx NCO
 lda NSLN,x
 cmp (W2),y
 bne nf3
 inc NCO
 iny
 cpy #11
 bne nf2
 clc
 rts
nf3: inc NCI
 jmp nf1
nf8: sec
 rts
; IS INITIAL: no inicio do corpo, JMP por cima de uma copia dos dados iniciais da unidade
; (CTO ate DIEL/DIEH) e lacos que a copiam de volta para os dados a cada CALL
DIL: .byte 0
DIH: .byte 0
DIGL: .byte 0
DIGH: .byte 0
DISL: .byte 0
DISH: .byte 0
dpini: lda #0
 sta INIF
 lda DIEL
 sec
 sbc CTO
 sta DIL
 lda DIEH
 sbc CTO+1
 sta DIH
 ora DIL
 beq di9
 lda #$4C
 jsr emit
 lda OP
 clc
 adc DIL
 tay
 lda OP+1
 adc DIH
 tax
 tya
 clc
 adc #2
 bcc di0a
 inx
di0a: jsr emitw
 lda OP
 sta DIGL
 lda OP+1
 sta DIGH
 lda CTO
 sta W
 sta DISL
 lda CTO+1
 sta W+1
 sta DISH
di1: ldy #0
 lda (W),y
 jsr emit
 inc W
 bne di2
 inc W+1
di2: lda W
 cmp DIEL
 bne di1
 lda W+1
 cmp DIEH
 bne di1
di3: ldx DIL
 dex
 lda DIH
 beq di5
 ldx #$FF
di5: txa
 pha
 lda #$A2
 jsr emit
 pla
 jsr emit
 lda #$BD
 jsr emit
 lda DIGL
 ldx DIGH
 jsr emitw
 lda #$9D
 jsr emit
 lda DISL
 ldx DISH
 jsr emitw
 lda #$CA
 jsr emit
 lda #$E0
 ldx #$FF
 jsr emitw
 lda #$D0
 ldx #$F5
 jsr emitw
 inc DIGH
 inc DISH
 lda DIH
 beq di9
 dec DIH
 lda DIH
 ora DIL
 bne di3
di9: rts
