; ================= V2.0 banco 5: SORT, MERGE, RELEASE, RETURN
; Cada comando vira texto COBOL comum (OPEN/READ/WRITE/PERFORM...) que o lexico le em seguida (inj.asm).
; O SD e um arquivo indexado de trabalho: chave Z9Kn = [chaves do SORT, 22 bytes][Z9Sn ordem de chegada, 4 digitos].
; DESCENDING so em chave numerica DISPLAY de ate 9 digitos: Z9Nn = 999999999 - chave (x 10^escala).
CSD: .byte 0
SDSL: .byte 0
SDSH: .byte 0
SRL: .byte 0
SRH: .byte 0
KDIR: .byte 0
KTOT: .byte 0
MIDF: .byte 0
RJ: .byte 0
RP: .byte 0
SKN: .byte 0,0
SKL: .byte 0,0,0,0,0,0,0,0,0,0,0,0
SKH: .byte 0,0,0,0,0,0,0,0,0,0,0,0
mstsd: .asc "SORT: SD ESPERADO"
 .byte 0
mstky: .asc "SORT: CHAVE NAO SUPORTADA"
 .byte 0
mstrl: .asc "RELEASE ANTES DO SORT"
 .byte 0
wdup: .byte 10,$44,$55,$50,$4C,$49,$43,$41,$54,$45,$53
wordr: .byte 5,$4F,$52,$44,$45,$52
; ---- textos
tso1: .asc "OPEN OUTPUT"
 .byte 0
tso2: .asc " MOVE 0 TO Z9S# "
 .byte 0
tsu1: .asc " OPEN INPUT"
 .byte 0
tsu2: .asc " MOVE 0 TO Z9E# PERFORM UNTIL Z9E# = 1 READ"
 .byte 0
tsu3: .asc " AT END MOVE 1 TO Z9E# NOT AT END"
 .byte 0
tinto: .asc " INTO"
 .byte 0
tto: .asc " TO"
 .byte 0
tsu4: .asc " END-READ END-PERFORM CLOSE"
 .byte 0
tsg1: .asc " NEXT AT END MOVE 1 TO Z9E# NOT AT END MOVE"
 .byte 0
twr: .asc " WRITE"
 .byte 0
tewr: .asc " END-WRITE"
 .byte 0
tcl: .asc " CLOSE"
 .byte 0
tpf: .asc " PERFORM"
 .byte 0
tthr: .asc " THRU"
 .byte 0
trm1: .asc " MOVE"
 .byte 0
trm2: .asc "(1:"
 .byte 0
trm3: .asc ") TO Z9A#("
 .byte 0
tcol: .asc ":"
 .byte 0
trp: .asc ")"
 .byte 0
trd1: .asc " COMPUTE Z9N# = 999999999 -"
 .byte 0
trd2: .asc " MOVE Z9D#("
 .byte 0
tmul: .asc " * 1"
 .byte 0
trad: .asc " ADD 1 TO Z9S#"
 .byte 0
trn: .asc " READ"
 .byte 0
tnx: .asc " NEXT"
 .byte 0
tin: .asc " INTO"
 .byte 0
terr: lda #<mstsd
 ldx #>mstsd
 jmp cerr
tkerr: lda #<mstky
 ldx #>mstky
 jmp cerr
; palavra atual (TB/TL) com espaco antes
mtok: lda #$20
 jsr mxput
 ldx #0
mt1: cpx TL
 beq mt9
 lda TB,x
 jsr mpc
 inx
 bne mt1
mt9: rts
; TB/TL igual ao texto A/X ([n][letras])? Z=1
stcmp: sta W
 stx W+1
 ldy #0
 lda (W),y
 cmp TL
 bne stc9
 tay
stc1: lda (W),y
 cmp TB-1,y
 bne stc9
 dey
 bne stc1
stc9: rts
; simbolo SP_ e um arquivo SD? -> CSD (0/1), C=0
fsd: ldy #1
 lda (SP_),y
 cmp #$FC
 bne fsd9
 ldx #0
fsd1: cpx SDN
 bcs fsd9
 txa
 asl a
 tay
 lda SDT,y
 sta W
 lda SDT+1,y
 sta W+1
 ldy #4
 lda (SP_),y
 cmp W
 bne fsd2
 iny
 lda (SP_),y
 cmp W+1
 bne fsd2
 stx CSD
 clc
 rts
fsd2: inx
 bne fsd1
fsd9: sec
 rts
; registro (nivel 01) do arquivo cujo simbolo esta em SP_ -> SP_ ; C=1 se nao achou
frec: ldy #4
 lda (SP_),y
 sta W
 iny
 lda (SP_),y
 sta W+1
 ldy #2
 lda (W),y
 sta X2
 iny
 lda (W),y
 sta X3
 lda #<SYMT
 sta SP_
 lda #>SYMT
 sta SP_+1
