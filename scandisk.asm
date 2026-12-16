; SCANDISK.COM - tela grafica: le os 560 setores, desenha um bloco por setor (35 trilhas x 16 setores)
COUT = $FDED
HOME = $FC58
SCAN = $F043
TRK = $03AC
BADL = $03AD
BADH = $03AE
SEC = $03AF
TRKB = $03B0
ST = $03B1
XC = $03B2
BYB = $03B3
KK = $03B4
PB = $03B5
CAN = $03B6
NLST = $03B7
BADLST = $7E00
LSTL = $03B8
LSTH = $03B9
CURL = $03BA
CURH = $03BB
SRL = $03BC
SRH = $03BD
DSL = $03BE
DSH = $03BF
NN = $03C0
KD = $03C1
JD = $03C2
GPL = $03C3
GPH = $03C4
CC = $03C5
II = $03C6
FI = $03C7
BSL = $03C8
BSH = $03C9
BI = $03CA
MVN = $03CB
MVD = $03CC
TCH = $03CD
SL = $03CE
SH = $03CF
TM = $03D0
TM2 = $03D1
JON = $03D2
TKS = $03D3
STP = $03D4
VEL = $03D5
VEH = $03D6
RCE = $03D7
JV = $03ED
NMB = $03D8
NIT = $0394
FCX = $0395
WFI = $0396
KK2 = $0397
NR = $0398
JX = $0399
JFL = $039A
JFH = $039B
TOOM = $039C
IXL = $A500
IXH = $A600
IXN = $A700
IXF = $A800
IXI = $A900
IXT = $AA00
IXP = $AB00
.org $9000
 jmp dsrun
dsbody:
 lda #0
 sta BADL
 sta BADH
 sta TRK
 sta CAN
 sta NLST
 sta RCE
 jsr HOME
 jsr rcvr
 ldx #11
 ldy #0
 jsr at
 lda #<mtit
 ldx #>mtit
 jsr pm
; grade inicial: todos "a ler"
 lda #0
 sta ST
 sta TRK
gi1: lda #0
 sta SEC
gi2: jsr gcell
 inc SEC
 lda SEC
 cmp #16
 bne gi2
 inc TRK
 lda TRK
 cmp #35
 bne gi1
; barra inicial
 lda #0
 sta TRK
 sta ST
gb1: lda TRK
 clc
 adc #2
 sta XC
 lda #153
 sta BYB
 jsr dcell
 inc TRK
 lda TRK
 cmp #35
 bne gb1
; legenda
 lda #177
 sta BYB
 lda #2
 sta XC
 sta ST
 jsr dcell
 ldx #4
 ldy #22
 jsr at
 lda #<mus
 ldx #>mus
 jsr pm
 lda #11
 sta XC
 lda #1
 sta ST
 jsr dcell
 ldx #13
 ldy #22
 jsr at
 lda #<mli
 ldx #>mli
 jsr pm
 lda #20
 sta XC
 lda #0
 sta ST
 jsr dcell
 ldx #22
 ldy #22
 jsr at
 lda #<mal
 ldx #>mal
 jsr pm
 lda #29
 sta XC
 lda #3
 sta ST
 jsr dcell
 ldx #31
 ldy #22
 jsr at
 lda #<mer
 ldx #>mer
 jsr pm
 ldx #2
 ldy #23
 jsr at
 lda #<mesc
 ldx #>mesc
 jsr pm
 jsr errtxt
; leitura
 jsr mkub
 lda #0
 sta TRK
tl: lda CAN
 beq tl0
 jmp fimleit
tl0: ldx #2
 ldy #20
 jsr at
 lda #<mtr
 ldx #>mtr
 jsr pm
 lda TRK
 jsr num
 lda #<msp
 ldx #>msp
 jsr pm
 lda TRK
 sta S_TRKW
 jsr S_seek
 lda #0
 sta S_NIBL
 sta S_NIBH
 jsr S_rdtrack
 beq tok
 lda #1
 sta TRKB
 jmp tsec
tok: lda #0
 sta TRKB
tsec: lda #0
 sta SEC
ts1: lda TRKB
 bne bad
 lda SEC
 sta S_SECT
 lda #$60
 sta S_DSTH
 jsr S_decode
 beq good
bad: jsr report
 lda #3
 sta ST
 jmp ts2
good: lda TRK
 asl a
 asl a
 asl a
 asl a
 clc
 adc SEC
 sta S_TNL
 lda TRK
 lsr a
 lsr a
 lsr a
 lsr a
 sta S_TNH
 jsr bpos
 and UB,x
 bne livre
 lda #2
 jmp ts3
