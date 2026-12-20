; ================= calculo decimal: pilha de numeros de 37 bytes [sinal][36 digitos]
; JSR r_calc / bytecode: 1 w push | 2 add | 3 sub | 4 mul | 5 div | 6 pow | 7 neg
;                        8 w f store (f: bit0 ROUNDED, bit1 tem SIZE ERROR) | 9 pop | 10 cmp | 0 fim
; ao sair: A = CMPR (0 menor, 1 igual, 2 maior), SZF = houve estouro em algum destino
r_calc: jsr getp
 lda #0
 sta SZF
 sta DSP
rc1: jsr nxb
 bne rc2
 jmp retp
rc2: asl a
 tax
 lda rctab-2,x
 sta Q3
 lda rctab-1,x
 sta Q3+1
 jsr rcj
 jmp rc1
rcj: jmp (Q3)
rctab: .word cpush,cadd,csub,cmul,cdiv,cpow,cneg,cstore,cpop,ccmp,v_r_fn
; Q1 = topo, Q2 = segundo
setp: ldx DSP
 lda #<DSTK
 sta Q1
 lda #>DSTK
 sta Q1+1
sp1: dex
 beq sp2
 lda Q1
 clc
 adc #37
 sta Q1
 bcc sp1
 inc Q1+1
 jmp sp1
sp2: lda Q1
 sec
 sbc #37
 sta Q2
 lda Q1+1
 sbc #0
 sta Q2+1
 rts
cpush: jsr nxw
 sta D1
 stx D1+1
cpshd: lda DSP
 bne cpu1
 sta OVF
cpu1: cmp #8
 bcc cpu2
 lda #<mstk
 ldx #>mstk
 jmp rterr
cpu2: jsr unpack
 inc DSP
 jsr setp
 ; ACC/ASGN -> topo
 ldy #0
 lda ASGN
 sta (Q1),y
 ldx #0
cpu3: lda ACC,x
 iny
 sta (Q1),y
 inx
 cpx #36
 bne cpu3
 jmp nzs1
cpop: dec DSP
 rts
; topo -> ACC/ASGN
tacc: jsr setp
 ldy #0
 lda (Q1),y
 sta ASGN
 ldx #0
ta1: iny
 lda (Q1),y
 sta ACC,x
 inx
 cpx #36
 bne ta1
 rts
; zera o sinal se a entrada Q1 for zero
nzs1: ldy #36
 lda #0
nz1: ora (Q1),y
 dey
 bne nz1
 tax
 bne nz2
 sta (Q1),y
nz2: rts
nzs2: ldy #36
 lda #0
nz3: ora (Q2),y
 dey
 bne nz3
 tax
 bne nz4
 sta (Q2),y
nz4: rts
cneg: jsr setp
 ldy #0
 lda (Q1),y
 eor #$FF
 sta (Q1),y
 jmp nzs1
csub: jsr cneg
cadd: jsr setp
 ldy #0
 lda (Q1),y
 cmp (Q2),y
 bne ca2
 ; mesmos sinais: soma as magnitudes em Q2
 ldy #36
 clc
ca1: lda (Q2),y
 adc (Q1),y
 cmp #10
 bcc ca1b
 sbc #10
ca1b: sta (Q2),y
 dey
 bne ca1
 bcc ca9
 lda #1
 sta OVF
 jmp ca9
ca2: jsr cmpm
 bcs ca3
 jsr swape
ca3: ; Q2 = |Q2| - |Q1|
 ldy #36
 sec
ca4: lda (Q2),y
 sbc (Q1),y
 bcs ca5
 adc #10
 clc
ca5: sta (Q2),y
 dey
 bne ca4
ca9: dec DSP
 jsr setp
 jmp nzs1
; C=1 se |Q2| >= |Q1|
cmpm: ldy #1
cm1: lda (Q2),y
 cmp (Q1),y
 bne cm2
 iny
 cpy #37
 bne cm1
 sec
cm2: rts
; troca as entradas Q1 e Q2
swape: ldy #36
sw1: lda (Q1),y
 tax
 lda (Q2),y
 sta (Q1),y
 txa
 sta (Q2),y
 dey
 bpl sw1
 rts
