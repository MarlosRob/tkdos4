; ---- modulo TXT: INSPECT, STRING, UNSTRING
LPC = $0EA0
; ---- utilitarios
; Q3 = registro (10 bytes) da clausula ICK
iclr: lda ICK
 asl a
 sta IW
 asl a
 asl a
 clc
 adc IW
 clc
 adc ICB
 sta Q3
 lda ICB+1
 adc #0
 sta Q3+1
 rts
; X = ICK*8 (estado da clausula em IST)
ist: lda ICK
 asl a
 asl a
 asl a
 tax
 rts
; descritor da palavra em (Q3),Y -> P1/LN (LN ate 255). Z=1 se a palavra e zero
idsc: lda (Q3),y
 sta D1
 iny
 lda (Q3),y
 sta D1+1
 ora D1
 beq idz
ld1c: jsr ld1
 lda LN+1
 beq idd
 lda #255
 sta LN
idd: lda #1
idz: rts
; primeira ocorrencia do padrao P1/LN no texto ISA/ISL -> A (ISL se nao achou)
ifind: lda #0
 sta IX1
if1: lda IX1
 clc
 adc LN
 bcs ifn
 cmp ISL
 beq if2
 bcs ifn
if2: jsr imat
 beq ifok
 inc IX1
 jmp if1
ifn: lda ISL
 rts
ifok: lda IX1
 rts
; compara P1/LN com o texto na posicao IX1 -> Z=1 se igual
imat: lda ISA
 clc
 adc IX1
 sta P2
 lda ISA+1
 adc #0
 sta P2+1
 ldy #0
im1: cpy LN
 beq imok
 lda (P1),y
 cmp (P2),y
 bne imno
 iny
 jmp im1
imok: lda #0
imno: rts
; soma 1 a parte inteira do ACC
accinc: ldx #17
ac1: inc ACC,x
 lda ACC,x
 cmp #10
 bcc ac2
 lda #0
 sta ACC,x
 dex
 bpl ac1
ac2: rts
; grava o inteiro A(lo)/X(hi) no campo do descritor D2
stint: sta BIN
 stx BIN+1
 lda #0
 sta BIN+2
 sta BIN+3
 sta ASGN
 ldx #35
si0: sta ACC,x
 dex
 bpl si0
 jsr bin2d
 ldx #9
si1: lda DGT,x
 sta ACC+8,x
 dex
 bpl si1
 jmp pack
; valor inteiro do campo D1 -> SBV ; C=1 se negativo ou grande
; soma ICT (16 bits) ao campo D2 (contador)
addcnt: lda D2
 sta D1
 lda D2+1
 sta D1+1
 lda D2
 pha
 lda D2+1
 pha
 jsr unpack
ad1: lda ICT
 ora ICT+1
 beq ad3
 jsr accinc
 lda ICT
 bne ad2
 dec ICT+1
ad2: dec ICT
 jmp ad1
ad3: pla
 sta D2+1
 pla
 sta D2
 jmp pack

; ---- INSPECT: JSR r_insp / .word sujeito / clausulas [tipo][contador][padrao][por][ba][inicial] / 0
; tipo: 1 TALLYING CHARACTERS, 2 ALL, 3 LEADING; 4 REPLACING CHARACTERS, 5 ALL, 6 LEADING, 7 FIRST ; ba: 1 BEFORE, 2 AFTER
r_insp: jsr getp
 jsr nxw
 sta D1
 stx D1+1
 jsr ld1
 lda P1
 sta ISA
 lda P1+1
 sta ISA+1
 lda LN
 ldx LN+1
 beq ri0
 lda #255
ri0: sta ISL
 lda RP
 clc
 adc #1
 sta ICB
 lda RP+1
 adc #0
 sta ICB+1
 lda #0
 sta ICK
xri1: jsr iclr
 ldy #0
 lda (Q3),y
 beq ri5
 jsr ist
 lda #0
 sta IST,x
 sta IST+2,x
 sta IST+3,x
 lda #1
 sta IST+4,x
 lda ISL
 sta IST+1,x
 ldy #7
 lda (Q3),y
 beq ri4
 sta IX3
 ldy #8
 jsr idsc
 beq ri4
 jsr ifind
 sta IX2
 jsr ist
 lda IX3
 cmp #1
 bne ri3
 lda IX2
 sta IST+1,x
 jmp ri4
ri3: lda IX2
 cmp ISL
 beq ri3b
 clc
 adc LN