fr1: ldy #0
 lda (SP_),y
 beq fr8
 iny
 lda (SP_),y
 cmp #1
 bne fr2
 ldy #4
 lda (SP_),y
 cmp X2
 bne fr2
 iny
 lda (SP_),y
 cmp X3
 bne fr2
 clc
 rts
fr2: ldy #0
 lda (SP_),y
 clc
 adc SP_
 sta SP_
 bcc fr1
 inc SP_+1
 bne fr1
fr8: sec
 rts
; nome do arquivo atual (T_ID) -> SP_ = simbolo do arquivo; C=1 se nao e arquivo
ffile: lda TT
 cmp #T_ID
 bne ff9
 jsr symfind
 bcs ff9
 ldy #1
 lda (SP_),y
 cmp #$FC
 bne ff9
 clc
 rts
ff9: sec
 rts
; nomes do SD (S) e do seu registro (R)
mS: lda SDSL
 sta SP_
 lda SDSH
 sta SP_+1
 jmp mnam
mR: lda SRL
 sta SP_
 lda SRH
 sta SP_+1
 jmp mnam
; registro do SD atual: SP_ = SD -> SRL/SRH
srec: jsr frec
 bcs terr2
 lda SP_
 sta SRL
 lda SP_+1
 sta SRH
 rts
terr2: jmp terr
; ---- texto do RELEASE (chaves do SD CSD, ordem de chegada, WRITE)
mrel: lda #0
 sta RJ
 lda #1
 sta RP
mrl1: ldx CSD
 lda RJ
 cmp SKN,x
 bcs mrl9
 lda SDOF,x
 clc
 adc RJ
 tax
 lda SKL,x
 sta SP_
 lda SKH,x
 pha
 and #$7F
 sta SP_+1
 pla
 bmi mrd
 lda #<trm1
 ldx #>trm1
 jsr mstr
 jsr mnam
 lda #<trm2
 ldx #>trm2
 jsr mstr
 jsr mlen
 jmp mrl5
mrd: lda #<trd1
 ldx #>trd1
 jsr mstr
 jsr mnam
 ldy #3
 lda (SP_),y
 beq mrd2
 sta X4
 lda #<tmul
 ldx #>tmul
 jsr mstr
mrd1: lda #$30
 jsr mpc
 dec X4
 bne mrd1
mrd2: lda #<trd2
 ldx #>trd2
 jsr mstr
 ldy #6
 lda #10
 sec
 sbc (SP_),y
 jsr mxnum
 lda #<tcol
 ldx #>tcol
 jsr mstr
 jsr mlen
mrl5: lda #<trm3
 ldx #>trm3
 jsr mstr
 lda RP
 jsr mxnum
 lda #<tcol
 ldx #>tcol
 jsr mstr
 jsr mlen
 lda #<trp
 ldx #>trp
 jsr mstr
 ldy #6
 lda (SP_),y
 clc
 adc RP
 sta RP
 inc RJ
 jmp mrl1
mrl9: lda #<trad
 ldx #>trad
 jsr mstr
 lda #<twr
 ldx #>twr
 jsr mstr
 jsr mR
 lda #<tewr
 ldx #>tewr
 jmp mstr
; tamanho do simbolo SP_
mlen: ldy #6
 lda (SP_),y
 jmp mxnum
; ================= SORT / MERGE
ssort: jsr next
 lda TT
 cmp #T_ID
 bne terr2
 jsr symfind
 bcs terr2
 jsr fsd
 bcc ssd
 jmp tsrt
ssd:
 lda SP_
 sta SDSL
 lda SP_+1
 sta SDSH
 jsr srec
 lda CSD
 ora #$31
 sta MDIG
 jsr minit
 lda #<tso1
 ldx #>tso1
 jsr mstr
 jsr mS
 lda #<tso2
 ldx #>tso2
 jsr mstr
 ldx CSD
 lda #0
 sta SKN,x
 sta KTOT
 sta MIDF
 lda #$FF
 sta KDIR
; chaves
sk1: jsr next
 lda TT
 cmp #T_KW
 bne sk5
 lda TK
 cmp #K_ON
 beq sk1
 cmp #K_KEY
 beq sk1
 cmp #K_IS
 beq sk1
 cmp #K_WITH
 beq sk1
 cmp #K_IN
 beq sk1
 ldx #0
 cmp #K_ASCENDING
 beq sk2
 inx
 cmp #K_DESCENDING
 bne sk3
sk2: stx KDIR
 jmp sk1
sk3: cmp #K_COLLATING
 bne sp0
 jsr next
 jsr optis
 jsr next
 jmp sk1
