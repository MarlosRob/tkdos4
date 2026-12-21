; ================= Parte 3: PROCEDURE DIVISION, comandos, descritores, gravacao, erros
; ---- MOVE origem TO destino...
smove: jsr next
 jsr operand
 bcc sm1
 jmp opinv
sm1: lda #K_TO
 jsr expkw
sm2: jsr next
 lda TT
 cmp #T_ID
 bne sm3
 jsr operand
 jmp sm2
sm3: jsr unget
 lda NOPS
 cmp #2
 bcs sm4
 jmp opinv
sm4: jsr fixops
 ldx #1
sm5: stx OPI
 lda #$20
 jsr emit
 lda #<R_r_move
 ldx #>R_r_move
 jsr emitw
 ldx #0
 jsr opw
 ldx OPI
 jsr opw
 ldx OPI
 inx
 cpx NOPS
 bne sm5
 rts
; ================= operandos
; simbolo atual -> lista OPL (3 bytes: tipo 0 nome/1 literal/2 descritor pronto, lo, hi). C=1 se nao e operando
operand: lda TT
 cmp #T_ID
 bne op2
 jsr symfind
 bcc op1
 jmp opcd
op1: ldy #1
 lda (SP_),y
 cmp #88
 beq op1x
 cmp #$FC
 bcc op1b
op1x: jmp opinv
op1b: jsr qualif
 lda SP_
 sta W2
 lda SP_+1
 sta W2+1
 jsr gext
 bne op1s
 ; V1.4: nome(inicio:tamanho)
 jsr next
 lda TT
 cmp #T_LP
 bne op1u
 jmp refmod
op1s: sta SUBX
 jsr next
 lda TT
 cmp #T_LP
 beq opsub
op1u: jsr unget
op1c: lda #0
 ldx SP_
 ldy SP_+1
 jmp addop
op2: lda #K_LENGTH
 jsr iskw
 bne op2a
 jsr lenof
op2a: jsr litval
 bcc op3
 rts
op3: lda EVTY
 cmp #3
 bne op4
 lda #2
 ldx EVDL
 ldy EVDH
 jmp addop
op4: jsr mklrec
 lda #1
 ldx W
 ldy W+1
 jmp addop
; V1.8: FUNCTION CURRENT-DATE [(inicio:tamanho)]: campo de 21 bytes AAAAMMDDHHMMSSCC00000,
; preenchido antes do comando por JSR r_date (codigo 3 nos 8 primeiros, 2 nos 8 seguintes)
CDS: .byte 0
CDN: .byte 0
CDL: .byte 0
pcd: .byte 12,$43,$55,$52,$52,$45,$4E,$54,$0D,$44,$41,$54,$45
opcd: jsr isfn
 bcs ocd9
 lda #<pcd
 ldx #>pcd
 jsr peekw
 bcc ocd0
ocd9: jmp opfn
ocde: jmp opinv
ocd0: jsr next
 lda #4
 jsr usem
 lda #1
 sta CDS
 lda #21
 sta CDN
 jsr next
 lda TT
 cmp #T_LP
 bne ocdu
 jsr cdnum
 sta CDS
 jsr next
 lda TT
 cmp #T_OTH
 bne ocde
 jsr cdnum
 sta CDN
 jsr next
 lda TT
 cmp #T_RP
 bne ocde
 lda CDS
 beq ocde
 clc
 adc CDN
 cmp #23
 bcs ocde
 bcc ocd1
ocdu: jsr unget
ocd1: lda #0
 sta BLKO
 jsr openblk
 lda OP
 sta FNBL
 lda OP+1
 sta FNBH
 ldx #21
ocd2: lda #$30
 jsr emit
 dex
 bne ocd2
 lda OP
 sta FNDL
 lda OP+1
 sta FNDH
 ldx CDS
 dex
 txa
 ldy CDN
 jsr cdesc
 lda OP
 pha
 lda OP+1
 pha
 lda #0
 ldy #8
 jsr cdesc
 lda OP
 pha
 lda OP+1
 pha
 lda #8
 ldy #8
 jsr cdesc
 jsr rfclo
 lda #2
 sta CDN
