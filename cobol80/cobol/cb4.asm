; ================= Parte 4: sentencas, IF, condicoes, contas, PERFORM, GO TO
; temporarios da PROCEDURE DIVISION (a pilha de niveis da DATA DIVISION ja nao e usada)
C8EL = $0E00
C8EH = $0E01
C8O = $0E02
C8N = $0E03
NEGF = $0E04
ISF = $0E05
NSRC = $0E06
QTB = $0F00
QSV = $0F84
AMOD = $0E07
GON = $0E08
EI = $0E09
SUBN = $0E0A
SUBE = $0E0B
SUBK = $0E0D
PSUBN = $0E0E
SUBR = $0E0F
SUBX = $0E11
SUBT = $0E12
PSUB = $0E21
QL = $0E2D
QH = $0E2E
R_SZF = $0FA1
; ================= Fase 2 (PROCEDURE DIVISION): carregada em PHBEG por gproc
dproc: lda #0
 sta UFRD+1
 lda #<endcls
 sta WHOOK
 lda #>endcls
 sta WHOOK+1
 lda #K_DIVISION
 jsr expkw
 ; V1.7: subprograma (fonte chamado por CALL): cabecalho de entrada no lugar do inicio do programa
 lda CTU
 beq dpm
 lda #K_USING
 jsr bkcall
 jmp dpc
dpm: jsr next
 ; V2.1: PROCEDURE DIVISION USING num fonte compilado sozinho = subprograma para o CALL do disco:
 ; lgo -> JSR r_init / JMP r_stop (rodar sozinho so para) / .word cabecalho de entrada (JMP corpo / np / descritores)
 lda #K_USING
 jsr iskw
 beq dpmu
 jsr isret
 bne dpm0
; V2.4: cabecalho do subprograma sozinho foi para o banco 3 (cb10, dpsa)
dpmu: lda #K_LINKAGE
 jsr bkcall
 jmp dpc
dpdum: .fill 14,0
dpm0: jsr unget
 jsr expper
dpm2: lda OP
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
 jsr dcinit
dpc: lda #0
 sta CURPL
 sta CURPH
 sta CURSL
 sta CURSH
 sta NSCL
 sta NSCH
 sta SUBJT
 sta DCLJ
 sta DCLJ+1
 ; V1.7: vagas de saida dos paragrafos e contadores do TIMES continuam entre o principal e os subprogramas
 lda CTP
 sta NTMP
 lda CSL
 sta NSLOTL
 lda CSL+1
 sta NSLOTH
pl: jsr next
 lda TT
 bne pl1
 jmp pend
pl1: cmp #T_PER
 bne pl1b
 jsr nsfix
 jmp pl
pl1b: jsr numid
 lda TT
 cmp #T_ID
 bne pl2
 jsr para
 jmp pl
; V2.5: IDENTIFICATION/PROGRAM-ID no meio da PROCEDURE: comeca um programa aninhado; esta unidade termina aqui
pl2: lda #K_IDENTIFICATION
 jsr iskw
 beq plnst
 lda #K_PROGRAM_ID
 jsr iskw
 bne pl2k
plnst: lda #K_IDENTIFICATION
 sta TK
 jsr bkfind
 jsr bkst2
 jmp pend
pl2k: lda #K_END
 jsr iskw
 bne pl2e
 jsr next
 lda #K_DECLARATIVES
 jsr iskw
 bne pl2q
 jmp pldecl
pl2q: lda #K_PROGRAM
 jsr iskw
 beq pl2p
 jsr isfn
 bcc pl2p
 jmp slerr
pl2p: jmp pend
pl2e: jsr unget
 jsr stlist
 jsr next
 lda TT
 beq pl3
 cmp #T_PER
 beq pl3
 ; V2.4: END-IF solto (IF ja fechado pelo ponto) e ignorado
 lda #K_END_IF
 jsr iskw
 bne pl3e
 jmp pl
pl3e: lda #<melse
 ldx #>melse
 jmp cerr
pl3: jsr unget
 jmp pl
; V1.7: END DECLARATIVES: fecha a secao, liga o JMP do inicio aqui e registra a lista dos USE ($1018)
DCLJ = $08AE
LUSE = $08B0
pldecl: jsr psend
 lda DCLJ
 ora DCLJ+1
 bne pld1
 jmp slerr
pld1: lda DCLJ
 ldx DCLJ+1
 jsr patch
 lda #$18
 jsr plds
 lda LUSE+1
 jsr plds2
 lda #0
 sta DCLJ
 sta DCLJ+1
 jsr expper
 jmp pl
plds: pha
 lda #$A9
 jsr emit
 lda LUSE
 jsr emit
 pla
plds1: tax
 lda #$8D
 jsr emit
 txa
 ldx #$10
 jmp emitw
plds2: pha
 lda #$A9
 jsr emit
 pla
 jsr emit
 lda #$19
 bne plds1
; fim de sentenca: resolve NEXT SENTENCE
nsfix: lda NSCL
 ldx NSCH
 jsr patch
 lda #0
 sta NSCL
 sta NSCH
 rts
; fim do programa
pend: lda #<wdi3
 sta WHOOK
 lda #>wdi3
 sta WHOOK+1
 jsr nsfix
 jsr psend
 jsr secfix
 jsr chkfwd
; V1.7: fim do texto, GOBACK e EXIT PROGRAM: no subprograma voltam para o CALL
eret: lda CTU
 ora SUBAL
 beq estop
 jsr ufret
 lda #$4C
 jsr emit
 lda #<R_r_ret
 ldx #>R_r_ret
 jmp emitw
; V2.4: FUNCTION-ID (e todo subprograma com RETURNING): antes de voltar, copia tamanho/tipo/escala do
; descritor do resultado para $0ED0-$0ED5 (livre no COBRT; $6000-$67FF sao buffers dos arquivos); quem chamou f(x) copia dali para o descritor do campo do resultado
UFRD: .word 0
ufret: lda UFRD+1
 beq ufr9
 lda #$A2
 ldx #5
 jsr emitw
 lda #$BD
 jsr emit
 lda UFRD
 clc
 adc #2
 pha
 lda UFRD+1
 adc #0
 tax
 pla
 jsr emitw
 lda #$9D
 jsr emit
 lda #$D0
 ldx #$0E
 jsr emitw
 lda #$CA
 ldx #$10
 jsr emitw
 lda #$F7
 jmp emit
ufr9: rts
estop: lda #$4C
 jsr emit
 lda #<R_r_stop
 ldx #>R_r_stop
 jmp emitw
; fim do paragrafo atual / da secao atual
ppend: jsr pxfix
 lda CURPL
 ora CURPH
 beq pp1
 lda CURPL
 ldx CURPH
 jsr empend
 lda #0
 sta CURPL
 sta CURPH
pp1: rts
psend: jsr ppend
 lda SXCL
 ldx SXCH
 jsr patch
 lda #0
 sta SXCL
 sta SXCH
 lda CURSL
 ora CURSH
 beq pse1
 lda CURSL
 ldx CURSH
 jsr empend
 lda #0
 sta CURSL
 sta CURSH
pse1: rts
empend: sta W2
 stx W2+1
 lda #$20
 jsr emit
 lda #<R_r_pend
 ldx #>R_r_pend
 jsr emitw
 ldy #6
 jmp em2
; paragrafo ou secao
para: jsr symfind
 bcs pa0
 ldy #1
 lda (SP_),y
 cmp #$FD
 beq pa1
 cmp #$FF
 bne padup
 jsr pdupok
 bcc pa0
padup: lda #<mdup
 ldx #>mdup
 jmp cerr
