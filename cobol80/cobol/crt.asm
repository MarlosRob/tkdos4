; CRT.ASM - biblioteca de execucao do COBOL para TK-DOS 4 (6502 nativo)
; Vai no inicio de todo programa .COM gerado (logo depois do JMP em $9000).
; Codigo gerado chama as rotinas com JSR e parametros em linha.
; Descritor de dado (8 bytes): +0,1 endereco  +2,3 tamanho  +4 tipo  +5 escala  +6,7 aux
; tipo bits 0-2: 0 X alfanum, 1 9 numerico, 2 num editado, 3 A alfabetico, 4 X editado, 5 grupo, 6 figurativa/ALL
;      bit 7: COMP (binario)  bit 6: com sinal (S)  bit 5: COMP-3 (decimal compactado)
;      bit 4: JUSTIFIED RIGHT   bit 3: BLANK WHEN ZERO
; aux: COMP/COMP-3 = quantidade de digitos da PICTURE; editado = endereco da mascara
COUT = $FDED
C_ALN = 0
C_NUM = 1
C_NED = 2
C_ALP = 3
C_AED = 4
C_GRP = 5
C_FIG = 6
; pagina zero (salva e restaurada: $C0-$DF)
RP = $C0
P1 = $C2
P2 = $C4
D1 = $C6
D2 = $C8
LN = $CA
T0 = $CC
T1 = $CD
T2 = $CE
T3 = $CF
Q1 = $D0
Q2 = $D2
Q3 = $D4
U0 = $D6
U1 = $D7
U2 = $D8
U3 = $D9
U4 = $DA
U5 = $DB
U6 = $DC
U7 = $DD
; areas de trabalho (fora da imagem do programa)
SLOTS = $0800
PSTK = $0A00
TMPS = $1080
DSTK = $0B00
PROD = $0C30
RW = $0C80
TXB2 = $0D00
; variaveis da biblioteca ($0F00-$0FFF)
RSPS = $0F00
ASGN = $0F01
ZSAVE = $0F02
ACC = $0F22
TDESC = $0F46
IBUF = $0F50
IMAX = 78
PSP = $0FA0
SZF = $0FA1
OVF = $0FA2
CMPR = $0FA3
BIN = $0FA4
DGT = $0FA8
TD2 = $0FB2
EFLT = $0FBA
ESIG = $0FBB
ENEG = $0FBC
EFIL = $0FBD
EDI = $0FBE
EFLA = $0FBF
EZER = $0FC0
NDIG = $0FC1
DSP = $0FC2
EP = $0FC3
ENIN = $0FC4
DCF = $0FC5
PSF = $0FC6
TD3 = $0FC8
TXB = $0FE0
; ---------------------------------------------------------------
r_init: tsx
 inx
 inx
 stx RSPS
 ldx #31
ri1: lda $C0,x
 sta ZSAVE,x
 dex
 bpl ri1
 cld
 lda #0
 tax
ri2: sta SLOTS,x
 sta SLOTS+256,x
 sta PSTK,x
 inx
 bne ri2
 sta PSP
 sta DSP
 sta SZF
 sta DCF
 sta $1000
 sta $1019
 rts
r_stop: lda $1000
 beq rsc9
 jsr v_r_fend
rsc9: lda $24
 beq rsc0
 lda #$8D
 jsr COUT
rsc0: ldx #31
rs1: lda ZSAVE,x
 sta $C0,x
 dex
 bpl rs1
 ldx RSPS
 txs
 rts
; erro de execucao: mensagem (A/X) e fim do programa
rterr: sta P1
 stx P1+1
 lda #$8D
 jsr COUT
 ldy #0
re1: lda (P1),y
 beq re2
 jsr COUT
 iny
 bne re1
re2: lda #$8D
 jsr COUT
 jmp r_stop
; ---- caractere na tela sem rolar: na ultima coluna da ultima linha a ROM
; pularia de linha e rolaria a tela; aqui o fundo da janela ($23) sobe para 25
; so durante esse caractere e o cursor fica na ultima casa (X e Y preservados)
; V1.3: scf = 1 quando o ultimo caractere ficou parado na ultima casa; se vier outro caractere (linha com mais
; de 40 colunas), passa antes para a linha de baixo, como a ROM faz nas outras linhas, e nada se perde
scout: cmp #$8D
 bne sc0
 lsr scf
 jmp COUT