ocd3: pla
 sta X1
 pla
 sta X0
 lda #$20
 jsr emit
 lda #<R_r_date
 ldx #>R_r_date
 jsr emitw
 lda X0
 ldx X1
 jsr emitw
 lda CDN
 jsr emit
 inc CDN
 lda CDN
 cmp #4
 bne ocd3
 lda #2
 ldx FNDL
 ldy FNDH
 jmp addop
; descritor alfanumerico: FNB + A, tamanho Y
cdesc: sty CDL
 clc
 adc FNBL
 pha
 lda FNBH
 adc #0
 tax
 pla
 jsr emitw
 lda CDL
 ldx #0
 jsr emitw
 lda #C_ALN
 jsr emit
 lda #0
 jsr emit
 lda #0
 tax
 jmp emitw
cdnum: jsr next
 lda TT
 cmp #T_NUM
 bne ocde
 jsr numv16
 bcs ocde
 lda X1
 bne ocde
 lda X0
 rts
; registro do literal atual em LSTASH -> W
mklrec: lda LSTL
 sta W
 lda LSTH
 sta W+1
 lda EVTY
 ldx #C_ALN
 cmp #1
 beq op5
 ldx #C_FIG
 cmp #4
 beq op5
 lda #C_NUM
 ora EVNEG
 tax
op5: txa
 ldy #0
 sta (W),y
 iny
 lda #0
 cpx #C_FIG
 beq op5b
 txa
 and #7
 cmp #C_NUM
 bne op5b
 lda EVSCL
op5b: sta (W),y
 iny
 lda EVLEN
 sta (W),y
 ldx #0
op6: cpx EVLEN
 beq op7
 iny
 lda EVBUF,x
 sta (W),y
 inx
 jmp op6
op7: iny
 tya
 clc
 adc LSTL
 sta LSTL
 bcc op8
 inc LSTH
op8: lda LSTH
 cmp #>LVST
 bcc op9
 lda #<mgrd
 ldx #>mgrd
 jmp cerrn
op9: rts
addop: sta X0
 lda NOPS
 cmp #40
 bcc ad1
 jmp opinv
ad1: asl a
 adc NOPS
 stx X1
 tax
 lda X0
 sta OPL,x
 lda X1
 sta OPL+1,x
 tya
 sta OPL+2,x
 inc NOPS
 clc
 rts
opinv: lda #<mops
 ldx #>mops
 jmp cerr
; emite o ponteiro do descritor do operando X
opw: txa
 asl a
 sta X0
 txa
 clc
 adc X0
 tax
 lda OPL+1,x
 pha
 lda OPL+2,x
 tax
 pla
 jmp emitw
; cria (no fluxo de codigo, com JMP por cima) os descritores que faltam
fixops: lda #0
 sta BLKO
 sta OPI
fx1: lda OPI
 cmp NOPS
 bne fx2
 lda BLKO
 beq fx0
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
 jmp emsubs
fx0: rts
fx2: asl a
 adc OPI
 tax
 lda OPL,x
 cmp #2
 beq fxn
 lda OPL+1,x
 sta W2
 lda OPL+2,x
 sta W2+1
 lda OPL,x
 cmp #3
 bne fxs0
 jmp fxsub
fxs0: cmp #1
 beq fxlit
 ; nome: descritor ja criado?
 ldy #8
 lda (W2),y
 iny
 ora (W2),y
 beq fxs1
 lda (W2),y
 sta OPL+2,x
 dey
 lda (W2),y
 sta OPL+1,x
 jmp fxk
fxs1: stx X3
 jsr emdesc
 ldy #8
 sta (W2),y
 pha
 txa
 iny
 sta (W2),y
 ldx X3
 sta OPL+2,x
 pla
 sta OPL+1,x
 jmp fxk
