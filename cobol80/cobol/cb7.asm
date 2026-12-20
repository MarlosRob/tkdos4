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
 ; V1.7: EXIT PROGRAM: volta do subprograma; no programa principal nao faz nada
 lda #K_PROGRAM
 jsr iskw
 bne sxq
 lda CTU
 beq sxq9
 jmp eret
sxq9: rts
sxq: lda #K_PERFORM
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
RFW: .byte 0
RFWL: .byte 0
RFWH: .byte 0
RFQL: .byte 0
RFQH: .byte 0
mrfm: .asc "PEDACO DE CAMPO INVALIDO"
 .byte 0
refmod: lda SP_
 sta RFEL
 lda SP_+1
 sta RFEH
 lda #0
 sta RFV
 sta RFW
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
 ; V2.3: tamanho em nome numerico: o comando grava o valor no descritor (JSR r_calc)
rf3a: lda TT
 cmp #T_ID
 bne rf3b
 jsr symfind
 bcs rferr
 ldy #2
 lda (SP_),y
 and #7
 cmp #C_NUM
 bne rferr
 inc RFW
 lda SP_
 sta RFWL
 lda SP_+1
 sta RFWH
 lda #1
 sta RFLL
 lda #0
 sta RFLH
 beq rf4
rf3b: cmp #T_NUM
 bne rferr
 jsr numv16
 bcs rferr
 lda X0
 sta RFLL
 lda X1
 sta RFLH
 ora X0
 beq rferr
rf4: jsr next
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
 lda RFW
 beq rf7
 lda OP
 sta RFQL
 lda OP+1
 sta RFQH
 lda RFDL
 clc
 adc #2
 tay
 lda RFDH
 adc #0
 tax
 tya
 jsr emitw
 lda #2
 ldx #0
 jsr emitw
 lda #C_NUM+$80
 jsr emit
 lda #0
 jsr emit
 lda #4
 ldx #0
 jsr emitw
 lda RFWL
 sta W2
 lda RFWH
 sta W2+1
 jsr mkdesc
 sta RFWL
 stx RFWH
rf7: lda RFV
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
 lda RFW
 beq rf9
 lda #$20
 jsr emit
 lda #<R_r_calc
 ldx #>R_r_calc
 jsr emitw
 lda #1
 jsr emit
 lda RFWL
 ldx RFWH
 jsr emitw
 lda #8
 jsr emit
 lda RFQL
 ldx RFQH
 jsr emitw
 lda #0
 tax
 jsr emitw
rf9: lda #2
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
 cmp #13
 beq bcxn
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
bcxn: lda #11
 jsr emit
 lda #12
 bne bcxq
bcxo: lda #11
 jsr emit
 lda #4
bcxq: jsr emit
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
 .byte 10,$55,$50,$50,$45,$52,$2D,$43,$41,$53,$45,8
 .byte 10,$4C,$4F,$57,$45,$52,$2D,$43,$41,$53,$45,9
 .byte 4,$54,$52,$49,$4D,10
 .byte 3,$52,$45,$4D,11
 .byte 6,$4E,$55,$4D,$56,$41,$4C,12
 .byte 8,$4E,$55,$4D,$56,$41,$4C,$2D,$43,12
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
 cmp #11
 bcs fe1
 cmp #6
 bcs feop
fe1: sta FNI
 lda #16
 jsr usem
 lda FNI
 cmp #3
 beq fer
 cmp #4
 beq feo
 cmp #12
 beq feo
 ; INTEGER, MOD, INTEGER-OF-DATE, REM, RANDOM(semente): ( argumentos ) ; a funcao sai no )
fe2: jsr fnlp
 lda FNI
 ora #$80
 jsr expush
 lda #$FF
 jsr expush
 lda #0
 sta X7
 clc
 rts
fer: jsr next
 lda TT
 cmp #T_LP
 php
 jsr unget
 plp
 bne fer1
 lda #13
 sta FNI
 jmp fe2
fer1: lda #11
 ldx #3
 jsr exout
 jmp fee
feo: jsr fnlp
 jsr next
 jsr operand
 bcc feo1
 jmp fnerr
feo1: jsr fnrq
 lda FNI
 cmp #12
 beq feo2
 lda #12
 .byte $2C
feo2: lda #13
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
; V2.3: FUNCTION em operando (REVERSE, LENGTH, UPPER-CASE, LOWER-CASE, TRIM) mora no banco 6 (cb13.asm)
opfn: jsr isfn
 bcc of1
 lda #<mndef
 ldx #>mndef
 jmp cerr
of1: lda #0
fnop2: sta FNA
 lda #K_PROMPT
 sta TK
 jsr bkfind
 jsr bkst2
 lda FNRC
 beq of4
 cmp #1
 beq of5
 lda #2
 ldx FNDL
 ldy FNDH
 jmp addop
of4: jmp op4
of5: jsr lo1
 jmp op2a
FNA: .byte 0
FNRC: .byte 0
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
 jsr dofs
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


;================= V2.3: palavras fora da tabela na PROCEDURE DIVISION (gancho do lexico, depois de END-x)
; EQUALS = EQUAL; CANCEL vira Q-RW-Q, comando do banco 3 que aceita e ignora os nomes
walias: ldx #0
wal1: lda waltb,x
 beq wal9
 stx WALX
 cmp TL
 bne wal5
 ldy #0
wal2: lda waltb+1,x
 cmp TB,y
 bne wal5
 inx
 iny
 cpy TL
 bne wal2
 lda waltb+1,x
 sta TK
 lda #T_KW
 sta TT
wal9: rts
wal5: ldx WALX
 lda waltb,x
 sec
 adc WALX
 tax
 inx
 jmp wal1
WALX: .byte 0
waltb: .byte 6,$45,$51,$55,$41,$4C,$53,K_EQUAL
 .byte 6,$43,$41,$4E,$43,$45,$4C,K_Q_RW_Q
 .byte 0

; V2.3: mensagens so da fase 2, tiradas da parte A (abre lugar para # e _ nos nomes)
mpars: .asc "PARAGRAFOS OU LACOS DEMAIS"
 .byte 0
mpar: .asc "ESPERAVA NOME DE PARAGRAFO"
 .byte 0
mcond: .asc "CONDICAO INVALIDA"
 .byte 0
mexpr: .asc "EXPRESSAO INVALIDA"
 .byte 0

; V2.3: palavra RETURNING (PROCEDURE DIVISION ... RETURNING nome); Z=1 se o simbolo atual e RETURNING
isret: lda #<wret
 ldx #>wret
 jmp tcmpi
wret: .byte 9,$52,$45,$54,$55,$52,$4E,$49,$4E,$47
