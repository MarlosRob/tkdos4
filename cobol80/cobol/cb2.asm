; ================= Fase 1 (DATA DIVISION): carregada em PHBEG
PHBEG:
 jmp compile
 jmp compile
; variaveis da fase 1 (na area VD da fase 2)
EOCCL = $08EE
EOCCH = $08EF
NIDXQ = $08F0
RDSP = $08F1
RDS = $08F2
NIDX = $08FB
ENDX = $08FC
EINDX = $08FD
IDXB = $0C00
RTOT = $0EF0
RLEN = $0EF4
RCNT = $0EF6
DCLV = $08FE
NP = $08FF
IXBASE = $0E00
; ================= compilacao
; V1.5: IDENTIFICATION DIVISION opcional (pode comecar em PROGRAM-ID)
compile: jsr mkrun
 lda #0
 sta GBF
 sta FREEM
 sta DBGM
 sta MODX
 sta CURCH
 ; V1.7 CALL: cada fonte (programa principal e subprogramas) comeca com COPY liberado e ponto decimal
 sta INPH2
 lda #$2E
 sta DPCH
 ; primeira unidade (OP no inicio): zera a tabela dos subprogramas e os contadores que seguem entre unidades
 lda OP
 cmp #<R_END
 bne cpn9
 lda OP+1
 cmp #>R_END
 bne cpn9
 lda #0
 sta CTN
 sta CTM
 sta CTU
 sta NESTP
 sta CIX
 sta CTP
 sta CSL
 sta CTL
 sta CTL+1
 lda #8
 sta CSL+1
cpn9: lda CTU
 beq cpn8
 ; subprograma: o salto do carregador volta a apontar o inicio do programa principal
 lda CTG
 sta LGOP
 lda CTG+1
 sta LGOP+1
cpn8:
 ; V1.7: o MOVE do VALUE roda em tempo de compilacao; SIGN e COMP-3 usam as copias de mod_sgn/mod_pk3 da fase 1
 lda #<CM_r_sgnu
 sta R_r_sgnu+1
 lda #>CM_r_sgnu
 sta R_r_sgnu+2
 lda #<CM_r_sgnp
 sta R_r_sgnp+1
 lda #>CM_r_sgnp
 sta R_r_sgnp+2
 lda #<CM_r_sgnd
 sta R_r_sgnd+1
 lda #>CM_r_sgnd
 sta R_r_sgnd+2
 lda #<CM_r_upk
 sta R_r_upk+1
 lda #>CM_r_upk
 sta R_r_upk+2
 lda #<CM_r_ppk
 sta R_r_ppk+1
 lda #>CM_r_ppk
 sta R_r_ppk+2
 lda #0
 sta SDN
 sta SDIJ
 sta RCIJ
 jsr next
 lda #<sid
 ldx #>sid
 jsr tcmpid
 beq cpid
 lda #K_IDENTIFICATION
 jsr iskw
 bne cp0
cpid: lda #K_DIVISION
 jsr expkw
 jsr expper
 jsr next
cp0: lda #K_PROGRAM_ID
 jsr iskw
 beq cp00
 ; V2.3: FUNCTION-ID nome = PROGRAM-ID (funcao do usuario vira subprograma; RETURNING e mais um parametro)
 lda #<wfid
 ldx #>wfid
 jsr tcmpid
 beq cp00
; V1.8: AUTHOR/DATE-WRITTEN etc. antes do PROGRAM-ID
 lda TT
 cmp #T_KW
 bne cp0x
 jsr idpar
 bcs cp0x
cpa: jsr expper
cpa1: jsr next
 lda TT
 bne cpa2
 jmp ideof
cpa2: cmp #T_KW
 bne cpa1
 lda TFIRST
 beq cpa1
 lda TK
 cmp #K_PROGRAM_ID
 beq cp00
 jsr idpar
 bcc cpa
 jmp cpa1
cp0x: jsr nohdr
 jsr unget
 lda #K_PROGRAM_ID
 jsr expkw
; V2.3: ponto depois de PROGRAM-ID opcional (PROGRAM-ID NOME.)
cp00: jsr next
 lda TT
 cmp #T_PER
 bne cp0a
 jsr next
 lda TT
cp0a: cmp #T_ID
 beq cp1
 cmp #T_STR
 beq cp1
 ; V2.5: nome que e palavra reservada (PROGRAM-ID. Dynamic)
 cmp #T_KW
 beq cp1
 lda #<mnome
 ldx #>mnome
 jmp cerr
; V2.5: programa aninhado: pula o fonte ate o PROGRAM-ID com o nome procurado
cp1: lda NESTF
 beq cp1a
 ; a tabela do CALL guarda 11 letras: nome maior compara so as 11 primeiras
 lda #11
 cmp TL
 bcs cp1n
 sta TL
cp1n: lda #<NESTN
 ldx #>NESTN
 jsr tcmpp
 beq cp1m
nsk: jsr next
 lda TT
 beq ideof
 cmp #T_KW
 bne nsk
 lda TK
 cmp #K_PROGRAM_ID
 bne nsk
 jmp cp00
cp1m: lda #0
 sta NESTF
; V1.5: ponto depois do nome do programa e opcional
cp1a: jsr next
 lda TT
 cmp #T_PER
 beq idp
 cmp #T_EOF
 beq ideof
 cmp #T_KW
 bne cp1a
 lda TK
 cmp #K_INITIAL
 bne cp1b
 sta INIF
cp1b: lda TFIRST
 beq cp1a
 jsr unget
; paragrafos opcionais da IDENTIFICATION (texto livre ate o proximo paragrafo)
idp: jsr next
 lda TT
 cmp #T_KW
 beq idp1
 lda #<srmk
 ldx #>srmk
 jsr tcmpid
 bne iderr
 beq idrm
idp1: jsr idpar
 bcs id3
idrm: jsr expper
id2: jsr next
 lda TT
 beq ideof
 cmp #T_KW
 bne id2
 lda TFIRST
 beq id2
 jsr idpar
 bcs id2b
 jsr unget
 jmp idp
id2b: lda TK
 cmp #K_ENVIRONMENT
 beq id3
 cmp #K_DATA
 beq id3
 cmp #K_PROCEDURE
 beq id3
 jsr isdsec
 beq id3
 jmp id2
id3: lda TK
 cmp #K_ENVIRONMENT
 beq denv
 cmp #K_DATA
 bne id4
 jmp ddata
id4: cmp #K_PROCEDURE
 bne id5
 jmp gproc
; V2.4: WORKING-STORAGE/LINKAGE/FILE SECTION sem DATA DIVISION
id5: jsr isdsec
 bne iderr
 jsr unget
 jmp ddat0
ideof: lda #<mfim
 ldx #>mfim
 jmp cerrn
iderr: lda #<mdiv
 ldx #>mdiv
 jmp cerr
; C=0 se TK e paragrafo da IDENTIFICATION; C=1 senao
idpar: ldx #4
ip0: lda TK
 cmp idtab,x
 beq ip1
 dex
 bpl ip0
 sec
 rts
ip1: clc
 rts
; V1.6: ID DIVISION, REMARKS
sid: .byte 2,$49,$44
srmk: .byte 7,$52,$45,$4D,$41,$52,$4B,$53
tcmpid: ldy TT
 cpy #T_ID
 bne tci9
 jmp tcmpp
tci9: rts
idtab: .byte K_AUTHOR,K_INSTALLATION,K_DATE_WRITTEN,K_DATE_COMPILED,K_SECURITY
; ENVIRONMENT DIVISION: (marco 1) ignorada ate DATA ou PROCEDURE DIVISION
denv: lda #K_DIVISION
 jsr expkw
 jsr expper
dv1: jsr next
 lda TT
 beq ideof
 jsr isdsec
 bne dv1q
 jsr unget
 jmp ddat0
