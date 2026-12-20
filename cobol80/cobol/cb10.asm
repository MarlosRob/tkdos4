; ================= V1.7: CALL "nome" [USING [BY REFERENCE|BY CONTENT] arg ...]
; [[ON] EXCEPTION|OVERFLOW comandos] [NOT [ON] EXCEPTION|OVERFLOW comandos] [END-CALL]
; O subprograma nome.CBL e compilado depois do principal para dentro do mesmo .COM (como o L80 do
; Microsoft COBOL-80 juntava os modulos); por isso o CALL nao falha e os comandos do EXCEPTION nao rodam.
SCMD: .byte 0
SCN: .byte 0
SCI: .byte 0
SCEL: .byte 0
SCEH: .byte 0
SCNA: .word 0
SCT: .word 0
CNM: .byte 0,0,0,0,0,0,0,0,0,0,0
wref: .byte 9,$52,$45,$46,$45,$52,$45,$4E,$43,$45
wcont: .byte 7,$43,$4F,$4E,$54,$45,$4E,$54
mcful: .asc "SUBPROGRAMAS DEMAIS"
 .byte 0
scall: jsr next
 lda TT
 cmp #T_STR
 beq sca1
 jmp opinv
sca1: ldx #0
sca2: lda #$A0
 cpx TL
 bcs sca3
 lda TB,x
 ora #$80
 cmp #$E1
 bcc sca3
 and #$DF
sca3: sta CNM,x
 inx
 cpx #11
 bne sca2
 lda #<CT0
 sta W2
 lda #>CT0
 sta W2+1
 ldx #0
scf1: cpx CTN
 beq scf4
 ldy #10
scf2: lda (W2),y
 cmp CNM,y
 bne scf3
 dey
 bpl scf2
 jmp scf6
scf3: lda W2
 clc
 adc #CTEL
 sta W2
 bcc scf3a
 inc W2+1
scf3a: inx
 jmp scf1
scf4: cpx #CTMAX
 bcc scf5
 lda #<mcful
 ldx #>mcful
 jmp cerr
scf5: inc CTN
 ldy #10
scf5a: lda CNM,y
 sta (W2),y
 dey
 bpl scf5a
 lda #0
 ldy #11
 sta (W2),y
 iny
 sta (W2),y
 iny
 sta (W2),y
scf6: lda W2
 sta SCEL
 lda W2+1
 sta SCEH
 lda #0
 sta SCN
 sta SCMD
 jsr next
 lda #K_USING
 jsr iskw
 beq sc4
 ; V2.3: CALL ... [USING ...] RETURNING nome: o resultado vai como ultimo parametro (por referencia), como no FUNCTION-ID
 jsr isret
 bne sc8
sc4: jsr next
 lda #K_BY
 jsr iskw
 bne sc5
 jsr next
sc5: lda TT
 cmp #T_ID
 bne sc6
 jsr isret
 bne sc5a
 lda #0
 sta SCMD
 jmp sc4
sc5a: lda #<wref
 ldx #>wref
 jsr tcmp
 bne sc5b
 lda #0
 sta SCMD
 jmp sc4
sc5b: lda #<wcont
 ldx #>wcont
 jsr tcmp
 bne sc6
 lda #1
 sta SCMD
 jmp sc4
sc6: jsr operand
 bcs sc8
 ldx SCN
 lda SCMD
 sta TPK,x
 inc SCN
 lda SCN
 cmp #TPMAX
 bcc sc4
 jmp opinv
sc8: jsr unget
 jsr fixops
 lda #$20
 jsr emit
 lda #<R_r_call
 ldx #>R_r_call
 jsr emitw
 lda SCEL
 sta W2
 lda SCEH
 sta W2+1
 ldy #13
 lda (W2),y
 bne sc9
 ; subprograma ainda nao compilado: a palavra entra na cadeia do nome
 ldy #11
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr ewch
 ldy #11
 sta (W2),y
 txa
 iny
 sta (W2),y
 jmp sc10
sc9: ldy #11
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr emitw
sc10: lda OP
 sta SCNA
 lda OP+1
 sta SCNA+1
 lda SCN
 jsr emit
 lda #0
sc11: sta SCI
 cmp SCN
 beq sc12
 tax
 jsr opw
 ldx SCI
 lda TPK,x
 jsr emit
 lda SCI
 clc
 adc #1
 jmp sc11