; comparacao: CMPR = Q2 ? Q1 (0 menor, 1 igual, 2 maior); tira os dois
ccmp: jsr setp
 ldy #0
 lda (Q1),y
 cmp (Q2),y
 beq cc2
 ; sinais diferentes: o positivo e maior
 lda (Q2),y
 bne cclt
ccgt: lda #2
 jmp cc9
cclt: lda #0
 jmp cc9
cc2: jsr cmpm
 beq cceq
 ; |Q2| >< |Q1|; com sinal negativo inverte
 lda #0
 rol a
 ldy #0
 eor (Q1),y
 and #1
 bne ccgt
 jmp cclt
cceq: lda #1
cc9: sta CMPR
 dec DSP
 dec DSP
 rts
; ---- multiplicacao: Q2 = Q2 * Q1
cmul: jsr setp
 ldx #71
 lda #0
cmu0: sta PROD,x
 dex
 bpl cmu0
 ; primeiro digito nao zero de Q2 (b)
 ldy #1
cmu1: lda (Q2),y
 bne cmu2
 iny
 cpy #37
 bne cmu1
 jmp cmu9
cmu2: sty U5
 ldy #36
 sty U0
cmu3: ldy U0
 lda (Q1),y
 beq cmu7
 sta U1
 lda #0
 sta U2
 ; posicao no produto: i + j + 1 com i=U0-1, j=36-1 -> U0+35 (base 0) ... percorre j
 lda U0
 clc
 adc #35
 sta U3
 ldy #36
cmu4: lda (Q2),y
 ; A = a * b
 ldx U1
 sta U4
 lda #0
cmu5: clc
 adc U4
 dex
 bne cmu5
 clc
 adc U2
 ldx U3
 clc
 adc PROD,x
 ldx #0
cmu6: cmp #10
 bcc cmu6b
 sbc #10
 inx
 jmp cmu6
cmu6b: stx U2
 ldx U3
 sta PROD,x
 dec U3
 dey
 cpy U5
 bcs cmu4
 ldx U3
 lda U2
 sta PROD,x
cmu7: dec U0
 bne cmu3
cmu9: ; estouro se PROD[0..17] nao zero; resultado PROD[18..53]
 ldx #17
cmu10: lda PROD,x
 beq cmu11
 lda #1
 sta OVF
cmu11: dex
 bpl cmu10
 ldy #0
 lda (Q2),y
 eor (Q1),y
 sta (Q2),y
 ldx #18
 ldy #1
cmu12: lda PROD,x
 sta (Q2),y
 inx
 iny
 cpy #37
 bne cmu12
 dec DSP
 jsr setp
 jmp nzs1
; ---- divisao: Q2 = Q2 / Q1 (18 decimais, truncado)
cdiv: jsr setp
 ldy #1
cd1: lda (Q1),y
 bne cd2
 iny
 cpy #37
 bne cd1
 ; divisao por zero: estouro, resultado zero
 lda #1
 sta OVF
 ldy #36
 lda #0
cd1b: sta (Q2),y
 dey
 bpl cd1b
 jmp cd9
cd2: dey
 sty U5
 ldx #36
 lda #0
cd3: sta RW,x
 dex
 bpl cd3
 lda #0
 sta U0
cd4: ; desloca RW[U5..36] uma casa e poe o proximo digito do dividendo
 ldx U5
cd5: lda RW+1,x
 sta RW,x
 inx
 cpx #36
 bne cd5
 lda #0
 ldy U0
 cpy #36
 bcs cd6
 iny
 lda (Q2),y
cd6: sta RW+36
 lda #0
 sta U1
cd7: ; RW >= divisor?  RW[U5] vs 0, RW[k+1] vs d[k] (k=U5..35)
 ldx U5
 lda RW,x
 bne cd8
 ldy U5
 iny
cd7a: lda RW+1,x
 cmp (Q1),y
 bne cd7b
 inx
 iny
 cpy #37
 bne cd7a
 jmp cd8
cd7b: bcc cd10
cd8: ; RW = RW - divisor
 lda #36
 sec
 sbc U5
 sta U3
 ldx #35
 ldy #36
 sec
cd8a: lda RW+1,x
 sbc (Q1),y
 bcs cd8b
 adc #10
 clc
cd8b: sta RW+1,x
 dey
 dex
 dec U3
 bne cd8a
 ldx U5
 lda RW,x
 sbc #0
 sta RW,x
 inc U1
 jmp cd7
