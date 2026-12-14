;================= Parte 7 (V1.4, fase 2b): EXIT PERFORM
; PERFORM em linha: EXDL/H = saida do laco (o JMP que pula o corpo), EXSL/H = vaga de saida do corpo,
; EXCL/H = cadeia dos JMP para o fim do corpo (JSR r_pend). EXIT PERFORM grava a saida do laco na vaga
; e salta para o fim do corpo: r_pend desempilha o PERFORM e continua depois do laco.
EXDL: .byte 0
EXDH: .byte 0
EXSL: .byte 0
EXSH: .byte 0
EXCL: .byte 0
EXCH: .byte 0
; guarda o contexto de fora na pilha (6 bytes abaixo do endereco de volta)
xpush: pla
 sta X6
 pla
 sta X7
 ldx #5
xpu1: lda EXDL,x
 pha
 dex
 bpl xpu1
 lda X7
 pha
 lda X6
 pha
 rts
; restaura o contexto de fora (o PERFORM em linha termina com jmp xpop: os 6 bytes estao no topo)
xpop: ldx #0
xpo1: pla
 sta EXDL,x
 inx
 cpx #6
 bne xpo1
 rts
; contexto novo: saida = OP; vaga = simbolo do corpo (na pilha do chamador: $0103/$0104 depois do jsr)
xset: lda OP
 sta EXDL
 lda OP+1
 sta EXDH
 tsx
 lda $0104,x
 sta W
 lda $0103,x
 sta W+1
 ldy #6
 lda (W),y
 sta EXSL
 iny
 lda (W),y
 sta EXSH
 lda #0
 sta EXCL
 sta EXCH
 rts
; ---- EXIT [PERFORM]
sexit: jsr next
 lda #K_PERFORM
 jsr iskw
 beq sxp1
 lda TT
 cmp #T_ID
 bne sxp0
 lda #<spar
 ldx #>spar
 jsr tcmp
 bne sxp0
 ; V1.4: EXIT PARAGRAPH = salto para o fim do paragrafo atual
 lda PXCL
 ldx PXCH
 jsr ejch
 sta PXCL
 stx PXCH
 rts
sxp0: jmp unget
sxp1: lda EXDH
 bne sxp2
 lda #<mexp
 ldx #>mexp
 jmp cerr
sxp2: lda #$A9
 jsr emit
 lda EXDL
 jsr emit
 lda #$8D
 jsr emit
 lda EXSL
 ldx EXSH
 jsr emitw
 lda #$A9
 jsr emit
 lda EXDH
 jsr emit
 lda #$8D
 jsr emit
 lda EXSL
 clc
 adc #1
 ldx EXSH
 bcc sxp3
 inx
sxp3: jsr emitw
 lda EXCL
 ldx EXCH
 jsr ejch
 sta EXCL
 stx EXCH
 rts
mexp: .asc "EXIT PERFORM FORA DE PERFORM EM LINHA"
 .byte 0
spar: .byte 9,$50,$41,$52,$41,$47,$52,$41,$50,$48
PXCL: .byte 0
PXCH: .byte 0
; fim do paragrafo: os EXIT PARAGRAPH saltam para ca
pxfix: lda PXCL
 ldx PXCH
 jsr patch
 lda #0
 sta PXCL
 sta PXCH
 rts
;---- ACCEPT ... FROM DATE YYYYMMDD (ADK 3) / DAY YYYYDDD (ADK 4): ano com 4 digitos
adyy: lda ADK
 cmp #2
 bcs ay9
 jsr next
 lda TT
 cmp #T_ID
 bne ay8
 lda #<tyymd
 ldx #>tyymd
 ldy ADK
 beq ay2
 lda #<tyydd
 ldx #>tyydd
ay2: jsr tcmp
 bne ay8
 lda ADK
 clc
 adc #3
 sta ADK
 rts
ay8: jmp unget
ay9: rts
tyymd: .byte 8
 .byte 89,89,89,89,77,77,68,68
tyydd: .byte 7
 .byte 89,89,89,89,68,68,68
; tcmp: Z=1 se o simbolo atual (TB, TL letras) e o texto A/X (1o byte = tamanho)
tcmp: sta W
 stx W+1
 ldy #0
 lda (W),y
 cmp TL
 bne tc9
 tay
tc1: lda (W),y
 cmp TB-1,y
 bne tc9
 dey
 bne tc1
tc9: rts
;---- LENGTH OF nome: vira o literal numerico com o tamanho do campo (bytes)
lenof: jsr next
 lda #K_OF
 jsr iskw
 bne lo8
 jsr next
 lda TT
 cmp #T_ID
 bne lo8
 jsr symfind
 bcc lo1
 lda #<mndef
 ldx #>mndef
 jmp cerr