ri3b: sta IST,x
ri4: inc ICK
 jmp xri1
ri5: lda ICK
 sta ICN
 lda Q3
 sta RP
 lda Q3+1
 sta RP+1
 ; varredura da esquerda para a direita
 lda #0
 sta IPOS
xrs1: lda IPOS
 cmp ISL
 bcc rs2
 jmp rfin
rs2: lda #$FF
 sta IMK
 lda #0
 sta ICK
rs3: lda ICK
 cmp ICN
 bcc rs4
 jsr lead
 inc IPOS
 jmp xrs1
rs4: jsr ist
 lda IST+4,x
 beq rsnx
 lda IPOS
 cmp IST,x
 bcc rsnx
 cmp IST+1,x
 bcs rsnx
 jsr iclr
 ldy #0
 lda (Q3),y
 sta IX3
 cmp #1
 beq rsch
 cmp #4
 beq rsch
 ldy #3
 jsr idsc
 lda LN
 beq rsnx
 lda IPOS
 sta IX1
 clc
 adc LN
 bcs rsnx
 sta IX2
 jsr ist
 lda IST+1,x
 cmp IX2
 bcc rsnx
 jsr imat
 bne rsnx
 lda LN
 sta IPL
 jmp rsm
rsch: lda #1
 sta IPL
rsm: lda ICK
 sta IMK
 jsr ist
 lda IX3
 cmp #4
 bcs rsrep
 inc IST+2,x
 bne rsm2
 inc IST+3,x
 jmp rsm2
rsrep: jsr iclr
 ldy #5
 jsr idsc
 lda ISA
 clc
 adc IPOS
 sta P2
 lda ISA+1
 adc #0
 sta P2+1
 ldy #0
 ldx #0
xrr1: cpy IPL
 beq xrr2
 sty IX1
 txa
 tay
 lda (P1),y
 ldy IX1
 sta (P2),y
 inx
 cpx LN
 bcc rr1b
 ldx #0
rr1b: iny
 jmp xrr1
xrr2: lda IX3
 cmp #7
 bne rsm2
 jsr ist
 lda #0
 sta IST+4,x
rsm2: jsr lead
 lda IPOS
 clc
 adc IPL
 sta IPOS
 jmp xrs1
rsnx: inc ICK
 jmp rs3
; LEADING que nao casou nesta posicao (dentro da sua faixa) para de valer
lead: lda #0
 sta ICK
le1: lda ICK
 cmp ICN
 bcs le9
 cmp IMK
 beq le8
 jsr iclr
 ldy #0
 lda (Q3),y
 cmp #3
 beq le2
 cmp #6
 bne le8
le2: jsr ist
 lda IPOS
 cmp IST,x
 bcc le8
 cmp IST+1,x
 bcs le8
 lda #0
 sta IST+4,x
le8: inc ICK
 jmp le1
le9: rts
; soma as contagens nos contadores
rfin: lda #0
 sta ICK
rf1: lda ICK
 cmp ICN
 bcs rf9
 jsr iclr
 ldy #0
 lda (Q3),y
 cmp #4
 bcs rf8
 ldy #1
 lda (Q3),y
 sta D2
 iny
 lda (Q3),y
 sta D2+1
 ora D2
 beq rf8
 jsr ist
 lda IST+2,x
 sta ICT
 lda IST+3,x
 sta ICT+1
 jsr addcnt
rf8: inc ICK
 jmp rf1
rf9: jmp retp

; ---- STRING: JSR r_str / grupos (.byte k / k x .word origem / .word delimitador ou 0 = SIZE) / .byte 0 / .word destino / .word ponteiro ou 0
r_str: jsr getp
 lda #0
 sta SZF
 sta SPOS
 sta BADP
 lda RP
 sta SS1
 lda RP+1
 sta SS1+1
sr1: jsr nxb
 beq sr3
 sta LPC
 inc LPC
sr2: jsr nxw
 dec LPC
 bne sr2
 jmp sr1
sr3: jsr nxw
 sta D2
 stx D2+1
 jsr ld2
 lda P2
 sta SDA
 lda P2+1
 sta SDA+1
 lda T2
 ldx T3
 beq sr4
 lda #255