pa0: jsr newpar
pa1: lda SP_
 sta PTGT
 lda SP_+1
 sta PTGT+1
 jsr next
 lda #K_SECTION
 jsr iskw
 bne pa2
 jsr psend
 jsr secfix
 lda OP
 sta SECOL
 lda OP+1
 sta SECOH
 ldx PTGT
 stx CURSL
 ldx PTGT+1
 stx CURSH
 jsr next
 ; V1.3: o nivel $FE da secao era perdido (jsr next troca A)
 lda #$FE
 jmp pa3
pa2: jsr ppend
 lda #$FF
 ldx PTGT
 stx CURPL
 ldx PTGT+1
 stx CURPH
pa3: pha
 lda PTGT
 sta SP_
 lda PTGT+1
 sta SP_+1
 pla
 jsr pdset
 lda TT
 cmp #T_PER
 beq pa4
 lda #<mper
 ldx #>mper
 jmp cerr
pa4: rts
; nivel A no simbolo SP_; resolve as referencias adiantadas e fixa o endereco em OP
pdset: ldy #1
 sta (SP_),y
 ldy #4
 lda (SP_),y
 pha
 iny
 lda (SP_),y
 tax
 lda OP+1
 sta (SP_),y
 dey
 lda OP
 sta (SP_),y
 pla
 jmp patch
; V1.6: paragrafo de mesmo nome em outra secao: o antigo some da busca (nome com tamanho 0)
; se nao foi definido nem usado na secao atual. C=0 se pode
SECOL: .byte 0
SECOH: .byte 0
pdupok: ldy #5
 lda (SP_),y
 cmp SECOH
 bne pdk1
 dey
 lda (SP_),y
 cmp SECOL
pdk1: bcs pdk9
 ldy #12
 lda #0
 sta (SP_),y
 clc
 rts
pdk9: sec
 rts
; cria paragrafo ainda nao definido (nivel $FD), com sua vaga de saida
newpar: jsr symadd
 ldy #10
 lda #0
 sta (SP_),y
 iny
 sta (SP_),y
 ldy #1
 lda #$FD
 sta (SP_),y
 ldy #6
 lda NSLOTL
 sta (SP_),y
 iny
 lda NSLOTH
 sta (SP_),y
 lda NSLOTL
 clc
 adc #2
 sta NSLOTL
 bcc np1
 inc NSLOTH
np1: lda NSLOTH
 cmp #$0A
 bcc np2
 lda #<mpars
 ldx #>mpars
 jmp cerrn
np2: rts
; nome de paragrafo no simbolo atual -> SP_
parref: jsr numid
 lda TT
 cmp #T_ID
 beq pr1
pr0: lda #<mpar
 ldx #>mpar
 jmp cerr
pr1: jsr symfind
 bcc pr2
 jmp newpar
pr2: ldy #1
 lda (SP_),y
 cmp #$FD
 bcc pr0
 cmp #$FF
 bne pr9
 ldy #5
 lda (SP_),y
 cmp SECOH
 bne pr3
 dey
 lda (SP_),y
 cmp SECOL
pr3: bcs pr9
 ; V1.6: paragrafo de secao anterior: vira referencia adiantada da secao atual; se a secao
 ; nao definir esse nome, no fim dela volta para o antigo (secfix)
 lda SP_
 sta SXPL
 lda SP_+1
 sta SXPH
 ldy #12
 lda #0
 sta (SP_),y
 jsr newpar
 ldy #10
 lda SXPL
 sta (SP_),y
 iny
 lda SXPH
 sta (SP_),y
 sta W+1
 lda SXPL
 sta W
 ldy #6
 lda (W),y
 sta (SP_),y
 iny
 lda (W),y
 sta (SP_),y
pr9: rts
SXPL: .byte 0
SXPH: .byte 0
SXOL: .byte 0
SXOH: .byte 0
SXSL: .byte 0
SXSH: .byte 0
secfix: lda SP_
 sta SXSL
 lda SP_+1
 sta SXSH
 lda #<SYMT
 sta SP_
 lda #>SYMT
 sta SP_+1
sx1: ldy #0
 lda (SP_),y
 bne sx2
 lda SXSL
 sta SP_
 lda SXSH
 sta SP_+1
 rts
sx2: ldy #1
 lda (SP_),y
 cmp #$FD
 bne sxn
 ldy #11
 lda (SP_),y
 beq sxn
 sta W+1
 dey
 lda (SP_),y
 sta W
 lda #0
 sta (SP_),y
 iny
 sta (SP_),y
 ldy #12
 lda (SP_),y
 sta (W),y
 lda #0
 sta (SP_),y
 ldy #1
 lda #$FF
 sta (SP_),y
 lda OP
 sta SXOL
 lda OP+1
 sta SXOH
 ldy #4
 lda (W),y
 sta OP
 iny
 lda (W),y
 sta OP+1
 lda (SP_),y
 tax
 dey
 lda (SP_),y
 jsr patch
 lda SXOL
 sta OP
 lda SXOH
 sta OP+1
sxn: ldy #0
 lda (SP_),y
 clc
 adc SP_
 sta SP_
 bcc sx1
 inc SP_+1
 jmp sx1
; emite o endereco do paragrafo SP_ (encadeia se ainda nao definido)
emtgt: ldy #1
 lda (SP_),y
 cmp #$FD
 bne et1
 ldy #4
 lda (SP_),y
 pha
 iny
 lda (SP_),y
 tax
 lda OP+1
 sta (SP_),y
 dey
 lda OP
 sta (SP_),y
 pla
 jmp emitw
et1: ldy #4
 lda (SP_),y
 pha
 iny
 lda (SP_),y
 tax
 pla
 jmp emitw
; paragrafos usados e nunca definidos
chkfwd: lda #<SYMT
 sta SP_
 lda #>SYMT
 sta SP_+1
cf1: ldy #0
 lda (SP_),y
 bne cf2
 rts
cf2: ldy #1
 lda (SP_),y
 cmp #$FD
 bne cf4
 ldy #12
 lda (SP_),y
 sta TL
 tax
cf3: txa
 clc
 adc #12
 tay
 lda (SP_),y
 sta TB-1,x
 dex
 bne cf3
 lda #<mpndef
 ldx #>mpndef
 jmp cerr
cf4: ldy #0
 lda (SP_),y
 clc
 adc SP_
 sta SP_
 bcc cf1
 inc SP_+1
 jmp cf1
; ---- cadeias de saltos para a frente (palavras ligadas, 0 no fim)
; ejch: emite JMP com destino na cadeia A/X; devolve a cadeia nova em A/X
ejch: pha
 lda #$4C
 jsr emit
 pla
ewch: pha
 lda OP
 sta X0
 lda OP+1
 sta X1
 pla
 jsr emitw
 lda X0
 ldx X1
 rts
; patch: todas as palavras da cadeia A/X recebem OP
patch: sta W
 stx W+1
pt1: lda W
 ora W+1
 beq pt9
 ldy #0
 lda (W),y
 pha
 iny
 lda (W),y
 tax
 lda OP+1
 sta (W),y
 dey
 lda OP
 sta (W),y
 pla
 sta W
 stx W+1
 jmp pt1
pt9: rts
; chcat: cadeia A/X seguida da cadeia CAT -> A/X
chcat: sta W
 stx W+1
 ora W+1
 bne cc1
 lda CATL
 ldx CATH
 rts
cc1: lda W
 pha
 lda W+1
 pha
cc2: ldy #0
 lda (W),y
 iny
 ora (W),y
 beq cc3
 lda (W),y
 tax
 dey
 lda (W),y
 sta W
 stx W+1
 jmp cc2