lo1: ldy #1
 lda (SP_),y
 cmp #$FC
 bcs lo8
 ldy #6
 lda (SP_),y
 sta X0
 iny
 lda (SP_),y
 sta X1
 ; X0/X1 -> digitos decimais em TB (sem zeros a esquerda)
 lda #0
 sta TL
 sta X2
 ldx #4
lo2: ldy #$30
lo3: lda X0
 sec
 sbc lo10l,x
 pha
 lda X1
 sbc lo10h,x
 bcc lo4
 sta X1
 pla
 sta X0
 iny
 bne lo3
lo4: pla
 cpy #$30
 bne lo5
 lda X2
 bne lo5
 cpx #0
 bne lo6
lo5: tya
 ldy TL
 sta TB,y
 inc TL
 inc X2
lo6: dex
 bpl lo2
 lda #T_NUM
 sta TT
 rts
lo8: jmp opinv
lo10l: .byte 1,10,100,232,16
lo10h: .byte 0,0,0,3,39
;================= V1.4: INITIALIZE nome... [REPLACING categoria [DATA] BY figurativa ...]
; Cada item elementar recebe MOVE SPACES (alfanumerico, alfabetico, editado X) ou MOVE ZEROS (numerico,
; numerico editado). FILLER e nivel 88 ficam de fora. Tabela (OCCURS): inicia a 1a ocorrencia e copia
; essa ocorrencia por cima das outras (copia de bytes da esquerda para a direita).
IRAL: .byte 0
IRAH: .byte 0
IRNL: .byte 0
IRNH: .byte 0
ITN: .byte 0
ITGL: .byte 0,0,0,0,0,0,0,0
ITGH: .byte 0,0,0,0,0,0,0,0
IWL: .byte 0
IWH: .byte 0
ILT: .byte 0
ILW: .byte 0
INXL: .byte 0
INXH: .byte 0
IPSP: .byte 0
IPL: .byte 0,0,0,0
IPH: .byte 0,0,0,0
IPV: .byte 0,0,0,0
IQL: .byte 0
IQH: .byte 0
ISL: .byte 0
ISH: .byte 0
IML: .byte 0
IMH: .byte 0
ICAT: .byte 0
ITI: .byte 0
malnum: .byte 12,$41,$4C,$50,$48,$41,$4E,$55,$4D,$45,$52,$49,$43
sinit: lda #<R_d_space
 sta IRAL
 lda #>R_d_space
 sta IRAH
 lda #<R_d_zero
 sta IRNL
 lda #>R_d_zero
 sta IRNH
 lda #0
 sta ITN
zi1: jsr next
 lda TT
 cmp #T_ID
 bne zi3
 jsr symfind
 bcc zi2
 lda #<mndef
 ldx #>mndef
 jmp cerr
zi2: ldy #1
 lda (SP_),y
 cmp #88
 beq ziinv
 cmp #$FC
 bcs ziinv
 ldx ITN
 cpx #8
 bcs ziinv
 lda SP_
 sta ITGL,x
 lda SP_+1
 sta ITGH,x
 inc ITN
 jmp zi1
ziinv: jmp opinv
zi3: lda ITN
 beq ziinv
 lda #K_REPLACING
 jsr iskw
 bne zi8
zi4: jsr next
 lda #K_NUMERIC
 jsr iskw
 bne zi4a
 lda #1
 bne zi4c
zi4a: lda #K_ALPHABETIC
 jsr iskw
 beq zi4b
 lda TT
 cmp #T_ID
 bne zi8
 lda #<malnum
 ldx #>malnum
 jsr tcmp
 bne ziinv
zi4b: lda #0
zi4c: sta ICAT
 jsr next
 lda #K_DATA
 jsr iskw
 bne zi5
 jsr next
zi5: lda #K_BY
 jsr iskw
 bne ziinv
 jsr next
 lda TT
 cmp #T_KW
 bne ziinv
 lda TK
 ldx #<R_d_space
 ldy #>R_d_space
 cmp #K_SPACE
 beq zi6
 cmp #K_SPACES
 beq zi6
 ldx #<R_d_zero
 ldy #>R_d_zero
 cmp #K_ZERO
 beq zi6
 cmp #K_ZEROS
 beq zi6
 cmp #K_ZEROES
 beq zi6
 ldx #<R_d_high
 ldy #>R_d_high
 cmp #K_HIGH_VALUES
 beq zi6
 ldx #<R_d_low
 ldy #>R_d_low
 cmp #K_LOW_VALUES
 bne ziinv