dv1q: lda #K_FILE_CONTROL
 jsr iskw
 bne dv1s
 jsr fctl
 jmp dv1
dv1s: lda #K_SELECT
 jsr iskw
 bne dv1x
 jsr unget
 jsr fctls
 jmp dv1
 ; V2.4: REPOSITORY (funcoes do usuario): nome(arg) nao definido vira chamada da funcao
dv1x: lda #<srepo
 ldx #>srepo
 jsr tcmpid
 bne dv1y
 lda #1
 sta REPF
 jmp dv1
srepo: .byte 10,$52,$45,$50,$4F,$53,$49,$54,$4F,$52,$59
 ; V1.8: CLASS nome IS "x" [THRU "y"] ... -> simbolo nivel $FA com a tabela: [n][de,ate]...
dv1y: lda #<scls
 ldx #>scls
 jsr tcmpid
 bne dv1a
 jsr next
 jsr symadd
 ldy #1
 lda #$FA
 sta (SP_),y
 ldy X0
 sty CLW0
 iny
 sty CLW
 jsr optis
cl1: jsr next
 jsr litval
 bcs cl9
 ldx #0
cl2: cpx EVLEN
 beq cl4
 lda EVBUF,x
 ldy CLW
 sta (SP_),y
 iny
 sta (SP_),y
 iny
 sty CLW
 inx
 bne cl2
cl4: jsr next
 lda #K_THRU
 jsr iskw
 beq cl3
 lda #K_THROUGH
 jsr iskw
 bne cl8
cl3: jsr next
 jsr litval
 bcs cl9
 lda EVBUF
 ldy CLW
 dey
 sta (SP_),y
 jmp cl1
cl8: jsr unget
 jmp cl1
cl9: jsr unget
 lda CLW
 sec
 sbc CLW0
 lsr a
 ldy CLW0
 sta (SP_),y
 ldy #0
 lda CLW
 sta (SP_),y
 clc
 adc SP_
 sta STENDL
 lda SP_+1
 adc #0
 sta STENDH
 lda #0
 ldy CLW
 sta (SP_),y
 jmp dv1
CLW: .byte 0
CLW0: .byte 0
scls: .byte 5,67,76,65,83,83
 ; V1.4: DECIMAL-POINT IS COMMA
dv1a: lda #K_DECIMAL_POINT
 jsr iskw
 bne dv1b
 jsr optis
 jsr next
 lda #K_COMMA
 jsr iskw
 bne dv1
 lda #$2C
 sta DPCH
 jmp dv1
dv1b: lda #K_DEBUGGING
 jsr iskw
 bne dv1c
 lda #1
 sta DBGM
 jmp dv1
dv1c: lda #K_CURRENCY
 jsr iskw
 bne dv1d
 jsr next
 lda #K_SIGN
 jsr iskw
 beq dv1e
 jsr unget
dv1e: jsr optis
 jsr next
 jsr litval
 bcs dv1f
 lda EVBUF
 sta CURCH
dv1f: jmp dv1
dv1d: lda #K_DATA
 jsr iskw
 beq dv2
 lda #K_PROCEDURE
 jsr iskw
 bne dv1
 jsr fres
 jmp gproc
dv2: jmp ddata
; V2.0: programa sem IDENTIFICATION/PROGRAM-ID (comeca na ENVIRONMENT, DATA, PROCEDURE ou direto numa secao)
nohdr: lda TT
 cmp #T_KW
 bne nh5
 lda TK
 cmp #K_ENVIRONMENT
 bne nh1
 pla
 pla
 jmp denv
nh1: cmp #K_DATA
 bne nh2
 pla
 pla
 jmp ddata
nh2: cmp #K_PROCEDURE
 bne nh3
 pla
 pla
 jmp gproc
nh3: ldx #nhen-1
nh3a: cmp nhenv,x
 beq nh4
 dex
 bpl nh3a
nh5: jsr isdsec
 bne nh9
 pla
 pla
 jsr unget
 jmp ddat0
nh4: pla
 pla
 jsr unget
 jmp dv1
nh9: rts
nhenv: .byte K_CONFIGURATION,K_INPUT_OUTPUT,K_FILE_CONTROL,K_SPECIAL_NAMES,K_SOURCE_COMPUTER,K_OBJECT_COMPUTER
nhend:
nhen = nhend-nhenv
; Z=1 se o simbolo e WORKING-STORAGE, LOCAL-STORAGE, LINKAGE ou FILE (secao da DATA DIVISION)
isdsec: lda #K_WORKING_STORAGE
 jsr iskw
 beq isd9
 lda #K_LINKAGE
 jsr iskw
 beq isd9
 lda #K_FILE
 jsr iskw
 beq isd9
islocs: lda TT
 cmp #T_ID
 bne isd9
 ldx TL
 cpx #13
 bne isd9
dls1: lda TB-1,x
 cmp mlocs-1,x
 bne isd9
 dex
 bne dls1
isd9: rts
mlocs: .byte $4C,$4F,$43,$41,$4C,$2D,$53,$54,$4F,$52,$41,$47,$45
; V2.2: nome com 5 letras ou mais fora da FILE SECTION vai em chave de 4 bytes
HSON: .byte 0
symadh: lda HSON
 beq sah0
 lda TL
 cmp #5
 bcs sah1
sah0: jmp symadd
sah1: pha
 lda #4
 sta TL
 jsr symadd
 pla
 sta TL
 ora #$40
 ldy #12
 sta (SP_),y
 jsr hkey
 ldy #13
 ldx #0
sah2: lda HKA,x
 sta (SP_),y
 iny
 inx
 cpx #4
 bne sah2
 rts
; ================= DATA DIVISION
ddata: lda #K_DIVISION
 jsr expkw
 jsr expper
ddat0: lda #0
 sta RDSP
 lda CIX
 sta NIDX
dd1: lda #0
 sta HSON
 jsr next
 lda #K_WORKING_STORAGE
 jsr iskw
 beq dws
 ; V1.5: LOCAL-STORAGE vale como WORKING-STORAGE
 jsr islocs
 beq dws
dd1b:
 lda #K_PROCEDURE
 jsr iskw
 bne dd2
 jsr sdpr
 bcs dd1j
 jsr closeall
 jsr fres
 jmp gproc
dd1j: jmp dd1
dd2: lda TT
 cmp #T_KW
 bne dd3
 lda TK
 cmp #K_FILE
 bne dd2f
 jsr fsec
 jmp dd1
dd2f: cmp #K_LINKAGE
 bne dd3
 jsr sdpr
 bcs dd1j
 lda #1
 sta RCIJ
 jmp dws
dd3: lda #<msec
 ldx #>msec
 jmp cerr
dnsup: jmp nsup
; V2.3: 66 nome RENAMES a [THRU b]. = campo alfanumerico do inicio de a ao fim de b (registro ja fechado)
dren: lda #1
 jsr dclose
 jsr next
 lda TT
 cmp #T_ID
 bne drnx
 jsr symadh
 lda SP_
 sta ESYML
 lda SP_+1
 sta ESYMH
 jsr next
 jsr next
 jsr rnsym
 bcs drnx
 ldy #4
 jsr drput
 jsr next
 lda #K_THRU
 jsr iskw
 beq drn1
 lda #K_THROUGH
 jsr iskw
 bne drn2
drn1: jsr next
 jsr rnsym
 bcs drnx
 jmp drn3
drn2: jsr unget
drn3: lda ESYML
 sta W
 lda ESYMH
 sta W+1
 ldy #4
 lda X4
 sec
 sbc (W),y
 pha
 iny
 lda X5
 sbc (W),y
 tax
 pla
 ldy #6
 jsr drput
 lda #66
 ldy #1
 sta (W),y
 jmp expper