; emite o descritor da entrada W2 (no bloco de dados) -> A/X = endereco
emdesc: jsr openblk
 lda OP
 pha
 lda OP+1
 pha
 ldy #4
 jsr em2
 ldy #6
 jsr em2
 ldy #2
 jsr em2
 ; item editado: aux aponta a mascara, emitida logo depois do descritor
 ldy #2
 lda (W2),y
 and #7
 cmp #C_NED
 beq fxm
 cmp #C_AED
 beq fxm
 ldy #10
 jsr em2
 jmp fxs2
fxm: lda OP
 clc
 adc #2
 pha
 lda OP+1
 adc #0
 tax
 pla
 jsr emitw
 ldy #12
 lda (W2),y
 jsr dfix
 clc
 adc #13
 sta X4
 ldy #6
 lda (W2),y
 sta X2
 inc X2
fxm1: ldy X4
 lda (W2),y
 jsr emit
 inc X4
 dec X2
 bne fxm1
fxs2: pla
 tax
 pla
 rts
fxlit: stx X3
 jsr emlit
 pha
 txa
 ldx X3
 sta OPL+2,x
 pla
 sta OPL+1,x
 jmp fxk
; emite o descritor do literal W2 -> A/X = endereco
emlit: jsr openblk
 lda OP
 pha
 lda OP+1
 pha
 lda OP
 clc
 adc #8
 pha
 lda OP+1
 adc #0
 tax
 pla
 jsr emitw
 ldy #2
 lda (W2),y
 sta X4
 jsr emit
 lda #0
 jsr emit
 ldy #0
 lda (W2),y
 jsr emit
 ldy #1
 lda (W2),y
 jsr emit
 lda #0
 jsr emit
 lda #0
 jsr emit
 ldx #0
fxl1: cpx X4
 beq fxl2
 txa
 clc
 adc #3
 tay
 lda (W2),y
 jsr emit
 inx
 jmp fxl1
fxl2: pla
 tax
 pla
 rts
fxk: lda #2
 sta OPL,x
fxn: inc OPI
 jmp fx1
; emite 2 bytes da entrada W2 a partir de Y
em2: lda (W2),y
 sty X5
 jsr emit
 ldy X5
 iny
 lda (W2),y
 jmp emit
openblk: lda BLKO
 bne ob1
 lda #1
 sta BLKO
 lda #$4C
 jsr emit
 lda OP
 sta BLKL
 lda OP+1
 sta BLKH
 lda #0
 jsr emit
 lda #0
 jsr emit
ob1: rts
; ================= grava NOME.COM
finish: lda #K_PROGRAM
 jsr bkcall
 jsr modld
 lda SUBAL
 beq fin0
 lda #<msuba
 ldx #>msuba
 jsr pstr
 jsr fi1n
 lda #<msubb
 ldx #>msubb
 jsr pstr
 jsr pcr
 jmp fin0
SUBAL: .byte 0
msuba: .asc "SUBPROGRAMA SEM ERROS: "
 .byte 0
msubb: .asc " (PARA CALL DO DISCO)"
 .byte 0
fin0:
 jsr cpnome
 pha
 lda #<S_fdel
 sta T_gov
 lda #>S_fdel
 sta T_gov+1
 pla
 jsr T_go
 jsr cpnome
 lda #2
 sta S_FTYPE
 lda #0
 sta S_FLD0
 lda #$90
 sta S_FLD1
 sta S_ESH
 lda OP
 sta S_FLN0
 lda OP+1
 sec
 sbc #$90
 sta S_FLN1
 jsr T_fcreate
 beq fi1
 cmp #$77
 bne fi0
 lda #0
 sta LINENO
 sta LINENO+1
 lda #<mcheio
 ldx #>mcheio
 jmp cerrn
