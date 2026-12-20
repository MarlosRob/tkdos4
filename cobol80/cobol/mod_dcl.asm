; ---- modulo DCL (V1.7): DECLARATIVES / USE AFTER ERROR, so entra no programa que usa
; r_fuse: JSR do mod_fst quando a lista dos USE ($1018) nao esta vazia.
; Nao achou o USE do arquivo ou do modo: volta (RTS). Achou: roda a secao declarativa
; e continua depois do comando de arquivo (como a V1.7 fazia dentro do mod_fst).
FLIB = $1000
FEX = $1001
FOP = $1002
FCBA = $1004
FMODE = $1010
FZS = $1020
FPZ = $E4
F_MODE = 28
r_fuse: jsr fuse
 bcc dfnd
 rts
dfnd: pla
 pla
 ldx #11
dfz: lda FZS,x
 sta FPZ,x
 dex
 bpl dfz
 lda RP+1
 pha
 lda RP
 pha
 jsr fucal
 pla
 sta RP
 pla
 sta RP+1
 lda #0
 sta FEX
 jmp retp
fucal: jmp (FUW)
; procura na lista dos USE (em $1018) o bloco do arquivo (tipo 1) ou, depois, do modo (tipo 2)
FUW = $101A
FUK = $101C
FUM = $101D
fuse: lda FOP
 bne fum1
 lda FMODE
 jmp fum2
fum1: lda FCBA
 sta FPZ
 lda FCBA+1
 sta FPZ+1
 ldy #F_MODE
 lda (FPZ),y
fum2: sta FUM
 ldx #1
fu0: lda $1018
 sta D1
 lda $1019
 sta D1+1
fu1: lda D1
 ora D1+1
 beq fu8
 ldy #2
 lda (D1),y
 sta FUW
 iny
 lda (D1),y
 sta FUW+1
 ldy #4
fu2: lda (D1),y
 beq fu5
 sta FUK
 iny
 cpx FUK
 bne fu4
 cpx #1
 bne fu3
 lda (D1),y
 cmp FCBA
 bne fu4
 iny
 lda (D1),y
 cmp FCBA+1
 bne fu4b
 clc
 rts
fu3: lda (D1),y
 cmp FUM
 bne fu4
 clc
 rts
fu4: iny
fu4b: iny
 bne fu2
fu5: ldy #0
 lda (D1),y
 pha
 iny
 lda (D1),y
 sta D1+1
 pla
 sta D1
 jmp fu1
fu8: inx
 cpx #3
 bcc fu0
 rts
; ---- V1.7: CALL / LINKAGE (mesmo modulo: so entra no programa que usa DECLARATIVES ou CALL)
; chamador: JSR r_call / .word entrada / .byte n / n x (.word descritor do argumento, .byte modo 0=REFERENCE 1=CONTENT)
; subprograma: entrada: JMP corpo / .byte np / np x .word descritor do parametro (LINKAGE)
; Os parametros sao copiados na ida e, se REFERENCE, na volta (so o menor dos dois tamanhos).
; Fim do subprograma (GOBACK, EXIT PROGRAM, fim do texto): JMP r_ret, que volta a pilha do 6502
; para o ponto do CALL e desfaz os PERFORM que ficaram abertos dentro do subprograma.
CSP2 = $0FC7
CAP = $0EC8
CPP = $0ECA
CK = $0ECC
CDIR = $0ECD
CPSV = $0ECE
r_call: jsr getp
 jsr nxw
 ; V2.1: a palavra aponta um nome (nao um JMP): subprograma em NOME.COM no disco
 sta Q1
 stx Q1+1
 ldy #0
 lda (Q1),y
 cmp #$4C
 beq rcs
 jmp r_xc
rcs:
 lda RP
 pha
 lda RP+1
 pha
 lda PSP
 pha
 lda CSP2
 pha
 clc
 jsr cpar
 jsr cjmp
 pla
 sta CSP2
 pla
 sta CPSV
cu1: lda PSP
 cmp CPSV
 bcc cu2
 beq cu2
 jsr cpsp
 jmp cu1
cu2: pla
 sta RP+1
 pla
 sta RP
 sec
 jsr cpar
 ; pula n e os n x 3 bytes
 jsr nxb
 and #$7F
 sta CK
 asl a
 adc CK
 clc
 adc RP
 sta RP
 bcc cu3
 inc RP+1
