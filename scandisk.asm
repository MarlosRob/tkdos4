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
IXL = $A400
IXH = $A500
IXN = $A600
IXF = $A700
IXI = $A800
IXT = $A900
IXP = $AA00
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
 sta S_SLO
 lda TRK
 lsr a
 lsr a
 lsr a
 lsr a
 sta S_SHI
 jsr S_bmcalc
 lda S_bitm,y
 and S_BMAP,x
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
 sta S_SLO
 lda TRK
 lsr a
 lsr a
 lsr a
 lsr a
 sta S_SHI
 jsr S_bmcalc
 lda S_bitm,y
 and S_BMAP,x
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
; destino = cursor; a trilha 17 (272..287) nao pode ser coberta
calcdst: lda CURH
 cmp #1
 bcc cd1
 bne cdok
 lda CURL
 cmp #$20
 bcs cdok
cd1: lda CURL
 clc
 adc NN
 sta TM
 lda CURH
 adc #0
 sta TM2
 cmp #1
 bcc cdok
 bne cdj
 lda TM
 cmp #$11
 bcc cdok
cdj: lda #$20
 sta CURL
 lda #1
 sta CURH
cdok: lda CURL
 sta DSL
 lda CURH
 sta DSH
 rts
; proximo arquivo: carrega FI, SR, NN, DS, GP; avanca LST e CUR. carry setado = acabou
step: jsr selnext
 bcc st1
 sec
 rts
st1: ldx BI
 lda IXI,x
 sta FI
 lda IXL,x
 sta SRL
 lda IXH,x
 sta SRH
 lda IXN,x
 sta NN
 lda SRL
 sta LSTL
 lda SRH
 sta LSTH
 ldx BI
 lda IXP,x
 beq st2
 lda SRL
 sta DSL
 lda SRH
 sta DSH
 jmp st3
st2: jsr calcdst
st3: lda DSL
 clc
 adc NN
 sta CURL
 lda DSH
 adc #0
 sta CURH
 lda SRL
 sec
 sbc DSL
 sta GPL
 lda SRH
 sbc DSH
 sta GPH
 clc
 rts
; conta quantos arquivos precisam mover
plan: lda #0
 sta LSTL
 sta LSTH
 sta MVN
 sta CURH
 lda #16
 sta CURL
pl1: jsr step
 bcs pl9
 lda GPL
 ora GPH
 beq pl1
 inc MVN
 jmp pl1
pl9: rts
; ---- tela e laco principal
defrag: lda RCE
 beq dfa
 rts
dfa: jsr mkix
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
dg9: jsr plan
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
 lda GPL
 ora GPH
 beq dl3
 jsr ctx
 bne dlerr
 jsr showf
 jsr mvfile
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
; ---- diario (setores 10 e 11 da trilha 17 = paginas $7E e $7F)
jwrite: lda #$4A
 sta $7E00
 lda FI
 sta $7E01
 lda SRL
 sta $7E02
 lda SRH
 sta $7E03
 lda DSL
 sta $7E04
 lda DSH
 sta $7E05
 lda NN
 sta $7E06
 lda JD
 sta $7E07
 lda JFL
 sta $7E08
 lda JFH
 sta $7E09
 ldx #9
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
 sta $7E0A
 lda TM2
 sta $7E0B
 ldx #11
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
 cmp #$4A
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
 cpy #10
 bne jv1
 lda (S_CMPL),y
 cmp TM
 bne jvn
 iny
 lda (S_CMPL),y
 cmp TM2
jvn: rts
; escolhe o diario valido de maior D e carrega os parametros. carry setado = ha diario
jfind: lda #0
 sta S_CMPL
 sta JV
 lda #$7E
 sta S_CMPH
 jsr jval
 bne jf1
 lda #1
 sta JV
jf1: lda #$7F
 sta S_CMPH
 jsr jval
 bne jf2
 lda JV
 ora #2
 sta JV
jf2: lda JV
 beq jfn
 cmp #3
 bne jf3
 lda $7F07
 cmp $7E07
 bcs jfb
 jmp jfa
jf3: cmp #1
 bne jfb
jfa: lda #$7E
 bne jfg
jfb: lda #$7F
jfg: sta S_CMPH
 ldy #1
 lda (S_CMPL),y
 sta FI
 iny
 lda (S_CMPL),y
 sta SRL
 iny
 lda (S_CMPL),y
 sta SRH
 iny
 lda (S_CMPL),y
 sta DSL
 iny
 lda (S_CMPL),y
 sta DSH
 iny
 lda (S_CMPL),y
 sta NN
 iny
 lda (S_CMPL),y
 sta JD
 iny
 lda (S_CMPL),y
 sta JFL
 iny
 lda (S_CMPL),y
 sta JFH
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
 beq rvc
 lda $7F00
 cmp #$4A
 beq rvc
 lda $7E01
 cmp #$EE
 beq rvc
 lda $7F01
 cmp #$EE
 bne rvr
rvc: jsr jclear
rvr: rts
rv1: ldx #2
 ldy #10
 jsr at
 lda #<mrec
 ldx #>mrec
 jsr pm
 jsr recov
 bne rv2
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
recov: lda JD
 sta KD
 lda #$FF
 sta TCH
 lda #1
 sta JON
 lda SRL
 sec
 sbc DSL
 sta GPL
 lda SRH
 sbc DSH
 sta GPH
 lda JFL
 ora JFH
 beq rcr
 lda JFL
 sta SL
 lda JFH
 sta SH
 jsr ldfold
 bne rce2