sr4: sta SDL
 jsr nxw
 sta SPD
 stx SPD+1
 lda RP
 sta SS2
 lda RP+1
 sta SS2+1
 lda SPD
 ora SPD+1
 beq sr6
 lda SPD
 sta D1
 lda SPD+1
 sta D1+1
 jsr valint
 bcs sr5
 lda SBV+1
 bne sr5
 lda SBV
 beq sr5
 sec
 sbc #1
 sta SPOS
 cmp SDL
 bcc sr6
 beq sr6
sr5: lda #1
 sta SZF
 sta BADP
 jmp srf
sr6: lda SS1
 sta RP
 lda SS1+1
 sta RP+1
sg1: jsr nxb
 bne sg2
 jmp srf
sg2: sta IX3
 lda RP
 sta SS3
 lda RP+1
 sta SS3+1
 lda IX3
 sta LPC
sg3: jsr nxw
 dec LPC
 bne sg3
 jsr nxw
 sta SDLM
 stx SDLM+1
 lda RP
 sta IW
 lda RP+1
 sta IW+1
 lda SS3
 sta RP
 lda SS3+1
 sta RP+1
sg4: jsr nxw
 ldy SZF
 bne sg8
 sta D1
 stx D1+1
 jsr ld1c
 lda P1
 sta ISA
 lda P1+1
 sta ISA+1
 lda LN
 sta ISL
 sta IX2
 lda SDLM
 ora SDLM+1
 beq sg5
 lda SDLM
 sta D1
 lda SDLM+1
 sta D1+1
 jsr ld1c
 jsr ifind
 sta IX2
sg5: lda ISA
 sta P1
 lda ISA+1
 sta P1+1
 lda SDA
 clc
 adc SPOS
 sta P2
 lda SDA+1
 adc #0
 sta P2+1
 ldy #0
sg6: cpy IX2
 beq sg8
 lda SPOS
 cmp SDL
 bcc sg7
 lda #1
 sta SZF
 jmp sg8
sg7: lda (P1),y
 sta (P2),y
 iny
 inc SPOS
 jmp sg6
sg8: dec IX3
 bne sg4
 lda IW
 sta RP
 lda IW+1
 sta RP+1
 jmp sg1
srf: lda SS2
 sta RP
 lda SS2+1
 sta RP+1
 lda BADP
 bne sr9
 lda SPD
 ora SPD+1
 beq sr9
 lda SPD
 sta D2
 lda SPD+1
 sta D2+1
 ldx #0
 lda SPOS
 clc
 adc #1
 bcc sr8
 inx
sr8: jsr stint
sr9: jmp retp

; ---- UNSTRING: JSR r_unst / .word origem / .byte nd / nd x (.byte ALL, .word delim) / .byte nr / nr x (.word destino, .word DELIMITER IN, .word COUNT IN) / .word ponteiro / .word TALLYING
r_unst: jsr getp
 lda #0
 sta SZF
 sta SPOS
 sta BADP
 sta UCNT
 jsr nxw
 sta D1
 stx D1+1
 jsr ld1c
 lda P1
 sta ISA
 lda P1+1
 sta ISA+1
 lda LN
 sta ISL
 jsr nxb
 sta UND
 lda RP
 sta UDB
 lda RP+1
 sta UDB+1
 lda UND
 beq un2
 sta LPC
un1: jsr nxb
 jsr nxw
 dec LPC
 bne un1
un2: jsr nxb
 sta UNR
 lda RP
 sta URP
 lda RP+1
 sta URP+1
 lda UNR
 beq un4
 sta LPC
un3: jsr nxw
 jsr nxw
 jsr nxw
 dec LPC
 bne un3
un4: jsr nxw
 sta SPD
 stx SPD+1
 jsr nxw
 sta UTD
 stx UTD+1
 lda RP
 sta SS2
 lda RP+1
 sta SS2+1
 lda SPD
 ora SPD+1
 beq un6
 lda SPD
 sta D1
 lda SPD+1
 sta D1+1
 jsr valint
 bcs un5
 lda SBV+1
 bne un5
 lda SBV
 beq un5
 sec
 sbc #1
 sta SPOS
 cmp ISL
 bcc un6
un5: lda #1
 sta SZF
 sta BADP
 jmp unf
un6: lda URP
 sta RP
 lda URP+1
 sta RP+1
 lda UNR
 sta UFIM
uf1: lda UFIM
 bne uf1b
 ; todos os destinos usados: sobrou texto = OVERFLOW
 lda SPOS
 cmp ISL
 bcs uf1a
 lda #1
 sta SZF
uf1a: jmp unf
uf1b: lda SPOS
 cmp ISL
 bcc uf2
 jmp unf