; erro ao gravar: mostra entre parenteses o codigo do DOS e o estado da ultima gravacao
; (codigo, trilha, setor, cabecalhos, contador alto e baixo de nibbles, drive), em hexadecimal
fi0: ldy #0
 jsr fhx
 lda $0302
 jsr fhx
 lda $0303
 jsr fhx
 lda $0308
 jsr fhx
 lda $0310
 jsr fhx
 lda $030F
 jsr fhx
 lda $035C
 jsr fhx
 dey
 sty TL
 lda #1
 sta ERRTK
 lda #<mgrav
 ldx #>mgrav
 jmp ce0
fhx: pha
 lsr a
 lsr a
 lsr a
 lsr a
 jsr fhn
 pla
 and #$0F
 jsr fhn
 lda #$20
 sta TB,y
 iny
 rts
fhn: ora #$30
 cmp #$3A
 bcc fhn1
 adc #6
fhn1: sta TB,y
 iny
 rts
fi1: lda #<mok
 ldx #>mok
 jsr pstr
 jsr fi1n
 lda OP
 sta X0
 lda OP+1
 sec
 sbc #$90
 sta X1
 jsr pdec
 lda #<mbytes
 ldx #>mbytes
 jsr pstr
 lda LINENO
 sta X0
 lda LINENO+1
 sta X1
 jsr pdec
 lda #<mlin
 ldx #>mlin
 jsr pstr
 jmp pcr
fi1n: ldy #0
fi2: lda BASEN,y
 cmp #$A0
 beq fi3
 jsr T_cout
 iny
 cpy #20
 bne fi2
fi3: jmp pcr
cpnome: ldy #19
cn1: lda BASEN,y
 sta S_FNAME,y
 dey
 bpl cn1
 rts

; ================= indices (marco 3)
; operando com indices: nome ( i [+/- n] ... ) -> registro em LSTASH:
; [entrada lo,hi][descritor dinamico lo,hi][n] e por indice [tipo 0 nome/1 literal/2 descritor][lo][hi][desloc lo][hi]
opsub: lda SP_
 sta SUBE
 lda SP_+1
 sta SUBE+1
 lda #0
 sta SUBN
osb1: jsr next
 lda TT
 cmp #T_RP
 beq osb9
 lda SUBN
 cmp #3
 bcs osber
 asl a
 asl a
 adc SUBN
 sta SUBK
 tax
 lda #0
 sta SUBT+3,x
 sta SUBT+4,x
 lda TT
 cmp #T_ID
 bne osb3
 jsr symfind
 bcs osnd
 ldy #1
 lda (SP_),y
 cmp #50
 bcc osb2
 cmp #77
 bne osber
osb2: ldx SUBK
 lda #0
 sta SUBT,x
 lda SP_
 sta SUBT+1,x
 lda SP_+1
 sta SUBT+2,x
 ; deslocamento: + n / - n
 jsr next
 lda TT
 cmp #T_PLUS
 beq osb4
 cmp #T_MIN
 beq osb4
 cmp #T_NUM
 bne osb2u
 lda TB
 cmp #$2B
 beq osb5
 cmp #$2D
 beq osb5
osb2u: jsr unget
 jmp osb8
osb4: pha
 jsr next
 pla
 ldx TT
 cpx #T_NUM
 bne osber
 ldx #0
 cmp #T_MIN
 bne osb6
 jmp osb7
osb5: ldx #1
 cmp #$2D
 bne osb6
osb7: jsr numv16x
 bcs osber
 lda #0
 sec
 sbc X0
 sta X0
 lda #0
 sbc X1
 sta X1
 jmp osb6b
osb6: jsr numv16x
 bcs osber
osb6b: ldx SUBK
 lda X0
 sta SUBT+3,x
 lda X1
 sta SUBT+4,x
 jmp osb8
osb3: cmp #T_NUM
 bne osber
 jsr litval
 bcs osber
 jsr mklrec
 ldx SUBK
 lda #1
 sta SUBT,x
 lda W
 sta SUBT+1,x
 lda W+1
 sta SUBT+2,x