sc0: pha
 lda scf
 beq sc1
 lsr scf
 lda $25
 cmp #23
 bne sc1
 lda $24
 cmp #39
 bne sc1
 txa
 pha
 tya
 pha
 lda #$8D
 jsr COUT
 pla
 tay
 pla
 tax
 pla
 jmp COUT
sc1: lda $25
 cmp #23
 bne scp
 lda $24
 cmp #39
 bne scp
 txa
 pha
 lda $23
 pha
 lda #25
 sta $23
 tsx
 lda $0103,x
 jsr COUT
 pla
 sta $23
 lda #23
 sta $25
 lda #39
 sta $24
 lda #1
 sta scf
 pla
 tax
 pla
 rts
scp: pla
scn: jmp COUT
scf: .byte 0
; ---- parametros em linha: getp tira o endereco de retorno para RP; nxb/nxw leem; retp volta
getp: pla
 sta T2
 pla
 sta T3
 pla
 sta RP
 pla
 sta RP+1
 lda T3
 pha
 lda T2
 pha
 rts
nxb: inc RP
 bne nb1
 inc RP+1
nb1: ldy #0
 lda (RP),y
 rts
nxw: jsr nxb
 pha
 jsr nxb
 tax
 pla
 rts
retp: lda RP+1
 pha
 lda RP
 pha
 rts
; ---- MOVE: JSR r_move / .word origem / .word destino
r_move: jsr getp
 jsr nxw
 sta D1
 stx D1+1
 jsr nxw
 sta D2
 stx D2+1
 jsr mvcore
 jmp retp
; mvcore: D1 = descritor origem, D2 = descritor destino
mvcore: ldy #4
 lda (D2),y
 and #7
 cmp #C_NUM
 beq mvn
 cmp #C_NED
 bne mvc2
mvn: jsr unpack
 jmp pack
mvc2: cmp #C_AED
 bne mvc3
 jsr cvsrc
 jmp aedit
mvc3: jsr cvsrc
 jmp mvaln
; alfanumerico editado: mascara [0][codigos X A 9 B 0 /]
aedit: jsr ld1
 jsr ld2
 ldy #6
 lda (D2),y
 sta Q1
 iny
 lda (D2),y
 sta Q1+1
 lda #0
 sta U0
 sta U1
ae1: ldy U1
 cpy T2
 beq ae9
 iny
 lda (Q1),y
 cmp #$42
 bne ae2
 lda #$20
 jmp ae5
ae2: cmp #$30
 beq ae5
 cmp #$2F
 beq ae5
 ; posicao de caractere: proximo da origem ou espaco
 lda #$20
 ldy U0
 cpy LN
 bcs ae5
 lda (P1),y
 jsr unov
 inc U0
ae5: ldy U1
 sta (P2),y
 inc U1
 jmp ae1
ae9: rts
; cvsrc: origem numerica COMP/COMP-3 vira texto (digitos sem sinal) em TXB, D1 = TD2
cvsrc: ldy #4
 lda (D1),y
 tax
 and #7
 cmp #C_NUM
 bne cv9
 txa
 and #$A0
 beq cv9
 lda #0
 jmp cvs2
; cvdsp: igual, mas guarda o sinal (para DISPLAY)
cvdsp: ldy #4
 lda (D1),y
 tax
 and #7
 cmp #C_NUM
 bne cv9
 txa
 and #$A0
 beq cv9
 txa
 and #$40
cvs2: pha
 jsr unpack
 ldy #5
 lda (D1),y
 sta TD2+5
 ldy #6
 lda (D1),y
 sta TD2+2
 lda #0
 sta TD2+3
 sta TD2+6
 sta TD2+7
 pla
 ora #C_NUM
 sta TD2+4
 lda #<TXB
 sta TD2
 lda #>TXB
 sta TD2+1
 lda D2
 pha
 lda D2+1
 pha
 lda #<TD2
 sta D2
 sta D1
 lda #>TD2
 sta D2+1
 sta D1+1
 jsr pack
 pla
 sta D2+1
 pla
 sta D2
cv9: rts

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
 jmp v_r_upk
up1c: lda T1
 ; sinal: ultimo byte com bit 6 ($70-$79)
 and #$40
 beq up2
 ; V1.7: SIGN LEADING/SEPARATE ficam no modulo mod_sgn (so quem usa paga)
 lda T1
 and #$18
 beq up1t
 jmp v_r_sgnu
