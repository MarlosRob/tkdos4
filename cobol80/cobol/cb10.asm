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
scall: lda #0
 sta SCVF
 jsr next
 lda TT
 cmp #T_STR
 beq sca0
 cmp #T_ID
 beq scv
scvx: jmp opinv
sca0: jsr scnm
 jmp scf7
; V2.4: CALL variavel: o nome do programa (CALL do disco) esta no campo; antes do CALL o programa
; copia ate 11 letras do campo para um nome no formato da tabela (bit 7 ligado, maiusculas, $A0 no fim)
SCVF: .byte 0
SCVL: .byte 0
SCVB: .word 0
SCVA: .word 0
scv: jsr operand
 bcs scvx
 lda NOPS
 cmp #1
 bne scvx
 lda OPL
 bne scvx
 lda OPL+1
 sta W2
 lda OPL+2
 sta W2+1
 lda #0
 sta NOPS
 ldy #7
 lda (W2),y
 bne scvm
 dey
 lda (W2),y
 beq scvx
 cmp #12
 bcc scvn
scvm: lda #11
scvn: sec
 sbc #1
 sta SCVL
 ldy #4
 lda (W2),y
 sta SCVA
 iny
 lda (W2),y
 sta SCVA+1
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta SCVB
 lda OP+1
 sta SCVB+1
 ldx #11
scv1: lda #$A0
 jsr emit
 dex
 bne scv1
 jsr rfclo
 ; LDX #n / LDA campo,X / ORA #$80 / CMP #$E1 / BCC +2 / AND #$DF / STA nome,X / DEX / BPL
 lda #$A2
 ldx SCVL
 jsr emitw
 lda #$BD
 jsr emit
 lda SCVA
 ldx SCVA+1
 jsr emitw
 lda #$09
 ldx #$80
 jsr emitw
 lda #$C9
 ldx #$E1
 jsr emitw
 lda #$90
 ldx #$02
 jsr emitw
 lda #$29
 ldx #$DF
 jsr emitw
 lda #$9D
 jsr emit
 lda SCVB
 ldx SCVB+1
 jsr emitw
 lda #$CA
 ldx #$10
 jsr emitw
 lda #$EF
 jsr emit
 inc SCVF
 jmp scf7
; nome em TB/TL -> entrada da tabela dos subprogramas (SCEL/SCEH), criada se nao existe
scnm:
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
 rts
scf7: lda #0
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
 lda #K_VALUE
 jsr iskw
 bne sc5
 lda #1
 sta SCMD
 jmp sc4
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
 lda SCMD
 jsr ltmd
 ldx SCN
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
 lda SCVF
 beq sc8v
 lda SCVB
 ldx SCVB+1
 jsr emitw
 jmp sc10
sc8v: lda SCEL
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
 bcs nu6x
 sta SRCN,y
 iny
 bne nu6
 ; V2.5: aninhado: o fonte e o principal (nome base + .CBL)
nu6x: lda NESTF
 beq nu7
 ldy #0
nn1: cpy BASEL
 beq nn2
 lda BASEN,y
 sta SRCN,y
 iny
 bne nn1
nn2: ldx #0
nn3: lda mcbl,x
 sta SRCN,y
 iny
 inx
 cpx #4
 bne nn3
 lda #$A0
nn4: cpy #20
 bcs nu7
 sta SRCN,y
 iny
 bne nn4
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
; V2.4: veio da fase 2 (cb4): PROCEDURE DIVISION USING num fonte sozinho = subprograma do CALL do disco
dpsa: lda #K_USING
 sta TK
 inc SUBAL
 inc SUBA2
 lda OP
 sta LGOP
 lda OP+1
 sta LGOP+1
 lda #$03
 sta $9001
 lda #$90
 sta $9002
 lda #$20
 jsr emit
 lda #<R_r_init
 ldx #>R_r_init
 jsr emitw
 lda #$4C
 jsr emit
 lda #<R_r_stop
 ldx #>R_r_stop
 jsr emitw
 lda #0
 tax
 jsr emitw
 lda #128
 jsr usem
 lda #<dpdum
 sta CTE
 lda #>dpdum
 sta CTE+1
 lda #0
 sta dpdum+11
 sta dpdum+12
 jsr unget
 jsr dpsub
 ; o cabecalho fica depois dos descritores dos parametros: o endereco dele vai na palavra do lgo + 6
 lda LGOP
 clc
 adc #6
 sta W
 lda LGOP+1
 adc #0
 sta W+1
 ldy #0
 lda dpdum+11
 sta (W),y
 iny
 lda dpdum+12
 sta (W),y
 rts