livre: lda #1
ts3: sta ST
ts2: jsr gcell
 jsr SCAN
 bcc ts4
 cmp #$83
 bne ts4
 lda #1
 sta CAN
ts4: inc SEC
 lda SEC
 cmp #16
 bne ts1
 lda TRK
 clc
 adc #2
 sta XC
 lda #153
 sta BYB
 lda #2
 sta ST
 jsr dcell
 ldx TRK
 lda pcttab,x
 pha
 ldx #16
 ldy #20
 jsr at
 pla
 jsr num
 lda #<mpc
 ldx #>mpc
 jsr pm
 inc TRK
 lda CAN
 bne fimleit
 lda TRK
 cmp #35
 beq fimleit
 jmp tl
fimleit: ldx #2
 ldy #20
 jsr at
 lda CAN
 beq fl1
 lda #<mcan
 ldx #>mcan
 jsr pm
 jmp fl2
fl1: lda #<mcon
 ldx #>mcon
 jsr pm
 lda BADL
 ora BADH
 bne fl2
 jsr defrag
fl2: ldx #2
 ldy #23
 jsr at
 lda #<mtec
 ldx #>mtec
 jsr pm
 jsr $F01B
 jsr $FD35
 jsr HOME
; relatorio em texto
 lda TRK
 asl a
 asl a
 asl a
 asl a
 sta S_V0
 lda TRK
 lsr a
 lsr a
 lsr a
 lsr a
 sta S_V1
 lda #0
 sta S_V2
 lda CAN
 bne rl0
 lda #$30
 sta S_V0
 lda #2
 sta S_V1
rl0: jsr S_p24
 lda #<mlid
 ldx #>mlid
 jsr pm
 lda BADL
 sta S_V0
 lda BADH
 sta S_V1
 lda #0
 sta S_V2
 jsr S_p24
 lda #<merr
 ldx #>merr
 jsr pm
 lda NLST
 beq rl9
 lda #0
 sta SEC
rl1: lda SEC
 asl a
 clc
 adc SEC
 tax
 lda #<mtr2
 sta S_D2L
 lda #>mtr2
 sta S_D2H
 stx KK
 jsr S_prt
 ldx KK
 lda BADLST,x
 jsr num
 lda #<mse
 ldx #>mse
 jsr pm
 ldx KK
 lda BADLST+1,x
 jsr num
 ldx KK
 lda BADLST+2,x
 beq rl2
 lda #<muso
 ldx #>muso
 jsr pm
rl2: lda #$8D
 jsr COUT
 inc SEC
 lda SEC
 cmp NLST
 bne rl1
rl9: lda BADL
 ora BADH
 bne fim
 lda CAN
 bne fim
 lda #<mok
 ldx #>mok
 jmp pm
fim: rts
report: inc BADL
 bne rp1
 inc BADH
rp1: lda NLST
 cmp #32
 bcs rp3
 asl a
 clc
 adc NLST
 tax
 lda TRK
 sta BADLST,x
 lda SEC
 sta BADLST+1,x
 lda TRK
 asl a
 asl a
 asl a
 asl a
 clc
 adc SEC
 sta S_TNL
 lda TRK
 lsr a
 lsr a
 lsr a
 lsr a
 sta S_TNH
 jsr bpos
 and UB,x
 beq rp2
 lda #0
 jmp rp4
rp2: lda #1
rp4: sta ST
 lda NLST
 asl a
 clc
 adc NLST
 tax
 lda ST
 sta BADLST+2,x
 inc NLST
rp3: jsr errtxt
 rts
errtxt: ldx #2
 ldy #21
 jsr at
 lda #<mnerr
 ldx #>mnerr
 jsr pm
 lda BADL
 jsr num
 lda #<msp
 ldx #>msp
 jmp pm
; posiciona o cursor do texto da ROM: X = coluna, Y = linha
at: stx $24
 sty $25
 rts
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
num: sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jmp S_p24
; bloco da grade: coluna TRK+2, linha SEC
gcell: lda TRK
 clc
 adc #2
 sta XC
 lda SEC
 asl a
 asl a
 asl a
 clc
 adc #17
 sta BYB
; desenha um bloco: XC = coluna (byte), BYB = 1a linha de varredura, ST = estado
dcell: ldx ST
 lda pbase,x
 sta PB
 lda #0
 sta KK
dc1: lda BYB
 clc
 adc KK
 tay
 lda yl,y
 clc
 adc XC
 sta S_CMPL
 lda yh,y
 adc #0
 sta S_CMPH
 ldx PB
 lda pat,x
 ldy #0
 sta (S_CMPL),y
 inc PB
 inc KK
 lda KK
 cmp #6
 bne dc1
 rts