up1t:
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
upneg: lda #$FF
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
; COMP-3 (uppk) fica no modulo mod_pk3
; inteiros = LN - escala ; se > 18, pula os excedentes (perde a parte alta)
up2: ldx #0
 lda T0
 bpl u2a
 dex
u2a: stx T3
 lda LN
 sec
 sbc T0
 sta T2
 lda LN+1
 sbc T3
 sta T3
 bmi up4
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
 jmp v_r_ppk
pkd: jsr ld2
 ; V1.7: SIGN LEADING/SEPARATE (numerico com sinal) no modulo mod_sgn
 lda T1
 and #$58
 cmp #$41
 bcc pkd1
 jmp v_r_sgnp
pkd1: ldy #5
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
; COMP-3 (pkpk) fica no modulo mod_pk3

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
 cmp #$2D
 beq so1
 cmp #$2B
 bne so2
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

; ================= tabelas (marco 3): enderecos com indices
SBQ = $0FD0
SBN = $0FD2
SBV = $0FD3
SBS = $0FD5
SBC = $0FD7
SBO = $0FD9
SBD = $0FDB
SBW = $0FDD
; JSR r_sub / .word din / .word base / .byte n / n x (.word desc, desloc, passo, qtd)
r_sub: jsr getp
 jsr nxw
 sta SBD
 stx SBD+1
 jsr nxw
 sta SBQ
 stx SBQ+1
 jsr nxb
 sta SBN
rsb1: jsr nxw
 sta D1
 stx D1+1
 jsr nxw
 sta SBO
 stx SBO+1
 jsr nxw
 sta SBS
 stx SBS+1
 jsr nxw
 sta SBC
 stx SBC+1
 jsr unpack
 jsr accint
 bcs rsber
 lda SBV
 clc
 adc SBO
 sta SBV
 lda SBV+1
 adc SBO+1
 sta SBV+1
 bmi rsber
 ora SBV
 beq rsber
 lda SBC
 cmp SBV
 lda SBC+1
 sbc SBV+1
 bcc rsber
 lda SBV
 bne rsb2
 dec SBV+1
rsb2: dec SBV
rsb3: lda SBV
 ora SBV+1
 beq rsb5
 lsr SBV+1
 ror SBV
 bcc rsb4
 lda SBQ
 clc
 adc SBS
 sta SBQ
 lda SBQ+1
 adc SBS+1
 sta SBQ+1
rsb4: asl SBS
 rol SBS+1
 jmp rsb3
rsb5: dec SBN
 bne rsb1
 lda SBD
 sta P2
 lda SBD+1
 sta P2+1
 ldy #0
 lda SBQ
 sta (P2),y
 iny
 lda SBQ+1
 sta (P2),y
 jmp retp
rsber: lda #<msbe
 ldx #>msbe
 jmp rterr
msbe: .asc "ERRO: INDICE FORA DO LIMITE"
 .byte 0
; valor inteiro (0..65535) de ACC -> SBV ; C=1 se negativo ou grande demais
accint: lda ASGN
 bne aier
 ldx #0
ai1: lda ACC,x
 bne aier
 inx
 cpx #13
 bne ai1
 lda #0
 sta SBV
 sta SBV+1
ai2: asl SBV
 rol SBV+1
 bcs aier
 lda SBV
 sta SBW
 lda SBV+1
 sta SBW+1
 asl SBV
 rol SBV+1
 bcs aier
 asl SBV
 rol SBV+1
 bcs aier
 lda SBV
 clc
 adc SBW
 sta SBV
 lda SBV+1
 adc SBW+1
 sta SBV+1
 bcs aier
 lda SBV
 clc
 adc ACC,x
 sta SBV
 bcc ai3
 inc SBV+1
 beq aier
ai3: inx
 cpx #18
 bne ai2
 clc
 rts
aier: sec
 rts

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

; ---- DISPLAY: item especial (palavra $0000 = ERASE, $0001 = posicao com 2 x 3 bytes)
dspx: lda D1+1
 beq dx1
 jmp dsp1
dx1: lsr scf
 lda D1
 cmp #4
 bcc dx2
 jmp $FF3A
dx2: cmp #1
 beq rpos
 tax
 lda $24
 pha
 lda $25
 pha
 txa
 bne dx3
 jsr $FC42
 jmp dx5
dx3: ldy $24
 cmp #3
 bne dx4
 ldy #0
dx4: jsr $FC9B
dx5: pla
 sta $25
 pla
 sta $24
 rts
rpos: lsr scf
 ldy #0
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