zi6: lda ICAT
 bne zi6n
 stx IRAL
 sty IRAH
 jmp zi4
zi6n: stx IRNL
 sty IRNH
 jmp zi4
zi8: jsr unget
 ; gera o codigo de cada alvo
 lda #0
 sta ITI
zi9: ldx ITI
 cpx ITN
 bne zi10
 rts
zi10: lda ITGL,x
 sta IWL
 lda ITGH,x
 sta IWH
 jsr iwalk
 inc ITI
 jmp zi9
; percorre o item IWL/H e os que estao abaixo dele
iwalk: jsr iset
 ldy #1
 lda (SP_),y
 sta ILT
 lda #0
 sta IPSP
iw1: jsr iset
 ldy #1
 lda (SP_),y
 sta ILW
 ; proxima entrada que nao e nivel 88 -> INXL/H
 lda IWL
 sta INXL
 lda IWH
 sta INXH
iw2: lda INXL
 sta W
 lda INXH
 sta W+1
 ldy #0
 lda (W),y
 clc
 adc INXL
 sta INXL
 bcc iw2a
 inc INXH
iw2a: lda INXL
 sta W
 lda INXH
 sta W+1
 lda (W),y
 beq iw3
 iny
 lda (W),y
 cmp #88
 beq iw2
 ; filho se nivel > ILW e < 66 (nao 66, 77, 88, arquivo nem paragrafo)
 cmp #66
 bcs iw3
 cmp ILW
 beq iw3
 bcs iw4
iw3: ; elementar: MOVE da figurativa (FILLER fica de fora)
 jsr iset
 ldy #12
 lda (SP_),y
 beq iw4
 jsr imove
iw4: ; o proprio item tem OCCURS? empilha a copia das ocorrencias
 jsr iocc
 ; avanca
 lda INXL
 sta IWL
 lda INXH
 sta IWH
 jsr iset
 ldy #0
 lda (SP_),y
 beq iw8
 iny
 lda (SP_),y
 cmp #66
 bcs iw8
 cmp ILT
 bcc iw8
 beq iw8
 ; fecha as tabelas de nivel >= este
 sta ILW
iw5: ldx IPSP
 beq iw1
 lda IPV-1,x
 cmp ILW
 bcc iw1
 jsr ipop
 jmp iw5
iw8: ldx IPSP
 beq iw9
 jsr ipop
 jmp iw8
iw9: rts
iset: lda IWL
 sta SP_
 lda IWH
 sta SP_+1
 rts
; MOVE figurativa TO item SP_
imove: ldy #2
 lda (SP_),y
 and #7
 ldx IRNL
 ldy IRNH
 cmp #C_NUM
 beq im1
 cmp #C_NED
 beq im1
 ldx IRAL
 ldy IRAH
im1: stx W
 sty W+1
 jsr resetops
 lda #2
 ldx W
 ldy W+1
 jsr addop
 jsr iset
 lda #0
 ldx SP_
 ldy SP_+1
 jsr addop
 jsr sm4
 jmp resetops
; o item SP_ tem OCCURS proprio (ultima dimensao da extensao e ele mesmo)? empilha
iocc: jsr iset
 lda SP_
 sta W2
 lda SP_+1
 sta W2+1
 jsr gext
 beq ioc9
 lda (W2),y
 dey
 dey
 dey
 dey
 lda (W2),y
 cmp IWL
 bne ioc9
 iny
 lda (W2),y
 cmp IWH
 bne ioc9
 ldx IPSP
 cpx #4
 bcs ioc9
 lda IWL
 sta IPL,x
 lda IWH
 sta IPH,x
 lda ILW
 sta IPV,x
 inc IPSP
ioc9: rts
; desempilha uma tabela: copia a 1a ocorrencia por cima das outras
ipop: dec IPSP
 ldx IPSP
 lda IPL,x
 sta W2
 lda IPH,x
 sta W2+1
 jsr gext
 iny
 ; Y aponta o byte n+1? volta: qtd lo/hi = posicao n-2, n-1
 dey
 dey
 lda (W2),y
 sta IQH
 dey
 lda (W2),y
 sta IQL
 lda IQL
 bne ipo1
 dec IQH
ipo1: dec IQL
 lda IQL
 ora IQH
 bne ipo2
 rts
ipo2: ldy #6
 lda (W2),y
 sta ISL
 iny
 lda (W2),y
 sta ISH
 ; IM = (qtd-1) * tamanho
 lda #0
 sta IML
 sta IMH
 ldx #16
ipm: asl IML
 rol IMH
 asl IQL
 rol IQH
 bcc ipm1
 lda IML
 clc
 adc ISL
 sta IML
 lda IMH
 adc ISH
 sta IMH