; grava A/X no simbolo novo (ESYM), bytes Y e Y+1; deixa W apontando para ele
drput: pha
 lda ESYML
 sta W
 lda ESYMH
 sta W+1
 pla
 sta (W),y
 iny
 txa
 sta (W),y
 rts
drnx: jmp dcerr
dws: lda #1
 sta HSON
 lda #K_SECTION
 jsr expkw
 jsr expper
 jsr sdws
dw1: jsr next
 lda TT
 cmp #T_NUM
 bne dw2
 jsr dentry
 jmp dw1
dw2: jsr unget
 jsr closeall
 jmp dd1
; uma entrada de dados: nivel [nome|FILLER] clausulas .
dentry: jsr numval
 sta ELVL
 ldx #0
 stx L78
 cmp #77
 beq de1
; V2.0: nivel 78 = constante: vira 77 com PIC tirada do VALUE
 cmp #78
 bne de0
 inc L78
 lda #77
 sta ELVL
 bne de1
de0:
 cmp #1
 bcc delv
 cmp #50
 bcc de1
 cmp #66
 beq dren
 cmp #88
 bne delv
 jmp s88
delv: lda #<mnivel
 ldx #>mnivel
 jmp cerr
de1: lda ELVL
 cmp #77
 bne de1a
 lda #1
de1a: jsr dclose
 jsr fdrec
 lda #0
 sta EOCCL
 sta EOCCH
 sta NIDXQ
 sta EINDX
 sta EUSG
 sta EPIC
 sta EVTY
 sta EJUST
 sta EBLANK
 sta ESIGN
 jsr next
 lda TT
 cmp #T_ID
 bne de2
 jsr symadh
 jmp de4
de2: lda #K_FILLER
 jsr iskw
 bne de3
 lda #0
 sta TL
 jsr symadd
 jmp de4
de3: lda #0
 sta TL
 jsr symadd
 jsr unget
de4: lda SP_
 sta ESYML
 sta PARL
 lda SP_+1
 sta ESYMH
 sta PARH
; clausulas
dc0: jsr next
 lda TT
 cmp #T_PER
 bne dc1
 jmp dend
dc1: cmp #T_KW
 beq dc2
 jsr usgid
 bcc dcuid
 lda #<scon
 ldx #>scon
 jsr tcmpp
 bne dcerr
 jmp dccon
dcerr: lda #<mclau
 ldx #>mclau
 jmp cerr
dc2: lda TK
 cmp #K_PIC
 beq dcpic
 cmp #K_PICTURE
 bne dc3
dcpic: jsr getpic
 jsr pic
 lda #1
 sta EPIC
 jmp dc0
dc3: cmp #K_VALUE
 beq dcval
 cmp #K_VALUES
 bne dc4
dcval: jsr optis
 jsr next
 lda L78
 beq dcv1
 jmp dcc1
dcv1: jsr valcl
 jmp dc0
dc4: cmp #K_USAGE
 bne dc5
 jsr optis
 jsr next
 lda TT
 cmp #T_ID
 bne dc4k
 jsr usgid
 bcs dcerr
dcuid: jmp dcusg
dc4k: lda TK
dc5: cmp #K_DISPLAY
 bne dc5a
 jmp dc0
dc5a: cmp #K_INDEX
 bne dc5i
 lda #1
 sta EINDX
 sta EPIC
 jmp dc0
dc5i: ldx #$80
 cmp #K_COMP
 beq dcusg
 cmp #K_COMPUTATIONAL
 beq dcusg
 ldx #$20
 cmp #K_COMP_3
 beq dcusg
 cmp #K_COMPUTATIONAL_3
 bne dc5b
dcusg: stx EUSG
 jmp dc0
dc5b: cmp #K_SYNC
 beq dcsy
 cmp #K_SYNCHRONIZED
 bne dc5c
dcsy: jsr next
 lda #K_LEFT
 jsr iskw
 beq dcsy2
 lda #K_RIGHT
 jsr iskw
 beq dcsy2
 jsr unget
dcsy2: jmp dc0
dc5c:
 cmp #K_JUST
 beq dcjus
 cmp #K_JUSTIFIED
 bne dc6
dcjus: lda #$10
 sta EJUST
 jsr next
 lda #K_RIGHT
 jsr iskw
 beq dc0
 jsr unget
 jmp dc0
dc6: cmp #K_BLANK
 bne dc7
 jsr next
 lda #K_WHEN
 jsr iskw
 bne dc6b
 jsr next
dc6b: lda #$08
 sta EBLANK
 jmp dc0
dc7: cmp #K_OCCURS
 bne dc7b
 jmp docc
dc7b: cmp #K_REDEFINES
 bne dc7c
 jmp dred
dc7c: cmp #K_SIGN
 bne dc7e
 jsr optis
 jsr next
dc7f: lda #K_LEADING
 jsr iskw
 bne dsg1
 lda #$08
 sta ESIGN
 bne dsg2
dsg1: lda #K_TRAILING
 jsr iskw
 beq dsg2
 jmp dcerr
dsg2: jsr next
 lda #K_SEPARATE
 jsr iskw
 bne dsg4
 lda ESIGN
 ora #$10
 sta ESIGN
 jsr next
 lda #K_CHARACTER
 jsr iskw
 beq dsg5
dsg4: jsr unget
dsg5: jmp dc0
; V2.4: LEADING/TRAILING sem SIGN; IS solto (IS GLOBAL, IS EXTERNAL)
dc7e: cmp #K_LEADING
 beq dc7f
 cmp #K_TRAILING
 beq dc7f
 cmp #K_IS
 bne dc7d
 ; IS GLOBAL / IS EXTERNAL: a palavra depois do IS e ignorada (um programa so)
 jsr next
 jmp dc0
dc7d: jmp dcerr
; VALUE literal/figurativa
valcl: jsr litval
 bcc vc1
 lda #<mlit
 ldx #>mlit
 jmp cerr
vc1: rts
; literal no simbolo atual -> EVTY (1 alfa, 2 numerico, 3 figurativa EVDL/H, 4 ALL), EVBUF/EVLEN/EVSCL. C=1 se nao e literal
; valor do numero inteiro em TB (ate 255)
numval: lda #0
 sta X0
 ldx #0
nv1: cpx TL
 beq nv2
 lda X0
 asl a
 sta X1
 asl a
 asl a
 clc
 adc X1
 sta X1
 lda TB,x
 and #$0F
 clc
 adc X1
 sta X0
 inx
 jmp nv1
nv2: lda X0
 rts
; V1.6: VALUE "texto" sem PIC vira PIC X(tamanho do texto)
vpic: ldy #0
 lda EVLEN
vp1: cmp #100
 bcc vp2
 sbc #100
 iny
 bne vp1
vp2: sty TB+2
 ldy #0
vp3: cmp #10
 bcc vp4
 sbc #10
 iny
 bne vp3
vp4: ora #$30
 sta TB+4
 tya
 ora #$30
 sta TB+3
 lda TB+2
 ora #$30
 sta TB+2
 lda #$58
 sta TB
 lda #$28
 sta TB+1
 lda #$29
 sta TB+5
 lda #6
 sta TL
 jsr pic
 lda #1
 sta EPIC
 rts