sk5: cmp #T_ID
 bne sp0
 lda #<wdup
 ldx #>wdup
 jsr stcmp
 beq sk1
 lda #<wordr
 ldx #>wordr
 jsr stcmp
 beq sk1
 lda KDIR
 bmi sp0
 jsr symfind
 bcc sk6
 lda #<mndef
 ldx #>mndef
 jmp cerr
sk6: ldy #7
 lda (SP_),y
 bne tkerr2
 dey
 lda (SP_),y
 clc
 adc KTOT
 sta KTOT
 cmp #41
 bcs tkerr2
 lda KDIR
 beq sk7
 ; DESCENDING: numerico (tipo 1) de ate 9 digitos
 ldy #2
 lda (SP_),y
 and #7
 cmp #C_NUM
 bne tkerr2
 ldy #6
 lda (SP_),y
 cmp #10
 bcs tkerr2
sk7: ldx CSD
 lda SKN,x
 cmp #6
 bcs tkerr2
 lda SDOF,x
 clc
 adc SKN,x
 tay
 inc SKN,x
 lda SP_
 sta SKL,y
 lda SP_+1
 ldx KDIR
 beq sk7a
 ora #$80
sk7a: sta SKH,y
 jmp sk1
; 6 chaves por SD; o bit 7 de SKH marca DESCENDING (simbolos ficam abaixo de $7000)
SDOF: .byte 0,6
tkerr2: jmp tkerr
; USING / INPUT PROCEDURE / GIVING / OUTPUT PROCEDURE
sp0: lda TT
 cmp #T_KW
 bne sp9
 lda TK
 cmp #K_USING
 bne sp3
sp1: jsr next
 jsr ffile
 bcs sp2u
 jsr suse
 jmp sp1
sp2u: jmp sp0
sp3: cmp #K_INPUT
 beq sp4
 cmp #K_OUTPUT
 bne sp5
 jsr smid
sp4: lda #K_PROCEDURE
 jsr expkw
 jsr optis
 jsr next
 lda #<tpf
 ldx #>tpf
 jsr mstr
 jsr mtok
 jsr next
 lda #K_THRU
 jsr iskw
 beq sp4t
 lda #K_THROUGH
 jsr iskw
 bne sp8
sp4t: lda #<tthr
 ldx #>tthr
 jsr mstr
 jsr next
 jsr mtok
 jsr next
 jmp sp0
sp5: cmp #K_GIVING
 bne sp9
sp6: jsr next
 jsr ffile
 bcs sp0
 jsr sgiv
 jmp sp6
sp8: jmp sp0
sp9: jsr unget
 lda #<tcl
 ldx #>tcl
 jsr mstr
 jsr mS
 jmp mgo
; um arquivo do USING (SP_ = arquivo)
suse: lda SP_
 sta X6
 lda SP_+1
 sta X7
 lda #<tsu1
 ldx #>tsu1
 jsr mstr
 jsr mtok
; V2.0: READ arquivo INTO registro do SD (o registro do arquivo pode ser FILLER)
 lda #<tsu2
 ldx #>tsu2
 jsr mstr
 jsr mtok
 lda #<tinto
 ldx #>tinto
 jsr mstr
 jsr mR
 lda #<tsu3
 ldx #>tsu3
 jsr mstr
 jsr mrel
 lda #<tsu4
 ldx #>tsu4
 jsr mstr
 jmp mtok
terr3: jmp terr
; fim da entrada: fecha e reabre o SD para ler (antes de cada GIVING/OUTPUT)
smid: lda SP_
 pha
 lda SP_+1
 pha
 lda #<tcl
 ldx #>tcl
 jsr mstr
 jsr mS
 lda #<tsu1
 ldx #>tsu1
 jsr mstr
 jsr mS
 pla
 sta SP_+1
 pla
 sta SP_
 rts
; um arquivo do GIVING (SP_ = arquivo)
sgiv: jsr smid
 lda SP_
 sta X6
 lda SP_+1
 sta X7
 lda #$20
 jsr mxput
 lda #<tso1
 ldx #>tso1
 jsr mstr
 jsr mtok
 lda #<tsu2
 ldx #>tsu2
 jsr mstr
 jsr mS
 lda #<tsg1
 ldx #>tsg1
 jsr mstr
 jsr mR
 lda #<tto
 ldx #>tto
 jsr mstr
 lda X6
 sta SP_
 lda X7
 sta SP_+1
 jsr frec
 bcs terr3
 lda SP_
 sta X6
 lda SP_+1
 sta X7
 jsr mnam
 lda #<twr
 ldx #>twr
 jsr mstr
 lda X6
 sta SP_
 lda X7
 sta SP_+1
 jsr mnam
 lda #<tewr
 ldx #>tewr
 jsr mstr
 lda #<tsu4
 ldx #>tsu4
 jsr mstr
 jmp mtok