osb8: inc SUBN
 jmp osb1
osb9: lda SUBN
 cmp SUBX
 bne osbq
 ; copia o registro para LSTASH
 lda LSTL
 sta W
 lda LSTH
 sta W+1
 ldy #0
 lda SUBE
 sta (W),y
 iny
 lda SUBE+1
 sta (W),y
 iny
 lda #0
 sta (W),y
 iny
 sta (W),y
 iny
 lda SUBN
 sta (W),y
 asl a
 asl a
 adc SUBN
 sta SUBK
 ldx #0
osb10: cpx SUBK
 beq osb11
 iny
 lda SUBT,x
 sta (W),y
 inx
 jmp osb10
osb11: iny
 tya
 clc
 adc LSTL
 sta LSTL
 bcc osb12
 inc LSTH
osb12: lda LSTH
 cmp #>LVST
 bcs osgrd
 lda W
 sta RFW0
 lda W+1
 sta RFW1
 lda #K_SYNCHRONIZED
 sta TK
 jsr bkfind
 jsr bkst2
 lda #3
 ldx RFW0
 ldy RFW1
 jmp addop
osgrd: lda #<mgrd
 ldx #>mgrd
 jmp cerrn
osnd: lda #<mndef
 ldx #>mndef
 jmp cerr
osber: lda #<msub
 ldx #>msub
 jmp cerr
osbq: lda #<msubq
 ldx #>msubq
 jmp cerr
; qualificacao: nome OF|IN nome [OF|IN nome...]
qualif: ldx TL
 stx QSV
qs0: lda TB-1,x
 sta QSV,x
 dex
 bne qs0
 jsr next
 lda #K_OF
 jsr iskw
 beq ql1
 lda #K_IN
 jsr iskw
 beq ql1
 jmp unget
ql1: lda SP_
 sta SUBE
 lda SP_+1
 sta SUBE+1
 jsr next
 lda TT
 cmp #T_ID
 bne qler
 jsr symfind
 bcs qlnd
 lda SP_
 sta QL
 lda SP_+1
 sta QH
ql2: jsr next
 lda #K_OF
 jsr iskw
 beq ql2b
 lda #K_IN
 jsr iskw
 bne ql2c
ql2b: jsr next
 lda TT
 cmp #T_ID
 beq ql2
 jmp qler
ql2c: ldx #0
qls1: lda TB,x
 sta QTB+1,x
 inx
 cpx TL
 bcc qls1
 lda TL
 sta QTB
 ; nome do candidato de volta em TB (guardado em QSV) e sua chave
 ldx QSV
 stx TL
qr0: lda QSV,x
 sta TB-1,x
 dex
 bne qr0
 jsr hkey
ql4: lda SUBE
 sta SP_
 lda SUBE+1
 sta SP_+1
ql5: ; o qualificador e ascendente de SP_?
 lda SP_
 sta W2
 lda SP_+1
 sta W2+1
ql6: ldy #1
 lda (W2),y
 cmp #50
 bcc ql6b
 cmp #77
 bne ql8
ql6b: jsr gext
 asl a
 asl a
 sta X0
 tya
 sec
 sbc X0
 tay
 dey
 lda (W2),y
 tax
 dey
 lda (W2),y
 sta W2
 stx W2+1
 cpx #0
 beq ql8
 cmp QL
 bne ql6
 cpx QH
 bne ql6
 ; devolve o simbolo seguinte (guardado) e o entrega de novo
 ldx #0
qlr1: cpx QTB
 bcs qlr2
 lda QTB+1,x
 sta TB,x
 inx
 jmp qlr1
qlr2: lda QTB
 sta TL
 jsr unget
 clc
 rts
ql8: jsr sfnx
 bcc ql5
qlnd: lda #<mndef
 ldx #>mndef
 jmp cerr
qler: lda #<mqual
 ldx #>mqual
 jmp cerr