pbase: .byte 0,6,12,18
pat: .byte $3F,$21,$21,$21,$21,$3F
 .byte $2A,$15,$2A,$15,$2A,$15
 .byte $3F,$3F,$3F,$3F,$3F,$3F
 .byte $21,$12,$0C,$0C,$12,$21
mtit: .asc "TK-DOS 4 SCANDISK"
 .byte 0
mus: .asc "USADO"
 .byte 0
mli: .asc "LIVRE"
 .byte 0
mal: .asc "A LER"
 .byte 0
mer: .asc "ERRO"
 .byte 0
mesc: .asc "CTRL-C CANCELA"
 .byte 0
mtr: .asc "TRILHA "
 .byte 0
msp: .asc "  "
 .byte 0
mpc: .asc "% "
 .byte 0
mnerr: .asc "ERROS: "
 .byte 0
mcon: .asc "LEITURA CONCLUIDA     "
 .byte 0
mcan: .asc "LEITURA CANCELADA     "
 .byte 0
mtec: .asc "PRESSIONE UMA TECLA          "
 .byte 0
mlid: .asc " SETORES LIDOS, "
 .byte 0
merr: .asc " COM ERRO"
 .byte $8D,0
mtr2: .asc "ILEGIVEL: TRILHA "
 .byte 0
mse: .asc " SETOR "
 .byte 0
muso: .asc " (EM USO)"
 .byte 0
mok: .asc "SUPERFICIE SEM ERROS"
 .byte $8D,0

; =============== DEFRAG ===============
; indice A (0..63) -> (CMPL) = entrada do diretorio
entp: pha
 and #7
 asl a
 asl a
 asl a
 asl a
 asl a
 sta S_CMPL
 pla
 lsr a
 lsr a
 lsr a
 clc
 adc #>S_DIRB
 sta S_CMPH
 rts
; menor inicio > LST entre os itens do indice (raiz e pastas). BI = item. carry setado = nao ha
selnext: lda #$FF
 sta BSH
 sta BSL
 ldx #0
sn1: cpx NIT
 beq sn8
 lda IXH,x
 cmp LSTH
 bcc sn9
 bne sn2
 lda IXL,x
 cmp LSTL
 bcc sn9
 beq sn9
sn2: lda IXH,x
 cmp BSH
 bcc sn3
 bne sn9
 lda IXL,x
 cmp BSL
 bcs sn9
sn3: lda IXL,x
 sta BSL
 lda IXH,x
 sta BSH
 stx BI
sn9: inx
 jmp sn1
sn8: lda BSH
 cmp #$FF
 beq snn
 clc
 rts
snn: sec
 rts
; ---- cursor: pula a trilha 17 (272..287) e os setores fixos (SCANDISK em uso)
fixcur: lda CURH
 cmp #1
 bne fc1
 lda CURL
 cmp #$10
 bcc fc1
 cmp #$20
 bcs fc1
 lda #$20
 sta CURL
fc1: jsr cpos
 and PIN,x
 beq fc9
 inc CURL
 bne fixcur
 inc CURH
 jmp fixcur
fc9: rts
; posicao do setor CUR num mapa de 70 bytes: X = byte, A = bit
cpos: lda CURH
 sta TM2
 lda CURL
 lsr TM2
 ror a
 lsr TM2
 ror a
 lsr TM2
 ror a
 tax
 lda CURL
 and #7
 tay
 lda #1
cp1: dey
 bmi cp2
 asl a
 bne cp1
cp2: rts
incur: inc CURL
 bne icx
 inc CURH
icx: rts
; proximo item (menor 1o setor depois de LST): FI, SR, NN. carry setado = acabou
step: jsr selnext
 bcc st1
 rts
st1: ldx BI
 lda IXI,x
 sta FI
 lda IXL,x
 sta SRL
 sta LSTL
 lda IXH,x
 sta SRH
 sta LSTH
 lda IXN,x
 sta NN
 clc
 rts
; o item ja esta seguido no cursor? anda o cursor NN setores. A=0 sim, A=1 precisa mover
chkpos: lda #0
 sta TM
 lda SRL
 sta S_TNL
 lda SRH
 sta S_TNH
 lda NN
 sta CKN
ck0: jsr fixcur
 lda S_TNL
 cmp CURL
 bne ckm
 lda S_TNH
 cmp CURH
 beq ck1
ckm: lda #1
 sta TM
ck1: jsr incur
 dec CKN
 beq ck9
 jsr cnx
 bcc ck0
 lda #1
 sta TM
ck9: lda TM
 rts
; conta quantos itens precisam mover
plan: lda #0
 sta LSTL
 sta LSTH
 sta MVN
 sta CURH
 lda #16
 sta CURL