; V1.6: USAGE BINARY, COMP-4, COMP-5 = COMP. C=0 se o simbolo atual e um deles
ubin: .byte 6,$42,$49,$4E,$41,$52,$59
uc4: .byte 6,$43,$4F,$4D,$50,$2D,$34
uc5: .byte 6,$43,$4F,$4D,$50,$2D,$35
upkd: .byte 14,$50,$41,$43,$4B,$45,$44,$2D,$44,$45,$43,$49,$4D,$41,$4C
usgn: .byte 6,$53,$49,$47,$4E,$45,$44
uusg: .byte 8,$55,$4E,$53,$49,$47,$4E,$45,$44
ubch: .byte 11,$42,$49,$4E,$41,$52,$59,$2D,$43,$48,$41,$52
ubsh: .byte 12,$42,$49,$4E,$41,$52,$59,$2D,$53,$48,$4F,$52,$54
ublg: .byte 11,$42,$49,$4E,$41,$52,$59,$2D,$4C,$4F,$4E,$47
upim: .byte $53,$39,$28,$30,$29
; V1.8: nome CONSTANT [AS] literal: item com PIC tirada do literal e VALUE
scon: .byte 8,$43,$4F,$4E,$53,$54,$41,$4E,$54
sas: .byte 2,$41,$53
DCZ: .byte 0
L78: .byte 0
dccon: jsr next
 lda TT
 cmp #T_ID
 bne dcc1
 lda #<sas
 ldx #>sas
 jsr tcmpp
 bne dcc1
 jsr next
dcc1: jsr valcl
 ldx #0
 lda EVTY
 cmp #1
 bne dcc2
 lda #$58
 jsr dcpc
 lda EVLEN
 jsr dcpn
 jmp dcc9
dcc2: cmp #2
 beq dcc2b
 jmp dcerr
; V2.4: constante 78 inteira: guarda o valor (para OCCURS nome TIMES)
dcc2b: lda EVSCL
 ora EVNEG
 bne dcc2c
 jsr numv16
 bcs dcc2c
 ldx C78N
 cpx #7
 bcs dcc2c
 txa
 asl a
 asl a
 tay
 lda ESYML
 sta C78T,y
 lda ESYMH
 sta C78T+1,y
 lda X0
 sta C78T+2,y
 lda X1
 sta C78T+3,y
 inc C78N
dcc2c: ldx #0
 lda EVNEG
 beq dcc3
 lda #$53
 jsr dcpc
dcc3: lda EVLEN
 sec
 sbc EVSCL
 beq dcc4
 pha
 lda #$39
 jsr dcpc
 pla
 jsr dcpn
dcc4: lda EVSCL
 beq dcc9
 lda #$56
 jsr dcpc
 lda #$39
 jsr dcpc
 lda EVSCL
 jsr dcpn
dcc9: stx TL
 jsr pic
 lda #1
 sta EPIC
 jmp dc0
dcpc: sta TB,x
 inx
 rts
; ( n ) em decimal
dcpn: pha
 lda #$28
 jsr dcpc
 lda #0
 sta DCZ
 pla
 ldy #$2F
 sec
dpn1: iny
 sbc #100
 bcs dpn1
 adc #100
 jsr dpnd
 ldy #$2F
 sec
dpn2: iny
 sbc #10
 bcs dpn2
 adc #10
 jsr dpnd
 ora #$30
 jsr dcpc
 lda #$29
 jmp dcpc
dpnd: pha
 tya
 cmp #$30
 bne dpn3
 lda DCZ
 beq dpn4
 tya
dpn3: jsr dcpc
 inc DCZ
dpn4: pla
 rts
usgid: lda TT
 cmp #T_ID
 bne usg9
 lda #<ubin
 ldx #>ubin
 jsr tcmpp
 beq usg0
 lda #<uc4
 ldx #>uc4
 jsr tcmpp
 beq usg0
 lda #<uc5
 ldx #>uc5
 jsr tcmpp
 beq usg0
; V2.0: PACKED-DECIMAL = COMP-3
 lda #<upkd
 ldx #>upkd
 jsr tcmpp
 bne usg1
 ldx #$20
 clc
 rts
; V2.0: SIGNED/UNSIGNED depois do USAGE: ignorados
usg1: lda #<usgn
 ldx #>usgn
 jsr tcmpp
 beq usgk
 lda #<uusg
 ldx #>uusg
 jsr tcmpp
 bne usg2
usgk: ldx EUSG
 clc
 rts
; V2.0: BINARY-CHAR/SHORT/LONG = COMP com PIC S9(3)/S9(4)/S9(9)
usg2: lda #<ubch
 ldx #>ubch
 jsr tcmpp
 bne usg3
 lda #$33
 bne usgb
usg3: lda #<ubsh
 ldx #>ubsh
 jsr tcmpp
 bne usg4
 lda #$34
 bne usgb
usg4: lda #<ublg
 ldx #>ublg
 jsr tcmpp
 bne usg5
 lda #$39
 bne usgb
; V2.5: BINARY-DOUBLE = COMP com PIC S9(18)
usg5: lda #<ubdb
 ldx #>ubdb
 jsr tcmpp
 bne usg9
 ldx #5
usg6: lda updb,x
 sta TB,x
 dex
 bpl usg6
 lda #6
 sta TL
 bne usgc
usgb: pha
 ldx #4
usgb1: lda upim,x
 sta TB,x
 dex
 bpl usgb1
 pla
 sta TB+3
 lda #5
 sta TL
usgc: jsr pic
 lda #1
 sta EPIC
usg0: ldx #$80
 clc
 rts
usg9: sec
 rts
ubdb: .byte 13,$42,$49,$4E,$41,$52,$59,$2D,$44,$4F,$55,$42,$4C,$45
updb: .byte $53,$39,$28,$31,$38,$29
wfid: .byte 11,$46,$55,$4E,$43,$54,$49,$4F,$4E,$2D,$49,$44
tcmpp: sta W
 stx W+1
 ldy #0
 lda (W),y
 cmp TL
 bne tcp9
 tay
tcp1: lda (W),y
 cmp TB-1,y
 bne tcp9
 dey
 bne tcp1
tcp9: rts
; fim da entrada: fecha grupos, aloca
dend: lda ESYML
 sta SP_
 lda ESYMH
 sta SP_+1
 ldy #1
 lda ELVL
 sta (SP_),y
 ldy #4
 lda OP
 sta (SP_),y
 iny
 lda OP+1
 sta (SP_),y
 lda EPIC
 bne dn3
 lda EVTY
 cmp #1
 bne dngr
 lda ELVL
 cmp #77
 beq dnvp
 sta VPL
 lda SP_
 sta VPSL
 lda SP_+1
 sta VPSH
 lda OP
 sta VPA
 lda OP+1
 sta VPA+1
 lda EVLEN
 sta VPN
dnvp: jsr vpic
 jmp dn3
dngr: ; grupo
 lda ELVL
 cmp #77
 beq dnpic
 lda EVTY
 beq dngr2
 ; V2.5: grupo com VALUE figurativa (ZEROS, SPACES...): os filhos sem VALUE recebem a figurativa
 cmp #3
 bne dnsup3
 lda ELVL
 sta GFL
 lda EVDL
 sta GFDL
 lda EVDH
 sta GFDH
dngr2: ldy #2
 lda #C_GRP
 sta (SP_),y
 jsr mkext
 ldx LVSP
 cpx #48
 bcs dnfund
 lda ELVL
 sta LVST,x
 lda SP_
 sta LVST+1,x
 lda SP_+1
 sta LVST+2,x
 inx
 inx
 inx
 stx LVSP
 jmp mkidx
dnsup3: jmp nsup
dnfund: lda #<mniv2
 ldx #>mniv2
 jmp cerrn
dnpic: lda #<mpic77
 ldx #>mpic77
 jmp cerr
; elementar
dn3: lda EINDX
 beq dn3x
 lda #C_NUM
 sta PCLS
 lda #4
 sta N9
 lda #0
 sta PSCL
 sta PSGN
 sta EJUST
 sta EBLANK
 lda #$80
 sta EUSG
dn3x: lda EUSG
 beq dn3u
 lda PCLS
 cmp #C_NUM
 beq dn3c
 lda #<musg
 ldx #>musg
 jmp cerrn
dn3c: lda N9
 ldy #10
 sta (SP_),y
 lda EUSG
 bmi dn3bin
 ; COMP-3: n/2+1 bytes
dn3p: lda #64
 ora MODX
 sta MODX
 lda N9
 lsr a
 clc
 adc #1
 jmp dn3l
