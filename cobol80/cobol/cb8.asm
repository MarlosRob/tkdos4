; ================= V1.6: banco 1 (com os comandos de arquivo do cb6): INITIALIZE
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
