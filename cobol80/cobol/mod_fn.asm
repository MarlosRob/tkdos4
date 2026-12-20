; ---- modulo FN (V1.4): FUNCTION em contas. r_calc codigo 11, depois o numero da funcao:
; 1 INTEGER (maior inteiro <= topo), 2 MOD (a b -> a - b*INTEGER(a/b)), 3 RANDOM (empilha 0 <= r < 1),
; 4 ORD (.word descritor: empilha codigo do 1o caractere + 1), 5 INTEGER-OF-DATE (topo AAAAMMDD -> dias desde 31/12/1600)
r_fn: jsr nxb
 cmp #1
 beq fnint
 cmp #2
 beq fnmod
 cmp #3
 bne rfn1
 jmp fnrnd
rfn1: cmp #4
 bne rfn3
 jmp fnord
rfn3: cmp #11
 beq fnrem
 cmp #12
 bne rfn4
 jmp fnnum
rfn4: cmp #13
 bne rfn2
 jmp fnrsd
rfn2: jmp fniod
; V2.3: REM (a b -> a - b*trunc(a/b), sinal do dividendo)
fnrem: jsr fndup
 jsr fndup
 jsr cdiv
 jsr setp
 jsr fni2
 jsr cmul
 jmp csub
; piso do topo: zera a fracao; negativo com fracao soma 1 ao modulo
fnint: jsr setp
 ldy #0
 lda (Q1),y
 beq fni2
 ldy #19
fni1: lda (Q1),y
 bne fni3
 iny
 cpy #37
 bne fni1
 beq fni2
fni3: ldy #18
fni4: lda (Q1),y
 clc
 adc #1
 cmp #10
 bcc fni5
 lda #0
 sta (Q1),y
 dey
 bne fni4
 beq fni2
fni5: sta (Q1),y
fni2: ldy #19
 lda #0
fni6: sta (Q1),y
 iny
 cpy #37
 bne fni6
 jmp nzs1
; a b -> a b a b -> a b q -> a b piso(q) -> a b*piso(q) -> a - b*piso(q)
fnmod: jsr fndup
 jsr fndup
 jsr cdiv
 jsr fnint
 jsr cmul
 jmp csub
; copia o segundo da pilha para um novo topo
fndup: jsr setp
 lda Q2
 sta Q3
 lda Q2+1
 sta Q3+1
 jsr fnpsh
 ldy #36
fnd1: lda (Q3),y
 sta (Q1),y
 dey
 bpl fnd1
 rts
; novo topo zerado (Q1)
fnpsh: lda DSP
 bne fnp0
 sta OVF
fnp0: cmp #8
 bcc fnp1
 lda #<mstk
 ldx #>mstk
 jmp rterr
fnp1: inc DSP
 jsr setp
 ldy #36
 lda #0
fnp2: sta (Q1),y
 dey
 bpl fnp2
 rts
; RANDOM: 9 casas decimais; gerador xorshift de 16 bits (a 1a vez mistura o relogio do TK-DOS)
FSDL: .byte $E1
FSDH: .byte $AC
FSDK: .byte 0
fnrnd: lda FSDK
 bne frn0
 inc FSDK
 lda $8006
 eor FSDL
 sta FSDL
 lda $8007
 eor FSDH
 ora #1
 sta FSDH
frn0: jsr fnpsh
 ldy #19
frn1: sty U7
 jsr fnxs
 ; digito = (byte * 10) / 256
 sta U1
 lda #0
 sta U2
 lda U1
 asl a
 rol U2
 sta U3
 lda U2
 sta U4
 lda U3
 asl a
 rol U2
 asl a
 rol U2
 clc
 adc U3
 lda U2
 adc U4
 ldy U7
 sta (Q1),y
 iny
 cpy #28
 bne frn1
 rts
fnxs: lda FSDH
 lsr a
 lda FSDL
 ror a
 eor FSDH
 sta FSDH
 ror a
 eor FSDL
 sta FSDL
 eor FSDH
 sta FSDH
 rts
; ORD(campo): codigo do 1o caractere + 1
fnord: jsr nxw
 sta D1
 stx D1+1
 jsr ld1
 ldy #0
 lda (P1),y
 sta U1
 jsr fnpsh
 lda U1
 clc
 adc #1
 sta BIN
 lda #0
 adc #0
 sta BIN+1
 lda #0
 sta BIN+2
 sta BIN+3
 jmp fnput
; BIN -> digitos inteiros do topo (Q1)
fnput: jsr bin2d
 jsr setp
 ldx #9
 ldy #18
fpu1: lda DGT,x
 sta (Q1),y
 dey
 dex
 bpl fpu1
 jmp nzs1
; ---- INTEGER-OF-DATE
FYL: .byte 0
FYH: .byte 0
FMM: .byte 0
FDD: .byte 0
FNL: .byte 0
FNH: .byte 0
FQL: .byte 0
FQH: .byte 0
FR: .byte 0
FLL: .byte 0
FLH: .byte 0
FLP: .byte 0
fcuml: .byte 0,31,59,90,120,151,181,212,243,273,48,78
fcumh: .byte 0,0,0,0,0,0,0,0,0,1,1,1
; 2 digitos do topo a partir de Y -> A
fn2d: lda (Q1),y
 asl a
 sta U1
 asl a
 asl a
 clc
 adc U1
 iny
 clc
 adc (Q1),y
 rts
fniod: jsr setp
 lda #0
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 ldy #11
fio1: sty U7
 lda (Q1),y
 jsr bmul10
 jsr setp
 ldy U7
 iny
 cpy #15
 bne fio1
 lda BIN
 sta FYL
 lda BIN+1
 sta FYH
 jsr fn2d
 sta FMM
 iny
 jsr fn2d
 sta FDD
 ; confere: ano >= 1601, mes 1-12, dia 1-31 (senao o resultado e zero)
 lda FYL
 cmp #<1601
 lda FYH
 sbc #>1601
 bcc fiz
 lda FMM
 beq fiz
 cmp #13
 bcs fiz
 lda FDD
 beq fiz
 cmp #32
 bcc fio2