dn3bin: lda N9
 cmp #10
 bcc dn3b2
 ; V2.3: COMP com 10 a 18 digitos e guardado como COMP-3 (mesmos valores; so o formato na memoria muda)
 lda #$20
 sta EUSG
 bne dn3p
dn3b2: cmp #5
 lda #2
 bcc dn3l
 lda #4
dn3l: sta PLENL
 lda #0
 sta PLENH
 jmp dn3u
dn3u: lda PCLS
 cmp #C_NED
 beq dn3m
 cmp #C_AED
 bne dn3t
dn3m: ; mascara depois do nome: [flutuante][codigos]
 ldx #0
dn3m1: stx X5
 lda MASKB,x
 cmp #$24
 bne dn3m2
 lda CURCH
 bne dn3m2
 lda #$24
dn3m2:
 jsr sxb
 ldx X5
 inx
 dex
 cpx MLEN
 inx
 bcc dn3m1
 lda ESYML
 sta SP_
 lda ESYMH
 sta SP_+1
dn3t: lda PCLS
 cmp #C_NUM
 bne dn3s9
 lda EUSG
 bne dn3s9
 ; V1.7: numerico DISPLAY: bits $08 (LEADING) e $10 (SEPARATE) do SIGN; separado ocupa 1 byte
 lda PSGN
 beq dn3s8
 lda ESIGN
 and #$10
 beq dn3s7
 inc PLENL
 bne dn3s7
 inc PLENH
dn3s7: lda ESIGN
 beq dn3s8
 pha
 lda #32
 ora MODX
 sta MODX
 pla
dn3s8: sta EBLANK
 lda #0
 sta EJUST
dn3s9: jsr fdbin
 ldy #2
 lda PCLS
 ora PSGN
 ora EJUST
 ora EBLANK
 ora EUSG
 sta (SP_),y
 iny
 lda PSCL
 sta (SP_),y
 iny
 iny
 iny
 lda PLENL
 sta (SP_),y
 iny
 lda PLENH
 sta (SP_),y
 ; descritor temporario do item e valor inicial (MOVE feito pela propria biblioteca)
 jsr mkdd
 lda PCLS
 cmp #C_NED
 beq dn3e
 cmp #C_AED
 bne dn3f
dn3e: lda #C_ALN
 sta TDD+4
dn3f:
 ; V2.3: confere o tamanho antes de encher o campo (encher primeiro passava por cima da COBRT.LIB: ERRO INTERNO)
 lda OP
 clc
 adc PLENL
 lda OP+1
 adc PLENH
 bcs dn3g
 cmp ELIM
 bcc dn3h
dn3g: jmp dngrd
dn3h: lda EVTY
 bne dn4
 lda RDSP
 beq dn3n
 jmp dn5x
dn3n: lda OP+1
 cmp GVH
 bcc dn3sk
 bne dn3n0
 lda OP
 cmp GVL
 bcs dn3n0
dn3sk: jmp dn5x
dn3n0: lda GFDH
 beq dn3n1
 lda ELVL
 cmp #50
 bcs dn3gx
 cmp GFL
 beq dn3gx
 bcc dn3gx
 ; enche os bytes com a figurativa (como no grupo), mesmo se o filho e numerico
 lda #C_ALN
 sta TDD+4
 lda GFDL
 ldx GFDH
 jmp dn5
dn3gx: lda #0
 sta GFDH
dn3n1: ldy #2
 lda (SP_),y
 and #7
 cmp #C_NUM
 bne dn3b
 lda #<R_d_zero
 ldx #>R_d_zero
 jmp dn5
dn3b: lda #<R_d_space
 ldx #>R_d_space
 jmp dn5
dn4: cmp #3
 bne dn4b
 lda EVDL
 ldx EVDH
 jmp dn5
dn4b: lda #<EVBUF
 sta TDL
 lda #>EVBUF
 sta TDL+1
 lda EVLEN
 sta TDL+2
 lda #0
 sta TDL+3
 sta TDL+5
 sta TDL+6
 sta TDL+7
 lda EVTY
 cmp #2
 bne dn4c
 lda #C_NUM
 ora EVNEG
 sta TDL+4
 lda EVSCL
 sta TDL+5
 jmp dn4d
dn4c: ldx #C_ALN
 cmp #4
 bne dn4e
 ldx #C_FIG
dn4e: stx TDL+4
dn4d: lda #<TDL
 ldx #>TDL
dn5: sta R_D1
 stx R_D1+1
 lda #<TDD
 sta R_D2
 lda #>TDD
 sta R_D2+1
 jsr cmvc
 ; avanca o ponteiro de dados
dn5x: lda OP
 sta W
 clc
 adc PLENL
 sta OP
 lda OP+1
 sta W+1
 adc PLENH
 ; V2.3: campo que passa de $FFFF dava volta no endereco e ERRO INTERNO (PIC X(32760)); agora PROGRAMA GRANDE DEMAIS
 bcs dngrd
 sta OP+1
 cmp ELIM
 bcc dn6
dngrd: lda #<mgrd
 ldx #>mgrd
 jmp cerrn
dn6: lda PLENL
 sta RLEN
 lda PLENH
 sta RLEN+1
 lda EOCCL
 sta RCNT
 lda EOCCH
 sta RCNT+1
 jsr occrep
 jsr mkext
 jmp mkidx
; MOVE da biblioteca em tempo de compilacao: preserva $D0-$DF do compilador
cmvc: ldx #15
cmv1: lda $D0,x
 sta ZMSAVE,x
 dex
 bpl cmv1
 jsr R_mvcore
 ldx #15
cmv2: lda ZMSAVE,x
 sta $D0,x
 dex
 bpl cmv2
 rts
; descritor TDD a partir da entrada SP_
mkdd: ldy #4
 lda (SP_),y
 sta TDD
 iny
 lda (SP_),y
 sta TDD+1
 iny
 lda (SP_),y
 sta TDD+2
 iny
 lda (SP_),y
 sta TDD+3
 ldy #2
 lda (SP_),y
 sta TDD+4
 iny
 lda (SP_),y
 sta TDD+5
 ldy #10
 lda (SP_),y
 sta TDD+6
 iny
 lda (SP_),y
 sta TDD+7
 rts
; fecha grupos com nivel >= A ; closeall fecha todos
closeall: lda #0
; fecha grupos de nivel >= A e REDEFINES abertos de nivel >= A
dclose: sta DCLV
dcl1: ldx RDSP
 beq dcl9
 lda RDS-3,x
 cmp DCLV
 bcc dcl9
 jsr closegrp
 ldx RDSP
 lda OP
 cmp RDS-2,x
 lda OP+1
 sbc RDS-1,x
 bcs dcl2
 lda RDS-2,x
 sta OP
 lda RDS-1,x
 sta OP+1
dcl2: dex
 dex
 dex
 stx RDSP
 jmp dcl1
dcl9: jsr vpconv
 lda DCLV
closegrp: sta X4
cg1: ldx LVSP
 beq cg9
 lda LVST-3,x
 cmp X4
 bcc cg9
 lda LVST-2,x
 sta W
 lda LVST-1,x
 sta W+1
 ldy #4
 lda OP
 sec
 sbc (W),y
 ldy #6
 sta (W),y
 ldy #5
 lda OP+1
 sbc (W),y
 ldy #7
 sta (W),y
 jsr grpocc
 ldx LVSP
 dex
 dex
 dex
 stx LVSP
 jmp cg1
