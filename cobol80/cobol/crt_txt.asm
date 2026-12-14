; ---- marco 3: INSPECT, STRING, UNSTRING, DISPLAY/ACCEPT com posicao, ERASE, ACCEPT FROM DATE/DAY/TIME
; tabelas e variaveis em $0E80-$0EFF (indices INDEXED BY ficam em $0E00-$0E7F)
IST = $0E80
ISA = $0EE0
ISL = $0EE2
ICB = $0EE3
ICN = $0EE5
IPOS = $0EE6
ICK = $0EE7
IMK = $0EE8
IPL = $0EE9
ICT = $0EEA
IW = $0EEC
IX1 = $0EEE
IX2 = $0EEF
IX3 = $0EF0
SPOS = $0EF1
SDA = $0EF2
SDL = $0EF4
SPD = $0EF5
SS1 = $0EF7
SS2 = $0EF9
SS3 = $0EFB
SDLM = $0EFD
BADP = $0EFF
; UNSTRING (usa a area da tabela do INSPECT)
UND = $0E80
UNR = $0E81
UDB = $0E82
UTD = $0E84
UCNT = $0E86
UDST = $0E87
UDLI = $0E89
UCNI = $0E8B
URP = $0E8D
FEND = $0E8F
UNXT = $0E90
DLA = $0E91
DLL = $0E93
UDK = $0E94
UDP = $0E95
UAL = $0E97
UFIM = $0E98
; ACCEPT com posicao
AOPT = $0EC0
AFW = $0EC1
AC0 = $0EC2
AR0 = $0EC3
AD2 = $0EC4
AFIL = $0EC6
CLKB = $8006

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
valint: jsr unpack
 jmp accint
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
 tax
 inx
sr2: jsr nxw
 dex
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
 ldx IX3
sg3: jsr nxw
 dex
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
 ldx UND
 beq un2
un1: jsr nxb
 jsr nxw
 dex
 bne un1
un2: jsr nxb
 sta UNR
 lda RP
 sta URP
 lda RP+1
 sta URP+1
 ldx UNR
 beq un4
un3: jsr nxw
 jsr nxw
 jsr nxw
 dex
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

; ---- DISPLAY: item especial (palavra $0000 = ERASE, $0001 = posicao com 2 x 3 bytes)
dspx: lda D1+1
 beq dx1
 jmp dsp1
dx1: lda D1
 bne rpos
 lda $24
 pha
 lda $25
 pha
 jsr $FC42
 pla
 sta $25
 pla
 sta $24
 rts
rpos: ldy #0
 jsr rpsv
 sta $25
 ldy #1
 jsr rpsv
 sta $24
 rts
; especificacao (tipo 0 numero, 1 LIN/COL +- n, 2 campo) -> A (0-based); Y = 0 linha, 1 coluna
rpsv: sty IX3
 jsr nxb
 sta IX1
 jsr nxw
 sta IW
 stx IW+1
 lda IX1
 beq rpa
 cmp #1
 beq rpr
 lda IW
 sta D1
 lda IW+1
 sta D1+1
 jsr valint
 lda SBV
 ldx SBV+1
 beq rpa2
 lda #255
 jmp rpcl
rpa: lda IW
rpa2: sec
 sbc #1
 bcs rpcl
 lda #0
 jmp rpcl
rpr: lda IX3
 bne rpr1
 lda $25
 jmp rpr2
rpr1: lda $24
rpr2: clc
 adc IW
 ldx IW
 bpl rpr3
 bcs rpcl
 lda #0
 jmp rpcl
rpr3: bcc rpcl
 lda #255
rpcl: ldx IX3
 cmp rpmx,x
 bcc rpc2
 lda rpmx,x
 sec
 sbc #1
rpc2: rts
rpmx: .byte 24,40

; ---- ACCEPT (lin, col) campo [WITH opcoes]: JSR r_acp / .word 1 / 2 x 3 bytes / .word campo / .byte opcoes
; opcoes: 1 PROMPT, 2 UPDATE, 4 AUTO-SKIP, 8 BEEP, 16 LENGTH-CHECK
r_acp: jsr getp
 jsr nxw
 jsr rpos
 jsr nxw
 sta AD2
 stx AD2+1
 jsr nxb
 sta AOPT
 lda AD2
 sta D2
 lda AD2+1
 sta D2+1
 ; largura do campo
 ldy #4
 lda (D2),y
 sta IX3
 and #7
 cmp #C_NUM
 bne ap1
 ldy #6
 lda (D2),y
 tax
 lda IX3
 and #$40
 beq ap0
 inx
ap0: ldy #5
 lda (D2),y
 beq ap0b
 inx
ap0b: txa
 jmp ap2
ap1: ldy #3
 lda (D2),y
 bne ap1b
 dey
 lda (D2),y
 jmp ap2
ap1b: lda #IMAX
ap2: cmp #IMAX
 bcc ap3
 lda #IMAX
ap3: sta AFW
 lda $24
 sta AC0
 lda $25
 sta AR0
 lda #40
 sec
 sbc AC0
 cmp AFW
 bcs ap3b
 sta AFW
ap3b: lda #$A0
 sta AFIL
 lda AOPT
 and #1
 beq ap4
 lda #$AE
 sta AFIL
ap4: lda AOPT
 and #8
 beq ap5
 jsr beep
ap5: lda #0
 sta T0
 lda AOPT
 and #2
 beq ap6
 jsr apupd
ap6: jsr apdraw
ap7: jsr apcur
 jsr $F01B