cc3: lda CATH
 sta (W),y
 dey
 lda CATL
 sta (W),y
 pla
 tax
 pla
 rts
; ================= lista de comandos (ate ponto, ELSE ou fim)
stlist: jsr next
 lda TT
 beq sl9
 cmp #T_PER
 beq sl9
 cmp #T_ENDX
 beq sl9
 cmp #T_KW
 bne slerr
 lda TK
 cmp #K_ELSE
 beq sl9
 cmp #K_NOT
 beq sl9
 cmp #K_WHEN
 beq sl9
 cmp #K_END_EVALUATE
 bcc slx
 cmp #K_EVALUATE
 bcc sl9
slx: lda TK
 pha
 jsr stmt
 pla
 sta ENC0
 jsr next
 lda TT
 cmp #T_ENDX
 bne slx9
 lda TK
 cmp ENC0
 beq stlist
slx9: jsr unget
 jmp stlist
sl9: jmp unget
; V1.6: END-x de comando que nao e palavra reservada (END-ADD, END-DISPLAY ...)
; o lexico devolve T_ENDX com TK = codigo do comando; fecha a lista e o comando x
ENC0: .byte 0
endcls: lda #T_ID
 sta TT
 ldx TL
 cpx #5
 bcc ecl9
 ldx #3
ecl1: lda TB,x
 cmp send4,x
 bne ecl9
 dex
 bpl ecl1
 ldx #0
ecl2: lda TB+4,x
 sta TB,x
 inx
 cpx #60
 bcc ecl2
 lda TL
 sec
 sbc #4
 sta TL
 jsr kwlook
 php
 sta ENCK
 ldx #59
ecl3: lda TB,x
 sta TB+4,x
 dex
 bpl ecl3
 ldx #3
ecl4: lda send4,x
 sta TB,x
 dex
 bpl ecl4
 lda TL
 clc
 adc #4
 sta TL
 plp
 bcs eclr
 ldx #evbn-1
ecl5: lda ENCK
 cmp evbtab,x
 beq ecl6
 dex
 bpl ecl5
ecl9: jmp walias
ecl6: sta TK
 lda #T_ENDX
 sta TT
 rts
; V2.0: END-RETURN (RETURN fica fora da tabela de palavras)
eclr: lda TL
 cmp #10
 bne ecl9
 ldx #5
eclr1: lda TB+4,x
 cmp sret6,x
 bne ecl9
 dex
 bpl eclr1
 lda #K_RETURN
 bne ecl6
sret6: .byte $52,$45,$54,$55,$52,$4E
ENCK: .byte 0
send4: .byte $45,$4E,$44,$2D
evbtab: .byte K_ADD,K_SUBTRACT,K_MULTIPLY,K_DIVIDE,K_COMPUTE,K_DISPLAY,K_ACCEPT,K_STRING,K_UNSTRING,K_CALL,K_DELETE,K_REWRITE,K_START
evbn = 13
slerr: lda #<mcmd
 ldx #>mcmd
 jmp cerr
stmt: ldx #0
stm1: lda sttab,x
 beq stns
 cmp TK
 beq stm2
 inx
 inx
 inx
 jmp stm1
stm2: lda sttab+1,x
 pha
 lda sttab+2,x
 pha
 jsr resetops
 pla
 sta W+1
 pla
 sta W
 jmp (W)
stns: jsr bkfind
 bcc stns9
 ldx #vbn-1
st5: lda TK
 cmp vbtab,x
 beq stnsup
 dex
 bpl st5
 jmp slerr
stnsup: jmp nsup
stns9: jmp bkst
resetops: lda #0
 sta NOPS
 sta PSUBN
 lda #<LSTASH
 sta LSTL
 lda #>LSTASH
 sta LSTH
 rts
sttab: .byte K_MOVE
 .word smove
 .byte K_EXIT
 .word sexit
 .byte K_IF
 .word sif
 .byte K_ADD
 .word sadd
 .byte K_SUBTRACT
 .word ssub
 .byte K_MULTIPLY
 .word smul
 .byte K_DIVIDE
 .word sdiv
 .byte K_COMPUTE
 .word scomp
 .byte K_PERFORM
 .word sperf
 .byte K_GO
 .word sgo
 .byte K_NEXT
 .word snext
 .byte K_CONTINUE
 .word sexit
 .byte 0
vbtab: .byte K_INSPECT,K_STRING,K_UNSTRING,K_SEARCH,K_CALL,K_EXHIBIT,K_READY,K_RESET,K_COPY
vbe:
vbn = vbe-vbtab
; ---- V1.7: ALTER par1 TO [PROCEED TO] par2 ...: par1 tem um GO TO so; troca o destino do JMP
; codigo: JMP C / .word par2 / .word par1 / C: LDA W2 STA s1+1 LDA W2+1 STA s1+2 LDX #1 L: LDA W1-1,X s1: STA $0000,X INX CPX #3 BNE L
; V1.7: numero inteiro onde se espera nome de paragrafo vira nome (paragrafo 100.)
numid: lda TT
 cmp #T_NUM
 bne ni9
 ldx TL
ni1: lda TB-1,x
 cmp #$30
 bcc ni9
 cmp #$3A
 bcs ni9
 dex
 bne ni1
 lda #T_ID
 sta TT
ni9: rts
; C=0 se a palavra seguinte na linha e TIMES (PERFORM 3 TIMES)
nxtim: ldx LPOS
ntm1: cpx LLEN
 bcs ptno
 lda LB,x
 inx
 cmp #$20
 beq ntm1
 dex
 ldy #0
pt3: lda LB,x
 and #$DF
 cmp mtimes,y
 bne ptno
 inx
 iny
 cpy #5
 bne pt3
 clc
 rts
ptno: sec
 rts
mtimes: .byte $54,$49,$4D,$45,$53
snext: lda #K_SENTENCE
 jsr expkw
ejns: lda NSCL
 ldx NSCH
 jsr ejch
 sta NSCL
 stx NSCH
 rts
; ================= IF condicao comandos|NEXT SENTENCE [ELSE comandos|NEXT SENTENCE]
sif: lda #0
 sta CURFL
 sta CURFH
 jsr cond
 jsr next
 lda #K_THEN
 jsr iskw
 beq sif0
 jsr unget
sif0:
 lda CURFL
 pha
 lda CURFH
 pha
 jsr ifbr
 jsr next
 lda #K_ELSE
 jsr iskw
 bne if2
 lda #0
 tax
 jsr ejch
 sta CATL
 stx CATH
 pla
 tax
 pla
 jsr patch
 lda CATL
 pha
 lda CATH
 pha
 jsr ifbr
if2b: lda #K_END_IF
 jsr optend
 pla
 tax
 pla
 jmp patch
; consome a palavra de fim opcional A (END-IF, END-READ ...)
optend: pha
 jsr next
 pla
 jsr iskw
 beq oe1
 jmp unget
oe1: rts
tcmpi: ldy TT
 cpy #T_ID
 bne tci9
 jmp tcmp
tci9: rts
if2: jsr unget
 jmp if2b
ifbr: jsr next
 lda #K_NEXT
 jsr iskw
 bne ib1
 lda #K_SENTENCE
 jsr expkw
 jmp ejns
ib1: jsr unget
 jmp stlist
; ================= condicoes (codigo de saltos: falso vai para a cadeia CURF, verdadeiro segue)
cond: lda CURFL
 pha
 lda CURFH
 pha
 lda TCHL
 pha
 lda TCHH
 pha
 lda #0
 sta TCHL
 sta TCHH