pl1: jsr step
 bcs pl9
 ldx BI
 lda IXP,x
 bne pl1
 jsr chkpos
 beq pl1
 inc MVN
 jmp pl1
pl9: rts
; mapa PIN dos setores que nao saem do lugar (SCANDISK em uso e a pasta dele)
mkpin: ldx #69
 lda #0
mp0: sta PIN,x
 dex
 bpl mp0
 stx JX
mp1: inc JX
 ldx JX
 cpx NIT
 beq mp9
 lda IXP,x
 beq mp1
 lda IXL,x
 sta S_TNL
 lda IXH,x
 sta S_TNH
 lda IXN,x
 sta CKN
mp2: jsr bpos
 ora PIN,x
 sta PIN,x
 dec CKN
 beq mp1
 jsr cnx
 bcc mp2
 bcs mp1
mp9: rts
; ---- tela e laco principal
defrag: lda RCE
 beq dfa
 rts
dfa: jsr S_tcvt
 bne dgr
 jsr mkix
 beq dg9
 cmp #2
 bne dgr
 ldx #2
 ldy #21
 jsr at
 lda #<mmi
 ldx #>mmi
 jmp pm
dgr: ldx #2
 ldy #21
 jsr at
 lda #<mde
 ldx #>mde
 jmp pm
dg9: jsr mkpin
 jsr plan
 lda MVN
 bne df1
 ldx #2
 ldy #21
 jsr at
 lda #<mdn
 ldx #>mdn
 jmp pm
df1: ldx #2
 ldy #23
 jsr at
 lda #<mdf
 ldx #>mdf
 jsr pm
 jsr $F01B
 jsr $FD35
 cmp #$D3
 beq df2
 cmp #$F3
 beq df2
 ldx #2
 ldy #23
 jsr at
 lda #<mclr
 ldx #>mclr
 jmp pm
df2: lda TRK
 sta TKS
 lda #0
 sta MVD
 sta STP
 sta TRK
 sta ST
df3: lda TRK
 clc
 adc #2
 sta XC
 lda #153
 sta BYB
 jsr dcell
 inc TRK
 lda TRK
 cmp #35
 bne df3
 ldx #2
 ldy #23
 jsr at
 lda #<mesc2
 ldx #>mesc2
 jsr pm
 lda #0
 sta LSTL
 sta LSTH
 sta CURH
 lda #16
 sta CURL
dl1: jsr step
 bcs dldn
 ldx BI
 lda IXP,x
 bne dl3
 lda CURL
 sta CSL
 lda CURH
 sta CSH
 jsr chkpos
 beq dl3
 lda CSL
 sta CURL
 lda CSH
 sta CURH
 jsr ctx
 bne dlerr
 jsr showf
 jsr dofile
 bne dlerr
 inc MVD
dl3: jsr barupd
 jsr SCAN
 bcc dl4
 cmp #$83
 bne dl4
 lda #1
 sta STP
dl4: lda STP
 beq dl1
 jsr rootctx
 lda #<mdi
 ldx #>mdi
 jmp dl5
dldn: jsr rootctx
 lda #<mdc
 ldx #>mdc
dl5: pha
 txa
 pha
 ldx #2
 ldy #20
 jsr at
 pla
 tax
 pla
 jsr pm
 ldx #2
 ldy #21
 jsr at
 lda MVD
 jsr num
 lda #<mmv
 ldx #>mmv
 jsr pm
 ldx #2
 ldy #23
 jsr at
 lda #<mclr
 ldx #>mclr
 jsr pm
 lda TKS
 sta TRK
 rts
dlerr: jsr rootctx
 ldx #2
 ldy #20
 jsr at
 lda #<mde
 ldx #>mde
 jsr pm
 ldx #2
 ldy #21
 jsr at
 lda #<mclr
 ldx #>mclr
 jsr pm
 lda TKS
 sta TRK
 lda #1
 sta RCE
 rts
showf: ldx #2
 ldy #20
 jsr at
 lda #<mdo
 ldx #>mdo
 jsr pm
 lda MVD
 clc
 adc #1
 jsr num
 lda #<mde2
 ldx #>mde2
 jsr pm
 lda MVN
 jsr num
 lda #<msp
 ldx #>msp
 jsr pm
 lda FI
 jsr entp
 ldy #0
sf1: lda (S_CMPL),y
 sta NMB,y
 iny
 cpy #20
 bne sf1
 lda #0
 sta NMB,y
 ldx #2
 ldy #21
 jsr at
 lda #<NMB
 ldx #>NMB
 jmp pm