cg9: rts
; V1.6: grupo com VALUE "texto": o item foi feito X(n); se o proximo item e filho (nivel maior, ate 49),
; ele volta a ser grupo no mesmo endereco e os filhos dentro do texto nao recebem valor inicial proprio
VPL: .byte 0
VPSL: .byte 0
VPSH: .byte 0
VPA: .word 0
VPN: .byte 0
GVL: .byte 0
GFL: .byte 0
GFDL: .byte 0
GFDH: .byte 0
GVH: .byte 0
vpconv: lda VPSH
 beq vpc9
 lda DCLV
 cmp #50
 bcs vpc8
 cmp VPL
 bcc vpc8
 beq vpc8
 ldx LVSP
 cpx #48
 bcs vpc8
 lda VPL
 sta LVST,x
 lda VPSL
 sta LVST+1,x
 sta W
 lda VPSH
 sta LVST+2,x
 sta W+1
 inx
 inx
 inx
 stx LVSP
 ldy #2
 lda #C_GRP
 sta (W),y
 lda VPA
 sta OP
 clc
 adc VPN
 sta GVL
 lda VPA+1
 sta OP+1
 adc #0
 sta GVH
vpc8: lda #0
 sta VPSH
vpc9: rts
; ================= PICTURE em TB/TL -> PCLS, PLENL/H, PSCL, PSGN
pic: lda CURCH
 beq picc9
 ldx TL
picc1: dex
 bmi picc9
 lda TB,x
 cmp CURCH
 bne picc1
 lda #$24
 sta TB,x
 bne picc1
picc9: lda DPCH
 cmp #$2C
 bne pic0
 ldx TL
pcsw: dex
 bmi pic0
 lda TB,x
 cmp #$2E
 beq pcsw1
 cmp #$2C
 bne pcsw
 lda #$2E
 bne pcsw2
pcsw1: lda #$2C
pcsw2: sta TB,x
 jmp pcsw
pic0: lda #0
 sta MLEN
 sta MOVF
 sta MASKB
 sta PLENL
 sta PLENH
 sta PSCL
 sta PSGN
 sta N9
 sta NXA
 sta NA
 sta NED
 sta AFTV
 sta NP
 ldx #0
pc1: cpx TL
 bne pc2
 jmp pcend
pc2: lda TB,x
 sta X2
 inx
 ; repeticao (n)
 lda #1
 sta REPL
 lda #0
 sta REPH
 cpx TL
 bcs pc4
 lda TB,x
 cmp #$28
 bne pc4
 inx
 lda #0
 sta REPL
pc3: cpx TL
 bcs pcerr
 lda TB,x
 inx
 cmp #$29
 beq pc4
 cmp #$30
 bcc pcerr
 cmp #$3A
 bcs pcerr
 and #$0F
 pha
 ; REP = REP*10 + d
 lda REPL
 asl a
 sta X3
 lda REPH
 rol a
 sta X4
 lda X3
 asl a
 sta X5
 lda X4
 rol a
 sta X1
 lda X5
 asl a
 sta X5
 lda X1
 rol a
 sta X1
 lda X5
 clc
 adc X3
 sta REPL
 lda X1
 adc X4
 sta REPH
 pla
 clc
 adc REPL
 sta REPL
 bcc pc3
 inc REPH
 jmp pc3
pcerr: lda #<mpic
 ldx #>mpic
 jmp cerr
pc4: lda X2
 cmp #$39
 bne pc5
 lda REPL
 clc
 adc N9
 sta N9
 lda AFTV
 beq pcadd
 lda REPL
 clc
 adc PSCL
 sta PSCL
 jmp pcadd
pc5: cmp #$58
 bne pc6
 inc NXA
 jmp pcadd
pc6: cmp #$41
 bne pc7
 inc NA
 jmp pcadd
pc7: cmp #$53
 bne pc8
 lda #$40
 sta PSGN
 jmp pc1
pc8: cmp #$56
 bne pc9
 lda #1
 sta AFTV
 lda #$56
 jsr mput
 jmp pc1
pc9: cmp #$50
 bne pc9e
 ; V1.7: P = posicao decimal suposta (escala), nao ocupa espaco
 lda N9
 bne pcp1
 lda #$80
 ora NP
 sta NP
pcp1: lda NP
 clc
 adc REPL
 sta NP
 jmp pc1
pc9e: ldy #10
pc9a: cmp edtab,y
 beq pced
 dey
 bpl pc9a
 cmp #$43
 beq pccr
 cmp #$44
 bne pcerr
pccr: inc NED
 inx
 lda #2
 sta REPL
 lda #0
 sta REPH
 jmp pcadd
pced: inc NED
pcadd: lda X2
 cmp #$43
 beq pmcr
 cmp #$44
 beq pmdb
 lda REPH
 beq pma1
 lda #1
 sta MOVF
 jmp pma3
pma1: ldy REPL
pma2: tya
 beq pma3
 pha
 lda X2
 jsr mput
 pla
 tay
 dey
 jmp pma2
pmcr: lda #$63
 jsr mput
 lda #$72
 jmp pma4
pmdb: lda #$64
 jsr mput
 lda #$62
pma4: jsr mput
pma3: lda PLENL
 clc
 adc REPL
 sta PLENL
 lda PLENH
 adc REPH
 sta PLENH
 jmp pc1
edtab: .byte $5A,$2A,$2C,$2E,$2B,$2D,$42,$30,$2F,$24,$50
pcend: lda NED
 beq pce1
 lda NP
 beq pcen1
 jmp nsup
pcen1: jmp pced0
pce1: lda NXA
 bne pcx
 lda NA
 beq pce2
 lda N9
 bne pcx
 lda #C_ALP
 jmp pce4
pce2: lda N9
 beq pcerr
 cmp #19
 bcs pcbig
 lda NP
 beq pce3
 and #$7F
 clc
 adc N9
 cmp #19
 bcs pcbig
 ldx NP
 bmi pcpl
 lda NP
 eor #$FF
 clc
 adc #1
pcpl: sta PSCL
pce3: lda #C_NUM
 sta PCLS
 rts
pcbig: lda #<mdig
 ldx #>mdig
 jmp cerr
pcx: lda #C_ALN
pce4: sta PCLS
 lda #0
 sta PSGN
 sta PSCL
 rts

; mput: acrescenta A na mascara (MASKB+1...)
mput: ldy MLEN
 cpy #120
 bcc mpu1
 ldy #1
 sty MOVF
 rts
mpu1: sta MASKB+1,y
 inc MLEN
 rts
; PICTURE editada: alfanumerica (X A com B 0 /) ou numerica (9 Z * . , B 0 / $ + - CR DB, cadeia flutuante)
pced0: lda MOVF
 beq pe0
 jmp pcerr
pe0: lda #0
 sta MASKB
 lda NXA
 ora NA
 beq pen
 ; alfanumerica editada
 ldx MLEN
pea1: lda MASKB,x
 cmp #$56
 beq peerr
 dex
 bne pea1
 lda #C_AED
 sta PCLS
 lda #0
 sta PSGN
 sta PSCL
 sta PLENH
 lda MLEN
 sta PLENL
 rts
peerr: jmp pcerr
pen: ; simbolo flutuante: $ + ou - repetido
 ldy #2
pen1: lda flch,y
 sta X2
 lda #0
 sta X3
 ldx MLEN
pen2: lda MASKB,x
 cmp X2
 bne pen3
 inc X3
pen3: dex
 bne pen2
 lda X3
 cmp #2
 bcs pen4
 dey
 bpl pen1
 jmp pen6
pen4: lda X2
 sta MASKB
 ; primeiro vira F, os outros f
 ldx #1
 lda #$46
 sta X3
pen5: lda MASKB,x
 cmp X2
 bne pen5b
 lda X3
 sta MASKB,x
 lda #$66
 sta X3
pen5b: inx
 dex
 cpx MLEN
 inx
 bcc pen5
pen6: ; tira o V, conta digitos e escala
 lda #0
 sta N9
 sta PSCL
 sta AFTV
 ldx #1
 ldy #1
pen7: dex
 cpx MLEN
 inx
 bcs pen9
 lda MASKB,x
 inx
 cmp #$50
 beq pensup
 cmp #$56
 beq penv
 cmp #$2E
 bne pen8
 inc AFTV