co1: lda #0
 sta CURFL
 sta CURFH
 jsr andc
 jsr next
 lda #K_OR
 jsr iskw
 bne co2
 lda TCHL
 ldx TCHH
 jsr ejch
 sta TCHL
 stx TCHH
 lda CURFL
 ldx CURFH
 jsr patch
 jmp co1
co2: jsr unget
 lda TCHL
 ldx TCHH
 jsr patch
 pla
 sta TCHH
 pla
 sta TCHL
 pla
 sta CATH
 pla
 sta CATL
 lda CURFL
 ldx CURFH
 jsr chcat
 sta CURFL
 stx CURFH
 rts
andc: jsr notc
 jsr next
 lda #K_AND
 jsr iskw
 beq andc
 jmp unget
notc: jsr next
 lda #K_NOT
 jsr iskw
 bne nt5
 jsr next
 jsr isrelop
 bcs nt1
 ; NOT seguido de operador: relacao abreviada negada
 jsr unget
 lda #1
 sta NEGF
 jmp simpab
nt1: jsr unget
 lda CURFL
 pha
 lda CURFH
 pha
 lda #0
 sta CURFL
 sta CURFH
 jsr notc
 lda CURFL
 sta CATL
 lda CURFH
 sta CATH
 pla
 tax
 pla
 jsr ejch
 sta CURFL
 stx CURFH
 lda CATL
 ldx CATH
 jmp patch
nt5: lda TT
 cmp #T_LP
 bne nt6
 jsr cond
 jsr next
 lda TT
 cmp #T_RP
 bne cnderr
 rts
nt6: jsr unget
 lda #0
 sta NEGF
 jmp simple
cnderr: lda #<mcond
 ldx #>mcond
 jmp cerr
; C=0 se o simbolo atual comeca um operador de relacao
isrelop: lda TT
 cmp #T_EQ
 beq iro
 cmp #T_GT
 beq iro
 cmp #T_LT
 beq iro
 cmp #T_KW
 bne irn
 lda TK
 cmp #K_GREATER
 beq iro
 cmp #K_LESS
 beq iro
 cmp #K_EQUAL
 beq iro
irn: sec
 rts
iro: clc
 rts
; operador de relacao (simbolo atual) -> RELM (com NOT de NEGF)
relop: ldx #2
 lda TT
 cmp #T_EQ
 beq ro9
 ldx #4
 cmp #T_GT
 beq roge
 ldx #1
 cmp #T_LT
 beq roge
 lda TK
 ldx #4
 cmp #K_GREATER
 beq ro1
 ldx #1
 cmp #K_LESS
 beq ro1
 ; EQUAL [TO]
 ldx #2
 stx RELM
 jsr next
 lda #K_TO
 jsr iskw
 beq ro8
 jmp ro7
ro1: stx RELM
 jsr next
 lda #K_THAN
 jsr iskw
 bne ro1b
 jsr next
 ; V1.8: GREATER/LESS [THAN] OR EQUAL [TO]
ro1b: lda #K_OR
 jsr iskw
 bne ro7
 jsr peekeq
 bcs ro7
 jsr next
 lda RELM
 ora #2
 sta RELM
 jsr next
 lda #K_TO
 jsr iskw
 beq ro8
ro7: jsr unget
ro8: ldx RELM
ro9: txa
 ldy NEGF
 beq ro10
 eor #7
ro10: sta RELM
 rts
; V1.8: C=0 se a proxima palavra da linha (depois de OR) e EQUAL
peekeq: lda #<pqw
 ldx #>pqw
; V1.8: C=0 se a proxima palavra da linha e o texto A/X (1o byte = tamanho; letras com AND $DF)
peekw: sta X0
 stx X1
 ldy #0
 lda (X0),y
 sta PQL
 inc PQL
 ldx LPOS
pq0: cpx LLEN
 bcs pqn
 lda LB,x
 cmp #$20
 bne pq1
 inx
 bne pq0
pq1: ldy #1
pq2: cpx LLEN
 bcs pqn
 lda LB,x
 and #$DF
 cmp (X0),y
 bne pqn
 inx
 iny
 cpy PQL
 bne pq2
 cpx LLEN
 bcs pqy
 lda LB,x
 cmp #$2D
 beq pqn
 cmp #$30
 bcc pqy
 cmp #$3A
 bcc pqn
 and #$DF
 cmp #$41
 bcc pqy
 cmp #$5B
 bcc pqn
pqy: clc
 rts
pqn: sec
 rts
pqw: .byte 5,$45,$51,$55,$41,$4C
PQL: .byte 0
; > = ou < = (COBOL-85: >= e <=)
roge: stx RELM
 jsr next
 lda TT
 cmp #T_EQ
 bne ro7
 lda RELM
 ora #2
 sta RELM
 bne ro8
; condicao simples
simple: jsr next
 ; V2.4: AND IS <= y (abreviada com IS)
 lda #K_IS
 jsr iskw
 bne sim0
 jsr next
sim0: jsr isrelop
 bcs si1
 jsr unget
simpab: lda SUBJT
 bne sa1x
 jmp cnderr
sa1x: jsr resetops
 jsr next
 jsr relop
 jsr next
 jsr operand
 bcc sa2x
 jmp cnderr
sa2x: jsr fixops
 jmp emrsub
si1: lda TT
 cmp #T_ID
 bne si2
 jsr symfind
 bcs si2
 ldy #1
 lda (SP_),y
 cmp #88
 bne si2
 jmp cname
si2: jsr resetops
 lda #0
 sta ISF
 jsr unget
 jsr sexpr
 lda EXN
 sta SXN
si3: jsr next
 lda #K_IS
 jsr iskw
 bne si4
 inc ISF
 jsr next
si4: lda #K_NOT
 jsr iskw
 bne si5
 lda #1
 sta NEGF
 inc ISF
 jsr next
si5: jsr isrelop
 bcs si6
 jsr relop
 jsr sexpb
 jmp cexp
si6: jsr sxchk
 lda TT
 cmp #T_ID
 bne si6k
 ; V1.8: ALPHABETIC-UPPER (2), ALPHABETIC-LOWER (3), classe do SPECIAL-NAMES (4 + tabela)
 lda #<salu
 ldx #>salu
 jsr tcmp
 bne si6a
 ldx #2
 jmp sicl
si6a: lda #<sall
 ldx #>sall
 jsr tcmp
 bne si6b
 ldx #3
 jmp sicl
si6b: jsr symfind
 bcs si8
 ldy #1
 lda (SP_),y
 cmp #$FA
 bne si8
 jsr fixops
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta CLTL
 lda OP+1
 sta CLTH
 jsr dofs
 tay
 lda (SP_),y
 asl a
 tax
 inx
si6c: lda (SP_),y
 sty CLY
 stx X6
 jsr emit
 ldy CLY
 ldx X6
 iny
 dex
 bne si6c
 jsr rfclo
 ldx #4
 jmp sicl0
si6k: cmp #T_KW
 bne si8
 lda TK
 ldx #0
 cmp #K_NUMERIC
 beq sicl
 inx
 cmp #K_ALPHABETIC
 beq sicl
 ldx #4
 cmp #K_POSITIVE
 beq sisg
 ldx #1
 cmp #K_NEGATIVE
 beq sisg
 ldx #2
 cmp #K_ZERO
 beq sisg
 cmp #K_ZEROS
 beq sisg
 cmp #K_ZEROES
 beq sisg
si8: ; objeto de relacao abreviada: sujeito e operador da relacao anterior
 lda ISF
 bne si8e
 lda SUBJT
 beq si8e
 jsr unget
 jsr fixops
 ldx #0
 jmp emrs2