; descritores dos indices e o descritor dinamico; X = posicao em OPL
fxsub: stx X3
 lda W2
 sta SUBR
 lda W2+1
 sta SUBR+1
 ldy #4
 lda (W2),y
 sta SUBN
 lda #0
 sta SUBK
fsb1: lda SUBK
 cmp SUBN
 beq fsb5
 asl a
 asl a
 adc SUBK
 adc #5
 sta SUBX
 jsr ldrec
 ldy SUBX
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 iny
 lda (W2),y
 sta W2+1
 stx W2
 pla
 bne fsb2
 jsr mkdesc
 jmp fsb3
fsb2: jsr emlit
fsb3: pha
 txa
 pha
 jsr ldrec
 ldy SUBX
 lda #2
 sta (W2),y
 iny
 iny
 pla
 sta (W2),y
 dey
 pla
 sta (W2),y
 inc SUBK
 jmp fsb1
fsb5: jsr ldrec
 ldy #0
 lda (W2),y
 tax
 iny
 lda (W2),y
 stx W2
 sta W2+1
fsb5e: jsr emdesc
 sta X0
 stx X1
 jsr ldrec
 ldy #2
 lda X0
 sta (W2),y
 iny
 lda X1
 sta (W2),y
 ldx PSUBN
 cpx #6
 bcs fsber
 txa
 asl a
 tax
 lda SUBR
 sta PSUB,x
 lda SUBR+1
 sta PSUB+1,x
 inc PSUBN
 ldx X3
 lda X0
 sta OPL+1,x
 lda X1
 sta OPL+2,x
 jmp fxk
fsber: jmp opinv
ldrec: lda SUBR
 sta W2
 lda SUBR+1
 sta W2+1
 rts
; descritor da entrada W2 (cria no bloco se ainda nao existe) -> A/X
mkdesc: ldy #8
 lda (W2),y
 iny
 ora (W2),y
 beq mkd1
 lda (W2),y
 tax
 dey
 lda (W2),y
 rts
mkd1: jsr emdesc
 ldy #8
 sta (W2),y
 pha
 txa
 iny
 sta (W2),y
 tax
 pla
 rts
; JSR r_sub / .word din / .word base / .byte n / por indice: .word desc, desloc, passo, qtd
emsubs: lda #0
 sta SUBK
ems1: lda SUBK
 cmp PSUBN
 bne ems2
 lda #0
 sta PSUBN
 rts
ems2: asl a
 tax
 lda PSUB,x
 sta SUBR
 lda PSUB+1,x
 sta SUBR+1
 lda #$20
 jsr emit
 lda #<R_r_sub
 ldx #>R_r_sub
 jsr emitw
 jsr ldrec
 ldy #2
 jsr em2
 ldy #0
 lda (W2),y
 sta SUBE
 iny
 lda (W2),y
 sta SUBE+1
 jsr ldent
 ldy #4
 jsr em2
 jsr ldrec
 ldy #4
 lda (W2),y
 sta SUBN
 jsr emit
 jsr ldent
 jsr gext
 asl a
 asl a
 sta X0
 tya
 sec
 sbc X0
 sta SUBX
 ldx #0
ems3: stx X2
 cpx SUBN
 beq ems4
 txa
 asl a
 asl a
 adc X2
 adc #6
 sta X3
 tay
 jsr ldrec
 jsr em2
 lda X3
 clc
 adc #2
 tay
 jsr em2
 jsr ldent
 ldy SUBX
 lda (W2),y
 pha
 iny
 lda (W2),y
 sta W2+1
 pla
 sta W2
 ldy #6
 jsr em2
 jsr ldent
 ldy SUBX
 iny
 iny
 jsr em2
 lda SUBX
 clc
 adc #4
 sta SUBX
 ldx X2
 inx
 jmp ems3
ems4: inc SUBK
 jmp ems1
ldent: lda SUBE
 sta W2
 lda SUBE+1
 sta W2+1
 rts