rcr: lda FI
 jsr entp
 ldy #22
 lda (S_CMPL),y
 cmp DSL
 bne rcc
 iny
 lda (S_CMPL),y
 cmp DSH
 beq rcd
rcc: jsr dmcopy
 bne rce2
rcd: jsr dmcommit
 bne rce2
 jmp rootctx
rce2: rts
; ---- move o arquivo FI de SR para DS (NN setores, folga GP)
mvfile: lda #0
 sta KD
 sta JD
 lda #$FF
 sta TCH
 lda #1
 sta JON
 jsr jwrite
 bne mvx
 jsr dmcopy
 bne mvx
 jsr dmcommit
 bne mvx
 ldx BI
 lda DSL
 sta IXL,x
 lda DSH
 sta IXH,x
 jsr vacate
 lda #0
mvx: rts
; celulas liberadas: de max(SRC,DST+NN) ate SRC+NN-1
vacate: lda DSL
 clc
 adc NN
 sta SL
 lda DSH
 adc #0
 sta SH
 lda SH
 cmp SRH
 bcc vc1
 bne vc2
 lda SL
 cmp SRL
 bcs vc2
vc1: lda SRL
 sta SL
 lda SRH
 sta SH
vc2: lda SRL
 clc
 adc NN
 sta VEL
 lda SRH
 adc #0
 sta VEH
vc3: lda SH
 cmp VEH
 bcc vc4
 bne vcx
 lda SL
 cmp VEL
 bcs vcx
vc4: lda #1
 sta ST
 jsr gcabs
 inc SL
 bne vc3
 inc SH
 jmp vc3
vcx: rts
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
; copia os setores KD..NN-1 em blocos; A=0 ok
dmcopy: lda KD
 cmp NN
 bcc dm1
 jmp dmver
dm1: lda NN
 sec
 sbc KD
 cmp #16
 bcc dm2
 lda #16
dm2: sta CC
 lda GPH
 bne dm3
 lda GPL
 cmp CC
 bcs dm3
 sta CC
dm3: lda JON
 beq dm5
 lda KD
 clc
 adc CC
 sec
 sbc JD
 ldx GPH
 bne dm5
 cmp GPL
 beq dm5
 bcc dm5
 lda KD
 sta JD
 jsr jwrite
 beq dm5
 rts
dm5: lda SRL
 clc
 adc KD
 sta SL
 lda SRH
 adc #0
 sta SH
 lda #0
 sta II
dm6: jsr rdsrc
 beq dm7
 rts
dm7: inc SL
 bne dm8
 inc SH
dm8: inc II
 lda II
 cmp CC
 bne dm6
 lda DSL
 clc
 adc KD
 sta SL
 lda DSH
 adc #0
 sta SH
 lda #0
 sta II
dm9: jsr wrdst
 beq dma
 rts
dma: lda #2
 sta ST
 jsr gcabs
 inc SL
 bne dmb
 inc SH
dmb: inc II
 lda II
 cmp CC
 bne dm9
 lda KD
 clc
 adc CC
 sta KD
 jmp dmcopy
; confere que o destino le sem erro
dmver: lda #$FF
 sta TCH
 lda DSL
 sta SL
 lda DSH
 sta SH
 lda NN
 sta CC
dv1: lda #0
 sta II
 jsr rdsrc
 beq dv2
 rts
dv2: inc SL
 bne dv3
 inc SH
dv3: dec CC
 bne dv1
 lda #0
 rts
; grava: bitmap (destino usado), entrada, bitmap (origem livre), apaga diario
dmcommit: lda DSL
 sta S_SLO
 lda DSH
 sta S_SHI
 lda NN
 sta S_NSEC
 lda #0
 sta S_MODE
 jsr S_bmrun
 jsr S_flush1
 bne cm9
 lda FI
 jsr entp
 ldy #22
 lda DSL
 sta (S_CMPL),y
 iny
 lda DSH
 sta (S_CMPL),y
 lda S_CMPH
 jsr S_flushpg
 bne cm9
 lda SRL
 sta S_SLO
 lda SRH
 sta S_SHI
 lda NN
 sta S_NSEC
 lda #1
 sta S_MODE
 jsr S_bmrun
 lda DSL
 sta S_SLO
 lda DSH
 sta S_SHI
 lda NN
 sta S_NSEC
 lda #0
 sta S_MODE
 jsr S_bmrun
 jsr S_flush1
 bne cm9
 lda JON
 beq cm8
 jsr jclear
 rts
cm8: lda #0
cm9: rts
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
; le os 8 setores da pasta que comeca em SL/SH (JFL/JFH) para $76-$7D e passa a ser a pasta atual. Z=1 ok
ldfold: lda #$FF
 sta TCH
 lda #$16
 sta II
lf1: jsr rdsrc
 bne lfx
 inc SL
 bne lf2
 inc SH
lf2: inc II
 lda II
 cmp #$1E
 bne lf1
 lda JFL
 sta S_CWL
 lda JFH
 sta S_CWH
 lda #0
lfx: rts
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
 ldy WFI
 cpy #$FF
 beq pn9
 lda #1
 sta IXP,y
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
