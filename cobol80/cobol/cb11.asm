; V1.8: EVALUATE num banco (fase 2 cheia)
; ================= EVALUATE sujeito|TRUE  WHEN valor|condicao|OTHER comandos ... [END-EVALUATE]
; pilha: cadeia do fim (lo,hi), sujeito (lo,hi; 0 = TRUE)
seval: lda #0
 pha
 pha
 sta EVNT
; V1.6: ate 3 sujeitos separados por ALSO (TRUE = sem sujeito); objetos ALSO, ANY
evs1: jsr next
 lda #K_TRUE
 jsr iskw
 beq evst
 jsr resetops
 jsr operand
 bcc evs2
 jmp cnderr
evs2: jsr fixops
 ldx EVNT
 lda OPL+1
 sta EVTS,x
 lda OPL+2
 sta EVTS+1,x
 jmp evs3
evst: ldx EVNT
 lda #0
 sta EVTS,x
 sta EVTS+1,x
evs3: inx
 inx
 stx EVNT
 jsr isalso
 bne evs4
 lda EVNT
 cmp #6
 bcc evs1
 jmp cnderr
evs4: ldx #5
evs5: lda EVTS,x
 pha
 dex
 bpl evs5
 lda EVNT
 pha
evw: jsr next
 lda #K_WHEN
 jsr iskw
 bne evend
 jsr next
 lda #K_OTHER
 jsr iskw
 beq evoth
 jsr unget
 lda #0
 sta CURFL
 sta CURFH
 sta EVI
evo1: lda #0
 sta NEGF
 sta SUBJT
 tsx
 txa
 clc
 adc EVI
 tax
 lda $0103,x
 sta SUBJH
 ora $0102,x
 beq evc
 lda $0102,x
 sta SUBJL
 lda #1
 sta SUBJT
 lda #2
 sta RELM
evc: jsr next
 lda #<sany
 ldx #>sany
 jsr tcmpi
 beq evo2
 jsr unget
 jsr cond
 ; V1.8: WHEN a THRU b  (sujeito >= a E sujeito <= b)
 lda SUBJT
 beq evo2
 jsr next
 lda #K_THRU
 jsr iskw
 beq evth
 lda #K_THROUGH
 jsr iskw
 beq evth
 jsr unget
 jmp evo2
evth: sec
 lda OP
 sbc #6
 sta W
 lda OP+1
 sbc #0
 sta W+1
 ldy #0
 lda (W),y
 cmp #2
 bne evthe
 iny
 lda (W),y
 cmp #$D0
 bne evthe
 ldy #3
 lda (W),y
 cmp #$4C
 bne evthe
 ldy #0
 lda #6
 sta (W),y
 lda #0
 sta NEGF
 lda #3
 sta RELM
 jsr cond
 jmp evo2
evthe: jmp cnderr
evo2: inc EVI
 inc EVI
 tsx
 lda $0101,x
 cmp EVI
 beq evo3
 bcc evo3
 jsr isalso
 beq evo1
 jmp cnderr
evo3: lda CURFL
 pha
 lda CURFH
 pha
 jsr stlist
 tsx
 ldy $010B,x
 lda $010A,x
 tax
 tya
 jsr ejch
 sta X6
 stx X7
 tsx
 lda X6
 sta $010B,x
 lda X7
 sta $010A,x
 pla
 tax
 pla
 jsr patch
 jmp evw
evoth: jsr stlist
 jsr next
evend: lda #K_END_EVALUATE
 jsr iskw
 beq eve1
 jsr unget
eve1: ldx #7
eve2: pla
 dex
 bne eve2
 pla
 tax
 pla
 jmp patch
EVNT: .byte 0
EVI: .byte 0
EVTS: .byte 0,0,0,0,0,0
salso: .byte 4,$41,$4C,$53,$4F
sany: .byte 3,$41,$4E,$59
; Z=1 se o proximo simbolo e ALSO (senao devolve o simbolo)
isalso: jsr next
 lda #<salso
 ldx #>salso
 jsr tcmpi
 beq isa9
 jsr unget
 lda #1
isa9: rts
; V1.8: ALTER tambem no banco
salter: jsr next
 jsr parref
 lda SP_
 pha
 lda SP_+1
 pha
 lda #K_TO
 jsr expkw
 jsr next
 lda #K_PROCEED
 jsr iskw
 bne sal2
 lda #K_TO
 jsr expkw
 jsr next
sal2: jsr parref
 lda #$4C
 jsr emit
 lda OP
 clc
 adc #6
 pha
 lda OP+1
 adc #0
 tax
 pla
 jsr emitw
 jsr emtgt
 pla
 sta SP_+1
 pla
 sta SP_
 jsr emtgt
 lda OP
 sta X6
 lda OP+1
 sta X7
 ldx #0
sal3: lda saltt,x
 inx
 cmp #$FF
 bne sal5
 lda saltt,x
 inx
 stx X5
 tay
 clc
 adc X6
 pha
 tya
 and #$80
 beq sal4
 lda #$FF
sal4: adc X7
 tax
 pla
 jsr emitw
 jmp sal6
sal5: stx X5
 jsr emit
sal6: ldx X5
 cpx #saltn
 bne sal3
 jsr next
 lda TT
 cmp #T_ID
 beq salter0
 cmp #T_NUM
 beq salter0
 jmp unget
salter0: jsr unget
 jmp salter
saltt: .byte $AD,$FF,$FE,$8D,$FF,18,$AD,$FF,$FF,$8D,$FF,19,$A2,1,$BD,$FF,$FB,$9D,0,0,$E8,$E0,3,$D0,$F5
salte:
saltn = salte-saltt
; ---- STOP RUN / EXIT / NEXT SENTENCE

; ================= V1.8: ACCEPT e DISPLAY com clausulas (estilo GnuCOBOL), num banco
; ---- ACCEPT nome | ACCEPT nome FROM DATE/DAY/TIME | ACCEPT (lin, col) nome [WITH opcoes]
sacc: jsr tpres
 jsr next
 lda TT
 cmp #T_LP
 bne ksa1
 jmp sac2
ksa1: cmp #T_ID
 beq ksa5
 ; V2.4: ACCEPT OMITTED = espera o ENTER (le num campo de 1 byte que ninguem usa)
 lda #K_OMITTED
 jsr iskw
 beq ksom
 jmp opinv
OMA: .word 0
ksom: lda #0
 sta BLKO
 jsr openblk
 lda OP
 pha
 lda OP+1
 pha
 lda #$20
 jsr emit
 lda OP
 sta OMA
 lda OP+1
 sta OMA+1
 pla
 tax
 pla
 jsr emitw
 lda #1
 ldx #0
 jsr emitw
 lda #C_ALN
 jsr emit
 lda #0
 tax
 jsr emitw
 jsr emit
 jsr rfclo
 lda #2
 ldx OMA
 ldy OMA+1
 jsr addop
 jmp ksa6a
ksa5: jsr operand
 jsr next
 lda #K_FROM
 jsr iskw
 bne ksa6
 jsr next
 lda #K_ENVIRONMENT
 jsr iskw
 beq ksaev
 lda #0
 sta ADK
 lda #K_DATE
 jsr iskw
 beq ksa7
 inc ADK
 lda #K_DAY
 jsr iskw
 beq ksa7
 inc ADK
 lda #K_TIME
 jsr iskw
 beq ksa7
 lda #<sdow
 ldx #>sdow
 jsr tcmpi
 beq ksadw
 ; V2.3: ACCEPT x FROM SYSIN / CONSOLE = ACCEPT x (teclado)
 lda #<ssysi
 ldx #>ssysi
 jsr tcmpi
 beq ksa6a
 lda #<scons
 ldx #>scons
 jsr tcmpi
 beq ksa6a
 jmp opinv
ssysi: .byte 5,$53,$59,$53,$49,$4E
scons: .byte 7,$43,$4F,$4E,$53,$4F,$4C,$45
ksadw: lda #5
 sta ADK
ksa7: jsr adyy
 lda #0
 jsr tpx
 lda ADK
 jsr tpb
 lda #4
 jsr usem
 lda #<R_r_date
 ldx #>R_r_date
 jmp tpemit
; V2.0: ACCEPT x FROM ENVIRONMENT "nome": o TK-DOS 4 nao tem variaveis de ambiente,
; x recebe espacos (como no GnuCOBOL quando a variavel nao existe): MOVE SPACES TO x
ksaev: jsr next
 lda #T_KW
 sta TT
 lda #K_SPACES
 sta TK
 jsr operand
 ldx #2
ksaw: lda OPL,x
 ldy OPL+3,x
 sta OPL+3,x
 tya
 sta OPL,x
 dex
 bpl ksaw
 jmp sm4
ksa6: jsr unget
ksa6a: lda #0
 sta AOP
 jsr pclau
 lda CLF
 and #8
 beq ksa6b
 lda #32
 ora AOP
 sta AOP
ksa6b: lda CLL
 ora CLC
 ora AOP
 bne ksa8
 lda #0
 jsr tpx
 lda #<R_r_acc
 ldx #>R_r_acc
 jmp tpemit
sac2: jsr pospec
 jsr topnd
 lda #0
 sta AOP
 jsr next
 lda #K_WITH
 jsr iskw
 bne sac9
sac4: jsr next
 lda #0
 sta AOI
sac5: ldx AOI
 lda acok,x
 beq sac9
 jsr iskw
 beq sac6
 inc AOI
 jmp sac5
sac6: ldx AOI
 lda acob,x
 ora AOP
 sta AOP
 jmp sac4
sac9: jsr unget
sac9b: lda AOP
 jsr tpb
 lda #2
 jsr usem
 lda #<R_r_acp
 ldx #>R_r_acp
 jmp tpemit
acok: .byte K_PROMPT,K_UPDATE,K_AUTO_SKIP,K_BEEP,K_LENGTH_CHECK,K_SPACE_FILL,K_ZERO_FILL,K_LEFT_JUSTIFY,K_RIGHT_JUSTIFY,K_TRAILING_SIGN,0
acob: .byte 1,2,4,8,16,0,0,0,0,0
sdow: .byte 11,$44,$41,$59,$2D,$4F,$46,$2D,$57,$45,$45,$4B
;---- ACCEPT ... FROM DATE YYYYMMDD (ADK 3) / DAY YYYYDDD (ADK 4): ano com 4 digitos
adyy: lda ADK
 cmp #2
 bcc ay1
 ; V2.4: TIME STAMP = TIME
 bne ay9
 jsr next
 lda #<tstmp
 ldx #>tstmp
 jsr tcmpi
 bne ay8
 rts
tstmp: .byte 5,$53,$54,$41,$4D,$50
ay1:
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
; V1.8: ACCEPT nome com clausulas depois: posicao (sem posicao = onde o cursor esta), campo, opcoes
ksa8: jsr cpos
 bne ksa9
 lda #1
 jsr tpb
 lda #0
 jsr tpb
 jsr cps2
 jsr cps2
ksa9: lda #0
 jsr tpx
 jmp sac9b
; ---- V1.8: DISPLAY item [AT llcc | LINE l COLUMN c | WITH BLANK LINE | ERASE EOL|EOS | BELL | cores]... [END-DISPLAY]
; (a forma antiga com (lin, col) e ERASE antes do item continua valendo)
sdispx: jsr tpres
 lda #0
 sta DFLG
 sta ITC
 jsr tpb
dq1: jsr next
 lda TT
 cmp #T_LP
 bne dq1b
 jsr pospec
 lda #1
 sta DFLG
 inc ITC
 jmp dq1
; V2.5: "a" & "b": o & so junta
dq1b: lda TT
 cmp #T_OTH
 bne dq1e
 ldx LPOS
 lda LB-1,x
 cmp #$26
 beq dq1
dq1e: lda #K_ERASE
 jsr iskw
 bne dq1c
 lda #0
 jsr tpb
 lda #0
 jsr tpb
 inc ITC
 jmp dq1
dq1c: jsr operand
 bcs dq2
 lda TPN
 sta SDS
 jsr tpo
 inc ITC
 jsr pclau
 lda #0
 sta CLT
 jsr cpos
 beq dq3
 lda #1
 sta DFLG
 inc CLT
 inc ITC
dq3: lda CLF
 and #4
 beq dq3b
 lda #3
 jsr dqw
dq3b: lda CLF
 and #2
 beq dq3c
 lda #2
 jsr dqw
dq3c: lda CLF
 and #16
 beq dq3d
 lda #0
 jsr dqw
dq3d: lda CLF
 and #1
 beq dq4
 lda #4
 jsr dqw
 ; o operando (1 posicao no modelo) vai para depois dos itens especiais
dq4: lda CLT
 beq dq1
 ldx SDS
 lda TPV,x
 pha
 lda TPK,x
 pha
dq4b: lda TPV+1,x
 sta TPV,x
 lda TPK+1,x
 sta TPK,x
 inx
 inx
 cpx TPN
 dex
 bcc dq4b
 pla
 sta TPK,x
 pla
 sta TPV,x
 jmp dq1
dqw: jsr tpb
 lda #0
 jsr tpb
 inc ITC
 inc CLT
 rts
dq2: lda #K_UPON
 jsr iskw
 bne dq2b
 jsr next
 jsr next
dq2b: lda #K_WITH
 jsr iskw
 bne dq2c
 jsr next
dq2c: lda #K_NO
 jsr iskw
 bne dq2d
 lda #K_ADVANCING
 jsr expkw
 lda #1
 sta DFLG
 jsr next
dq2d: jsr unget
 lda ITC
 bne dq2e
 jmp opinv
dq2e: sta TPV
 lda DFLG
 jsr tpb
 lda #<R_r_disp
 ldx #>R_r_disp
 jmp tpemit
; posicao das clausulas -> modelo (palavra 1 + linha + coluna); Z=1 se nao houve posicao
; so LINE: coluna 1; so COLUMN: linha atual
cpos: lda CLL
 ora CLC
 beq cp9
 lda #1
 jsr tpb
 lda #0
 jsr tpb
 lda CLL
 ldx CLLI
 jsr cps1
 lda CLC
 bne cp2
 lda CLL
 beq cp2
 lda #1
cp2: ldx CLCI
 jsr cps1
 lda #1
cp9: rts
cps1: cmp #0
 beq cps2
 ; V2.5: LINE/COLUMN campo ($FF): tipo 2 com o operando X
 cmp #$FF
 bne cps3
 txa
 pha
 lda #2
 jsr tpb
 pla
 jmp tpx
cps3: pha
 lda #0
 jsr tpb
 pla
 jsr tpb
 lda #0
 jmp tpb
cps2: lda #1
 jsr tpb
 lda #0
 jsr tpb
 lda #0
 jmp tpb
; ---- clausulas depois do item: CLL/CLC (0 = nao dada), CLF: 1 BELL, 2 ERASE EOL, 4 BLANK LINE, 8 SECURE, 16 ERASE EOS
pclau: lda #0
 sta CLL
 sta CLC
 sta CLF
pc1: jsr next
 lda TT
 cmp #T_ID
 beq pcid
 cmp #T_KW
 beq pc2
pcx: jmp unget
pc2: lda TK
 cmp #K_WITH
 beq pc1
 cmp #K_AT
 beq pcat
 cmp #K_LINE
 beq pcln
 cmp #K_COL
 beq pccl
 cmp #K_BEEP
 beq pcbel
 cmp #K_BLANK
 beq pcbl
 cmp #K_ERASE
 beq pcer
 cmp #K_NO
 beq pcno
 ldx #0
pc3: lda acok,x
 beq pcx
 cmp TK
 beq pc4
 inx
 bne pc3
pc4: lda acob,x
 ora AOP
 sta AOP
 jmp pc1
pcno: lda #K_ADVANCING
 jsr expkw
 lda #1
 sta DFLG
 jmp pc1
pcbel: lda #1
pcf: ora CLF
 sta CLF
 jmp pc1
pcbl: jsr next
 lda #4
 bne pcf
pcer: jsr next
 lda #<seol
 ldx #>seol
 jsr tcmpi
 bne pcer2
 lda #2
 bne pcf
pcer2: lda #16
 bne pcf
pcln: jsr next
 jsr pcvar
 bcc pcl9
 jsr pnum
 lda X0
 sta CLL
 jmp pc1
pccl: jsr next
 jsr pcvar
 bcc pcc9
 jsr pnum
 lda X0
 sta CLC
 jmp pc1
pcc9: stx CLCI
 sta CLC
 jmp pc1
pcl9: stx CLLI
 sta CLL
 jmp pc1
; V2.5: LINE/COLUMN com campo: C=0, A=$FF, X = numero do operando
pcvar: lda TT
 cmp #T_ID
 bne pcv9
 jsr operand
 bcs pcv8
 ldx NOPS
 dex
 lda #$FF
 clc
 rts
pcv8: jmp pserr
pcv9: sec
 rts
CLLI: .byte 0
CLCI: .byte 0
 ; AT llcc
pcat: jsr next
 lda TT
 cmp #T_NUM
 bne pcbad
 ldx #0
 jsr numv16x
 bcs pcbad
 ldx #0
pa1: lda X0
 sec
 sbc #100
 tay
 lda X1
 sbc #0
 bcc pa2
 sta X1
 sty X0
 inx
 bne pa1
pa2: stx CLL
 lda X0
 sta CLC
 jmp pc1
pcbad: jmp pserr
 ; palavras que nao sao reservadas: tabela [tamanho][letras][acao]
pcid: ldx #0
pi1: lda ctab,x
 beq pcx
 stx CTI
 txa
 clc
 adc #<ctab
 pha
 lda #>ctab
 adc #0
 tax
 pla
 jsr tcmp
 php
 ldx CTI
 lda ctab,x
 sec
 adc CTI
 tax
 lda ctab,x
 plp
 beq pi2
 inx
 jmp pi1
pi2: cmp #1
 beq pccl
 cmp #2
 beq pcbel
 cmp #3
 bne pi3
 lda #8
 bne pcf
pi3: cmp #4
 bne pi4
 rts
pi4: cmp #5
 bne pi5
 jsr next
 lda #K_IS
 jsr iskw
 bne pi4b
 jsr next
pi4b: jmp pc1
pi5: jmp pc1
seol: .byte 3,69,79,76
ctab: .byte 6,67,79,76,85,77,78,1
 .byte 4,66,69,76,76,2
 .byte 6,83,69,67,85,82,69,3
 .byte 11,69,78,68,45,68,73,83,80,76,65,89,4
 .byte 10,69,78,68,45,65,67,67,69,80,84,4
 .byte 16,70,79,82,69,71,82,79,85,78,68,45,67,79,76,79,82,5
 .byte 16,66,65,67,75,71,82,79,85,78,68,45,67,79,76,79,82,5
 .byte 9,72,73,71,72,76,73,71,72,84,6
 .byte 8,76,79,87,76,73,71,72,84,6
 .byte 13,82,69,86,69,82,83,69,45,86,73,68,69,79,6
 .byte 9,85,78,68,69,82,76,73,78,69,6
 .byte 5,66,76,73,78,75,6
 ; V2.5: REVERSED e BLINKING (Micro Focus), aceitos
 .byte 8,82,69,86,69,82,83,69,68,6
 .byte 8,66,76,73,78,75,73,78,71,6
 .byte 0
CLL = MDI
CLC = MPG
CLF = MDL
SDS = MVN
CLT = MVY
CTI = MHI