si8e: jmp cnderr
sicl: stx X6
 jsr fixops
 ldx X6
sicl0: stx X6
 lda #$20
 jsr emit
 lda #<R_r_class
 ldx #>R_r_class
 jsr emitw
 ldx #0
 jsr opw
 lda X6
 jsr emit
 lda X6
 cmp #4
 bne sicl1
 lda CLTL
 ldx CLTH
 jsr emitw
sicl1: lda NEGF
 beq sicl2
 lda #$F0
 jmp brf
sicl2: lda #$D0
 jmp brf
CLTL: .byte 0
CLY: .byte 0
CLTH: .byte 0
salu: .byte 16,65,76,80,72,65,66,69,84,73,67,45,85,80,80,69,82
sall: .byte 16,65,76,80,72,65,66,69,84,73,67,45,76,79,87,69,82
sisg: txa
 ldy NEGF
 beq sisg2
 eor #7
sisg2: sta RELM
 lda #2
 ldx #<R_d_zero
 ldy #>R_d_zero
 jsr addop
 jsr fixops
 ldx #0
 ldy #1
 jmp emrel
; relacao com o sujeito guardado: objeto = OPL[X]
emrsub: ldx #0
emrs2: stx X6
 lda #$20
 jsr emit
 lda #<R_r_rel
 ldx #>R_r_rel
 jsr emitw
 lda SUBJL
 ldx SUBJH
 jsr emitw
 ldx X6
 jsr opw
 jmp emrm
; JSR r_rel / .word OPL[X] / .word OPL[Y] / .byte RELM ; BNE +3 ; JMP falso
emrel: stx X6
 sty X7
 lda #$20
 jsr emit
 lda #<R_r_rel
 ldx #>R_r_rel
 jsr emitw
 ldx X6
 jsr opw
 ldx X7
 jsr opw
emrm: lda RELM
 jsr emit
 lda #$D0
; desvio de 3 (codigo A) e JMP para a cadeia de falso
brf: jsr emit
 lda #3
 jsr emit
 lda CURFL
 ldx CURFH
 jsr ejch
 sta CURFL
 stx CURFH
 rts
; nome de condicao (nivel 88): OU dos valores
cname: lda SP_
 sta C8EL
 lda SP_+1
 sta C8EH
 jsr dofs
 sta C8O
 ; V2.4: nome de condicao com indice (banco 6); o banco devolve o TK (pode haver palavra devolvida)
 lda TK
 sta C8TK
 lda #K_NATIVE
 sta TK
 jsr bkfind
 jsr bkst2
 jsr c8rd
 sta C8N
 lda CURFL
 pha
 lda CURFH
 pha
 lda TCHL
 pha
 lda TCHH
 pha
 lda #0
 sta TCHL
 sta TCHH
cnm1: lda #0
 sta CURFL
 sta CURFH
 sta NEGF
 jsr c8rec
 jsr c8rd
 bne cn2
 lda #2
 sta RELM
 ldx #0
 ldy #1
 jsr emrel
 jmp cn3
cn2: lda #6
 sta RELM
 ldx #0
 ldy #1
 jsr emrel
 jsr c8rec
 lda #3
 sta RELM
 ldx #0
 ldy #1
 jsr emrel
cn3: lda TCHL
 ldx TCHH
 jsr ejch
 sta TCHL
 stx TCHH
 lda CURFL
 ldx CURFH
 jsr patch
 dec C8N
 bne cnm1
 lda TCHL
 sta CATL
 lda TCHH
 sta CATH
 pla
 sta TCHH
 pla
 sta TCHL
 pla
 tax
 pla
 jsr ejch
 sta CURFL
 stx CURFH
 lda CATL
 ldx CATH
 jmp patch
c8rd: lda C8EL
 sta W
 lda C8EH
 sta W+1
 ldy C8O
 lda (W),y
 inc C8O
 ora #0
 rts
; operandos: OPL[0] = item pai, OPL[1] = valor gravado
; V2.4: com indice, o operando 0 e o campo pai com o indice guardado no inicio do LSTASH
C8SF: .byte 0
C8SL: .byte 0
C8TK: .byte 0
c8rec: jsr resetops
 lda C8SF
 beq c8r0
 lda #K_STANDARD
 sta TK
 jsr bkfind
 jsr bkst2
 jmp c8r00
c8r0: lda C8EL
 sta W
 lda C8EH
 sta W+1
 ldy #4
 lda (W),y
 tax
 iny
 lda (W),y
 tay
 lda #0
 jsr addop
c8r00: jsr c8rd
 sta EVTY
 jsr c8rd
 sta EVLEN
 jsr c8rd
 sta EVSCL
 jsr c8rd
 sta EVNEG
 jsr c8rd
 sta EVDL
 jsr c8rd
 sta EVDH
 ldx #0
c8r1: cpx EVLEN
 beq c8r2
 stx X6
 jsr c8rd
 ldx X6
 sta EVBUF,x
 inx
 jmp c8r1
c8r2: jsr op3
 jmp fixops
; ================= contas
; fontes ate a palavra de ligacao (fica como simbolo atual)
srcs: jsr next
 jsr operand
 bcc srcs
 lda NOPS
 bne sr1
 jmp opinv
sr1: sta NSRC
 rts
; destinos [ROUNDED] ...
tgts: jsr next
 lda TT
 cmp #T_ID
 bne tg9
 jsr isrem
 beq tg9
 jsr operand
 ldx NOPS
 lda #0
 sta TFLG-1,x
 jsr next
 lda #K_ROUNDED
 jsr iskw
 bne tg2
 ldx NOPS
 lda #1
 sta TFLG-1,x
 jmp tgts
tg2: jsr unget
 jmp tgts
tg9: jmp unget
; [ON] SIZE ERROR -> SEFL = 2
sizecl: lda #0
 sta SEFL
 jsr next
 lda #K_ON
 jsr iskw
 bne sz1
 jsr next
sz1: lda #K_SIZE
 jsr iskw
 bne sz2
 lda #K_ERROR
 jsr expkw
 lda #2
 sta SEFL
 rts
sz2: jmp unget
; depois do JSR r_calc: imperativo de SIZE ERROR
sizeim: lda SEFL
 bne szi1
 rts
szi1: lda #$AD
 jsr emit
 lda #<R_SZF
 ldx #>R_SZF
 jsr emitw
 lda #$D0
 jsr emit
 lda #3
 jsr emit
 lda #0
 tax
 jsr ejch
 pha
 txa
 pha
 jsr stlist
 ; V2.4: NOT [ON] SIZE ERROR comandos: JMP por cima deles no fim dos comandos do erro
 jsr next
 lda #K_NOT
 jsr iskw
 bne szn
 jsr next
 lda #K_ON
 jsr iskw
 bne szn1
 jsr next
szn1: jsr next
 lda #0
 tax
 jsr ejch
 sta X6
 stx X7
 pla
 tax
 pla
 jsr patch
 lda X7
 pha
 lda X6
 pha
 jsr stlist
 pla
 tay
 pla
 tax
 tya
 jmp patch
szn: jsr unget
 pla
 tax
 pla
 jmp patch
; bytecode
bcpush: lda #1
 jsr emit
 jmp opw
bcop: jmp emit
bcst: stx X6
 lda #8
 jsr emit
 ldx X6
 jsr opw
 ldx X6
 lda TFLG,x
 ora SEFL
 jmp emit
bcbeg: jsr fixops
 lda #$20
 jsr emit
 lda #<R_r_calc
 ldx #>R_r_calc
 jmp emitw
bcend: lda #0
 jsr emit
 jmp sizeim