ipm1: dex
 bne ipm
 ; JMP por cima de dois descritores de grupo
 lda #$4C
 jsr emit
 lda OP
 sta X4
 lda OP+1
 sta X5
 lda #0
 jsr emit
 lda #0
 jsr emit
 ; origem: endereco, IM, grupo
 lda OP
 sta X2
 lda OP+1
 sta X3
 ldy #4
 lda (W2),y
 sta X0
 iny
 lda (W2),y
 sta X1
 lda X0
 jsr emit
 lda X1
 jsr emit
 jsr ipdsc
 ; destino: endereco + tamanho
 lda OP
 pha
 lda OP+1
 pha
 lda X0
 clc
 adc ISL
 jsr emit
 lda X1
 adc ISH
 jsr emit
 jsr ipdsc
 ldy #0
 lda OP
 sta (X4),y
 iny
 lda OP+1
 sta (X4),y
 ; JSR r_move / origem / destino
 lda #$20
 jsr emit
 lda #<R_r_move
 ldx #>R_r_move
 jsr emitw
 lda X2
 ldx X3
 jsr emitw
 pla
 tax
 pla
 jmp emitw
ipdsc: lda IML
 jsr emit
 lda IMH
 jsr emit
 lda #C_GRP
 jsr emit
 lda #0
 jsr emit
 lda #0
 jsr emit
 lda #0
 jmp emit
; V1.4: DECIMAL-POINT IS COMMA: o programa liga a troca de . e , na edicao numerica
dcinit: lda DPCH
 cmp #$2C
 bne dci9
 lda #$A9
 jsr emit
 lda #1
 jsr emit
 lda #$8D
 jsr emit
 lda #<R_DCF
 ldx #>R_DCF
 jmp emitw
dci9: rts
;================= V1.4: pedaco de campo nome(inicio:tamanho) / nome(inicio:)
; inicio numero ou nome numerico; tamanho numero (ou LENGTH OF). Vira um descritor alfanumerico
; no bloco de dados; com inicio em variavel, JSR r_sub calcula o endereco antes do comando
; (passo 1, limite = tamanho do item).
RFEL: .byte 0
RFEH: .byte 0
RFV: .byte 0
RFVL: .byte 0
RFVH: .byte 0
RFSL: .byte 0
RFSH: .byte 0
RFLL: .byte 0
RFLH: .byte 0
RFDL: .byte 0
RFDH: .byte 0
mrfm: .asc "PEDACO DE CAMPO INVALIDO"
 .byte 0
refmod: lda SP_
 sta RFEL
 lda SP_+1
 sta RFEH
 lda #0
 sta RFV
 jsr next
 lda TT
 cmp #T_NUM
 bne rf1
 jsr numv16
 bcs rferr
 lda X0
 sta RFSL
 lda X1
 sta RFSH
 ora X0
 beq rferr
 jmp rf2
rf1: cmp #T_ID
 bne rferr
 jsr symfind
 bcs rferr
 ldy #2
 lda (SP_),y
 and #7
 cmp #C_NUM
 bne rferr
 lda #1
 sta RFV
 lda SP_
 sta RFVL
 lda SP_+1
 sta RFVH
 lda #1
 sta RFSL
 lda #0
 sta RFSH
rf2: jsr next
 lda TT
 cmp #T_OTH
 bne rferr
 ldx LPOS
 lda LB-1,x
 cmp #$3A
 bne rferr
 ; tamanho
 jsr next
 lda TT
 cmp #T_RP
 bne rf3
 ; sem tamanho: ate o fim (so com inicio fixo)
 lda RFV
 bne rferr
 jsr rflen
 sec
 sbc RFSL
 sta RFLL
 txa
 sbc RFSH
 sta RFLH
 inc RFLL
 bne rf5
 inc RFLH
 jmp rf5
rferr: lda #<mrfm
 ldx #>mrfm
 jmp cerr
rf3: lda #K_LENGTH
 jsr iskw
 bne rf3a
 jsr lenof
rf3a: lda TT
 cmp #T_NUM
 bne rferr
 jsr numv16
 bcs rferr
 lda X0
 sta RFLL
 lda X1
 sta RFLH
 ora X0
 beq rferr
 jsr next
 lda TT
 cmp #T_RP
 bne rferr
rf5: ; inicio + tamanho - 1 <= tamanho do item
 lda RFSL
 clc
 adc RFLL
 sta X2
 lda RFSH
 adc RFLH
 sta X3
 lda X2
 bne rf5a
 dec X3
