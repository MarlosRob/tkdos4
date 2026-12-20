; ================= V1.6: banco 2: SEARCH, INSPECT, STRING, UNSTRING
; ================= V1.4: SEARCH [ALL] tabela [AT END comandos] WHEN condicao comandos ... [END-SEARCH]
; o indice e o primeiro INDEXED BY da tabela; SEARCH ALL procura em sequencia a partir de 1
SRAL: .byte 0
SRIL: .byte 0
SRIH: .byte 0
SRQL: .byte 0
SRQH: .byte 0
SRVF: .byte 0
SRVL: .byte 0
SRVH: .byte 0
SRJL: .byte 0
SRJH: .byte 0
msrc: .asc "SEARCH PEDE TABELA COM OCCURS E INDEXED BY"
 .byte 0
zqer: lda #<msrc
 ldx #>msrc
 jmp cerr
ssrch: lda #0
 sta SRVF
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
 ; V1.7: VARYING item: sub-rotina "item = item + 1" chamada a cada passo do indice
 ; operando 0 = literal 1 (antes do item, que espia o simbolo seguinte), operando 1 = item
 jsr resetops
 lda #T_NUM
 sta TT
 lda #$31
 sta TB
 lda #1
 sta TL
 jsr operand
 jsr next
 jsr operand
 bcc zqv1
 jmp opinv
zqv1:
 lda #0
 tax
 jsr ejch
 sta SRJL
 stx SRJH
 lda OP
 sta SRVL
 lda OP+1
 sta SRVH
 lda #1
 sta SRVF
 sta NSRC
 lda #0
 sta SEFL
 sta TFLG
 sta TFLG+1
 jsr bcbeg
 ldx #1
 jsr bcpush
 ldx #0
 jsr bcpush
 lda #2
 jsr emit
 ldx #1
 jsr bcst
 lda #0
 jsr emit
 lda #$60
 jsr emit
 lda SRJL
 ldx SRJH
 jsr patch
 jsr next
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
 lda SRVF
 beq zqe1
 lda #$20
 jsr emit
 lda SRVL
 ldx SRVH
 jsr emitw
zqe1:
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

; ---- INSPECT id [TALLYING ...] [REPLACING ...]
; bloco: .word sujeito / clausulas [tipo][contador][padrao][por][ba][inicial] / 0
; tipos 1-3 TALLYING CHARACTERS/ALL/LEADING, 4-7 REPLACING CHARACTERS/ALL/LEADING/FIRST
sinsp: jsr tpres
 lda #0
 sta ICLN
 jsr topnd
 jsr next
 lda #K_TALLYING
 jsr iskw
 bne ksi20
 jsr next
 jsr operand
 bcc ksi1
 jmp opinv
ksi1: jsr tpcnt
ksi2: jsr next
ksi3: lda #K_CHARACTERS
 jsr iskw
 bne ksi4
 lda #1
 sta CKND
 lda #$FF
 sta PATI
 jsr baopt
 jsr iemc
 jmp ksi10
ksi4: lda #K_ALL
 jsr iskw
 bne ksi5
 lda #2
 bne ksi6
ksi5: lda #K_LEADING
 jsr iskw
 beq ksi5b
 jmp opinv
ksi5b: lda #3
ksi6: sta CKND
 jsr next
 jsr operand
 bcc ksi7
 jmp opinv
ksi7: jsr tpat
 jsr baopt
 jsr iemc
ksi10: jsr next
 lda #K_REPLACING
 jsr iskw
 beq ksi21
 lda TT
 cmp #T_KW
 bne ksi11
 lda #K_CHARACTERS
 jsr iskw
 beq ksi3
 lda #K_ALL
 jsr iskw
 beq ksi3
 lda #K_LEADING
 jsr iskw
 beq ksi3
ksi11: jsr operand
 bcs ksi19
 ; operando: novo contador (se vem FOR) ou outro padrao do mesmo tipo
 jsr next
 lda #K_FOR
 jsr iskw
 bne ksi12
 lda NOPS
 sec
 sbc #1
 sta CNTI
 jmp ksi2
ksi12: jsr unget
 lda CKND
 cmp #1
 bne ksi7
 jmp opinv
ksi19: jmp siend
; tem de ser REPLACING
ksi20: lda TT
 cmp #T_ID
 bne ksi20r
 lda TL
 cmp #10
 bne ksi20r
 ldx #9
kcv0: lda TB,x
 cmp mcnv,x
 bne ksi20r
 dex
 bpl kcv0
 jmp sconv
ksi20r: lda #K_REPLACING
 jsr iskw
 beq ksi21
 jmp opinv
