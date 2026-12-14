; ================= Parte 5 (marco 3): DISPLAY/ACCEPT com posicao, ERASE, ACCEPT FROM DATE/DAY/TIME,
; INSPECT, STRING, UNSTRING e a juncao dos modulos opcionais da biblioteca
; modelo do bloco de parametros: TPV = valor, TPK = tipo (0 byte, 1 descritor do operando TPV, 2 palavra zero)
TPV = $0E80
TPK = $0EC0
TPMAX = 64
TPN: .byte 0
TPI: .byte 0
TPA: .word 0
ITC: .byte 0
PKW: .byte 0
PSG: .byte 0
ADK: .byte 0
AOP: .byte 0
AOI: .byte 0
CKND: .byte 0
CNTI: .byte 0
PATI: .byte 0
BYI: .byte 0
BAK: .byte 0
BAI: .byte 0
ICLN: .byte 0
GPOS: .byte 0
GK: .byte 0
UAL: .byte 0
MODU: .byte 0
MDI: .byte 0
MPG: .byte 0
MDL: .byte 0
MVN: .byte 0
MVY: .byte 0
MHI: .byte 0
MBS: .byte 0
MMK: .byte 0
MSM: .byte 0
MPASS: .byte 0
mlong: .asc "COMANDO GRANDE DEMAIS"
 .byte 0
mpos: .asc "POSICAO INVALIDA"
 .byte 0
; ---- modelo
tpres: lda #0
 sta TPN
 rts
tpb: ldx TPN
 cpx #TPMAX
 bcs tpful
 sta TPV,x
 lda #0
tpk: sta TPK,x
 inc TPN
 rts
tpz: ldx TPN
 cpx #TPMAX
 bcs tpful
 lda #2
 bne tpk
tpo: lda NOPS
 sec
 sbc #1
tpx: ldx TPN
 cpx #TPMAX
 bcs tpful
 sta TPV,x
 lda #1
 bne tpk
tpful: lda #<mlong
 ldx #>mlong
 jmp cerr
; proximo simbolo tem de ser operando -> modelo
topnd: jsr next
 jsr operand
 bcs topn9
 jmp tpo
topn9: jmp opinv
; [IN] operando -> modelo
inop: jsr next
 lda #K_IN
 jsr iskw
 bne inop1
 jsr next
inop1: jsr operand
 bcs topn9
 jmp tpo
; usa o modulo A (bit)
usem: ora MODU
 sta MODU
 rts
; descritores, JSR A/X e o bloco de parametros
tpemit: sta TPA
 stx TPA+1
 jsr fixops
 lda #$20
 jsr emit
 lda TPA
 ldx TPA+1
 jsr emitw
 ldx #0
te1: cpx TPN
 beq te9
 stx TPI
 lda TPK,x
 beq te2
 cmp #2
 beq te3
 lda TPV,x
 tax
 jsr opw
 jmp te4
te2: lda TPV,x
 jsr emit
 jmp te4
te3: lda #0
 jsr emit
 lda #0
 jsr emit
te4: ldx TPI
 inx
 jmp te1
te9: rts
; ---- posicao: ( linha , coluna ) -> palavra 1 + 2 x [tipo][lo][hi]
; tipo 0 numero (a partir de 1), 1 LIN/COL +- n, 2 campo
pospec: lda #1
 jsr tpb
 lda #0
 jsr tpb
 lda #K_LIN
 sta PKW
 jsr psp1
 lda #K_COL
 sta PKW
 jsr psp1
 jsr next
 lda TT
 cmp #T_RP
 bne pserr
 rts
pserr: lda #<mpos
 ldx #>mpos
 jmp cerr
psp1: jsr next
 lda PKW
 jsr iskw
 bne kps5
 ; LIN / COL [+|- n]
 jsr next
 lda TT
 cmp #T_PLUS
 beq kps2
 cmp #T_MIN
 beq kps3
 cmp #T_NUM
 bne kps1
 jsr pnum
 lda PSG
 beq pserr
 lda X0
 jmp kps4
kps1: jsr unget
 lda #0
 sta X0
 beq kps4
kps2: jsr next
 jsr pnum
 lda PSG
 bne pserr
 lda X0
 jmp kps4