fiz: lda #0
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 jsr setp
 ldy #36
 lda #0
fiz1: sta (Q1),y
 dey
 bpl fiz1
 rts
fio2: ; bissexto(ano)?
 lda #0
 sta FLP
 lda FYL
 and #3
 bne fio4
 lda FYL
 sta FNL
 lda FYH
 sta FNH
 jsr fd100
 lda FR
 bne fio3
 lda FQL
 and #3
 bne fio4
fio3: lda FMM
 cmp #3
 bcc fio4
 inc FLP
fio4: ; L(ano-1) = n/4 - n/100 + n/400
 lda FYL
 sec
 sbc #1
 sta FNL
 sta FLL
 lda FYH
 sbc #0
 sta FNH
 sta FLH
 lsr FLH
 ror FLL
 lsr FLH
 ror FLL
 jsr fd100
 lda FLL
 sec
 sbc FQL
 sta FLL
 lda FLH
 sbc FQH
 sta FLH
 lsr FQH
 ror FQL
 lsr FQH
 ror FQL
 lda FLL
 clc
 adc FQL
 sta FLL
 lda FLH
 adc FQH
 sta FLH
 ; menos L(1600) = 388
 lda FLL
 sec
 sbc #<388
 sta FLL
 lda FLH
 sbc #>388
 sta FLH
 ; BIN = 365 * (ano - 1601): BIN = 0, U0-U2 = ano-1601, multiplicador 365 em U3/U4
 lda FYL
 sec
 sbc #<1601
 sta U0
 lda FYH
 sbc #>1601
 sta U1
 lda #0
 sta U2
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 lda #<365
 sta U3
 lda #>365
 sta U4
fim1: lsr U4
 ror U3
 bcc fim2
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
fim2: asl U0
 rol U1
 rol U2
 lda U3
 ora U4
 bne fim1
 ; + L + dias antes do mes + bissexto + dia
 ldx FMM
 dex
 lda FLL
 clc
 adc fcuml,x
 sta FLL
 lda FLH
 adc fcumh,x
 sta FLH
 lda FLL
 clc
 adc FLP
 sta FLL
 bcc fim3
 inc FLH
fim3: lda FLL
 clc
 adc FDD
 sta FLL
 bcc fim4
 inc FLH
fim4: lda BIN
 clc
 adc FLL
 sta BIN
 lda BIN+1
 adc FLH
 sta BIN+1
 bcc fim5
 inc BIN+2
fim5: jsr setp
 ldy #36
 lda #0
fim6: sta (Q1),y
 dey
 bpl fim6
 jmp fnput
; FNL/FNH / 100 -> FQL/FQH, resto FR
fd100: lda #0
 sta FQL
 sta FQH
fdv1: lda FNL
 sec
 sbc #100
 tax
 lda FNH
 sbc #0
 bcc fdv9
 sta FNH
 stx FNL
 inc FQL
 bne fdv1
 inc FQH
 jmp fdv1
fdv9: lda FNL
 sta FR
 rts
; V2.3: RANDOM(semente): a semente vira o estado do gerador; tira a semente da pilha e empilha o sorteio
fnrsd: jsr setp
 lda #0
 sta FSDL
 sta FSDH
 ldy #36
frs1: lda (Q1),y
 eor FSDL
 asl a
 sta FSDL
 lda FSDH
 rol a
 adc (Q1),y
 sta FSDH
 dey
 bne frs1
 lda FSDL
 ora FSDH
 bne frs2
 inc FSDL
frs2: lda #1
 sta FSDK
 ldy #36
 lda #0
frs3: sta (Q1),y
 dey
 bpl frs3
 jsr fnrnd
 jmp cadd
; V2.3: NUMVAL(campo): espacos, sinal (- ou CR/DB), digitos com ponto decimal -> numero
NVN: .byte 0
NVI: .byte 0
NVD: .byte 0
NVF: .byte 0
NVY: .byte 0
fnnum: jsr nxw
 sta D1
 stx D1+1
 jsr ld1
 jsr fnpsh
 lda #0
 sta NVN
 sta NVI
 sta NVF
 ldy #0
nva1: cpy LN
 beq nva3
 lda (P1),y
 and #$7F
 cmp #$2E
 beq nva3
 cmp #$30
 bcc nva2
 cmp #$3A
 bcs nva2
 inc NVI
nva2: iny
 bne nva1
nva3: lda NVI
 cmp #19
 bcc nvb0
 lda #18
 sta NVI
nvb0: lda #19
 sec
 sbc NVI
 sta NVD
 ldy #0
nvb1: cpy LN
 beq nvb9
 lda (P1),y
 and #$7F
 cmp #$2D
 beq nvng
 cmp #$43
 beq nvng
 cmp #$44
 beq nvng
 cmp #$2E
 bne nvb2
 lda #19
 sta NVD
 sta NVF
 bne nvb5
nvb2: cmp #$30
 bcc nvb5
 cmp #$3A
 bcs nvb5
 and #$0F
 sty NVY
 ldy NVD
 cpy #37
 bcs nvb4
 ldx NVF
 bne nvb3
 cpy #19
 bcs nvb4
nvb3: sta (Q1),y
 inc NVD
nvb4: ldy NVY
 jmp nvb5
nvng: lda #$FF
 sta NVN
nvb5: iny
 bne nvb1
nvb9: ldy #0
 lda NVN
 sta (Q1),y
 jmp nzs1