; barra: preenche colunas ate a trilha de CUR-1
barupd: lda CURL
 sec
 sbc #1
 sta TM
 lda CURH
 sbc #0
 sta TM2
 lda TM
 lsr a
 lsr a
 lsr a
 lsr a
 sta TM
 lda TM2
 asl a
 asl a
 asl a
 asl a
 ora TM
 sta TM
 lda #0
 sta II
bu1: lda II
 clc
 adc #2
 sta XC
 lda #153
 sta BYB
 lda #2
 sta ST
 jsr dcell
 lda II
 cmp TM
 beq bu2
 inc II
 jmp bu1
bu2: rts
; marca no mapa o setor absoluto SL/SH com o estado ST
gcabs: lda SL
 lsr a
 lsr a
 lsr a
 lsr a
 sta TM
 lda SH
 asl a
 asl a
 asl a
 asl a
 ora TM
 sta TRK
 lda SL
 and #15
 sta SEC
 jmp gcell
; ---- DEFRAG da versao o (tabela de alocacao): move um setor por vez.
; Cada movimento: copia o setor para o destino livre e confere, grava o diario (setores 10 e 11 da trilha 17
; = paginas $7E e $7F) com origem, destino, seguinte e anterior, liga a tabela/entrada e apaga o diario.
; A ligacao refeita pela recuperacao da o mesmo resultado (pode repetir).
; diario: JREC = magico $4B, KIND (0 anterior na tabela, 1 entrada de diretorio, 2 sem anterior), JFI (entrada),
; MS (origem), MD (destino), NX (seguinte da origem), PV (anterior), JRF (pasta da entrada, 0 = raiz); 2 somas
jwrite: ldx #12
jw0: lda JREC,x
 sta $7E00,x
 dex
 bpl jw0
 ldx #12
 lda #0
 sta TM
 lda #$A5
 sta TM2
jw2: lda $7E00,x
 clc
 adc TM
 sta TM
 lda $7E00,x
 eor TM2
 sta TM2
 dex
 bpl jw2
 lda TM
 sta $7E0D
 lda TM2
 sta $7E0E
 ldx #14
jw1: lda $7E00,x
 sta $7F00,x
 dex
 bpl jw1
 lda #$7E
 jsr S_flushpg
 bne jwx
 lda #$7F
 jsr S_flushpg
jwx: rts
jclear: lda #0
 sta $7E00
 sta $7F00
 lda #$7E
 jsr S_flushpg
 bne jcx
 lda #$7F
 jsr S_flushpg
jcx: rts
; valida o diario da pagina S_CMPH: Z=1 se valido (magico e duas somas)
jval: ldy #0
 lda (S_CMPL),y
 cmp #$4B
 bne jvn
 lda #0
 sta TM
 lda #$A5
 sta TM2
jv1: lda (S_CMPL),y
 clc
 adc TM
 sta TM
 lda (S_CMPL),y
 eor TM2
 sta TM2
 iny
 cpy #13
 bne jv1
 lda (S_CMPL),y
 cmp TM
 bne jvn
 iny
 lda (S_CMPL),y
 cmp TM2
jvn: rts
; carrega em JREC o diario valido ($7E ou $7F). carry setado = ha diario
jfind: lda #0
 sta S_CMPL
 lda #$7E
 sta S_CMPH
 jsr jval
 beq jfg
 lda #$7F
 sta S_CMPH
 jsr jval
 bne jfn
jfg: ldy #12
jf1: lda (S_CMPL),y
 sta JREC,y
 dey
 bpl jf1
 sec
 rts
jfn: clc
 rts
; ---- recuperacao no inicio do SCANDISK
rcvr: jsr S_fsmount
 jsr jfind
 bcs rv1
 lda $7E00
 cmp #$4A
 beq rvo
 lda $7F00
 cmp #$4A
 beq rvo
 lda $7E00
 ora $7F00
 beq rvr
 jsr jclear
rvr: rts
; diario do DEFRAG da versao anterior: nao e refeito aqui
rvo: lda #1
 sta RCE
 rts
rv1: ldx #2
 ldy #10
 jsr at
 lda #<mrec
 ldx #>mrec
 jsr pm
 lda #$FF
 sta FCX
 sta TCH
 jsr japply
 bne rv2
 jsr jclear
 bne rv2
 jsr rootctx
 ldx #2
 ldy #12
 jsr at
 lda #<mrok
 ldx #>mrok
 jsr pm
 jmp rv3
rv2: lda #1
 sta RCE
 ldx #2
 ldy #12
 jsr at
 lda #<mrer
 ldx #>mrer
 jsr pm
rv3: jsr $F01B
 jsr $FD35
 jmp HOME