cd10: ; digito do quociente U1 na posicao U0
 lda U0
 cmp #18
 bcs cd11
 lda U1
 beq cd12
 lda #1
 sta OVF
 jmp cd12
cd11: sec
 sbc #17
 tay
 lda U1
 sta (Q2),y
cd12: inc U0
 lda U0
 cmp #54
 bne cd4
 ldy #0
 lda (Q2),y
 eor (Q1),y
 sta (Q2),y
cd9: dec DSP
 jsr setp
 jmp nzs1
; ---- potencia: Q2 = Q2 ** inteiro(Q1)
cpow: jsr setp
 ; expoente: digitos inteiros 16,17 (ate 99)
 ldy #18
 lda (Q1),y
 sta U6
 dey
 lda (Q1),y
 tax
 beq cpw1
cpw0: lda U6
 clc
 adc #10
 sta U6
 dex
 bne cpw0
cpw1: ldy #0
 lda (Q1),y
 sta U7
 ; topo := 1
 ldy #36
 lda #0
cpw2: sta (Q1),y
 dey
 bpl cpw2
 ldy #18
 lda #1
 sta (Q1),y
cpw3: lda U6
 beq cpw5
 dec U6
 ; [b, r] -> [b, r, b] -> mul -> [b, r*b]
 lda DSP
 cmp #8
 bcc cpw4
 lda #<mstk
 ldx #>mstk
 jmp rterr
cpw4: jsr setp
 lda Q2
 sta Q3
 lda Q2+1
 sta Q3+1
 inc DSP
 jsr setp
 ldy #36
cpw4a: lda (Q3),y
 sta (Q1),y
 dey
 bpl cpw4a
 lda U6
 pha
 lda U7
 pha
 jsr cmul
 pla
 sta U7
 pla
 sta U6
 jmp cpw3
cpw5: ; [b, r] -> [r]
 jsr setp
 jsr swape
 dec DSP
 lda U7
 beq cpw6
 ; expoente negativo: 1 / r
 inc DSP
 jsr setp
 ldy #36
 lda #0
cpw5a: sta (Q1),y
 dey
 bpl cpw5a
 ldy #18
 lda #1
 sta (Q1),y
 jsr swape
 jmp cdiv
cpw6: rts
; ---- guarda o topo no destino (sem tirar): 8 w f
cstore: jsr nxw
 sta D2
 stx D2+1
 jsr nxb
 sta U6
 jsr tacc
 ; digitos (n) e escala (s) do destino
 jsr dstdig
 ldy #5
 lda (D2),y
 sta U4
 ; ROUNDED
 lda U6
 and #1
 beq cs3
 lda U4
 cmp #18
 bcs cs3
 clc
 adc #18
 tax
 lda ACC,x
 cmp #5
 bcc cs3
 dex
cs1: inc ACC,x
 lda ACC,x
 cmp #10
 bcc cs3
 lda #0
 sta ACC,x
 dex
 bpl cs1
 lda #1
 sta OVF
cs3: ; estouro: ACC[0 .. 17-(n-s)] tem de ser zero
 lda U5
 sec
 sbc U4
 sta U3
 lda #18
 sec
 sbc U3
 tax
 lda OVF
 bne cs6
cs4: dex
 bmi cs8
 lda ACC,x
 beq cs4
cs6: lda #1
 sta SZF
 lda U6
 and #2
 bne cs9
cs8: jmp pack
cs9: rts
; U5 = digitos do destino D2
dstdig: ldy #4
 lda (D2),y
 tax
 and #7
 cmp #C_NED
 beq dd2
 txa
 and #$A0
 beq dd1
 ldy #6
 lda (D2),y
 sta U5
 rts
dd1: ldy #2
 lda (D2),y
 sta U5
 rts
dd2: ldy #6
 lda (D2),y
 sta Q3
 iny
 lda (D2),y
 sta Q3+1
 ldy #2
 lda (D2),y
 tax
 lda #0
 sta U5
 ldy #1
dd3: lda (Q3),y
 jsr isdig
 bcs dd4
 inc U5
dd4: iny
 dex
 bne dd3
 rts
mstk: .asc "ERRO: CALCULO COMPLEXO DEMAIS"
 .byte 0