sc12: lda #128
 jsr usem
 jsr next
 lda #K_ON
 jsr iskw
 bne sc13
 jsr next
 jsr scexc
 bne scerr
 beq sc13a
sc13: jsr scexc
 bne sc14
; V2.1: [JMP L1][excecao][JMP L2][L1: NOT EXCEPTION][L2]; bit 7 de n avisa o CALL do disco
sc13a: lda SCNA
 sta W
 lda SCNA+1
 sta W+1
 ldy #0
 lda (W),y
 ora #$80
 sta (W),y
 lda #0
 tax
 jsr ejch
 pha
 txa
 pha
 jsr stlist
 lda #0
 tax
 jsr ejch
 sta SCT
 stx SCT+1
 pla
 tax
 pla
 jsr patch
 lda SCT+1
 pha
 lda SCT
 pha
 jsr next
 jsr sc14
 pla
 sta SCT
 pla
 tax
 lda SCT
 jmp patch
sc14: lda #K_NOT
 jsr iskw
 bne sc15
 jsr next
 lda #K_ON
 jsr iskw
 bne sc14b
 jsr next
sc14b: jsr scexc
 bne scerr
 jmp stlist
sc15: jmp unget
scerr: jmp opinv
scexc: lda #K_EXCEPTION
 jsr iskw
 beq scx9
 lda #K_OVERFLOW
 jsr iskw
scx9: rts

; ---- V1.7 CALL: fim de uma unidade. Se falta compilar um subprograma chamado, poe o nome dele
; (+ .CBL) como fonte, recarrega a biblioteca pelo carregador em $9003 (STB1) e volta em gu2 (STB2)
dnxu: lda MODU
 ora MODX
 ora CTM
 sta CTM
 lda NSLOTL
 sta CSL
 lda NSLOTH
 sta CSL+1
 lda NTMP
 sta CTP
 ; linhas somadas de todos os fontes (para a mensagem GRAVADO)
 lda CTL
 clc
 adc LINENO
 sta CTL
 sta LINENO
 lda CTL+1
 adc LINENO+1
 sta CTL+1
 sta LINENO+1
nus: lda #<CT0
 sta W2
 lda #>CT0
 sta W2+1
 ldx CTN
nu1: cpx #0
 beq nu9
 ldy #13
 lda (W2),y
 beq nu2
 lda W2
 clc
 adc #CTEL
 sta W2
 bcc nu1a
 inc W2+1
nu1a: dex
 jmp nu1
nu9: lda CTM
 sta MODU
 rts
nu2: jsr xsel
 bcc nu2a
 jmp nus
nu2a: lda W2
 sta CTE
 lda W2+1
 sta CTE+1
 lda #1
 sta CTU
 ldy #0
nu3: lda (W2),y
 cmp #$A0
 beq nu4
 sta SRCN,y
 iny
 cpy #11
 bne nu3
nu4: ldx #0
nu5: lda mcbl,x
 sta SRCN,y
 iny
 inx
 cpx #4
 bne nu5
 lda #$A0
nu6: cpy #20
 bcs nu7
 sta SRCN,y
 iny
 bne nu6
nu7: lda LGOP
 sta CTG
 lda LGOP+1
 sta CTG+1
 lda OP
 sta CTO
 lda OP+1
 sta CTO+1
 ldx #nxsn-1
nu8: lda nxst,x
 sta STB1,x
 dex
 bpl nu8
 lda #<STB2
 sta LGOP
 lda #>STB2
 sta LGOP+1
 ; a carga do COBRT.LIB usa o mesmo buffer de trilha: a fase 1 tem que ler a trilha de novo
 lda #$FF
 sta CURTRK
 jmp STB1
; STB1: liga a ROM e entra no carregador; STB2: liga a RAM, pilha do inicio, OP de volta, gu2
nxst: .byte $8D,$5A,$C0,$4C,$03,$90
 .byte $8D,$5B,$C0,$AE,$80,$08,$9A,$AD,$66,$6F,$85,$D2,$AD,$67,$6F,$85,$D3,$4C,<gu2,>gu2
nxse:
nxsn = nxse-nxst

; ---- V1.7: PROCEDURE DIVISION [USING a b ...] de subprograma
; entrada: JMP corpo / .byte np / np x .word descritor; resolve os CALL ja emitidos para este nome
DPN: .byte 0
DPI: .byte 0
dpsub: jsr resetops
 lda #0
 sta DPN
 jsr next
 lda #K_USING
 jsr iskw
 beq dps1
 jsr isret
 bne dps3