; V2.3: INSPECT campo CONVERTING "abc" TO "xyz" [BEFORE|AFTER ...] = REPLACING ALL "a" BY "x", ALL "b" BY "y"...
; (uma passada, cada posicao troca no maximo uma vez: igual ao CONVERTING). Ate 12 letras, so literais.
mcnv: .byte $43,$4F,$4E,$56,$45,$52,$54,$49,$4E,$47
CVN: .byte 0
CVI: .byte 0
CVA: .fill 12,0
CVB: .fill 12,0
sconv: jsr next
 jsr litval
 bcs cverr
 lda EVTY
 cmp #1
 bne cverr
 lda EVLEN
 beq cverr
 cmp #13
 bcs cverr
 sta CVN
 ldx #0
cv1: lda EVBUF,x
 sta CVA,x
 inx
 cpx CVN
 bne cv1
 lda #K_TO
 jsr expkw
 jsr next
 jsr litval
 bcs cverr
 lda EVTY
 cmp #1
 bne cverr
 lda EVLEN
 cmp CVN
 bne cverr
 ldx #0
cv2: lda EVBUF,x
 sta CVB,x
 inx
 cpx CVN
 bne cv2
 jsr baopt
 lda #0
 sta CVI
cv3: ldx CVI
 lda CVA,x
 jsr cvlit
 jsr tpat
 ldx CVI
 lda CVB,x
 jsr cvlit
 lda NOPS
 sec
 sbc #1
 sta BYI
 lda #5
 sta CKND
 jsr iemc
 inc CVI
 lda CVI
 cmp CVN
 bne cv3
 jsr next
 jmp siend
cvlit: sta EVBUF
 lda #1
 sta EVLEN
 sta EVTY
 jmp op4
cverr: jmp opinv
ksi21: jsr next
ksi22: lda #K_CHARACTERS
 jsr iskw
 bne ksi24
 lda #4
 sta CKND
 lda #$FF
 sta PATI
 jsr tpby
 jsr baopt
 jsr iemc
 jmp ksi30
ksi24: ldx #5
 lda #K_ALL
 jsr iskw
 beq ksi25
 ldx #6
 lda #K_LEADING
 jsr iskw
 beq ksi25
 ldx #7
 lda #K_FIRST
 jsr iskw
 beq ksi25
 jmp opinv
ksi25: lda TK
 cmp #K_ALL
 bne ksi25b
 lda #5
 bne ksi25d
ksi25b: cmp #K_LEADING
 bne ksi25c
 lda #6
 bne ksi25d
ksi25c: lda #7
ksi25d: sta CKND
 jsr next
 jsr operand
 bcc ksi26
 jmp opinv
ksi26: jsr tpat
 jsr tpby
 jsr baopt
 jsr iemc
ksi30: jsr next
 lda TT
 cmp #T_KW
 bne ksi31
 lda #K_CHARACTERS
 jsr iskw
 beq ksi22
 lda #K_ALL
 jsr iskw
 beq ksi22
 lda #K_LEADING
 jsr iskw
 beq ksi22
 lda #K_FIRST
 jsr iskw
 beq ksi22
ksi31: jsr operand
 bcs siend
 lda CKND
 cmp #4
 beq ksi32
 jmp ksi26
ksi32: jmp opinv
siend: jsr unget
 lda ICLN
 bne sie1
 jmp opinv
sie1: lda #0
 jsr tpb
 lda #1
 jsr usem
 lda #<R_r_insp
 ldx #>R_r_insp
 jmp tpemit
tpcnt: lda NOPS
 sec
 sbc #1
 sta CNTI
 lda #K_FOR
 jmp expkw
tpat: lda NOPS
 sec
 sbc #1
 sta PATI
 rts
; BY operando
tpby: lda #K_BY
 jsr expkw
 jsr next
 jsr operand
 bcc tpb1
 jmp opinv
tpb1: lda NOPS
 sec
 sbc #1
 sta BYI
 rts
; [BEFORE|AFTER [INITIAL] operando]
baopt: lda #0
 sta BAK
 jsr next
 lda #K_BEFORE
 jsr iskw
 bne kba1
 lda #1
 bne kba2
kba1: lda #K_AFTER
 jsr iskw
 bne kba9
 lda #2
kba2: sta BAK
 jsr next
 lda #K_INITIAL
 jsr iskw
 bne kba3
 jsr next
kba3: jsr operand
 bcc kba4
 jmp opinv
kba4: lda NOPS
 sec
 sbc #1
 sta BAI
 rts
kba9: jmp unget
; clausula -> modelo
iemc: inc ICLN
 lda ICLN
 cmp #13
 bcc ie0
 jmp tpful
ie0: lda CKND
 jsr tpb
 lda CKND
 cmp #4
 bcs ie1
 lda CNTI
 jsr tpx
 jmp ie2