rf5a: dec X2
 jsr rflen
 cmp X2
 txa
 sbc X3
 bcc rferr
 ; abre um bloco novo para o descritor (BLKO que sobra do comando anterior ja foi fechado por fixops)
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta RFDL
 lda OP+1
 sta RFDH
 jsr rfent
 ldy #4
 lda (W2),y
 clc
 adc RFSL
 sta X2
 iny
 lda (W2),y
 adc RFSH
 sta X3
 lda X2
 bne rf6
 dec X3
rf6: dec X2
 lda X2
 jsr emit
 lda X3
 jsr emit
 lda RFLL
 jsr emit
 lda RFLH
 jsr emit
 lda #C_ALN
 jsr emit
 lda #0
 jsr emit
 lda #0
 jsr emit
 lda #0
 jsr emit
 lda RFV
 beq rf8
 lda RFVL
 sta W2
 lda RFVH
 sta W2+1
 jsr mkdesc
 sta RFVL
 stx RFVH
 jsr rfclo
 ; JSR r_sub / din / base / 1 / desc, 0, 1, tamanho do item
 lda #$20
 jsr emit
 lda #<R_r_sub
 ldx #>R_r_sub
 jsr emitw
 lda RFDL
 ldx RFDH
 jsr emitw
 jsr rfent
 ldy #4
 jsr em2
 lda #1
 jsr emit
 lda RFVL
 ldx RFVH
 jsr emitw
 lda #0
 tax
 jsr emitw
 lda #1
 ldx #0
 jsr emitw
 jsr rfent
 ldy #6
 jsr em2
rf8: jsr rfclo
 lda #2
 ldx RFDL
 ldy RFDH
 jmp addop
rfent: lda RFEL
 sta W2
 lda RFEH
 sta W2+1
 rts
; A/X = tamanho do item
rflen: jsr rfent
 ldy #7
 lda (W2),y
 tax
 dey
 lda (W2),y
 rts
; fecha o bloco de dados aberto (o JMP passa a pular ate aqui)
rfclo: lda BLKO
 beq rfc9
 lda BLKL
 sta W
 lda BLKH
 sta W+1
 ldy #0
 lda OP
 sta (W),y
 iny
 lda OP+1
 sta (W),y
 lda #0
 sta BLKO
rfc9: rts
; ---- condicao com contas (A > B - C): sujeito em EXPB 0..SXN-1, objeto SXN..EXN-1
SXN: .byte 0
cexp: lda SXN
 cmp #2
 bne cx1
 lda EXN
 cmp #4
 bne cx1
 lda EXPB
 cmp #1
 bne cx1
 lda EXPB+2
 cmp #1
 bne cx1
 ; dois operandos simples: relacao comum
 jsr fixops
 jsr cxsub
 ldx EXPB+1
 ldy EXPB+3
 jmp emrel
cx1: jsr bcbeg
 jsr cxsub
 ldx #0
cx2: cpx EXN
 beq cx4
 jsr bcx
 inx
 inx
 jmp cx2
 ; compara (10), fim (0); LDA #RELM / LDX CMPR / BEQ +4 / LSR A / DEX / BNE -4 / AND #1
cx4: ldx #0
cx5: lda cxcod,x
 cmp #$FF
 bne cx6
 lda RELM
cx6: cpx #5
 bne cx7
 lda #<R_CMPR
cx7: cpx #6
 bne cx8
 lda #>R_CMPR
cx8: stx EI
 jsr emit
 ldx EI
 inx
 cpx #15
 bne cx5
 lda #$D0
 jmp brf
cxcod: .byte 10,0,$A9,$FF,$AE,0,0,$F0,4,$4A,$CA,$D0,$FC,$29,1
; guarda o sujeito (se for um operando so) para relacoes abreviadas
cxsub: lda #0
 sta SUBJT
 lda SXN
 cmp #2
 bne cxs9
 lda EXPB
 cmp #1
 bne cxs9
 lda EXPB+1
 sta X0
 asl a
 clc
 adc X0
 tax
 lda OPL+1,x
 sta SUBJL
 lda OPL+2,x
 sta SUBJH
 lda #1
 sta SUBJT
cxs9: rts
; sujeito tem de ser um operando so (classe, sinal, abreviada)
sxchk: lda SXN
 cmp #2
 beq sxc9
 jmp cnderr
sxc9: rts
; ---- emite o par EXPB,x da expressao (1 empilha, 11 funcao, 12 ORD de campo); preserva X
bcx: stx EI
 lda EXPB,x
 cmp #12
 beq bcxo
 jsr emit
 ldx EI
 lda EXPB,x
 cmp #1
 beq bcxw
 cmp #11
 bne bcx9
 lda EXPB+1,x
 jsr emit
 jmp bcx9