; ---- liga o movimento MS -> MD: entrada (KIND 1), tabela do destino, do anterior (KIND 0) e da origem. A=0 ok
japply: lda KIND
 cmp #1
 bne ja4
 jsr dirctx
 bne ja9
 lda JFI
 jsr entp
 ldy #22
 lda MDL
 sta (S_CMPL),y
 iny
 lda MDH
 sta (S_CMPL),y
 lda S_CMPH
 jsr S_flushpg
 bne ja9
ja4: lda MDL
 sta S_TNL
 lda MDH
 sta S_TNH
 lda NXL
 sta S_TVL
 lda NXH
 sta S_TVH
 jsr S_tset
 bne ja9
 lda KIND
 bne ja5
 lda PVL
 sta S_TNL
 lda PVH
 sta S_TNH
 lda MDL
 sta S_TVL
 lda MDH
 sta S_TVH
 jsr S_tset
 bne ja9
ja5: lda MSL
 sta S_TNL
 lda MSH
 sta S_TNH
 lda #0
 sta S_TVL
 sta S_TVH
 jsr S_tset
 bne ja9
 jsr S_tflush
ja9: tax
 lda #$FF
 sta TCH
 txa
 rts
; carrega o diretorio da entrada do diario (raiz ou pasta JRF). Z=1 ok
dirctx: lda JRF0
 ora JRF1
 bne dx1
 lda FCX
 cmp #$FF
 beq dx0
 jmp rootctx
dx0: lda #0
 rts
dx1: lda JRF0
 sta SL
 sta JFL
 lda JRF1
 sta SH
 sta JFH
 jsr ldfold
 ldx #$FE
 stx FCX
 cmp #0
 rts
; ---- move o setor MS para MD (anterior conforme KIND/PV/MBI). A=0 ok
mvsec: lda #$FF
 sta TCH
 lda MSL
 sta SL
 lda MSH
 sta SH
 lda #0
 sta II
 jsr rdsrc
 bne mvr
 lda MDL
 sta SL
 lda MDH
 sta SH
 jsr wrdst
 bne mvr
 lda #$FF
 sta TCH
 lda #1
 sta II
 jsr rdsrc
 bne mvr
 ldy #0
mv0: lda $6000,y
 cmp $6100,y
 beq mv01
 lda #$7D
 rts
mv01: iny
 bne mv0
 lda MSL
 sta S_TNL
 lda MSH
 sta S_TNH
 jsr S_tget
 bne mvr
 lda S_TVL
 sta NXL
 lda S_TVH
 sta NXH
 lda #$FF
 sta TCH
 jmp mv1x
mvr: rts
mv1x: lda KIND
 cmp #1
 bne mv2
 ldx MBI
 lda IXI,x
 sta JFI
 lda #0
 sta JRF0
 sta JRF1
 lda IXF,x
 cmp #$FF
 beq mv2
 tax
 lda IXL,x
 sta JRF0
 lda IXH,x
 sta JRF1
mv2: lda #$4B
 sta JREC
 jsr jwrite
 bne mvx
 jsr japply
 bne mvx
 jsr jclear
 bne mvx
 lda KIND
 cmp #1
 bne mv3
 ldx MBI
 lda MDL
 sta IXL,x
 lda MDH
 sta IXH,x
; pasta atual do shell mudou de lugar: o shell entra nela de novo pelo nome
 lda DST
 cmp DSC
 bne mv3
 lda DSW
 bne mv3
 lda MSL
 cmp S_DESL
 bne mv3
 lda MSH
 cmp S_DESH
 bne mv3
 lda MDL
 sta S_DESL
 lda MDH
 sta S_DESH
mv3: lda #$FE
 sta FCX
 lda MDL
 sta SL
 lda MDH
 sta SH
 lda #2
 sta ST
 jsr gcabs
 lda MSL
 sta SL
 lda MSH
 sta SH
 lda #1
 sta ST
 jsr gcabs
 lda #0
mvx: rts
mvv: lda #$7D
 rts
; ---- item BI: poe o setor k no cursor, k = 0..NN-1. A=0 ok
dofile: lda SRL
 sta LOCL
 lda SRH
 sta LOCH
 lda #0
 sta KD
 lda #1
 sta KIND
 lda BI
 sta MBI
do1: jsr fixcur
 lda LOCL
 cmp CURL
 bne do2
 lda LOCH
 cmp CURH
 beq do5
; cursor ocupado? o ocupante vai para um setor livre do alto
do2: lda KIND
 pha
 lda MBI
 pha
 lda PVL
 pha
 lda PVH
 pha
 lda CURL
 sta S_TNL
 lda CURH
 sta S_TNH
 jsr S_tget
 bne dop
 lda #$FF
 sta TCH
 lda S_TVL
 ora S_TVH
 beq do3
 jsr disp
 beq do3
dop: tax
 pla
 pla
 pla
 pla
 txa
 rts