; ---- vetores dos modulos opcionais (o compilador acerta o endereco ao juntar o modulo)
v_r_insp: jmp $A000
v_r_str: jmp $A000
v_r_unst: jmp $A000
v_r_acp: jmp $A000
v_r_date: jmp $A000
v_r_fio: jmp $A000
v_r_fend: jmp $A000
v_r_fn: jmp $A000
v_r_sgnu: jmp $A000
v_r_sgnp: jmp $A000
v_r_sgnd: jmp $A000
v_r_upk: jmp $A000
v_r_ppk: jmp $A000
v_r_fuse: jmp $A000
v_r_call: jmp $A000
v_r_ret: jmp $A000
valint: jsr unpack
 jmp accint

mvaln: jsr ld2
 ldy #4
 lda (D1),y
 sta T1
 and #7
 cmp #C_FIG
 bne ma1
 jmp mvfig
ma1: jsr ld1
 ldy #4
 lda (D2),y
 and #$10
 beq ma2
 jmp mvjr
; copia min(tamanhos) a esquerda e completa com espacos
ma2:
ma3: lda T2
 ora T3
 beq ma7
 lda LN
 ora LN+1
 beq ma6
 ldy #0
 lda (P1),y
 jsr unov
 sta (P2),y
 jsr ip1
 jsr ip2
 jsr dln
 jsr dt23
 jmp ma3
ma6: ldy #0
 lda #' '
 sta (P2),y
 jsr ip2
 jsr dt23
 jmp ma3
ma7: rts
; JUSTIFIED RIGHT: alinha pela direita (corta a esquerda / completa com espacos a esquerda)
mvjr: lda T2
 sec
 sbc LN
 sta T0
 lda T3
 sbc LN+1
 bcs mj2
 ; origem maior: pula (LN - dest) bytes da origem
 lda LN
 sec
 sbc T2
 clc
 adc P1
 sta P1
 lda LN+1
 sbc T3
 adc P1+1
 sta P1+1
 lda T2
 sta LN
 lda T3
 sta LN+1
 jmp ma2
mj2: sta T1
mj3: lda T0
 ora T1
 beq mj4
 ldy #0
 lda #' '
 sta (P2),y
 jsr ip2
 lda T0
 bne mj5
 dec T1
mj5: dec T0
 dec T2
 lda T2
 cmp #$FF
 bne mj3
 dec T3
 jmp mj3
mj4: jmp ma2
; figurativa: repete o padrao (tamanho LN da origem) no destino inteiro
mvfig: jsr ld1
 lda P1
 sta T0
 lda P1+1
 sta T1
 ldx #0
mf1: lda T2
 ora T3
 beq mf3
 txa
 tay
 lda (T0),y
 ldy #0
 sta (P2),y
 jsr ip2
 jsr dt23
 inx
 cpx LN
 bcc mf1
 ldx #0
 jmp mf1
mf3: rts
; digito com sinal embutido ($70-$79) volta a ser '0'-'9'

; V1.6: so desfaz o sinal embutido se a origem e numerica com sinal (texto com p-z fica como esta)
unov: pha
 ldy #4
 lda (D1),y
 ldy #0
 and #$47
 cmp #$41
 bne uo1
 pla
 and #$3F
 rts
uo1: pla
 rts
; ld1: P1 = end. origem, LN = tamanho origem ; ld2: P2 = end. destino, T2/T3 = tamanho destino
ld1: ldy #0
 lda (D1),y
 sta P1
 iny
 lda (D1),y
 sta P1+1
 iny
 lda (D1),y
 sta LN
 iny
 lda (D1),y
 sta LN+1
 rts
ld2: ldy #0
 lda (D2),y
 sta P2
 iny
 lda (D2),y
 sta P2+1
 iny
 lda (D2),y
 sta T2
 iny
 lda (D2),y
 sta T3
 rts
ip1: inc P1
 bne i1
 inc P1+1
i1: rts
ip2: inc P2
 bne i2
 inc P2+1
i2: rts
dln: lda LN
 bne dl1
 dec LN+1
dl1: dec LN
 rts
dt23: lda T2
 bne dt1
 dec T3
dt1: dec T2
 rts
; ---- 
r_disp: jsr getp
 jsr nxb
 sta T0
rd1: lda T0
 beq rd9
 jsr nxw
 sta D1
 stx D1+1
 lda T0
 pha
 jsr dspx
 pla
 sta T0
 dec T0
 jmp rd1
rd9: jsr nxb
 and #1
 bne rd10
 lda #$8D
 jsr COUT