cu3: jmp retp
cjmp: tsx
 stx CSP2
 ldy #0
 lda RP
 sec
 sbc #1
 sta Q1
 lda RP+1
 sbc #0
 sta Q1+1
 lda (Q1),y
 sta Q2
 iny
 lda (Q1),y
 sta Q2+1
 jmp (Q2)
r_ret: ldx CSP2
 txs
 rts
; desempilha um PERFORM (igual ao r_pend): restaura a saida antiga
cpsp: ldx PSP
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
 rts
; copia os parametros: C=0 ida (argumento -> parametro), C=1 volta (so REFERENCE)
; RP aponta o byte alto da palavra de entrada
cpar: ror CDIR
 lda RP
 sec
 sbc #1
 sta Q1
 lda RP+1
 sbc #0
 sta Q1+1
 ldy #0
 lda (Q1),y
 clc
 adc #4
 sta CPP
 iny
 lda (Q1),y
 adc #0
 sta CPP+1
 iny
 lda (Q1),y
 and #$7F
 sta CK
 lda Q1
 clc
 adc #3
 sta CAP
 lda Q1+1
 adc #0
 sta CAP+1
 ; np do subprograma: byte antes da lista
 lda CPP
 sec
 sbc #1
 sta Q1
 lda CPP+1
 sbc #0
 sta Q1+1
 ldy #0
 lda (Q1),y
 cmp CK
 bcs cp1
 sta CK
cp1: lda CK
 bne cp2
 rts
cp2: lda CAP
 sta Q1
 lda CAP+1
 sta Q1+1
 lda CPP
 sta Q2
 lda CPP+1
 sta Q2+1
 ldy #0
 lda (Q2),y
 sta D2
 iny
 lda (Q2),y
 sta D2+1
 dey
 lda (Q1),y
 sta D1
 iny
 lda (Q1),y
 sta D1+1
 bit CDIR
 bpl cpi
 iny
 lda (Q1),y
 bne cp4
 ; volta: troca origem e destino
 lda D1
 ldx D2
 sta D2
 stx D1
 lda D1+1
 ldx D2+1
 sta D2+1
 stx D1+1
cp5: jsr cpy
 jmp cp4
; V2.4: ida com modo 2 (literal): MOVE para o parametro, com o tamanho e o tipo dele
cpi: ldy #2
 lda (Q1),y
 cmp #2
 bne cp5
 jsr mvcore
cp4: lda CAP
 clc
 adc #3
 sta CAP
 bcc cp6
 inc CAP+1
cp6: lda CPP
 clc
 adc #2
 sta CPP
 bcc cp7
 inc CPP+1
cp7: dec CK
 bne cp2
 rts
; copia bytes: endereco e tamanho dos descritores D1 (origem) e D2 (destino), o menor tamanho
cpy: ldy #0
 lda (D1),y
 sta P1
 lda (D2),y
 sta P2
 iny
 lda (D1),y
 sta P1+1
 lda (D2),y
 sta P2+1
 iny
 lda (D1),y
 sta T0
 iny
 lda (D1),y
 sta T1
 cmp (D2),y
 bcc cy2
 bne cy1
 dey
 lda T0
 cmp (D2),y
 bcc cy2
cy1: ldy #2
 lda (D2),y
 sta T0
 iny
 lda (D2),y
 sta T1
cy2: ldy #0
cy3: lda T0
 ora T1
 beq cy9
 lda (P1),y
 sta (P2),y
 inc P1
 bne cy4
 inc P1+1
cy4: inc P2
 bne cy5
 inc P2+1
cy5: lda T0
 bne cy6
 dec T1
cy6: dec T0
 jmp cy3
cy9: rts

; ================= V2.1: CALL do disco. Bloco como o CALL de sempre, mas a palavra aponta o nome
; (11 bytes, $A0 no fim) e o bit 7 de n diz que ha ON EXCEPTION ([JMP L1][excecao][JMP L2][L1: NOT][L2]).
; O COBFIL.LIB (fxcal, $C209) carrega NOME.COM, roda e restaura o chamador; aqui fica o resto.
LBASE = $C200
r_xc: ldx #11
xc1: lda $E4,x
 pha
 dex
 bpl xc1
 lda RP+1
 pha
 lda RP
 pha
 lda PSP
 pha
 lda CSP2
 pha
 lda FLIB
 pha
 bne xc2
 jsr xld