; guarda o topo em todos os destinos NSRC..NOPS-1
bcall: ldx NSRC
ba1: cpx NOPS
 beq ba9
 stx EI
 jsr bcst
 ldx EI
 inx
 jmp ba1
ba9: rts
; soma das fontes 0..NSRC-1 (A = codigo da operacao entre elas)
bcsrc: sta X7
 ldx #0
bs1: stx EI
 jsr bcpush
 ldx EI
 beq bs2
 lda X7
 jsr emit
 ldx EI
bs2: inx
 cpx NSRC
 bne bs1
 rts
; garante um destino
needt: lda NOPS
 cmp NSRC
 beq nt0
 rts
nt0: jmp opinv
; ---- ADD fontes TO destinos | ADD fontes [TO x] GIVING destinos
sadd: jsr srcs
 lda #K_TO
 jsr iskw
 beq add1
 lda #K_GIVING
 jsr iskw
 beq adg
 jmp opinv
; V2.3: ADD a TO literal/ZERO GIVING b
add1: jsr litb
 bcc ad2
 jsr tgts
 jsr next
 lda #K_GIVING
 jsr iskw
 beq ad2
 jsr unget
 jsr needt
 jsr sizecl
 jsr bcbeg
 ldx NSRC
ad3: cpx NOPS
 beq ad4
 stx AMOD
 lda #2
 jsr bcsrc
 ldx AMOD
 jsr bcpush
 lda #2
 jsr emit
 ldx AMOD
 jsr bcst
 ldx AMOD
 inx
 jmp ad3
ad4: jmp bcend
ad2: lda NOPS
 sta NSRC
adg: jsr tgts
 jsr needt
 jsr sizecl
 jsr bcbeg
 lda #2
 jsr bcsrc
 jsr bcall
 jmp bcend
; ---- SUBTRACT fontes FROM destinos | ... FROM m GIVING destinos
ssub: jsr srcs
 lda #K_FROM
 jsr iskw
 beq sb1
 jmp opinv
sb1: jsr litb
 bcc sbg
 jsr tgts
 jsr next
 lda #K_GIVING
 jsr iskw
 beq sbg
 jsr unget
 jsr needt
 jsr sizecl
 jsr bcbeg
 ldx NSRC
sb2: cpx NOPS
 beq sb3
 stx AMOD
 jsr bcpush
 jsr subs
 ldx AMOD
 jsr bcst
 ldx AMOD
 inx
 jmp sb2
sb3: jmp bcend
sbg: ; minuendo = OPL[NSRC], destinos depois
 lda NOPS
 sec
 sbc NSRC
 cmp #1
 beq sbg1
 jmp opinv
sbg1: lda NOPS
 pha
 jsr tgts
 pla
 sta AMOD
 lda NSRC
 pha
 lda AMOD
 sta NSRC
 jsr needt
 jsr sizecl
 jsr bcbeg
 pla
 sta NSRC
 tax
 jsr bcpush
 jsr subs
 lda AMOD
 sta NSRC
 jsr bcall
 jmp bcend
; segundo operando literal (a BY 5 GIVING, a FROM 10 GIVING): C=0 se leu o literal e o GIVING
litb: jsr next
 lda TT
 cmp #T_ID
 beq lb9
 jsr operand
 bcc lb1
 jmp opinv
lb1: jsr next
 lda #K_GIVING
 jsr iskw
 beq lb2
 jmp opinv
lb2: clc
 rts
lb9: jsr unget
 sec
 rts
; empilha e subtrai cada fonte 0..NSRC-1
subs: ldx #0
su1: cpx NSRC
 beq su2
 stx EI
 jsr bcpush
 lda #3
 jsr emit
 ldx EI
 inx
 jmp su1
su2: rts
; ---- MULTIPLY a BY destinos | a BY b GIVING destinos
smul: jsr srcs
 lda #K_BY
 jsr iskw
 beq mu1
 jmp opinv
mu1: lda #4
 sta AMOD
 jmp mdcom
; ---- DIVIDE a INTO destinos | a INTO b GIVING d | a BY b GIVING d
sdiv: jsr srcs
 lda #K_INTO
 jsr iskw
 beq dvi1
 lda #K_BY
 jsr iskw
 beq dvi2
 jmp opinv
dvi1: lda #5
 sta AMOD
 jmp mdcom
dvi2: lda #$85
 sta AMOD
; comum a MULTIPLY/DIVIDE; AMOD: 4 mul, 5 div (INTO), $85 div (BY, exige GIVING)
mdcom: lda NSRC
 cmp #1
 beq md0
 jmp opinv
md0: jsr litb
 bcc mdg
 jsr tgts
 jsr next
 lda #K_GIVING
 jsr iskw
 beq mdg
 jsr unget
 lda AMOD
 bpl md1
 jmp opinv
md1: jsr needt
 jsr sizecl
 jsr bcbeg
 ldx NSRC
md2: cpx NOPS
 beq md3
 stx EI
 lda AMOD
 cmp #4
 bne md2d
 ; a * t
 ldx #0
 jsr bcpush
 ldx EI
 jsr bcpush
 jmp md2e
md2d: ; t / a
 ldx EI
 jsr bcpush
 ldx #0
 jsr bcpush
md2e: lda AMOD
 jsr emit
 ldx EI
 jsr bcst
 ldx EI
 inx
 jmp md2
md3: jmp bcend
mdg: lda NOPS
 sec
 sbc NSRC
 cmp #1
 beq mdg1
 jmp opinv
mdg1: lda NOPS
 sta NSRC
 jsr tgts
 jsr remcl
 jsr needt
 jsr sizecl
 jsr bcbeg
 ; operando 0 = a, operando 1 = b
 lda AMOD
 cmp #5
 bne mdg2
 ; INTO: b / a
 ldx #1
 jsr bcpush
 ldx #0
 jsr bcpush
 jmp mdg3
mdg2: ldx #0
 jsr bcpush
 ldx #1
 jsr bcpush
mdg3: lda AMOD
 and #$7F
 jsr emit
 jsr dvcall
 jmp bcend
; V1.6: DIVIDE ... GIVING q REMAINDER r: r = dividendo - q * divisor (q como ficou guardado)
srem: .byte 9,$52,$45,$4D,$41,$49,$4E,$44,$45,$52
REMF: .byte 0
REMD: .byte 0
isrem: lda #<srem
 ldx #>srem
 jmp tcmp
remcl: lda #0
 sta REMF
 jsr next
 lda TT
 cmp #T_ID
 bne rmc0
 jsr isrem
 beq rmc1
rmc0: jmp unget
rmc1: jsr next
 jsr operand
 bcs rmce
 ldx NOPS
 lda #0
 sta TFLG-1,x
 stx REMF
 rts
rmce: jmp opinv
dvcall: lda REMF
 bne dvc1
 jmp bcall
dvc1: dec NOPS
 jsr bcall
 inc NOPS
 ldx #0
 lda AMOD
 cmp #5
 bne dvc2
 inx
dvc2: stx REMD
 jsr bcpush
 ldx NSRC
 jsr bcpush
 lda REMD
 eor #1
 tax
 jsr bcpush
 lda #4
 jsr emit
 lda #3
 jsr emit
 ldx REMF
 dex
 jmp bcst
; ---- COMPUTE destinos [ROUNDED] = expressao
scomp: lda #0
 sta NSRC
 jsr tgts
 jsr needt
 jsr next
 lda TT
 cmp #T_EQ
 beq cm1
 lda #K_EQUAL
 jsr iskw
 beq cm1
 jmp opinv