do3: pla
 sta PVH
 pla
 sta PVL
 pla
 sta MBI
 pla
 sta KIND
; setor k: LOC -> CUR
 lda LOCL
 sta MSL
 lda LOCH
 sta MSH
 lda CURL
 sta MDL
 lda CURH
 sta MDH
 jsr mvsec
 bne dox
; o proximo setor tem como anterior o cursor
do5: lda CURL
 sta PVL
 lda CURH
 sta PVH
 lda #0
 sta KIND
 inc KD
 lda KD
 cmp NN
 beq do9
 lda CURL
 sta S_TNL
 lda CURH
 sta S_TNH
 jsr cnx
 bcs doe
 lda #$FF
 sta TCH
 lda S_TNL
 sta LOCL
 lda S_TNH
 sta LOCH
 jsr incur
 jmp do1
do9: jsr incur
 lda #0
dox: rts
doe: lda #$7C
 rts
; ---- tira o ocupante do cursor: anterior na tabela, ou entrada de item, ou nenhum. A=0 ok
disp: lda #0
 sta S_TNL
 sta S_TNH
dp1: jsr S_tget
 beq dp0
 rts
dp0: lda S_TVL
 cmp CURL
 bne dp2
 lda S_TVH
 cmp CURH
 bne dp2
 lda S_TNL
 sta PVL
 lda S_TNH
 sta PVH
 lda #0
 sta KIND
 beq dp5
dp2: jsr tnnx
 bcc dp1
 lda #2
 sta KIND
 ldx #0
dp3: cpx NIT
 beq dp5
 lda IXL,x
 cmp CURL
 bne dp4
 lda IXH,x
 cmp CURH
 bne dp4
 stx MBI
 lda #1
 sta KIND
 bne dp5
dp4: inx
 bne dp3
dp5: lda #$FF
 sta TCH
; setor livre mais alto
 lda #$2F
 sta S_TNL
 lda #2
 sta S_TNH
hf1: jsr isfr
 bcs hf3
 lda S_TNL
 bne hf2
 dec S_TNH
hf2: dec S_TNL
 lda S_TNH
 bne hf1
 lda S_TNL
 cmp #16
 bcs hf1
 lda #$77
 rts
hf3: lda #$FF
 sta TCH
 lda S_TNL
 sta MDL
 lda S_TNH
 sta MDH
 lda CURL
 sta MSL
 lda CURH
 sta MSH
 jmp mvsec
; le o setor absoluto SL/SH para a pagina $60+II
rdsrc: lda SL
 lsr a
 lsr a
 lsr a
 lsr a
 sta TM
 lda SH
 asl a
 asl a
 asl a
 asl a
 ora TM
 sta TM
 cmp TCH
 beq rs1
 sta TCH
 sta S_TRKW
 jsr S_seek
 lda #0
 sta S_NIBL
 sta S_NIBH
 jsr S_rdtrack
 beq rs1
 lda #$FF
 sta TCH
 lda #1
 rts
rs1: lda SL
 and #15
 sta S_SECT
 lda II
 clc
 adc #$60
 sta S_DSTH
 jmp S_decode
; grava a pagina $60+II no setor absoluto SL/SH
wrdst: lda SL
 lsr a
 lsr a
 lsr a
 lsr a
 sta TM
 lda SH
 asl a
 asl a
 asl a
 asl a
 ora TM
 sta S_TRKW
 jsr S_seek
 lda SL
 and #15
 sta S_SECT
 lda II
 clc
 adc #$60
 sta S_ESH
 jsr S_encode
 jmp S_wrsec
; mapa UB dos setores livres (bit 1 = livre), montado antes da leitura
mkub: ldx #69
 lda #0
mu0: sta UB,x
 dex
 bpl mu0
 sta S_TNL
 sta S_TNH
mu1: jsr isfr
 bcc mu2
 jsr bpos
 ora UB,x
 sta UB,x
mu2: jsr tnnx
 bcc mu1
 rts
JREC:
JMAG: .byte 0
KIND: .byte 0
JFI: .byte 0
MSL: .byte 0
MSH: .byte 0
MDL: .byte 0
MDH: .byte 0
NXL: .byte 0
NXH: .byte 0
PVL: .byte 0
PVH: .byte 0
JRF0: .byte 0
JRF1: .byte 0
MBI: .byte 0
LOCL: .byte 0
LOCH: .byte 0
CSL: .byte 0
CSH: .byte 0
CKN: .byte 0
UB = $AC00
PIN = $AC80
pnm: .asc "SCANDISK.COM"
 .byte $A0
mmi: .asc "MUITOS ARQUIVOS: DEFRAG NAO FEITO"
 .byte 0