pen8: sta MASKB,y
 iny
 cmp #$39
 beq pend9
 cmp #$5A
 beq pend9
 cmp #$2A
 beq pend9
 cmp #$66
 bne pen7
pend9: inc N9
 lda AFTV
 beq pen7
 inc PSCL
 jmp pen7
penv: inc AFTV
 jmp pen7
pensup: jmp nsup
pen9: dey
 sty MLEN
 sty PLENL
 lda #0
 sta PLENH
 sta PSGN
 lda N9
 cmp #19
 bcc pen10
 jmp pcbig
pen10: lda #C_NED
 sta PCLS
 rts
flch: .byte $24,$2B,$2D
; sxb: acrescenta o byte A na ultima entrada da tabela (ESYM)
sxb: pha
 lda STENDL
 sta W
 lda STENDH
 sta W+1
 cmp #>SYMTE
 bcs sxer
 lda ESYML
 sta W2
 lda ESYMH
 sta W2+1
 ldy #0
 lda (W2),y
 cmp #250
 bcs sxer
 clc
 adc #1
 sta (W2),y
 pla
 sta (W),y
 iny
 lda #0
 sta (W),y
 inc STENDL
 bne sx1
 inc STENDH
sx1: rts
sxer: lda #<mtab
 ldx #>mtab
 jmp cerrn
; nivel 88: 88 nome VALUE[S] [IS|ARE] lit [THRU lit] ... .
; depois do nome: [qtd] e para cada valor: [reg1][0] ou [reg1][1][reg2]
; registro: EVTY EVLEN EVSCL EVNEG EVDL EVDH bytes...
s88: jsr next
 lda TT
 cmp #T_ID
 beq s88a
 lda #<mclau
 ldx #>mclau
 jmp cerr
s88a: jsr symadh
 lda SP_
 sta ESYML
 lda SP_+1
 sta ESYMH
 ldy #1
 lda #88
 sta (SP_),y
 ldy #4
 lda PARL
 sta (SP_),y
 iny
 lda PARH
 sta (SP_),y
 ldy #0
 lda (SP_),y
 sta C88L
 lda #0
 jsr sxb
 jsr next
 lda #K_VALUE
 jsr iskw
 beq s88b
 lda #K_VALUES
 jsr iskw
 beq s88b
 jmp dcerr
s88b: jsr next
 lda #K_IS
 jsr iskw
 beq s88c
 lda #K_ARE
 jsr iskw
 beq s88c
 jsr unget
s88c: jsr next
 jsr litval
 bcc s88d
 ; fim da lista
 ; V2.4: [WHEN SET TO] FALSE [IS] literal: grava $FF e o registro do falso depois da lista
 lda #K_WHEN
 jsr iskw
 bne s88w
 jsr next
 jsr next
 jsr next
s88w: lda #<w88f
 ldx #>w88f
 jsr tcmpid
 bne s88u
 jsr next
 lda #K_IS
 jsr iskw
 bne s88v
 jsr next
s88v: jsr litval
 bcs s88x
 lda #$FF
 jsr sxb
 jsr s88r
 jsr next
s88u: jsr unget
 lda ESYML
 sta W2
 lda ESYMH
 sta W2+1
 ldy C88L
 lda (W2),y
 bne s88z
 jmp valcl
s88z: jmp expper
s88d: jsr s88r
 jsr next
 lda #K_THRU
 jsr iskw
 beq s88e
 lda #K_THROUGH
 jsr iskw
 beq s88e
 jsr unget
 lda #0
 jsr sxb
 jmp s88f
s88e: lda #1
 jsr sxb
 jsr next
 jsr valcl
 jsr s88r
s88f: lda ESYML
 sta W2
 lda ESYMH
 sta W2+1
 ldy C88L
 lda (W2),y
 clc
 adc #1
 sta (W2),y
 jmp s88c
s88x: jmp dcerr
w88f: .byte 5,$46,$41,$4C,$53,$45
; grava o literal atual (EV*) como registro
s88r: lda EVTY
 jsr sxb
 lda EVLEN
 jsr sxb
 lda EVSCL
 jsr sxb
 lda EVNEG
 jsr sxb
 lda EVDL
 jsr sxb
 lda EVDH
 jsr sxb
 ldx #0
s88r1: cpx EVLEN
 beq s88r2
 stx X5
 lda EVBUF,x
 jsr sxb
 ldx X5
 inx
 jmp s88r1
s88r2: rts
; ================= OCCURS, REDEFINES, INDEXED BY (marco 3)
; copia o elemento (W, RLEN bytes) RCNT-1 vezes para frente a partir de OP (fora de REDEFINES)
occrep: lda RDSP
 bne orp9
 lda RCNT+1
 bne orp1
 lda RCNT
 cmp #2
 bcc orp9
orp1: lda RCNT
 sec
 sbc #1
 sta RTOT+2
 lda RCNT+1
 sbc #0
 sta RTOT+3
 lda #0
 sta RTOT
 sta RTOT+1
orp2: lda RTOT
 clc
 adc RLEN
 sta RTOT
 lda RTOT+1
 adc RLEN+1
 sta RTOT+1
 bcs orpg
 lda RTOT+2
 bne orp3
 dec RTOT+3
orp3: dec RTOT+2
 lda RTOT+2
 ora RTOT+3
 bne orp2
 ; quantos bytes: RTOT
orp4: lda RTOT
 ora RTOT+1
 beq orp9
 lda OP+1
 cmp GVH
 bcc orp4s
 bne orp4c
 lda OP
 cmp GVL
 bcc orp4s
orp4c: ldy #0
 lda (W),y
 sta (OP),y
orp4s: inc W
 bne orp5
 inc W+1
orp5: inc OP
 bne orp6
 inc OP+1
 lda OP+1
 cmp ELIM
 bcs orpg
orp6: lda RTOT
 bne orp7
 dec RTOT+1
orp7: dec RTOT
 jmp orp4
orp9: rts
orpg: jmp dngrd
; grupo W fechado: se tem OCCURS proprio, repete o conteudo
grpocc: lda W
 sta W2
 lda W+1
 sta W2+1
 jsr gext
 beq gro9
 ; ultima dimensao em Y-4..Y-1: dono, quantidade
 dey
 lda (W2),y
 sta RCNT+1
 dey
 lda (W2),y
 sta RCNT
 dey
 lda (W2),y
 cmp W2+1
 bne gro9
 dey
 lda (W2),y
 cmp W2
 bne gro9
 ldy #6
 lda (W2),y
 sta RLEN
 iny
 lda (W2),y
 sta RLEN+1
 ldy #4
 lda (W2),y
 sta W
 iny
 lda (W2),y
 sta W+1
 lda X4
 pha
 jsr occrep
 pla
 sta X4
gro9: rts
; extensao da entrada ESYM: [pai lo][pai hi][dono lo,hi,qtd lo,hi]x n [n]
mkext: lda #0
 sta X0
 sta X1
 sta X5
 lda ELVL
 cmp #1
 beq mx1
 cmp #77
 beq mx1
 ldx LVSP
 beq mx1
 lda LVST-2,x
 sta X0
 lda LVST-1,x
 sta X1
mx1: lda X0
 jsr sxb
 lda X1
 jsr sxb
 lda X1
 beq mx3
 lda X0
 sta W2
 lda X1
 sta W2+1
 jsr gext
 sta X5
 asl a
 asl a
 beq mx3
 sta X3
 tya
 sec
 sbc X3
 sta X2
mx2: ldy X2
 lda (X0),y
 jsr sxb
 inc X2
 dec X3
 bne mx2