cm1: lda NOPS
 sta NSRC
 jsr sexpr
 ; os destinos ficam 0..NSRC-1: guarda NOPS das fontes
 jsr sizecl
 jsr bcbeg
 ldx #0
cm2: cpx EXN
 beq cm4
 jsr bcx
 inx
 inx
 jmp cm2
cm4: ldx #0
cm5: cpx NSRC
 beq cm6
 stx EI
 jsr bcst
 ldx EI
 inx
 jmp cm5
cm6: jmp bcend
; expressao -> EXPB (pares codigo, indice), notacao polonesa reversa
sexpr: lda #0
 sta EXN
sexpb: lda #0
 sta ESP
 sta X7
ex1: jsr next
 lda X7
 bne exop
 lda TT
 cmp #T_LP
 bne ex2
 lda #$FF
 jsr expush
 jmp ex1
ex2: cmp #T_MIN
 bne ex3
 lda #7
 jsr expush
 jmp ex1
ex3: cmp #T_PLUS
 beq ex1
 jsr fnex
 bcc ex1
 jsr operand
 bcc ex4
experr: lda #<mexpr
 ldx #>mexpr
 jmp cerr
ex4: lda #1
 ldx NOPS
 dex
 jsr exout
 lda #1
 sta X7
 jmp ex1