; ================= RELEASE registro [FROM x]
srelz: jsr next
 lda TT
 cmp #T_ID
 bne trl
 jsr symfind
 bcs trl
 ; acha o SD cujo registro tem este endereco
 ldy #4
 lda (SP_),y
 sta X2
 iny
 lda (SP_),y
 sta X3
 lda SP_
 sta SRL
 lda SP_+1
 sta SRH
 ldx #0
srl1: cpx SDN
 bcs trl
 txa
 asl a
 tay
 lda SDT,y
 sta W
 lda SDT+1,y
 sta W+1
 ldy #2
 lda (W),y
 cmp X2
 bne srl2
 iny
 lda (W),y
 cmp X3
 beq srl3
srl2: inx
 bne srl1
srl3: stx CSD
 lda SKN,x
 beq trl
 txa
 ora #$31
 sta MDIG
 jsr minit
 jsr next
 lda #K_FROM
 jsr iskw
 bne srl5
 jsr next
 lda #<trm1
 ldx #>trm1
 jsr mstr
 jsr mtok
 lda #<tto
 ldx #>tto
 jsr mstr
 jsr mR
 jsr next
srl5: jsr unget
 jsr mrel
 jmp mgo
trl: lda #<mstrl
 ldx #>mstrl
 jmp cerr
; ================= RETURN sd [RECORD] [INTO x]  -> READ sd NEXT [INTO x] (AT END segue no fonte)
sretz: jsr next
 lda TT
 cmp #T_ID
 bne trt
 jsr symfind
 bcs trt
 jsr fsd
 bcs trt
 jsr minit
 lda #<trn
 ldx #>trn
 jsr mstr
 jsr mtok
 lda #<tnx
 ldx #>tnx
 jsr mstr
 jsr next
 lda #K_RECORD
 jsr iskw
 bne rt1
 jsr next
rt1: lda #K_INTO
 jsr iskw
 bne rt2
 jsr next
 lda #<tin
 ldx #>tin
 jsr mstr
 jsr mtok
 jsr next
rt2: jsr unget
 jmp mgo
trt: jmp terr
; ================= V2.4: SORT tabela [ON] ASCENDING|DESCENDING [KEY] [IS] nome ... (tabela da WORKING-STORAGE)
; JSR r_calc / 11 17 / base / qtd / passo / deslocamento da chave / tamanho da chave / 0 sobe 1 desce / 0
; vale a primeira chave; sem KEY a chave e o elemento inteiro
TSB: .word 0
TSL: .byte 0
TKO: .byte 0
TKL: .byte 0
TDR: .byte 0
TSY: .byte 0
tsrt: lda SP_
 sta W2
 lda SP_+1
 sta W2+1
 jsr gext
 bne ts0
tserr: jmp terr2
ts0: asl a
 asl a
 sta X0
 tya
 sec
 sbc X0
 sta TSY
 ldy #4
 lda (W2),y
 sta TSB
 iny
 lda (W2),y
 sta TSB+1
 iny
 lda (W2),y
 sta TSL
 sta TKL
 lda #0
 sta TKO
 sta TDR
 lda #16
 jsr usem
 lda #$20
 jsr emit
 lda #<R_r_calc
 ldx #>R_r_calc
 jsr emitw
 lda #11
 ldx #17
 jsr emitw
 lda TSB
 ldx TSB+1
 jsr emitw
 ldy TSY
 iny
 iny
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr emitw
 ldy TSY
 lda (W2),y
 pha
 iny
 lda (W2),y
 sta W2+1
 pla
 sta W2
 ldy #6
 lda (W2),y
 pha
 iny
 lda (W2),y
 tax
 pla
 jsr emitw
 ; chaves: so a primeira vale
ts1: jsr next
 lda TT
 cmp #T_KW
 bne ts3
 lda TK
 cmp #K_ON
 beq ts1
 cmp #K_KEY
 beq ts1
 cmp #K_IS
 beq ts1
 cmp #K_ASCENDING
 beq ts1
 cmp #K_DESCENDING
 bne ts9
 lda TSY
 bmi ts1
 lda #1
 sta TDR
 jmp ts1
ts3: cmp #T_ID
 bne ts9
 lda TSY
 bmi ts1
 jsr symfind
 bcs tserr
 ldy #4
 lda (SP_),y
 sec
 sbc TSB
 sta TKO
 ldy #6
 lda (SP_),y
 sta TKL
 lda #$FF
 sta TSY
 jmp ts1
ts9: jsr unget
 lda TKO
 jsr emit
 lda TKL
 jsr emit
 lda TDR
 jsr emit
 lda #0
 jmp emit