dpsub: jsr resetops
 lda OP
 sta DIEL
 lda OP+1
 sta DIEH
 lda #0
 sta DPRF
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
 bne dps1r
 ; V2.4: guarda qual parametro e o resultado (o ufret copia o descritor dele na volta)
 lda DPN
 sta DPRX
 inc DPRF
 jmp dps1
dps1r:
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
 lda DPRF
 beq dps3b
 lda DPRX
 asl a
 adc DPRX
 tax
 lda OPL+1,x
 sta UFRD
 lda OPL+2,x
 sta UFRD+1
dps3b:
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
dps5: lda INIF
 beq dpx9
 ; subprograma sozinho (CALL do disco): os dados comecam em R_END
 lda CTU
 bne dps5u
 lda #<R_END
 sta CTO
 lda #>R_END
 sta CTO+1
dps5u:
 ; V2.5: IS INITIAL: os parametros (LINKAGE) recebem os valores do CALL: a copia para antes do primeiro deles
 ldx #0
dil1: cpx DPN
 beq dil9
 stx DPI
 txa
 asl a
 adc DPI
 tax
 lda OPL+1,x
 sta W
 lda OPL+2,x
 sta W+1
 ldy #0
 lda (W),y
 cmp DIEL
 iny
 lda (W),y
 sbc DIEH
 bcs dil2
 lda (W),y
 sta DIEH
 dey
 lda (W),y
 sta DIEL
dil2: ldx DPI
 inx
 bne dil1
dil9: lda #K_INITIAL
 sta TK
 jsr bkfind
 jmp bkst2
dpx9: rts

; ---- V2.1: subprograma ainda nao compilado (entrada em W2). Se ha NOME.COM no disco, ou se nao ha NOME.CBL,
; o CALL vai buscar NOME.COM na hora de rodar: o nome (11 bytes) entra no codigo, as palavras da cadeia
; passam a apontar para ele e a entrada fica marcada 2 (C=1). Ha so NOME.CBL: C=0 (compila junto, como na V1.7).
XSE: .byte 0
xsel: lda #0
 sta NESTF
 lda #<xmcom
 ldx #>xmcom
 jsr xfnd
 bcc xs2
 lda #<mcbl
 ldx #>mcbl
 jsr xfnd
 bcs xsn
 rts
; V2.5: nem NOME.COM nem NOME.CBL, e o fonte tem programa aninhado: compila do fonte principal
xsn: lda #K_PROGRAM_ID
 sta TK
 jsr bkfind
 jsr bkst2
 bcs xs2
 ldy #0
xn1: lda (W2),y
 cmp #$A0
 beq xn2
 and #$7F
 sta NESTN+1,y
 iny
 cpy #11
 bne xn1
xn2: sty NESTN
 lda #1
 sta NESTF
 clc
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
 jsr skret
 jmp eret
sst1: jsr next
 lda #K_RUN
 jsr iskw
 bne sst2
 jsr skret
 jmp estop
; V2.5: STOP RUN / GOBACK RETURNING valor: o valor e o codigo de volta para o sistema; no TK nao ha quem leia
skret: jsr next
 lda TT
 cmp #T_ID
 bne skr9
 jsr isret
 bne skr9
 jmp next
skr9: jmp unget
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