mx3: lda EOCCL
 ora EOCCH
 beq mx4
 inc X5
 lda X5
 cmp #4
 bcs mxer
 lda ESYML
 jsr sxb
 lda ESYMH
 jsr sxb
 lda EOCCL
 jsr sxb
 lda EOCCH
 jsr sxb
mx4: lda X5
 jmp sxb
mxer: lda #<mocc3
 ldx #>mocc3
 jmp cerrn
; cria as entradas dos INDEXED BY pendentes (9(4) COMP em IXBASE+2k)
mkidx: lda #0
 sta X2
mki1: lda X2
 cmp NIDXQ
 bne mki2
 rts
mki2: asl a
 asl a
 asl a
 asl a
 asl a
 tax
 lda IDXB,x
 sta TL
 ldy #0
mki3: lda IDXB+1,x
 sta TB,y
 inx
 iny
 cpy TL
 bne mki3
 jsr symadd
 lda SP_
 sta ESYML
 lda SP_+1
 sta ESYMH
 ldy #1
 lda #77
 sta (SP_),y
 iny
 lda #C_NUM+$80
 sta (SP_),y
 lda NIDX
 cmp #64
 bcs mkier
 asl a
 ldy #4
 sta (SP_),y
 iny
 lda #>IXBASE
 sta (SP_),y
 iny
 lda #2
 sta (SP_),y
 ldy #10
 lda #4
 sta (SP_),y
 inc NIDX
 inc CIX
 lda #0
 jsr sxb
 lda #0
 jsr sxb
 lda #0
 jsr sxb
 inc X2
 jmp mki1
mkier: lda #<mtab
 ldx #>mtab
 jmp cerrn
; OCCURS n [TIMES] [ASCENDING|DESCENDING [KEY] [IS] nomes] [INDEXED [BY] nomes]
docc: lda ELVL
 ; V1.4: OCCURS no nivel 01 aceito (como o GnuCOBOL)
 cmp #77
 beq docer
 jsr next
 lda TT
 cmp #T_NUM
 beq docn
 jsr c78
 bcs docer
 bcc docn2
docn: jsr numv16
 bcs docer
docn2:
 ; V2.3: OCCURS m TO n [TIMES] [DEPENDING ON nome]: reserva o maximo n
 jsr next
 lda #K_TO
 jsr iskw
 bne doc0
 jsr next
 lda TT
 cmp #T_NUM
 bne docer
 jsr numv16
 bcs docer
 jsr next
doc0: lda X0
 ora X1
 beq docer
 lda X0
 sta EOCCL
 lda X1
 sta EOCCH
 lda #K_TIMES
 jsr iskw
 beq doc1
 jsr unget
doc1: jsr next
doc1x: lda TT
 cmp #T_KW
 bne doc9
 lda TK
 cmp #K_ASCENDING
 beq doc2
 cmp #K_DESCENDING
 beq doc2
 cmp #K_INDEXED
 beq doc5
 cmp #K_DEPENDING
 bne doc9
dcdp: jsr next
 lda #K_ON
 jsr iskw
 beq dcdp
 lda TT
 cmp #T_ID
 bne docer
 ; V2.5: DEPENDING ON nome OF|IN grupo: a qualificacao e pulada
dcq: jsr next
 lda #K_OF
 jsr iskw
 beq dcq1
 lda #K_IN
 jsr iskw
 bne dcq2
dcq1: jsr next
 jmp dcq
dcq2: jmp doc1x
doc9: jsr unget
 jmp dc0
doc2: jsr next
 lda TT
 cmp #T_ID
 beq doc4
 lda #K_KEY
 jsr iskw
 beq doc2
 lda #K_IS
 jsr iskw
 beq doc2
 jmp doc1x
doc4: jsr next
 lda TT
 cmp #T_ID
 beq doc4
 jmp doc1x
doc5: jsr next
 lda #K_BY
 jsr iskw
 bne doc6
doc5b: jsr next
doc6: lda TT
 cmp #T_ID
 beq doc7
 jsr unget
 jmp doc1
doc7: lda NIDXQ
 cmp #3
 bcs docer
 asl a
 asl a
 asl a
 asl a
 asl a
 tax
 lda TL
 sta IDXB,x
 ldy #0
doc8: lda TB,y
 sta IDXB+1,x
 inx
 iny
 cpy TL
 bne doc8
 inc NIDXQ
 jmp doc5b
docer: lda #<mocc
 ldx #>mocc
 jmp cerr
; REDEFINES nome: volta OP ao endereco do item redefinido
dred: jsr next
 lda TT
 cmp #T_ID
 bne drer
 lda SP_
 pha
 lda SP_+1
 pha
 jsr symfind
 bcs drnd
drl: lda SP_
 sta W
 lda SP_+1
 sta W+1
 jsr sfnx
 bcc drl
 pla
 sta SP_+1
 pla
 sta SP_
 ldy #1
 lda (W),y
 cmp ELVL
 bne drer
 ldx RDSP
 cpx #9
 bcs drer
 lda ELVL
 sta RDS,x
 lda OP
 sta RDS+1,x
 lda OP+1
 sta RDS+2,x
 inx
 inx
 inx
 stx RDSP
 ldy #4
 lda (W),y
 sta OP
 iny
 lda (W),y
 sta OP+1
 jmp dc0
drnd: lda #<mndef
 ldx #>mndef
 jmp cerr
drer: lda #<mred
 ldx #>mred
 jmp cerr
; V1.9: monta a lista de trechos do COBOL.OVL (uma vez por compilacao; guarda MYS)
RUNC: .byte 0
RTL: .byte 0
RTH: .byte 0
RTSL: .byte 0
RTSH: .byte 0
mkrun: lda MYSL
 sta RTSL
 lda MYSH
 sta RTSH
 ldx #0
 stx NRUN
 lda OVSL
 sta RSL
 sta MYSL
 lda OVSH
 sta RSH
 sta MYSH
 lda #1
 sta RN
 lda #OVLNP-1
 sta RUNC
mkr1: lda RUNC
 beq mkr9
 lda MYSL
 clc
 adc #1
 sta RTL
 lda MYSH
 adc #0
 sta RTH
 jsr nxsec
 ldx NRUN
 lda MYSL
 cmp RTL
 bne mkr2
 lda MYSH
 cmp RTH
 bne mkr2
 inc RN,x
 jmp mkr3
mkr2: inx
 cpx #NRMX
 bcs mkrov
 stx NRUN
 lda MYSL
 sta RSL,x
 lda MYSH
 sta RSH,x
 lda #1
 sta RN,x
mkr3: dec RUNC
 jmp mkr1
mkrov: lda #0
 sta NRUN
 beq mkrx
mkr9: inc NRUN
mkrx: lda RTSL
 sta MYSL
 lda RTSH
 sta MYSH
 rts
; V2.4: voltou da parte A (fase 1 tem espaco)
rnsym: lda TT
 cmp #T_ID
 bne rns9
 jsr symfind
 bcs rns9
 ldy #4
 lda (SP_),y
 ldy #6
 clc
 adc (SP_),y
 sta X4
 ldy #5
 lda (SP_),y
 ldy #7
 adc (SP_),y
 sta X5
 ldy #5
 lda (SP_),y
 tax
 dey
 lda (SP_),y
 clc
 rts
rns9: sec
 rts
; V2.4: constante 78 pelo nome -> X0/X1 (C=0); a tabela vale so na fase 1 ($0C60: qtd, $0C61: 7 x [entrada, valor])
C78N = $0C60
C78T = $0C61
c78: cmp #T_ID
 bne c78e
 jsr symfind
 bcs c78e
 ldx C78N
c781: dex
 bmi c78e
 txa
 asl a
 asl a
 tay
 lda C78T,y
 cmp SP_
 bne c781
 lda C78T+1,y
 cmp SP_+1
 bne c781
 lda C78T+2,y
 sta X0
 lda C78T+3,y
 sta X1
 clc
 rts
c78e: sec
 rts