dps1: jsr next
 ; V2.3: RETURNING nome (FUNCTION-ID): o resultado e mais um parametro por referencia, o ultimo
 jsr isret
 beq dps1
 ; V2.2: USING BY REFERENCE / BY CONTENT no cabecalho do subprograma (a V2.1 dava FALTA O PONTO (BY))
 lda #K_BY
 jsr iskw
 beq dps1
 lda #K_VALUE
 jsr iskw
 beq dps1
 lda TT
 cmp #T_ID
 bne dps2
 lda #<wref
 ldx #>wref
 jsr tcmp
 beq dps1
 lda #<wcont
 ldx #>wcont
 jsr tcmp
 beq dps1
dps2: jsr operand
 bcs dps3
 inc DPN
 jmp dps1
dps3: jsr unget
 jsr expper
 jsr fixops
 lda CTE
 sta W2
 lda CTE+1
 sta W2+1
 ldy #11
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr patch
 ldy #11
 lda OP
 sta (W2),y
 iny
 lda OP+1
 sta (W2),y
 iny
 lda #1
 sta (W2),y
 lda #$4C
 jsr emit
 lda DPN
 asl a
 clc
 adc #3
 adc OP
 pha
 lda OP+1
 adc #0
 tax
 pla
 jsr emitw
 lda DPN
 jsr emit
 lda #0
dps4: sta DPI
 cmp DPN
 beq dps5
 tax
 jsr opw
 lda DPI
 clc
 adc #1
 jmp dps4
dps5: rts

; ---- V2.1: subprograma ainda nao compilado (entrada em W2). Se ha NOME.COM no disco, ou se nao ha NOME.CBL,
; o CALL vai buscar NOME.COM na hora de rodar: o nome (11 bytes) entra no codigo, as palavras da cadeia
; passam a apontar para ele e a entrada fica marcada 2 (C=1). Ha so NOME.CBL: C=0 (compila junto, como na V1.7).
XSE: .byte 0
xsel: lda #<xmcom
 ldx #>xmcom
 jsr xfnd
 bcc xs2
 lda #<mcbl
 ldx #>mcbl
 jsr xfnd
 bcs xs2
 rts
xs2: ldy #11
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr patch
 ldy #11
 lda OP
 sta (W2),y
 iny
 lda OP+1
 sta (W2),y
 iny
 lda #2
 sta (W2),y
 lda #0
 sta XSE
xs3: ldy XSE
 lda (W2),y
 jsr emit
 inc XSE
 lda XSE
 cmp #11
 bne xs3
 sec
 rts
; xfnd: S_FNAME = nome da entrada W2 + extensao (A/X, 4 bytes); C=0 achou
xfnd: sta W
 stx W+1
 ldy #0
xf1: lda (W2),y
 cmp #$A0
 beq xf2
 sta S_FNAME,y
 iny
 cpy #11
 bne xf1
xf2: sty XSE
 ldx #0
xf3: txa
 pha
 tay
 lda (W),y
 ldy XSE
 sta S_FNAME,y
 inc XSE
 pla
 tax
 inx
 cpx #4
 bne xf3
 ldy XSE
 lda #$A0
xf4: sta S_FNAME,y
 iny
 cpy #20
 bne xf4
 lda W2
 pha
 lda W2+1
 pha
 jsr T_ffind
 pla
 sta W2+1
 pla
 sta W2
 lda #$FF
 sta CURTRK
 rts
xmcom: .asc ".COM"
; V2.2: STOP veio da fase 2 para este banco (abriu espaco para a chave dos nomes)
; V2.3: CANCEL nome|"literal"... (o lexico troca CANCEL por Q-RW-Q): aceito e ignorado
; (os subprogramas do TK ficam no .COM ou sao lidos do disco a cada CALL; nao ha o que liberar)
scanc: jsr next
 lda TT
 cmp #T_STR
 beq scanc
 cmp #T_ID
 beq scanc
 jmp unget
sstop: lda GBF
 beq sst1
 lda #0
 sta GBF
 jmp eret
sst1: jsr next
 lda #K_RUN
 jsr iskw
 bne sst2
 jmp estop
 ; V1.7: STOP literal: mostra o literal e espera uma tecla (depois segue)
sst2: jsr unget
 jsr sdisp
 ldx #0
sst3: lda sstw,x
 jsr emit
 inx
 cpx #8
 bne sst3
 rts
sstw: .byte $20,$1B,$F0,$20,$43,$F0,$90,$FB