kps3: jsr next
 jsr pnum
 lda PSG
 bne pserr
 lda #0
 sec
 sbc X0
kps4: pha
 lda #1
 jsr tpb
 pla
 jsr tpb
 lda #0
 jmp tpb
kps5: lda TT
 cmp #T_NUM
 bne kps6
 jsr pnum
 lda PSG
 bne pserr
 lda #0
 jsr tpb
 lda X0
 jsr tpb
 lda #0
 jmp tpb
kps6: cmp #T_ID
 bne pserr
 jsr operand
 bcs pserr
 lda #2
 jsr tpb
 jmp tpo
; numero inteiro do simbolo atual (sinal colado em PSG: 1 se +, 2 se -) -> X0 (ate 255)
pnum: lda TT
 cmp #T_NUM
 bne pserr
 lda #0
 sta PSG
 ldx #0
 lda TB
 cmp #$2B
 beq pn1
 cmp #$2D
 bne pn2
 inc PSG
pn1: inc PSG
 inx
pn2: jsr numv16x
 bcs pserr
 lda X1
 bne pserr
 lda PSG
 cmp #2
 bne pn3
 lda #0
 sec
 sbc X0
 sta X0
 lda #1
 sta PSG
pn3: rts
; ---- DISPLAY {(lin, col) | ERASE | operando}... [UPON nome] [WITH NO ADVANCING]
sdisp: jsr tpres
 lda #0
 sta DFLG
 sta ITC
 jsr tpb
sd1: jsr next
 lda TT
 cmp #T_LP
 bne sd1b
 jsr pospec
 lda #1
 sta DFLG
 inc ITC
 jmp sd1
sd1b: lda #K_ERASE
 jsr iskw
 bne sd1c
 lda #0
 jsr tpb
 lda #0
 jsr tpb
 inc ITC
 jmp sd1
sd1c: jsr operand
 bcs sd2
 jsr tpo
 inc ITC
 jmp sd1
sd2: lda #K_UPON
 jsr iskw
 bne sd2b
 jsr next
 jsr next
sd2b: lda #K_WITH
 jsr iskw
 bne sd3
 jsr next
sd3: lda #K_NO
 jsr iskw
 bne sd4
 lda #K_ADVANCING
 jsr expkw
 lda #1
 sta DFLG
 jsr next
sd4: jsr unget
 lda ITC
 bne sd5
 jmp opinv
sd5: sta TPV
 lda DFLG
 jsr tpb
 lda #<R_r_disp
 ldx #>R_r_disp
 jmp tpemit
; ---- ACCEPT nome | ACCEPT nome FROM DATE/DAY/TIME | ACCEPT (lin, col) nome [WITH opcoes]
sacc: jsr tpres
 jsr next
 lda TT
 cmp #T_LP
 bne ksa1
 jmp sac2
ksa1: cmp #T_ID
 beq ksa5
 jmp opinv
ksa5: jsr operand
 jsr next
 lda #K_FROM
 jsr iskw
 bne ksa6
 jsr next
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
 jmp opinv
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
ksa6: jsr unget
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
 lda AOP
 jsr tpb
 lda #2
 jsr usem
 lda #<R_r_acp
 ldx #>R_r_acp
 jmp tpemit
acok: .byte K_PROMPT,K_UPDATE,K_AUTO_SKIP,K_BEEP,K_LENGTH_CHECK,K_SPACE_FILL,K_ZERO_FILL,K_LEFT_JUSTIFY,K_RIGHT_JUSTIFY,K_TRAILING_SIGN,0
acob: .byte 1,2,4,8,16,0,0,0,0,0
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
ksi20: lda #K_REPLACING
 jsr iskw
 beq ksi21
 jmp opinv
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
 lda #K_DELIMITED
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
 lda #0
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
; ---- junta ao programa os modulos opcionais usados (lidos do COBOL.OVL), cada um numa pagina nova
; relocacao: lista de distancias (1-254) ate o proximo byte alto a corrigir; 255 = so andar 255; 0 = fim
; V1.3: os modulos que somam ate 8 paginas (a maior soma possivel) rodam em $6800-$6FFF, livre durante o programa
; ($6000-$67FF sao os buffers dos arquivos abertos). Ficam no fim do .COM e o carregador copia para $6800.
modld: lda #0
 sta R_LMVN
 sta MHI
 sta MBS
 lda MODU
 bne mo0
 rts