bcxo: lda #11
 jsr emit
 lda #4
 jsr emit
 ldx EI
bcxw: lda EXPB+1,x
 tax
 jsr opw
bcx9: ldx EI
 rts
;================= V1.4: FUNCTION
; Em conta (COMPUTE, condicao): INTEGER, MOD, RANDOM, ORD, INTEGER-OF-DATE viram codigos do r_calc
; (11 + numero, modulo FN). Em qualquer operando: REVERSE (copia invertida) e LENGTH (constante).
FNI: .byte 0
FNLN: .byte 0
FNSL: .byte 0
FNSH: .byte 0
FNBL: .byte 0
FNBH: .byte 0
FNDL: .byte 0
FNDH: .byte 0
FNPL: .byte 0
FNPH: .byte 0
sfunc: .byte 8,$46,$55,$4E,$43,$54,$49,$4F,$4E
fntab: .byte 7,$49,$4E,$54,$45,$47,$45,$52,1
 .byte 3,$4D,$4F,$44,2
 .byte 3,$4F,$52,$44,4
 .byte 15,$49,$4E,$54,$45,$47,$45,$52,$2D,$4F,$46,$2D,$44,$41,$54,$45,5
 .byte 7,$52,$45,$56,$45,$52,$53,$45,6
 .byte 0
mfnv: .asc "FUNCTION INVALIDA"
 .byte 0
mfnx: .asc "ESTA FUNCTION SO VALE EM CONTA"
 .byte 0
; C=0 se o simbolo atual e a palavra FUNCTION
isfn: lda TT
 cmp #T_ID
 bne isf9
 lda #<sfunc
 ldx #>sfunc
 jsr tcmp
 bne isf9
 clc
 rts
isf9: sec
 rts
fnerr: lda #<mfnv
 ldx #>mfnv
 jmp cerr
fnlp: jsr next
 lda TT
 cmp #T_LP
 bne fnerr
 rts
fnrq: jsr next
 lda TT
 cmp #T_RP
 bne fnerr
 rts
; nome da funcao (simbolo atual) -> A: 1 INTEGER 2 MOD 3 RANDOM 4 ORD 5 INTEGER-OF-DATE 6 REVERSE 7 LENGTH
fnname: lda TT
 cmp #T_KW
 bne fnn1
 lda TK
 cmp #K_RANDOM
 bne fnn0
 lda #3
 rts
fnn0: cmp #K_LENGTH
 bne fnerr
 lda #7
 rts
fnn1: cmp #T_ID
 bne fnerr
 lda #<fntab
 sta FNPL
 lda #>fntab
 sta FNPH
fnn2: ldy #0
 lda FNPL
 sta W
 lda FNPH
 sta W+1
 lda (W),y
 beq fnerr
 lda FNPL
 ldx FNPH
 jsr tcmp
 beq fnn3
 ldy #0
 lda (W),y
 clc
 adc #2
 adc FNPL
 sta FNPL
 bcc fnn2
 inc FNPH
 jmp fnn2
fnn3: ldy #0
 lda (W),y
 tay
 iny
 lda (W),y
 rts
; operando de conta (sexpr): C=1 se nao e FUNCTION; C=0 ja tratado
fnex: jsr isfn
 bcc fe0
 rts
fe0: jsr next
 jsr fnname
 cmp #6
 bcs feop
 sta FNI
 lda #16
 jsr usem
 lda FNI
 cmp #3
 beq fer
 cmp #4
 beq feo
 ; INTEGER, MOD, INTEGER-OF-DATE: ( argumentos ) ; a funcao sai no )
 jsr fnlp
 lda FNI
 ora #$80
 jsr expush
 lda #$FF
 jsr expush
 lda #0
 sta X7
 clc
 rts
fer: lda #11
 ldx #3
 jsr exout
 jmp fee
feo: jsr fnlp
 jsr next
 jsr operand
 bcc feo1
 jmp fnerr
feo1: jsr fnrq
 lda #12
 ldx NOPS
 dex
 jsr exout
fee: lda #1
 sta X7
 clc
 rts
feop: jsr fnop2
 lda #1
 ldx NOPS
 dex
 jsr exout
 jmp fee