uf2: jsr nxw
 sta UDST
 stx UDST+1
 jsr nxw
 sta UDLI
 stx UDLI+1
 jsr nxw
 sta UCNI
 stx UCNI+1
 lda RP
 sta URP
 lda RP+1
 sta URP+1
 lda #0
 sta DLL
 lda UND
 bne uf4
 ; sem delimitador: o tamanho do destino
 lda UDST
 sta D2
 lda UDST+1
 sta D2+1
 jsr ld2
 lda T3
 bne uf3a
 lda SPOS
 clc
 adc T2
 bcs uf3a
 cmp ISL
 bcc uf3
uf3a: lda ISL
uf3: sta FEND
 sta UNXT
 jmp uf9
 ; procura o primeiro delimitador a partir de SPOS
uf4: lda SPOS
 sta IX2
uf5: lda IX2
 cmp ISL
 bcc uf6
 lda ISL
 sta FEND
 sta UNXT
 jmp uf9
uf6: lda UDB
 clc
 adc #1
 sta Q3
 lda UDB+1
 adc #0
 sta Q3+1
 lda UND
 sta UDK
uf7: ldy #0
 lda (Q3),y
 sta UAL
 ldy #1
 jsr idsc
 beq uf8
 lda LN
 beq uf8
 lda IX2
 sta IX1
 clc
 adc LN
 bcs uf8
 sta UNXT
 lda ISL
 cmp UNXT
 bcc uf8
 jsr imat
 bne uf8
 ; achou um delimitador na posicao IX2
 lda IX2
 sta FEND
 lda ISA
 clc
 adc IX2
 sta DLA
 lda ISA+1
 adc #0
 sta DLA+1
 lda LN
 sta DLL
 lda UAL
 beq uf9
ufa: lda UNXT
 sta IX1
 clc
 adc LN
 bcs uf9
 sta IW
 lda ISL
 cmp IW
 bcc uf9
 jsr imat
 bne uf9
 lda IW
 sta UNXT
 jmp ufa
uf8: lda Q3
 clc
 adc #3
 sta Q3
 bcc uf8b
 inc Q3+1
uf8b: dec UDK
 bne uf7
 inc IX2
 jmp uf5
 ; campo [SPOS, FEND) -> destino
uf9: lda ISA
 clc
 adc SPOS
 sta TDESC
 lda ISA+1
 adc #0
 sta TDESC+1
 lda FEND
 sec
 sbc SPOS
 sta TDESC+2
 sta IX3
 lda #0
 sta TDESC+3
 sta TDESC+4
 sta TDESC+5
 sta TDESC+6
 sta TDESC+7
 lda #<TDESC
 sta D1
 lda #>TDESC
 sta D1+1
 lda UDST
 sta D2
 lda UDST+1
 sta D2+1
 jsr mvcore
 lda UDLI
 ora UDLI+1
 beq ufb
 lda DLL
 beq ufa2
 lda DLA
 sta TDESC
 lda DLA+1
 sta TDESC+1
 lda DLL
 sta TDESC+2
 lda #0
 sta TDESC+3
 lda #<TDESC
 sta D1
 lda #>TDESC
 sta D1+1
 jmp ufa3
ufa2: lda #<d_space
 sta D1
 lda #>d_space
 sta D1+1
ufa3: lda UDLI
 sta D2
 lda UDLI+1
 sta D2+1
 jsr mvcore
ufb: lda UCNI
 ora UCNI+1
 beq ufc
 lda UCNI
 sta D2
 lda UCNI+1
 sta D2+1
 lda IX3
 ldx #0
 jsr stint
ufc: inc UCNT
 lda UNXT
 sta SPOS
 lda URP
 sta RP
 lda URP+1
 sta RP+1
 dec UFIM
 jmp uf1
unf: lda SS2
 sta RP
 lda SS2+1
 sta RP+1
 lda BADP
 bne un8
 lda SPD
 ora SPD+1
 beq un8
 lda SPD
 sta D2
 lda SPD+1
 sta D2+1
 ldx #0
 lda SPOS
 clc
 adc #1
 bcc un7
 inx
un7: jsr stint
un8: lda UTD
 ora UTD+1
 beq un9
 lda UTD
 sta D2
 lda UTD+1
 sta D2+1
 lda UCNT
 sta ICT
 lda #0
 sta ICT+1
 jsr addcnt
un9: jmp retp

