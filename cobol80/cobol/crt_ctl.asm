; ================= condicoes
; JSR r_rel / .word a / .word b / .byte mascara (bit0 menor, bit1 igual, bit2 maior) -> A<>0 se verdadeiro
r_rel: jsr getp
 jsr nxw
 sta D1
 stx D1+1
 jsr nxw
 sta D2
 stx D2+1
 jsr nxb
 sta U6
 jsr relc
 tax
 lda #1
rr1: dex
 bmi rr2
 asl a
 jmp rr1
rr2: and U6
 sta U6
 jmp rtpa
; volta depois dos parametros com A = U6 (Z conforme)
rtpa: lda RP+1
 pha
 lda RP
 pha
 lda U6
 rts
; relc: compara D1 com D2 -> A (0 menor, 1 igual, 2 maior)
relc: jsr isnum1
 bcs rlal
 jsr isnum2
 bcs rlal
 ; numerica: pela pilha de calculo
 lda #0
 sta DSP
 lda D2
 pha
 lda D2+1
 pha
 jsr unpack
 jsr cpu2b
 pla
 sta D1+1
 pla
 sta D1
 jsr unpack
 jsr cpu2b
 jsr ccmp
 lda CMPR
 rts
; C=0 se D1 e numerico ou ZERO
isnum1: lda D1
 ldx D1+1
 jmp isn
isnum2: lda D2
 ldx D2+1
isn: cmp #<d_zero
 bne isn1
 cpx #>d_zero
 beq isy
isn1: sta Q3
 stx Q3+1
 ldy #4
 lda (Q3),y
 and #7
 cmp #C_NUM
 beq isy
 sec
 rts
isy: clc
 rts
; alfanumerica: o menor completa com espacos; figurativa repete
; (COMP/COMP-3 viram texto: b em TXB2/TD3, a em TXB/TD2)
rlal: jsr swd
 jsr cvsrc
 lda D1
 cmp #<TD2
 bne ral1
 ldy #19
ral0: lda TXB,y
 sta TXB2,y
 dey
 bpl ral0
 ldy #7
ral0b: lda TD2,y
 sta TD3,y
 dey
 bpl ral0b
 lda #<TXB2
 sta TD3
 lda #>TXB2
 sta TD3+1
 lda #<TD3
 sta D1
 lda #>TD3
 sta D1+1
ral1: jsr swd
 jsr cvsrc
 lda D1
 sta Q1
 lda D1+1
 sta Q1+1
 lda D2
 sta Q2
 lda D2+1
 sta Q2+1
 ; Q1 = desc a, Q2 = desc b
 ldy #0
 lda (Q1),y
 sta P1
 iny
 lda (Q1),y
 sta P1+1
 iny
 lda (Q1),y
 sta T0
 ldy #0
 lda (Q2),y
 sta P2
 iny
 lda (Q2),y
 sta P2+1
 iny
 lda (Q2),y
 sta T1
 ; tamanho maior
 lda T0
 cmp T1
 bcs ral2
 lda T1
ral2: sta T2
 ldy #4
 lda (Q1),y
 and #7
 sta U0
 lda (Q2),y
 and #7
 sta U1
 lda #0
 sta U2
 sta U3
 sta U4
ral3: lda U4
 cmp T2
 bne ral4
 lda #1
 rts
ral4: ; caractere de a
 ldx U0
 lda U2
 ldy T0
 jsr alch1
 sta U5
 ldx U1
 lda U3
 ldy T1
 jsr alch2
 cmp U5
 beq ral5
 bcc ral6
 lda #0
 rts
ral6: lda #2
 rts
ral5: inc U2
 lda U2
 cmp T0
 bcc ral7
 lda U0
 cmp #C_FIG
 bne ral7
 lda #0
 sta U2
ral7: inc U3
 lda U3
 cmp T1
 bcc ral8
 lda U1
 cmp #C_FIG
 bne ral8
 lda #0
 sta U3
ral8: inc U4
 jmp ral3
; caractere na posicao A do operando (P1 tam Y / P2 tam Y), espaco alem do fim
alch1: sty Q3
 cmp Q3
 bcs alsp
 tay
 lda (P1),y
 rts
alch2: sty Q3
 cmp Q3
 bcs alsp
 tay
 lda (P2),y
 rts
alsp: lda #$20
 rts
swd: ldx #1
sw0: lda D1,x
 ldy D2,x
 sta D2,x
 sty D1,x
 dex
 bpl sw0
 rts
; empilha ACC/ASGN (para comparacoes)
cpu2b: inc DSP
 jsr setp
 ldy #0
 lda ASGN
 sta (Q1),y
 ldx #0
cpb1: lda ACC,x
 iny
 sta (Q1),y
 inx
 cpx #36
 bne cpb1
 jmp nzs1
; JSR r_class / .word d / .byte tipo (0 NUMERIC, 1 ALPHABETIC) -> A<>0 se verdadeiro
r_class: jsr getp
 jsr nxw
 sta D1
 stx D1+1
 jsr nxb
 sta U6
 jsr ld1
 ldy #4
 lda (D1),y
 sta T1
 lda U6
 bne rca
 ; NUMERIC
 lda T1
 bmi rcy
 and #$20
 bne rcpk
 ldy #0
rcn1: cpy LN
 beq rcy
 lda (P1),y
 iny
 cpy LN
 bne rcn2
 ; ultimo: aceita sinal embutido se o item tem S
 tax
 lda T1
 and #$40
 beq rcn1b
 txa
 and #$F0
 cmp #$70
 beq rcy
rcn1b: txa
rcn2: cmp #$30
 bcc rcno
 cmp #$3A
 bcs rcno
 jmp rcn1