ie1: jsr tpz
ie2: lda PATI
 cmp #$FF
 bne ie3
 jsr tpz
 jmp ie4
ie3: jsr tpx
ie4: lda CKND
 cmp #4
 bcc ie5
 lda BYI
 jsr tpx
 jmp ie6
ie5: jsr tpz
ie6: lda BAK
 jsr tpb
 lda BAK
 beq ie7
 lda BAI
 jmp tpx
ie7: jmp tpz
; ---- STRING {origem... DELIMITED [BY] {delim|SIZE}}... INTO destino [WITH POINTER p] [ON OVERFLOW imperativo]
sstr: jsr tpres
 jsr next
sg0: lda TPN
 sta GPOS
 lda #0
 sta GK
 jsr tpb
sg1: jsr operand
 bcs sg2
 jsr tpo
 inc GK
 jsr next
 jmp sg1
sg2: lda GK
 beq sgerr
 ; V2.4: sem DELIMITED (STRING a b INTO c) = DELIMITED BY SIZE
 lda #K_INTO
 jsr iskw
 bne sg2d
 jsr tpz
 ldx GPOS
 lda GK
 sta TPV,x
 jmp sgin
sg2d: lda #K_DELIMITED
 jsr iskw
 bne sgerr
 jsr next
 lda #K_BY
 jsr iskw
 bne sg3
 jsr next
sg3: lda #K_SIZE
 jsr iskw
 bne sg4
 jsr tpz
 jmp sg5
sg4: jsr operand
 bcs sgerr
 jsr tpo
sg5: ldx GPOS
 lda GK
 sta TPV,x
 jsr next
 lda #K_INTO
 jsr iskw
 bne sg0
sgin: lda #0
 jsr tpb
 jsr topnd
 jsr wptr
 jsr ovfl
 lda #1
 jsr usem
 lda #<R_r_str
 ldx #>R_r_str
 jsr tpemit
 jmp sizeim
sgerr: jmp opinv
; [WITH] POINTER p -> modelo (ou palavra zero)
wptr: jsr next
 lda #K_WITH
 jsr iskw
 bne wp1
 jsr next
wp1: lda #K_POINTER
 jsr iskw
 bne wp2
 jmp topnd
wp2: jsr unget
 jmp tpz
; [ON] OVERFLOW -> SEFL = 2
ovfl: lda #0
 sta SEFL
 jsr next
 lda #K_ON
 jsr iskw
 bne ovf1
 jsr next
ovf1: lda #K_OVERFLOW
 jsr iskw
 bne ovf2
 lda #2
 sta SEFL
 rts
ovf2: jmp unget
; ---- UNSTRING origem [DELIMITED [BY] [ALL] d [OR [ALL] d]...] INTO {destino [DELIMITER [IN] d] [COUNT [IN] c]}...
;      [WITH POINTER p] [TALLYING [IN] t] [ON OVERFLOW imperativo]
sunst: jsr tpres
 jsr topnd
 lda TPN
 sta GPOS
 lda #0
 sta GK
 jsr tpb
 jsr next
 lda #K_DELIMITED
 jsr iskw
 bne ksu4
 jsr next
 lda #K_BY
 jsr iskw
 bne ksu1
 jsr next
ksu1: lda #0
 sta UAL
 lda #K_ALL
 jsr iskw
 bne ksu2
 inc UAL
 jsr next
ksu2: jsr operand
 bcs sgerr
 lda UAL
 jsr tpb
 jsr tpo
 inc GK
 jsr next
 lda #K_OR
 jsr iskw
 bne ksu4
 jsr next
 jmp ksu1
ksu4: ldx GPOS
 lda GK
 sta TPV,x
 lda #K_INTO
 jsr iskw
 bne sgerr
 lda TPN
 sta GPOS
 lda #0
 sta GK
 jsr tpb
ksu5: jsr next
 jsr operand
 bcs ksu8
 jsr tpo
 inc GK
 jsr next
 lda #K_DELIMITER
 jsr iskw
 bne ksu6
 jsr inop
 jsr next
 jmp ksu6b
ksu6: jsr tpz
ksu6b: lda #K_COUNT
 jsr iskw
 bne ksu7
 jsr inop
 jmp ksu5
ksu7: jsr unget
 jsr tpz
 jmp ksu5
ksu8: ldx GPOS
 lda GK
 bne ksu8b
 jmp opinv
ksu8b: sta TPV,x
 jsr unget
 jsr wptr
 jsr next
 lda #K_TALLYING
 jsr iskw
 bne ksu9
 jsr inop
 jmp ksu10
ksu9: jsr unget
 jsr tpz
ksu10: jsr ovfl
 lda #1
 jsr usem
 lda #<R_r_unst
 ldx #>R_r_unst
 jsr tpemit
 jmp sizeim