exop: lda TT
 cmp #T_RP
 bne ex6
 ; ) sem ( aberto na conta: fecha a condicao de fora
 jsr hasgp
 bcs exend
ex5: ldx ESP
 beq experr
 lda OPSTK-1,x
 dec ESP
 cmp #$FF
 beq ex5f
 ldx #0
 jsr exout
 jmp ex5
ex5f: jsr fnrp
 jmp ex1
ex6: ldx #4
ex6a: cmp extk,x
 beq ex7
 dex
 bpl ex6a
 ; fim da expressao (ou novo argumento de FUNCTION)
 jsr fnarg
 bcc ex1
exend: jsr unget
ex6b: ldx ESP
 beq ex6c
 lda OPSTK-1,x
 dec ESP
 cmp #$FF
 beq experr
 ldx #0
 jsr exout
 jmp ex6b
ex6c: lda EXN
 beq experr
 lda X7
 beq experr
 rts
ex7: lda excd,x
 sta X6
 ; tira da pilha os de precedencia maior (ou igual, se associa a esquerda)
ex8: ldx ESP
 beq ex9
 lda OPSTK-1,x
 cmp #$FF
 beq ex9
 tay
 lda expr,y
 ldy X6
 cmp expr,y
 bcc ex9
 bne ex8b
 cpy #6
 beq ex9
ex8b: ldx ESP
 lda OPSTK-1,x
 dec ESP
 ldx #0
 jsr exout
 jmp ex8
ex9: lda X6
 jsr expush
 lda #0
 sta X7
 jmp ex1
expush: ldx ESP
 cpx #40
 bcs experr
 sta OPSTK,x
 inc ESP
 rts
exout: ldy EXN
 cpy #120
 bcs experr
 sta EXPB,y
 txa
 sta EXPB+1,y
 iny
 iny
 sty EXN
 rts
extk: .byte T_PLUS,T_MIN,T_STAR,T_SL,T_POW
excd: .byte 2,3,4,5,6
; precedencia por codigo (0..7)
expr: .byte 0,0,1,1,2,2,3,4
; ================= PERFORM
; V1.6: [WITH] TEST BEFORE|AFTER. Com AFTER o corpo vem antes do teste (VARYING so com 1 nivel)
PTAFT: .byte 0
stest: .byte 4,$54,$45,$53,$54
ptest: lda #K_WITH
 jsr iskw
 beq ptt0
 lda TT
 cmp #T_ID
 bne ptt9
 lda #<stest
 ldx #>stest
 jsr tcmp
 bne ptt9
 jmp ptt2
ptt0: jsr next
 lda #<stest
 ldx #>stest
 jsr tcmp
 bne pterr
ptt2: jsr next
 lda #K_AFTER
 jsr iskw
 bne ptt1
 inc PTAFT
 jmp next
ptt1: lda #K_BEFORE
 jsr iskw
 bne pterr
 jmp next
ptt9: rts
pterr: jmp slerr
ptaft: lda PTAFT
 beq ptt9
 jmp emperf
ptbody: lda PTAFT
 bne ptt9
 jmp emperf
sperf: lda #0
 sta PTAFT
 jsr next
 jsr ptest
 jsr pinchk
 bcs pfout
 jmp pinl
pfout: jsr parref
 lda SP_
 sta PTGT
 sta PTHRU
 lda SP_+1
 sta PTGT+1
 sta PTHRU+1
 jsr next
 lda #K_THRU
 jsr iskw
 beq pf1
 lda #K_THROUGH
 jsr iskw
 bne pf2
pf1: jsr next
 jsr parref
 lda SP_
 sta PTHRU
 lda SP_+1
 sta PTHRU+1
 jsr next
pf2: jsr ptest
 lda #K_UNTIL
 jsr iskw
 bne pf3
 jmp puntil
pf3: lda #K_VARYING
 jsr iskw
 bne pf4
 jmp pvary
pf4: lda TT
 cmp #T_ID
 beq pf5
 cmp #T_NUM
 beq pf5
 jsr unget
 jmp emperf
pf5: jmp ptimes
; JSR r_perf / .word vaga do ultimo / .word inicio
emperf: lda PTHRU
 sta W2
 lda PTHRU+1
 sta W2+1
 lda #$20
 jsr emit
 lda #<R_r_perf
 ldx #>R_r_perf
 jsr emitw
 ldy #6
 jsr em2
 lda PTGT
 sta SP_
 lda PTGT+1
 sta SP_+1
 jmp emtgt
; C=0 se o PERFORM e em linha (VARYING, UNTIL, n TIMES ou campo TIMES, sem nome de paragrafo)
pinchk: lda #K_VARYING
 jsr iskw
 beq pic0
 lda #K_UNTIL
 jsr iskw
 beq pic0
 lda TT
 cmp #T_NUM
 bne pic2
 jsr nxtim
 bcc pic0
 jsr numid
 sec
 rts
pic2: cmp #T_ID
 bne pic1
 jsr symfind
 bcs pic1
 ldy #1
 lda (SP_),y
 cmp #$FC
 bcs pic1
pic0: clc
 rts
pic1: sec
 rts
; PERFORM ... comandos END-PERFORM: o corpo vira um paragrafo sem nome
pinl: jsr xpush
 lda TL
 pha
 lda #0
 sta TL
 jsr newpar
 pla
 sta TL
 lda SP_
 sta PTGT
 sta PTHRU
 pha
 lda SP_+1
 sta PTGT+1
 sta PTHRU+1
 pha
 jsr pf2
 jsr xset
 lda #0
 tax
 jsr ejch
 pha
 txa
 pha
 tsx
 lda $0104,x
 sta SP_
 lda $0103,x
 sta SP_+1
 lda #$FF
 jsr pdset
 jsr stlist
 lda #K_END_PERFORM
 jsr expkw
 lda EXCL
 ldx EXCH
 jsr patch
 pla
 sta X7
 pla
 sta X6
 pla
 tax
 pla
 jsr empend
 lda X6
 ldx X7
 jsr patch
 jmp xpop
; n TIMES
ptimes: jsr resetops
 jsr operand
 lda #K_TIMES
 jsr expkw
 jsr fixops
 lda NTMP
 cmp #64
 bcc pt0
 lda #<mpars
 ldx #>mpars
 jmp cerr
pt0: asl a
 sta X6
 inc NTMP
 lda #$20
 jsr emit
 lda #<R_r_tset
 ldx #>R_r_tset
 jsr emitw
 ldx #0
 jsr opw
 jsr emtmp
 lda OP
 pha
 lda OP+1
 pha
 lda #$20
 jsr emit
 lda #<R_r_times
 ldx #>R_r_times
 jsr emitw
 jsr emtmp
 lda #0
 tax
 jsr ewch
 sta VDONE
 stx VDONE+1
 jsr emperf
 lda #$4C
 jsr emit
 pla
 tax
 pla
 jsr emitw
 lda VDONE
 ldx VDONE+1
 jmp patch
emtmp: lda X6
 clc
 adc #<TMPS
 ldx #>TMPS
 jmp emitw
TMPS = $1080
; UNTIL condicao
puntil: lda OP
 sta VT
 lda OP+1
 sta VT+1
 jsr ptaft
 lda #0
 sta CURFL
 sta CURFH
 jsr cndx
 lda #0
 tax
 jsr ejch
 sta VDONE
 stx VDONE+1
 lda CURFL
 ldx CURFH
 jsr patch
 jsr ptbody
 lda #$4C
 jsr emit
 lda VT
 ldx VT+1
 jsr emitw
 lda VDONE
 ldx VDONE+1
 jmp patch
; VARYING i FROM a BY b UNTIL c [AFTER ... ] (ate 3 niveis)
pvary: lda #0
 tax
 jsr ejch
 sta VINIT
 stx VINIT+1
 lda #0
 sta VLEV
 sta VDONE
 sta VDONE+1
 sta VINC
 sta VINC+1
 sta VINC+2
 sta VINC+3
pv1: jsr resetops
 jsr next
 jsr operand
 bcs pverr
 lda #K_FROM
 jsr expkw
 jsr next
 jsr operand
 bcs pverr
 lda #K_BY
 jsr expkw
 jsr next
 jsr operand
 bcs pverr
 jsr fixops
 ; guarda os 3 descritores
 lda VLEV
 asl a
 sta X6
 asl a
 adc X6
 tax
 lda OPL+1
 sta VD,x
 lda OPL+2
 sta VD+1,x
 lda OPL+4
 sta VD+2,x
 lda OPL+5
 sta VD+3,x
 lda OPL+7
 sta VD+4,x
 lda OPL+8
 sta VD+5,x
 lda #K_UNTIL
 jsr expkw
 lda VLEV
 asl a
 tax
 lda OP
 sta VT,x
 lda OP+1
 sta VT+1,x
 jsr ptaft
 lda #0
 sta CURFL
 sta CURFH
 jsr cond
 lda VLEV
 bne pv2
 lda VDONE
 ldx VDONE+1
 jsr ejch
 sta VDONE
 stx VDONE+1
 jmp pv3
pverr: jmp opinv
pv2: asl a
 tax
 lda VINC-2,x
 pha
 lda VINC-1,x
 tax
 pla
 jsr ejch
 pha
 lda VLEV
 asl a
 tay
 pla
 sta VINC-2,y
 txa
 sta VINC-1,y
pv3: lda CURFL
 ldx CURFH
 jsr patch
 jsr next
 lda #K_AFTER
 jsr iskw
 bne pv4
 lda VLEV
 cmp #2
 bcs pverr
 lda PTAFT
 bne pverr
 inc VLEV
 jmp pv1
pv4: jsr unget
 jsr ptbody
 ; incrementos, do nivel mais interno para fora
 lda VLEV
 sta EI
pv5: lda EI
 cmp VLEV
 beq pv6
 asl a
 tax
 lda VINC,x
 pha
 lda VINC+1,x
 tax
 pla
 jsr patch
 ; nivel de dentro volta ao FROM
 ldx EI
 inx
 jsr emvfrom
pv6: ; i = i + by
 lda #$20
 jsr emit
 lda #<R_r_calc
 ldx #>R_r_calc
 jsr emitw
 lda EI
 jsr vdoff
 lda #1
 jsr emit
 ldy #0
 jsr evd
 lda #1
 jsr emit
 ldy #4
 jsr evd
 lda #2
 jsr emit
 lda #8
 jsr emit
 ldy #0
 jsr evd
 lda #0
 jsr emit
 lda #0
 jsr emit
 lda #$4C
 jsr emit
 lda EI
 asl a
 tax
 lda VT,x
 pha
 lda VT+1,x
 tax
 pla
 jsr emitw
 dec EI
 bpl pv5
 ; inicio: todos recebem o FROM
 lda VINIT
 ldx VINIT+1
 jsr patch
 ldx #0
pv7: stx EI
 jsr emvfrom
 ldx EI
 inx
 dex
 cpx VLEV
 inx
 bcc pv7
 lda #$4C
 jsr emit
 lda VT
 ldx VT+1
 jsr emitw
 lda VDONE
 ldx VDONE+1
 jmp patch
; X = nivel: JSR r_move / .word FROM / .word i
emvfrom: txa
 pha
 lda #$20
 jsr emit
 lda #<R_r_move
 ldx #>R_r_move
 jsr emitw
 pla
 jsr vdoff
 ldy #2
 jsr evd
 ldy #0
 jmp evd
; X6 = 6 * A
vdoff: sta X6
 asl a
 adc X6
 asl a
 sta X6
 rts
; emite a palavra VD[X6+Y]
evd: tya
 clc
 adc X6
 tax
 lda VD,x
 pha
 lda VD+1,x
 tax
 pla
 jmp emitw
; ================= GO TO p | GO TO p1 p2 ... DEPENDING ON x
sgo: jsr next
 lda #K_TO
 jsr iskw
 beq go1
 jsr unget
go1: lda #0
 sta GON
go2: jsr next
 jsr numid
 lda TT
 cmp #T_ID
 bne go3
 jsr parref
 lda GON
 cmp #20
 bcs goerr
 asl a
 tax
 lda SP_
 sta OPSTK,x
 lda SP_+1
 sta OPSTK+1,x
 inc GON
 jmp go2
go3: lda GON
 beq goerr
 lda #K_DEPENDING
 jsr iskw
 beq go5
 jsr unget
 lda GON
 cmp #1
 bne goerr
 lda #$4C
 jsr emit
 lda OPSTK
 sta SP_
 lda OPSTK+1
 sta SP_+1
 jmp emtgt
goerr: jmp opinv
go5: jsr next
 lda #K_ON
 jsr iskw
 bne go6
 jsr next
go6: jsr resetops
 jsr operand
 bcs goerr
 jsr fixops
 lda #$20
 jsr emit
 lda #<R_r_godep
 ldx #>R_r_godep
 jsr emitw
 ldx #0
 jsr opw
 lda GON
 jsr emit
 ldx #0
go7: stx EI
 lda OPSTK,x
 sta SP_
 lda OPSTK+1,x
 sta SP_+1
 jsr emtgt
 ldx EI
 inx
 inx
 txa
 lsr a
 cmp GON
 bcc go7
 rts

; ---- SET indices TO valor | SET indices UP|DOWN BY valor (marco 3)

; V1.7: rotina de banco chamada pela palavra A (PROCEDURE DIVISION USING de subprograma, fim de unidade)
bkcall: sta TK
 jsr bkfind
 jmp bkst
; V2.2: byte +12 em A -> A tal que A+13 = inicio dos dados extras (nome em chave: 4)
dfix: cmp #$40
 bcc df1
 lda #4
df1: rts
; A = inicio dos dados extras da entrada SP_ (13 + tamanho do nome, ou 17 se o nome esta em chave)
dofs: ldy #12
 lda (SP_),y
 jsr dfix
 clc
 adc #13
 rts