rcpk: ; COMP-3: digitos 0-9 e sinal valido
 ldy #0
rcp1: lda (P1),y
 tax
 lsr a
 lsr a
 lsr a
 lsr a
 cmp #10
 bcs rcno
 iny
 txa
 and #$0F
 cpy LN
 beq rcp2
 cmp #10
 bcs rcno
 jmp rcp1
rcp2: cmp #10
 bcc rcno
 jmp rcy
rca: ; ALPHABETIC (1), -UPPER (2): A-Z e espaco; -LOWER (3): a-z e espaco; 4 = classe: .word tabela [n][de,ate]...
 cmp #4
 beq rcu
 ldx #$41
 cmp #3
 bne rca0
 ldx #$61
rca0: stx Q1
 ldy #0
rca1: cpy LN
 beq rcy
 lda (P1),y
 iny
 cmp #$20
 beq rca1
 sec
 sbc Q1
 cmp #26
 bcc rca1
 bcs rcno
rcu: jsr nxw
 sta Q2
 stx Q2+1
 ldy #0
 sty Q1
rcu1: ldy Q1
 cpy LN
 beq rcy
 inc Q1
 lda (P1),y
 sta T2
 ldy #0
 lda (Q2),y
 tax
rcu2: iny
 lda T2
 cmp (Q2),y
 iny
 bcc rcu3
 lda (Q2),y
 cmp T2
 bcs rcu1
rcu3: dex
 bne rcu2
rcno: lda #0
 jmp rcx
rcy: lda #1
rcx: sta U6
 jmp rtpa
; ================= PERFORM
; JSR r_perf / .word saida / .word inicio   (volta para depois dos parametros)
r_perf: jsr getp
 jsr nxw
 sta Q1
 stx Q1+1
 jsr nxw
 sta Q2
 stx Q2+1
 ldx PSP
 cpx #252
 bcc pf1
 lda #<mpf
 ldx #>mpf
 jmp rterr
pf1: lda Q1
 sta PSTK,x
 lda Q1+1
 sta PSTK+1,x
 ldy #0
 lda (Q1),y
 sta PSTK+2,x
 iny
 lda (Q1),y
 sta PSTK+3,x
 inx
 inx
 inx
 inx
 stx PSP
 ; saida := endereco de retorno (depois dos parametros)
 lda RP
 clc
 adc #1
 ldy #0
 sta (Q1),y
 lda RP+1
 adc #0
 iny
 sta (Q1),y
 jmp (Q2)
; fim de paragrafo/secao: JSR r_pend / .word saida
r_pend: jsr getp
 jsr nxw
 sta Q1
 stx Q1+1
 ldy #0
 lda (Q1),y
 iny
 ora (Q1),y
 bne pe1
 jmp retp
pe1: lda (Q1),y
 sta Q2+1
 dey
 lda (Q1),y
 sta Q2
 ; desempilha: restaura o valor antigo da saida
 ldx PSP
 dex
 dex
 dex
 dex
 stx PSP
 lda PSTK,x
 sta Q1
 lda PSTK+1,x
 sta Q1+1
 lda PSTK+2,x
 ldy #0
 sta (Q1),y
 lda PSTK+3,x
 iny
 sta (Q1),y
 jmp (Q2)
; JSR r_tset / .word valor / .word contador (inteiro 16 bits)
r_tset: jsr getp
 jsr nxw
 sta D1
 stx D1+1
 jsr nxw
 sta Q1
 stx Q1+1
 jsr unpack
 lda #0
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 ldx #13
ts1: lda ACC,x
 stx U6
 jsr bmul10
 ldx U6
 inx
 cpx #18
 bne ts1
 lda ASGN
 bne ts2
 lda BIN+2
 ora BIN+3
 beq ts3
 lda #$FF
 sta BIN
 sta BIN+1
 jmp ts3
ts2: lda #0
 sta BIN
 sta BIN+1
ts3: ldy #0
 lda BIN
 sta (Q1),y
 iny
 lda BIN+1
 sta (Q1),y
 jmp retp
; JSR r_times / .word contador / .word fim  (se zero vai para fim; senao decrementa)
r_times: jsr getp
 jsr nxw
 sta Q1
 stx Q1+1
 jsr nxw
 sta Q2
 stx Q2+1
 ldy #0
 lda (Q1),y
 iny
 ora (Q1),y
 bne tm1
 jmp (Q2)
tm1: dey
 lda (Q1),y
 bne tm2
 iny
 lda (Q1),y
 sec
 sbc #1
 sta (Q1),y
 dey
tm2: lda (Q1),y
 sec
 sbc #1
 sta (Q1),y
 jmp retp
; GO TO ... DEPENDING ON: JSR r_godep / .word valor / .byte n / .word p1..pn
r_godep: jsr getp
 jsr nxw
 sta D1
 stx D1+1
 jsr nxb
 sta U5
 jsr unpack
 ; valor inteiro (ate 255) dos digitos 15-17
 lda ASGN
 bne gd9
 lda ACC+15
 bne gd9
 lda ACC+16
 tax
 lda ACC+17
gd1: dex
 bmi gd2
 clc
 adc #10
 jmp gd1
gd2: sta U6
 beq gd9
 cmp U5
 beq gd3
 bcs gd9
gd3: ; pula para o U6-esimo endereco
 asl a
 tay
 dey
 lda (RP),y
 sta Q2
 iny
 lda (RP),y
 sta Q2+1
 jmp (Q2)
gd9: ; fora da faixa: segue depois da lista
 lda U5
 asl a
 clc
 adc RP
 sta RP
 bcc gd10
 inc RP+1
gd10: jmp retp
mpf: .asc "ERRO: PERFORM ANINHADO DEMAIS"
 .byte 0