ap8: jsr $F043
 bcc ap8
 cmp #$8D
 beq ap20
 cmp #$88
 beq ap30
 cmp #$A0
 bcc ap7
 ldx T0
 cpx AFW
 bcs ap7
 pha
 jsr apos
 pla
 ldx T0
 pha
 and #$7F
 sta IBUF,x
 pla
 jsr COUT
 inc T0
 lda AOPT
 and #4
 beq ap7
 lda T0
 cmp AFW
 bcc ap7
 jmp ap40
ap20: lda AOPT
 and #16
 beq ap40
 lda T0
 cmp AFW
 bcs ap40
 jsr beep
 jmp ap7
ap30: lda T0
 beq ap7
 dec T0
 jsr apos
 lda AFIL
 jsr COUT
 jmp ap7
ap40: lda T0
 cmp AFW
 bcs ap41
 jsr apos
 lda AFIL
 jsr COUT
ap41: lda AD2
 sta D2
 lda AD2+1
 sta D2+1
 jmp racc2
apos: lda AC0
 clc
 adc T0
 sta $24
 lda AR0
 sta $25
 rts
apcur: lda T0
 cmp AFW
 bcs apc9
 jsr apos
 lda #$DF
 jsr COUT
 jsr apos
apc9: rts
apdraw: lda AC0
 sta $24
 lda AR0
 sta $25
 ldx #0
apd1: cpx AFW
 beq apd9
 lda AFIL
 cpx T0
 bcs apd2
 lda IBUF,x
 ora #$80
apd2: stx IX2
 jsr COUT
 ldx IX2
 inx
 jmp apd1
apd9: rts
; UPDATE: valor atual do campo -> IBUF/T0
apupd: ldy #4
 lda (D2),y
 and #7
 cmp #C_NUM
 beq apu5
 jsr ld2
 ldy #0
apu1: cpy AFW
 beq apu3
 lda T3
 bne apu2
 cpy T2
 beq apu3
apu2: lda (P2),y
 and #$7F
 sta IBUF,y
 iny
 jmp apu1
apu3: sty T0
apu4: ldy T0
 beq apu9
 dey
 lda IBUF,y
 cmp #$20
 bne apu9
 sty T0
 jmp apu4
apu9: rts
apu5: lda D2
 sta D1
 lda D2+1
 sta D1+1
 jsr unpack
 ldx #0
 lda ASGN
 beq apu6
 lda #$2D
 sta IBUF
 inx
apu6: ldy #6
 lda (D2),y
 sec
 ldy #5
 sbc (D2),y
 sta IX1
 lda (D2),y
 sta IX2
 lda #18
 sec
 sbc IX1
 tay
apu7: cpy #18
 beq apu8
 lda ACC,y
 ora #$30
 sta IBUF,x
 inx
 iny
 jmp apu7
apu8: lda IX2
 beq apu10
 lda #$2E
 sta IBUF,x
 inx
 ldy #18
apu8b: lda IX2
 beq apu10
 lda ACC,y
 ora #$30
 sta IBUF,x
 inx
 iny
 dec IX2
 jmp apu8b
apu10: stx T0
 cpx AFW
 bcc apu11
 lda AFW
 sta T0
apu11: rts
beep: ldx #60
bp1: lda $C030
 ldy #90
bp2: dey
 bne bp2
 dex
 bne bp1
 rts

; ---- ACCEPT campo FROM DATE/DAY/TIME: JSR r_date / .word campo / .byte 0 DATE (AAMMDD), 1 DAY (AADDD), 2 TIME (HHMMSSCC)
; relogio do TK-DOS 4 em $8006: +0 seg, +1 min, +2 hora, +3 dia, +4 mes, +5 ano-1980
r_date: jsr getp
 jsr nxw
 sta D2
 stx D2+1
 jsr nxb
 sta IX3
 ldx #0
 cmp #2
 beq dt3
 lda CLKB+5
 clc
 adc #80
 cmp #100
 bcc dt0
 sbc #100
dt0: jsr xdd2
 lda IX3
 bne xdt1
 lda CLKB+4
 jsr xdd2
 lda CLKB+3
 jsr xdd2
 jmp dt9
xdt1: lda CLKB+3
 sta IW
 lda #0
 sta IW+1
 ldy CLKB+4
dt1a: dey
 beq dt2
 lda dtdm-1,y
 clc
 adc IW
 sta IW
 bcc dt1b
 inc IW+1
dt1b: cpy #2
 bne dt1a
 lda CLKB+5
 and #3
 bne dt1a
 inc IW
 bne dt1a
 inc IW+1
 jmp dt1a
dt2: jsr xdd3
 jmp dt9
dt3: lda CLKB+2
 jsr xdd2
 lda CLKB+1
 jsr xdd2
 lda CLKB
 jsr xdd2
 lda #0
 jsr xdd2
dt9: stx T0
 jmp racc2
xdd2: ldy #$30
dd2a: cmp #10
 bcc dd2b
 sbc #10
 iny
 jmp dd2a
dd2b: pha
 tya
 sta IBUF,x
 inx
 pla
 ora #$30
 sta IBUF,x
 inx
 rts
xdd3: ldy #$30
dd3a: lda IW+1
 bne dd3s
 lda IW
 cmp #100
 bcc dd3b
dd3s: lda IW
 sec
 sbc #100
 sta IW
 lda IW+1
 sbc #0
 sta IW+1
 iny
 jmp dd3a
dd3b: tya
 sta IBUF,x
 inx
 lda IW
 jmp xdd2
dtdm: .byte 31,28,31,30,31,30,31,31,30,31,30,31