mo0: ldx #31
mh1: stx MMK
 txa
 and MODU
 cmp MMK
 bne mh4
 lda #0
 sta MSM
 ldy #0
mh2: lda md_bit,y
 and MMK
 beq mh3
 lda MSM
 clc
 adc md_ns,y
 sta MSM
mh3: iny
 cpy #MODN
 bne mh2
 lda MSM
 cmp #9
 bcs mh4
 cmp MBS
 bcc mh4
 beq mh4
 sta MBS
 lda MMK
 sta MHI
mh4: dex
 bne mh1
 lda MYSL
 pha
 lda MYSH
 pha
 lda #0
 sta MPASS
 jsr mlp
 lda MHI
 beq mo9
 lda OP
 beq mo1
 lda #0
 sta OP
 inc OP+1
mo1: lda OP+1
 sta R_LMVS
 lda #$FF
 sta MPASS
 jsr mlp
 ; paginas a copiar = do inicio do primeiro movido ao fim do ultimo (nunca passa de $BFFF)
 lda OP
 cmp #1
 lda OP+1
 adc #0
 sec
 sbc R_LMVS
 sta R_LMVN
mo9: pla
 sta MYSH
 pla
 sta MYSL
 rts
mlp: ldx #0
ml1: stx MDI
 lda md_bit,x
 and MODU
 beq ml1n
 lda md_bit,x
 and MHI
 beq ml1c
 lda MPASS
 bne ml1b
ml1n: jmp ml9
ml1c: lda MPASS
 bne ml1n
ml1b: lda OP
 beq ml2
 lda #0
 sta OP
 inc OP+1
ml2: lda OP+1
 sta MPG
 sta X5
 clc
 adc md_ns,x
 bcs mlbig
 ldy MPASS
 beq ml2a
 cmp #$C1
 bcc ml3
 bcs mlbig
ml2a: cmp #LIBPG+1
 bcc ml3
mlbig: lda #<mgrd
 ldx #>mgrd
 jmp cerrn
ml3: lda OVSL
 clc
 adc #OVLN1+OVLN2
 sta MYSL
 lda OVSH
 adc #0
 sta MYSH
 lda MYSL
 clc
 adc md_sec,x
 sta MYSL
 bcc ml4
 inc MYSH
ml4: lda md_ns,x
 sta X4
 jsr ovrd
 ldx MDI
 lda MPG
 ldy MPASS
 beq ml4a
 ; roda em $6800 + (pagina no .COM - primeira pagina movida): a copia do carregador e pagina por pagina
 sec
 sbc R_LMVS
 clc
 adc #$68
ml4a: sec
 sbc #$A0
 sta MDL
 ; W = inicio-1, W2 = lista de relocacao
 lda #$FF
 sta W
 ldy MPG
 dey
 sty W+1
 lda md_ll,x
 sta W2
 lda MPG
 clc
 adc md_lh,x
 sta W2+1
 ldy #0
mr1: lda (W2),y
 inc W2
 bne mr2
 inc W2+1
mr2: cmp #0
 beq mr5
 cmp #$FF
 bne mr3
 clc
 adc W
 sta W
 bcc mr1
 inc W+1
 jmp mr1
mr3: clc
 adc W
 sta W
 bcc mr4
 inc W+1
mr4: lda (W),y
 clc
 adc MDL
 sta (W),y
 jmp mr1
 ; vetores da biblioteca
mr5: lda md_vn,x
 sta MVN
 lda md_v0,x
 sta MVY
mv1: lda MVN
 beq mv9
 lda MVY
 asl a
 tay
 lda md_vec,y
 sta W
 lda md_vec+1,y
 sta W+1
 ldy #2
 lda (W),y
 clc
 adc MDL
 sta (W),y
 inc MVY
 dec MVN
 jmp mv1
mv9: ldx MDI
 lda md_ll,x
 sta OP
 lda MPG
 clc
 adc md_lh,x
 sta OP+1
ml9: ldx MDI
 inx
 cpx #MODN
 beq ml10
 jmp ml1
ml10: rts