; depois de ) : se o ( era de uma funcao, ela sai agora
fnrp: ldx ESP
 beq fnr9
 lda OPSTK-1,x
 cmp #$FF
 beq fnr9
 cmp #$80
 bcc fnr9
 dec ESP
 and #$7F
 tax
 lda #11
 jsr exout
fnr9: rts
; operando depois de operando dentro de funcao: novo argumento (C=0)
fnarg: ldx ESP
fna1: beq fna9
 lda OPSTK-1,x
 cmp #$FF
 beq fna2
 dex
 jmp fna1
fna2: cpx #2
 bcc fna9
 lda OPSTK-2,x
 cmp #$FF
 beq fna9
 cmp #$80
 bcc fna9
fna3: ldx ESP
 lda OPSTK-1,x
 cmp #$FF
 beq fna4
 dec ESP
 ldx #0
 jsr exout
 jmp fna3
fna4: jsr unget
 lda #0
 sta X7
 clc
 rts
fna9: sec
 rts
; operando comum que nao e nome definido: FUNCTION REVERSE / LENGTH
opfn: jsr isfn
 bcc of1
 lda #<mndef
 ldx #>mndef
 jmp cerr
of1: jsr next
 jsr fnname
 cmp #6
 bcs fnop2
 lda #<mfnx
 ldx #>mfnx
 jmp cerr
fnop2: cmp #7
 bne fnrev
 ; FUNCTION LENGTH(nome): igual a LENGTH OF nome
 jsr fnlp
 jsr next
 lda TT
 cmp #T_ID
 bne fnerr2
 jsr symfind
 bcs fnerr2
 lda SP_
 pha
 lda SP_+1
 pha
 jsr fnrq
 pla
 sta SP_+1
 pla
 sta SP_
 jsr lo1
 jmp op2a
fnerr2: jmp fnerr
; FUNCTION REVERSE(nome): copia invertida num campo de trabalho (ate 255 bytes, sem OCCURS)
fnrev: jsr fnlp
 jsr next
 lda TT
 cmp #T_ID
 bne fnerr2
 jsr symfind
 bcs fnerr2
 ldy #1
 lda (SP_),y
 cmp #88
 beq fnerr2
 cmp #$FC
 bcs fnerr2
 lda SP_
 sta W2
 lda SP_+1
 sta W2+1
 jsr gext
 bne fnerr2
 ldy #7
 lda (SP_),y
 bne fnerr2
 dey
 lda (SP_),y
 beq fnerr2
 sta FNLN
 ldy #4
 lda (SP_),y
 sta FNSL
 iny
 lda (SP_),y
 sta FNSH
 jsr fnrq
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta FNBL
 lda OP+1
 sta FNBH
 ldx FNLN
frv1: lda #$20
 jsr emit
 dex
 bne frv1
 lda OP
 sta FNDL
 lda OP+1
 sta FNDH
 lda FNBL
 ldx FNBH
 jsr emitw
 lda FNLN
 ldx #0
 jsr emitw
 lda #C_ALN
 jsr emit
 lda #0
 jsr emit
 lda #0
 tax
 jsr emitw
 jsr rfclo
 ; LDX #0 / LDY #n-1 / LDA orig,Y / STA trab,X / INX / DEY / CPX #n / BNE -12
 lda #$A2
 jsr emit
 lda #0
 jsr emit
 lda #$A0
 jsr emit
 ldx FNLN
 dex
 txa
 jsr emit
 lda #$B9
 jsr emit
 lda FNSL
 ldx FNSH
 jsr emitw
 lda #$9D
 jsr emit
 lda FNBL
 ldx FNBH
 jsr emitw
 lda #$E8
 jsr emit
 lda #$88
 jsr emit
 lda #$E0
 jsr emit
 lda FNLN
 jsr emit
 lda #$D0
 jsr emit
 lda #$F4
 jsr emit
 lda #2
 ldx FNDL
 ldy FNDH
 jmp addop
; C=0 se ha ( aberto na pilha da conta
hasgp: ldx ESP
hg1: beq hg9
 lda OPSTK-1,x
 cmp #$FF
 beq hg8
 dex
 jmp hg1
hg8: clc
 rts
hg9: sec
 rts
; ================= V1.4: SET condicao-88 TO TRUE (chamado no inicio do SET)
settr: jsr next
 lda TT
 cmp #T_ID
 bne st8
 jsr symfind
 bcs st8
 ldy #1
 lda (SP_),y
 cmp #88
 bne st8
 pla
 pla
 lda SP_
 sta C8EL
 lda SP_+1
 sta C8EH
 ldy #12
 lda (SP_),y
 clc
 adc #13
 sta C8O
 jsr c8rd
 jsr c8rec
 lda #K_TO
 jsr expkw
 lda #K_TRUE
 jsr expkw
 lda #$20
 jsr emit
 lda #<R_r_move
 ldx #>R_r_move
 jsr emitw
 ldx #1
 jsr opw
 ldx #0
 jmp opw
st8: jmp unget
; ================= V1.4: SEARCH [ALL] tabela [AT END comandos] WHEN condicao comandos ... [END-SEARCH]
; o indice e o primeiro INDEXED BY da tabela; SEARCH ALL procura em sequencia a partir de 1
SRAL: .byte 0
SRIL: .byte 0
SRIH: .byte 0
SRQL: .byte 0
SRQH: .byte 0
msrc: .asc "SEARCH PEDE TABELA COM OCCURS E INDEXED BY"
 .byte 0
zqer: lda #<msrc
 ldx #>msrc
 jmp cerr
ssrch: lda #0
 sta SRAL
 jsr next
 lda #K_ALL
 jsr iskw
 bne zq0
 inc SRAL
 jsr next
zq0: lda TT
 cmp #T_ID
 bne zqer
 jsr symfind
 bcs zqer
 lda SP_
 sta W2
 lda SP_+1
 sta W2+1
 jsr gext
 beq zqer
 dey
 dey
 dey
 dey
 lda (W2),y
 cmp SP_
 bne zqer
 iny
 lda (W2),y
 cmp SP_+1
 bne zqer
 iny
 lda (W2),y
 clc
 adc #1
 sta SRQL
 iny
 lda (W2),y
 adc #0
 sta SRQH
 ldy #0
 lda (W2),y
 clc
 adc W2
 sta W2
 bcc zq1
 inc W2+1
zq1: ldy #0
 lda (W2),y
 beq zqer
 iny
 lda (W2),y
 cmp #77
 bne zqer
 iny
 lda (W2),y
 cmp #C_NUM+$80
 bne zqer
 ldy #10
 lda (W2),y
 cmp #4
 bne zqer
 ldy #4
 lda (W2),y
 sta SRIL
 iny
 lda (W2),y
 sta SRIH
 lda SRAL
 beq zq2
 ; SEARCH ALL: indice = 1
 lda #$A9
 jsr emit
 lda #1
 jsr emit
 jsr srsti
 lda #$A9
 jsr emit
 lda #0
 jsr emit
 jsr srsth
 ; L: LDA lo / CMP #<q+1 / LDA hi / SBC #>q+1 / BCS +3 / JMP IR
zq2: lda SRIL
 pha
 lda SRIH
 pha
 lda OP
 pha
 lda OP+1
 pha
 lda #$AD
 jsr emit
 jsr sradl
 lda #$C9
 jsr emit
 lda SRQL
 jsr emit
 lda #$AD
 jsr emit
 jsr sradh
 lda #$E9
 jsr emit
 lda SRQH
 jsr emit
 lda #$B0
 jsr emit
 lda #3
 jsr emit
 lda #0
 tax
 jsr ejch
 pha
 txa
 pha
 jsr next
 lda #K_VARYING
 jsr iskw
 bne zq3
 jmp opinv
zq3: lda #K_AT
 jsr iskw
 bne zq4
 lda #K_END
 jsr expkw
 jsr stlist
 jmp zq5
zq4: jsr unget
zq5: lda #0
 tax
 jsr ejch
 sta X6
 stx X7
 pla
 tax
 pla
 jsr patch
 lda X6
 pha
 lda X7
 pha
zqw: jsr next
 lda #K_WHEN
 jsr iskw
 bne zqend
 lda #0
 sta CURFL
 sta CURFH
 sta NEGF
 sta SUBJT
 jsr cond
 lda CURFL
 pha
 lda CURFH
 pha
 jsr stlist
 tsx
 ldy $0104,x
 lda $0103,x
 tax
 tya
 jsr ejch
 sta X6
 stx X7
 tsx
 lda X6
 sta $0104,x
 lda X7
 sta $0103,x
 pla
 tax
 pla
 jsr patch
 jmp zqw
zqend: jsr unget
 ; nenhum WHEN: INC indice / JMP L
 tsx
 lda $0105,x
 sta SRIH
 lda $0106,x
 sta SRIL
 lda #$EE
 jsr emit
 jsr sradl
 lda #$D0
 jsr emit
 lda #3
 jsr emit
 lda #$EE
 jsr emit
 jsr sradh
 lda #$4C
 jsr emit
 tsx
 lda $0104,x
 pha
 lda $0103,x
 tax
 pla
 jsr emitw
 lda #K_END_SEARCH
 jsr optend
 pla
 tax
 pla
 jsr patch
 pla
 pla
 pla
 pla
 rts
srsti: lda #$8D
 jsr emit
sradl: lda SRIL
 ldx SRIH
 jmp emitw
srsth: lda #$8D
 jsr emit
sradh: lda SRIL
 clc
 adc #1
 ldx SRIH
 jmp emitw
