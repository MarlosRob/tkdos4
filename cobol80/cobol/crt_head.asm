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