DPRX: .byte 0
DPRF: .byte 0
; ================= V2.4: funcao do usuario num comando: nome(arg...) -> CALL "NOME" USING arg... resultado
; O resultado e um campo de 64 bytes; depois do CALL o descritor dele recebe tamanho/tipo/escala que o
; FUNCTION-ID deixou em $0ED0-$0ED5 (ufret). Saida: FNDL/FNDH = descritor do resultado.
UFE: .byte 0
UFI: .byte 0
UFA: .word 0
ufc: lda REPF
 beq ufnd
 ; FUNCTION nome sem ( : funcao sem argumentos
 lda UFK
 bne ufok
 ldx LPOS
ufp: cpx LLEN
 bcs ufnd
 lda LB,x
 inx
 cmp #$20
 beq ufp
 cmp #$28
 beq ufok
ufnd: lda #<mndef
 ldx #>mndef
 jmp cerr
ufok: jsr scnm
 lda NOPS
 sta UFE
 jsr next
 lda TT
 cmp #T_LP
 beq uf1
 jsr unget
 jmp uf2
uf1: jsr next
 lda TT
 cmp #T_RP
 beq uf2
 lda TT
 cmp #T_OTH
 beq uf1
 ; f(g(x)): a funcao de dentro usa as mesmas variaveis; guarda as desta na pilha
 lda UFE
 pha
 lda SCEL
 pha
 lda SCEH
 pha
 jsr operand
 pla
 sta SCEH
 pla
 sta SCEL
 pla
 sta UFE
 bcs ufer
 lda NOPS
 sec
 sbc UFE
 cmp #16
 bcc uf1
ufer: jmp opinv
; V2.4: literal no CALL ou na funcao: modo 2 = o r_call faz MOVE para o parametro (tamanho e tipo dele)
UFMD: .fill 48,0
LTM: .byte 0
LTI: .byte 0
ltmd: sta LTM
 lda NOPS
 sec
 sbc #1
 sta LTI
 asl a
 adc LTI
 tax
 lda OPL,x
 cmp #1
 bne lt1
 lda #2
 sta LTM
lt1: lda LTM
 rts
; V2.4: modo de cada argumento antes do fixops: nome = 0 (referencia); literal ou resultado de conta = 2
uf2: ldx UFE
uf2a: cpx NOPS
 beq uf2c
 stx UFI
 txa
 asl a
 adc UFI
 tay
 lda #0
 sta UFMD,x
 lda OPL,y
 cmp #1
 beq uf2b
 cmp #2
 bne uf2d
uf2b: lda #2
 sta UFMD,x
uf2d: inx
 jmp uf2a
uf2c: lda #0
 sta UFMD,x
 jsr fixops
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta UFA
 lda OP+1
 sta UFA+1
 ldx #64
uf3: lda #$20
 jsr emit
 dex
 bne uf3
 lda OP
 sta FNDL
 lda OP+1
 sta FNDH
 lda UFA
 ldx UFA+1
 jsr emitw
 lda #64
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
 lda #2
 ldx FNDL
 ldy FNDH
 jsr addop
 ; JSR r_call / nome / n / n x (descritor, modo)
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
 bne uf4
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
 jmp uf5
uf4: ldy #11
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr emitw
uf5: lda NOPS
 sec
 sbc UFE
 jsr emit
 lda UFE
uf6: sta UFI
 cmp NOPS
 beq uf7
 tax
 jsr opw
 ldx UFI
 lda UFMD,x
 jsr emit
 lda UFI
 clc
 adc #1
 jmp uf6
uf7: lda #128
 jsr usem
 ; LDX #5 / LDA $0ED0,X / STA desc+2,X / DEX / BPL
 lda #$A2
 ldx #5
 jsr emitw
 lda #$BD
 jsr emit
 lda #$D0
 ldx #$0E
 jsr emitw
 lda #$9D
 jsr emit
 lda FNDL
 clc
 adc #2
 pha
 lda FNDH
 adc #0
 tax
 pla
 jsr emitw
 lda #$CA
 ldx #$10
 jsr emitw
 lda #$F7
 jsr emit
 lda UFE
 sta NOPS
 rts