; ---- pastas no DEFRAG: contexto = diretorio carregado em $76-$7D (raiz ou uma pasta)
; volta a raiz (remonta volume e bitmap do disco). Z=1 ok
rootctx: lda #0
 jsr S_fchdir
 pha
 lda #$FF
 sta FCX
 sta TCH
 lda #0
 sta JFL
 sta JFH
 pla
 rts
; le os 8 setores da pasta que comeca em SL/SH (JFL/JFH), pela cadeia, para $76-$7D e passa a ser a pasta atual. Z=1 ok
ldfold: lda #$16
 sta II
lf1: lda #$FF
 sta TCH
 jsr rdsrc
 bne lfx
 inc II
 lda II
 cmp #$1E
 beq lf3
 lda SL
 sta S_TNL
 lda SH
 sta S_TNH
 jsr cnx
 bcs lfe
 lda S_TNL
 sta SL
 lda S_TNH
 sta SH
 jmp lf1
lf3: lda JFL
 sta S_CWL
 lda JFH
 sta S_CWH
 lda #0
lfx: rts
lfe: lda #$7C
 rts
; deixa carregado o diretorio do item BI (raiz ou a pasta dele). Z=1 ok
ctx: ldx BI
 lda IXF,x
 cmp FCX
 bne cx1
 lda #0
 rts
cx1: cmp #$FF
 bne cx2
 jmp rootctx
cx2: pha
 tax
 lda IXL,x
 sta SL
 sta JFL
 lda IXH,x
 sta SH
 sta JFH
 jsr ldfold
 beq cx3
 pla
 lda #$FE
 sta FCX
 lda #1
 rts
cx3: pla
 sta FCX
 lda #0
 rts
; indice de todos os arquivos: raiz e pastas. A=0 ok, 1 erro de leitura, 2 muitos itens
mkix: lda #0
 sta NIT
 sta TOOM
 jsr rootctx
 bne mkx
 lda #$FF
 sta WFI
 jsr scand
 lda NIT
 sta NR
 lda #0
 sta JX
mk1: lda JX
 cmp NR
 beq mk9
 tax
 lda IXT,x
 cmp #4
 bne mk2
 stx WFI
 lda IXL,x
 sta SL
 sta JFL
 lda IXH,x
 sta SH
 sta JFH
 jsr ldfold
 bne mkx
 jsr scand
mk2: inc JX
 jmp mk1
mk9: jsr rootctx
 bne mkx
 lda TOOM
mkx: rts
; acrescenta ao indice as entradas do diretorio carregado (pasta WFI)
scand: lda #0
 sta KK2
sc1: lda KK2
 jsr entp
 ldy #0
 lda (S_CMPL),y
 beq sc9
 ldy #24
 lda (S_CMPL),y
 beq sc9
 ldx NIT
 cpx #255
 bne sc2
 lda #2
 sta TOOM
 rts
sc2: sta IXN,x
 ldy #22
 lda (S_CMPL),y
 sta IXL,x
 iny
 lda (S_CMPL),y
 sta IXH,x
 ldy #20
 lda (S_CMPL),y
 sta IXT,x
 lda WFI
 sta IXF,x
 lda KK2
 sta IXI,x
 lda #0
 sta IXP,x
 ldy #0
pn1: lda (S_CMPL),y
 cmp pnm,y
 bne pn9
 iny
 cpy #13
 bne pn1
 lda #1
 sta IXP,x
pn9: inc NIT
sc9: inc KK2
 lda KK2
 cmp #64
 bne sc1
 rts
mdf: .asc "DESFRAGMENTAR O DISCO? (S/N)  "
 .byte 0
mdn: .asc "DISCO JA ESTA DESFRAGMENTADO        "
 .byte 0
mdo: .asc "DESFRAGMENTANDO ARQUIVO "
 .byte 0
mde2: .asc " DE "
 .byte 0
mdc: .asc "DESFRAGMENTACAO CONCLUIDA           "
 .byte 0
mdi: .asc "DESFRAGMENTACAO INTERROMPIDA        "
 .byte 0
mde: .asc "ERRO NO DEFRAG. USE SCANDISK        "
 .byte 0
mmv: .asc " ARQUIVOS MOVIDOS                  "
 .byte 0
mesc2: .asc "CTRL-C PARA APOS O ARQUIVO"
 .byte 0
mclr: .asc "                              "
 .byte 0
mrec: .asc "DEFRAG INTERROMPIDO. RECUPERANDO"
 .byte 0
mrok: .asc "RECUPERADO. PRESSIONE UMA TECLA"
 .byte 0
mrer: .asc "FALHA NA RECUPERACAO. TECLA"
 .byte 0