xc2: lda RP
 sec
 sbc #1
 tay
 lda RP+1
 sbc #0
 tax
 tya
 sta $C05B
 jsr LBASE+9
 sta $C05A
 sta CPSV
 ; se o COBFIL.LIB foi carregado so para este CALL, o chamador continua sem arquivos (o r_stop nao fecha nada)
 pla
 bne xc2a
 sta FLIB
xc2a: pla
 sta CSP2
 pla
 sta PSP
 pla
 sta RP
 pla
 sta RP+1
 ldx #0
xc3: pla
 sta $E4,x
 inx
 cpx #12
 bne xc3
 ; nome (para a mensagem) e pula n e os n x 3 bytes
 lda RP
 sec
 sbc #1
 sta Q1
 lda RP+1
 sbc #0
 sta Q1+1
 ldy #0
 lda (Q1),y
 sta Q2
 iny
 lda (Q1),y
 sta Q2+1
 jsr nxb
 sta CDIR
 and #$7F
 sta CK
 asl a
 adc CK
 clc
 adc RP
 sta RP
 bcc xc4
 inc RP+1
xc4: lda CPSV
 beq xc9
 bit CDIR
 bpl xcerr
 ; ON EXCEPTION: pula o JMP L1 e roda os comandos da excecao
 lda RP
 clc
 adc #3
 sta RP
 bcc xc9
 inc RP+1
xc9: jmp retp
xcerr: ldx CPSV
 lda xmtl-1,x
 sta Q1
 lda xmth-1,x
 sta Q1+1
 ldy #0
 ldx #0
xe1: lda (Q1),y
 beq xe2
 sta $0200,x
 inx
 iny
 bne xe1
xe2: ldy #0
xe3: lda (Q2),y
 cmp #$A0
 beq xe4
 sta $0200,x
 inx
 iny
 cpy #11
 bne xe3
xe4: lda #0
 sta $0200,x
 lda #$00
 ldx #$02
 jmp rterr
xmtl: .byte <xm1,<xm2,<xm3,<xm4,<xm5
xmth: .byte >xm1,>xm2,>xm3,>xm4,>xm5
xm1: .asc "SUBPROGRAMA NAO ACHADO: "
 .byte 0
xm2: .asc "MEMORIA CHEIA NO CALL DE "
 .byte 0
xm3: .asc "ERRO DE LEITURA NO CALL DE "
 .byte 0
xm4: .asc "COBRT.LIB DE OUTRA VERSAO EM "
 .byte 0
xm5: .asc "NAO E SUBPROGRAMA: "
 .byte 0
; carrega COBFIL.LIB na RAM sob a ROM (igual ao mod_fst)
xld: lda #0
 sta S_PIX
xd1: jsr S_fpent
 bmi xdler
 bne xd1
 ldy #19
xd2: lda xlnm,y
 cpy #10
 bcc xd3
 lda #$A0
xd3: sta S_FNAME,y
 dey
 bpl xd2
 jsr S_ffind
 bcs xd1
 ldy #24
 lda (S_ENTL),y
 cmp #40
 bcs xdler
 lda #>LBASE
 sta S_DPG
 sta $C05B
 jsr S_fload
 sta $C05A
 pha
 jsr xdir
 pla
 bne xdler
 sta $C05B
 lda LBASE+9
 cmp #$4C
 bne xd64
 jsr LBASE
 sta $C05A
 lda #1
 sta FLIB
 rts
xd64: sta $C05A
 lda #<xm64
 ldx #>xm64
 jmp rterr
xdler: jsr xdir
 lda #<xmlb
 ldx #>xmlb
 jmp rterr
xmlb: .asc "ERRO: FALTA O ARQUIVO COBFIL.LIB"
 .byte 0
xm64: .asc "ERRO: ARQUIVOS PRECISAM DE TK2000 COM 64K"
 .byte 0
xlnm: .asc "COBFIL.LIB"
xdir: lda S_CWL
 cmp S_DESL
 bne xd4
 lda S_CWH
 cmp S_DESH
 beq xdx
xd4: lda S_DESL
 ora S_DESH
 beq xd5
 ldy #19
xd6: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl xd6
 lda #1
 jsr S_fchdir
 beq xdx
xd5: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
xdx: rts