rd10: jmp retp

dsp1: jsr cvdsp
 jsr ld1
 ldy #4
 lda (D1),y
 sta T1
 and #7
 cmp #C_FIG
 bne ds1
 lda #1
 sta LN
 lda #0
 sta LN+1
ds1: lda LN
 ora LN+1
 beq ds3
 ldy #0
 lda (P1),y
 jsr unov
 ora #$80
 jsr scout
 jsr ip1
 jsr dln
 jmp ds1
ds3: lda T1
 and #$47
 cmp #$41
 bne ds4
 ; V1.7: SIGN LEADING/SEPARATE no modulo mod_sgn
 lda T1
 and #$18
 beq ds3a
 jmp v_r_sgnd
ds3a: jsr ld1
 lda P1
 clc
 adc LN
 sta P1
 lda P1+1
 adc LN+1
 sta P1+1
 ldy #$FF
 dec P1+1
 lda (P1),y
 and #$F0
 ldx #$2B
 cmp #$70
 bne ds5
 ldx #$2D
ds5: txa
 ora #$80
 jmp scout
ds4: rts
; ---- ACCEPT: JSR r_acc / .word destino   (le uma linha do teclado)

r_acc: jsr getp
 jsr nxw
 sta D2
 stx D2+1
 jsr rdln
racc2: ldy #4
 lda (D2),y
 and #7
 cmp #C_NUM
 beq ra2
 lda #<IBUF
 sta TDESC
 lda #>IBUF
 sta TDESC+1
 lda T0
 sta TDESC+2
 lda #0
 sta TDESC+3
 sta TDESC+4
 sta TDESC+5
 lda #<TDESC
 sta D1
 lda #>TDESC
 sta D1+1
 jsr mvaln
 jmp retp
ra2: jsr untxt
 jsr pack
 jmp retp
; texto IBUF (T0 chars) -> ACC: sinal '-', digitos, ponto decimal
untxt: ldx #35
 lda #0
 sta ASGN
ut0: sta ACC,x
 dex
 bpl ut0
 ldx #0
 ldy #0
ut1: cpy T0
 beq ut3
 lda IBUF,y
 cmp #'.'
 beq ut3
 cmp #','
 beq ut3
 cmp #'0'
 bcc ut2
 cmp #'9'+1
 bcs ut2
 inx
ut2: iny
 jmp ut1
ut3: stx T1
 lda #18
 sec
 sbc T1
 tax
 ldy #0
ut4: cpy T0
 beq ut6
 lda IBUF,y
 cmp #$2D
 bne ut5
 lda #$FF
 sta ASGN
ut5: cmp #'0'
 bcc ut7
 cmp #'9'+1
 bcs ut7
 cpx #36
 bcs ut7
 and #$0F
 sta ACC,x
 inx
ut7: iny
 jmp ut4
ut6: rts
; le linha do teclado para IBUF (T0 = tamanho), com eco, cursor '_' e retrocesso
rdln: lda #0
 sta T0
rl1: lda #$DF
 jsr COUT
 lda #$88
 jsr COUT
 jsr $F01B
rl2: jsr $F043
 bcc rl2
 cmp #$8D
 beq rl9
 cmp #$88
 beq rl5
 cmp #$A0
 bcc rl1
 ldx T0
 cpx #IMAX
 bcs rl1
 pha
 and #$7F
 sta IBUF,x
 inc T0
 pla
 jsr COUT
 jmp rl1
rl5: lda T0
 beq rl1
 dec T0
 lda #$A0
 jsr COUT
 lda #$88
 jsr COUT
 lda #$88
 jsr COUT
 jmp rl1
rl9: lda #$A0
 jsr COUT
 lda #$88
 jsr COUT
 lda #$8D
 jmp COUT
; ---- figurativas

d_zero: .word fz
 .word 1
 .byte C_FIG,0
 .word 0
d_space: .word fs
 .word 1
 .byte C_FIG,0
 .word 0
d_high: .word fh
 .word 1
 .byte C_FIG,0
 .word 0
d_low: .word fl
 .word 1
 .byte C_FIG,0
 .word 0
d_quote: .word fq
 .word 1
 .byte C_FIG,0
 .word 0
fz: .byte '0'
fs: .byte ' '
fh: .byte $FF
fl: .byte 0
fq: .byte 34

xtr: sta $C05A
 jsr xjv
 sta $C05B
 rts
xjv: jmp $0000

r_end:
