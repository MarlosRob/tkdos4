; ================= V2.3: banco 6 (FUNCTION em operando), chamado pela cb7 com bkcall K_PROMPT
; entrada: FNA = 0 (simbolo atual e a palavra FUNCTION) ou codigo da funcao (6 a 10) ja lido
; saida: FNRC = 0 literal pronto (op4), 1 LENGTH de nome (lo1 + op2a), 2 descritor FNDL/FNDH (addop)
bfn: lda FNA
 bne bfn2
 jsr next
 jsr fnname
 cmp #11
 bcs bfnx
 cmp #6
 bcs bfn2
; V2.3: funcao de conta como operando (MOVE FUNCTION NUMVAL(x) TO y): conta num campo de trabalho
bfnx: sta FNC
 lda #16
 jsr usem
 lda NOPS
 sta FNE
 jsr next
 lda TT
 cmp #T_LP
 beq fx1
 jsr unget
 jmp fx5
fx1: lda FNC
 cmp #3
 bne fx2
 lda #13
 sta FNC
fx2: jsr next
 lda TT
 cmp #T_RP
 beq fx5
 jsr operand
 bcc fx2
 jmp fnerr
fx5: jsr fixops
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta FNSL
 lda OP+1
 sta FNSH
 ldx #27
fx6: lda #$30
 jsr emit
 dex
 bne fx6
 lda OP
 sta FNDL
 lda OP+1
 sta FNDH
 lda FNSL
 ldx FNSH
 jsr emitw
 lda #27
 ldx #0
 jsr emitw
 lda #C_NUM+$40
 jsr emit
 lda #9
 jsr emit
 lda #0
 tax
 jsr emitw
 jsr rfclo
 lda #$20
 jsr emit
 lda #<R_r_calc
 ldx #>R_r_calc
 jsr emitw
 ldx FNE
fx7: cpx NOPS
 beq fx9
 stx FNCL
 lda FNC
 cmp #4
 beq fx8
 cmp #12
 beq fx8
 lda #1
 jsr emit
 jmp fx8b
fx8: lda #11
 jsr emit
 lda FNC
 jsr emit
fx8b: ldx FNCL
 jsr opw
 ldx FNCL
 inx
 jmp fx7
fx9: lda FNC
 cmp #4
 beq fx10
 cmp #12
 beq fx10
 lda #11
 jsr emit
 lda FNC
 jsr emit
fx10: lda #8
 jsr emit
 lda FNDL
 ldx FNDH
 jsr emitw
 lda #0
 jsr emit
 lda #0
 jsr emit
 lda FNE
 sta NOPS
 lda #2
 sta FNRC
 rts
bfn2: cmp #7
 bne fnrev
 ; FUNCTION LENGTH(nome): igual a LENGTH OF nome
 jsr fnlp
 jsr next
 ; V2.3: LENGTH(FUNCTION ...) = tamanho do resultado em tempo de execucao (bytes +2/+3 do descritor)
 jsr isfn
 bcs fln0
 lda NOPS
 sta FNE
 jsr operand
 bcs fnerr2
 lda FNE
 sta NOPS
 asl a
 adc FNE
 tax
 lda OPL,x
 cmp #2
 bne fnerr2
 lda OPL+1,x
 clc
 adc #2
 sta FNCL
 lda OPL+2,x
 adc #0
 sta FNCH
 jsr fnrq
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta FNDL
 lda OP+1
 sta FNDH
 lda FNCL
 ldx FNCH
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
 jsr rfclo
 lda #2
 sta FNRC
 rts
fln0: lda TT
 cmp #T_ID
 bne fnerr2
 jsr symfind
 bcs fnerr2
 lda SP_
 pha
 lda SP_+1
 pha
 ; V2.3: LENGTH(nome(indice)) = tamanho de um elemento: pula o indice
 jsr next
 lda TT
 cmp #T_LP
 bne fln2
 ldx #1
fln1: txa
 pha
 jsr next
 pla
 tax
 lda TT
 cmp #T_LP
 bne fln3
 inx
fln3: cmp #T_RP
 bne fln1
 dex
 bne fln1
 beq fln4
fln2: jsr unget
fln4: jsr fnrq
 pla
 sta SP_+1
 pla
 sta SP_
 lda #1
 sta FNRC
 rts
fnerr2: jmp fnerr
; FUNCTION REVERSE(nome): copia invertida num campo de trabalho (ate 255 bytes, sem OCCURS)
fnrev: sta FNC
 jsr fnlp
 jsr next
 lda TT
 cmp #T_STR
 bne frid
 ; V1.8: TRIM("literal" [LEADING|TRAILING]) feito na compilacao
 jsr litval
 lda FNC
 cmp #10
 beq flt0
 ; V2.3: UPPER-CASE, LOWER-CASE e REVERSE de literal feitos na compilacao
 jsr fnrq
 ldx EVLEN
 beq flz
 lda FNC
 cmp #6
 beq flrv
flc: lda EVBUF-1,x
 ldy FNC
 cpy #8
 bne fll
 cmp #$61
 bcc fln
 cmp #$7B
 bcs fln
 and #$DF
 bne fln
fll: cmp #$41
 bcc fln
 cmp #$5B
 bcs fln
 ora #$20
fln: sta EVBUF-1,x
 dex
 bne flc
flz: jmp ftl9
flrv: ldy #0
fr1: dex
 txa
 sty FNE
 cmp FNE
 bcc flz
 beq flz
 lda EVBUF,x
 pha
 lda EVBUF,y
 sta EVBUF,x
 pla
 sta EVBUF,y
 iny
 bne fr1
flt0: jsr fnmd
 jsr fnrq
 lda FNMD
 cmp #1
 beq ftl0
ftt: ldx EVLEN
 cpx #2
 bcc ftl0
 lda EVBUF-1,x
 cmp #$20
 bne ftl0
 dec EVLEN
 bne ftt
ftl0: lda FNMD
 cmp #2
 beq ftl9
fls: lda EVLEN
 cmp #2
 bcc ftl9
 lda EVBUF
 cmp #$20
 bne ftl9
 ldx #0
fls1: lda EVBUF+1,x
 sta EVBUF,x
 inx
 cpx EVLEN
 bne fls1
 dec EVLEN
 bne fls
ftl9: lda #0
 sta FNRC
 rts
; V2.3: argumento geral (nome com indice, pedaco, OF, ou outra FUNCTION): copiado antes para um campo de trabalho
frid: lda FNC
 pha
 lda NOPS
 pha
 jsr operand
 bcc fg1
 jmp fnerr
fg1: pla
 sta FNE
 pla
 sta FNC
 ; tamanho do argumento: entrada FNE da lista OPL (tipo, lo, hi)
 lda FNE
 asl a
 adc FNE
 tax
 lda OPL+1,x
 sta W
 lda OPL+2,x
 sta W+1
 lda OPL,x
 beq fgn
 cmp #3
 beq fg3s
 cmp #2
 bne fgerr
 ldy #3
 lda (W),y
 bne fgerr
 dey
 lda (W),y
 bne fgl
 beq fgerr
 ; nome com indice: registro comeca com o ponteiro do simbolo base
fg3s: ldy #0
 lda (W),y
 pha
 iny
 lda (W),y
 sta W+1
 pla
 sta W
fgn: ldy #7
 lda (W),y
 bne fgerr
 dey
 lda (W),y
fgl: sta FNLN
 tax
 bne fg2
fgerr: jmp fnerr
fg2: lda #0
 sta FNMD
 lda FNC
 cmp #10
 bne fg3
 jsr fnmd
fg3: jsr fnrq
 jsr fixops
 lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta FNSL
 lda OP+1
 sta FNSH
 ldx FNLN
fg4: lda #$20
 jsr emit
 dex
 bne fg4
 lda OP
 sta FNBL
 lda OP+1
 sta FNBH
 ldx FNLN
fg5: lda #$20
 jsr emit
 dex
 bne fg5
 ; descritor da copia
 lda OP
 sta FNCL
 lda OP+1
 sta FNCH
 lda FNSL
 ldx FNSH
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
fgd:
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
 lda #$20
 jsr emit
 lda #<R_r_move
 ldx #>R_r_move
 jsr emitw
 ldx FNE
 jsr opw
 lda FNCL
 ldx FNCH
 jsr emitw
 lda FNE
 sta NOPS
 lda FNC
 cmp #6
 beq frv
 jsr fntx
 jmp frv9
frv: ; LDX #0 / LDY #n-1 / LDA orig,Y / STA trab,X / INX / DEY / CPX #n / BNE -12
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
frv9: lda #2
 sta FNRC
 rts
fnmd: lda #0
 sta FNMD
 jsr next
 inc FNMD
 lda #K_LEADING
 jsr iskw
 beq frq0
 inc FNMD
 lda #K_TRAILING
 jsr iskw
 beq frq0
 lda #0
 sta FNMD
 jsr unget
frq0: lda #$22
 ldx FNMD
 beq frq1
 lda #$18
frq1: sta FNOF
 rts
; V1.6: UPPER-CASE, LOWER-CASE, TRIM [LEADING|TRAILING]: codigo em linha a partir de modelos
; ($FF k: 1 S-1, 2 B-1, 3 D+2, 4 n, 5 S, 6 B, 7 n-1, 8 desvio do TRIM; $FF 0 = fim)
FNC: .byte 0
FNMD: .byte 0
FNOF: .byte 0
tup: .byte $A0,$FF,4,$B9,$FF,1,$C9,$61,$90,6,$C9,$7B,$B0,2,$29,$DF,$99,$FF,2,$88,$D0,$ED,$FF,0
tlo: .byte $A0,$FF,4,$B9,$FF,1,$C9,$41,$90,6,$C9,$5B,$B0,2,$09,$20,$99,$FF,2,$88,$D0,$ED,$FF,0
ttA: .byte $A2,0,$BD,$FF,5,$C9,$20,$D0,$11,$E8,$E0,$FF,4,$D0,$F4
 .byte $A9,1,$8D,$FF,3,$A9,$20,$8D,$FF,6,$D0,$FF,8,$FF,0
ttX: .byte $A2,0,$FF,0
ttY: .byte $A0,$FF,7,$FF,0
ttL: .byte $A0,$FF,7,$B9,$FF,5,$C9,$20,$D0,3,$88,$D0,$F6,$FF,0
ttC: .byte $C8,$8C,$FF,3,$A0,0,$BD,$FF,5,$99,$FF,6,$E8,$C8,$EC,$FF,3,$D0,$F3,$8C,$FF,3,$FF,0
fntx: lda FNC
 cmp #8
 bne ftx1
 lda #<tup
 ldx #>tup
 jmp fntp
ftx1: cmp #9
 bne ftx2
 lda #<tlo
 ldx #>tlo
 jmp fntp
ftx2: lda FNMD
 cmp #2
 beq ftx3
 lda #<ttA
 ldx #>ttA
 jsr fntp
 lda FNMD
 beq ftx4
 lda #<ttY
 ldx #>ttY
 jsr fntp
 jmp ftx5
ftx3: lda #<ttX
 ldx #>ttX
 jsr fntp
ftx4: lda #<ttL
 ldx #>ttL
 jsr fntp
ftx5: lda #<ttC
 ldx #>ttC
fntp: sta ftl+1
 stx ftl+2
ft1: jsr ftg
 cmp #$FF
 bne ftem
 jsr ftg
 bne fs0
 rts
fs0: cmp #4
 bne fs1
 lda FNLN
 jmp ftem
fs1: cmp #8
 bne fs1b
 lda FNOF
 jmp ftem
fs1b: cmp #7
 bne fs2
 ldx FNLN
 dex
 txa
 jmp ftem
fs2: cmp #3
 bne fs3
 lda FNDL
 clc
 adc #2
 pha
 lda FNDH
 adc #0
 tax
 pla
 jmp ftw
fs3: tay
 and #3
 cmp #1
 bne fs4
 lda FNSL
 ldx FNSH
 jmp fs5
fs4: lda FNBL
 ldx FNBH
fs5: cpy #4
 bcs ftw
 sec
 sbc #1
 bcs ftw
 dex
ftw: jsr emitw
 jmp ft1
ftem: jsr emit
 jmp ft1
ftg:
ftl: lda $FFFF
 inc ftl+1
 bne ftg9
 inc ftl+2
ftg9: ora #0
 rts
FNE: .byte 0
FNCL: .byte 0
FNCH: .byte 0
