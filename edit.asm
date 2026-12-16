; EDIT.COM - editor de texto TK-DOS 4 (40 colunas, menu CTRL-C, atalhos CTRL)
COUT = $FDED
HOME = $FC58
LBUF = $0200
BUF = $AC00
BUFE = $C000
MAXS = 19
P = S_CMPL
PH = S_CMPH
Q = S_CMQL
QH = S_CMQH
TPL = $0800
TPH = $0801
CPL = $0802
CPH = $0803
TOL = $0804
TOH = $0805
ENL = $0806
ENH = $0807
RPL = $0808
RPH = $0809
ROWV = $080A
EOLF = $080B
CNT = $080C
DIRTY = $080D
HASN = $080E
QUITF = $080F
CROW = $0810
CCOL = $0811
CURON = $0812
KEY = $0813
MNU = $0814
ITM = $0815
SEL = $0816
TOPI = $0817
NFL = $0818
TY = $0819
LDL = $081A
LDH = $081B
ROWC = $081C
RMAX = $081D
XB = $081E
YB = $081F
WB = $0820
SC = $0821
CNL = $0822
CNH = $0823
NLEN = $0824
NSV = $0825
COLC = $0826
BX = $0827
BY = $0828
BW = $0829
BH = $082A
TMP = $082B
SVL = $082C
SVH = $082D
ESVL = $082E
ESVH = $082F
FNM = $0830
MSGF = $0845
NB = $0870
DC0 = $0846
LNPL = $084B
LNPH = $084C
LNVL = $084D
LNVH = $084E
LNINV = $084F
FULLST = $0890
SLNL = $0891
SLNH = $0892
SCC = $0893
SDI = $0894
PADN = $0847
RDPAD = $0848
RDOFF = $0849
SCL = $084A
NIB = $0850
FIDX = $0900
.org $9000
 jmp start
; ---------------- ponteiros
; TP -> inicio da linha
ls: lda TPH
 cmp #>BUF
 bne ls2
 lda TPL
 beq lsx
ls2: lda TPL
 sec
 sbc #1
 sta P
 lda TPH
 sbc #0
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 beq lsx
 lda P
 sta TPL
 lda PH
 sta TPH
 jmp ls
lsx: rts
; TP -> fim da linha (aponta o CR ou o fim do texto)
le: lda TPH
 cmp ENH
 bcc le1
 bne lex
 lda TPL
 cmp ENL
 bcs lex
le1: lda TPL
 sta P
 lda TPH
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 beq lex
 inc TPL
 bne le
 inc TPH
 jmp le
lex: rts
; TP = TP + 1
tpinc: inc TPL
 bne tpi1
 inc TPH
tpi1: rts
tpdec: lda TPL
 bne tpd1
 dec TPH
tpd1: dec TPL
 rts
; carry setado se TP >= EN
tpge: lda TPH
 cmp ENH
 bcc tg0
 bne tg1
 lda TPL
 cmp ENL
 bcs tg1
tg0: clc
 rts
tg1: sec
 rts
; ---------------- inserir A na posicao do cursor. carry setado se cheio
ins: pha
 lda ENH
 cmp #>BUFE
 bcc ins0
 pla
 sec
 rts
ins0: lda ENL
 sec
 sbc CPL
 sta CNL
 lda ENH
 sbc CPH
 sta CNH
 lda ENL
 sta Q
 lda ENH
 sta QH
 lda ENL
 sec
 sbc #1
 sta P
 lda ENH
 sbc #0
 sta PH
ins1: lda CNL
 ora CNH
 beq ins2
 ldy #0
 lda (P),y
 sta (Q),y
 lda P
 bne ins3
 dec PH
ins3: dec P
 lda Q
 bne ins4
 dec QH
ins4: dec Q
 lda CNL
 bne ins5
 dec CNH
ins5: dec CNL
 jmp ins1
ins2: lda CPL
 sta P
 lda CPH
 sta PH
 pla
 ldy #0
 sta (P),y
 inc ENL
 bne ins6
 inc ENH
ins6: inc CPL
 bne ins7
 inc CPH
ins7: lda #1
 sta DIRTY
 clc
 rts
; apaga o byte sob o cursor
del1: lda CPH
 cmp ENH
 bcc dl0
 bne dlx
 lda CPL
 cmp ENL
 bcs dlx
dl0: lda CPL
 sta P
 lda CPH
 sta PH
 lda CPL
 clc
 adc #1
 sta Q
 lda CPH
 adc #0
 sta QH
 lda ENL
 sec
 sbc Q
 sta CNL
 lda ENH
 sbc QH
 sta CNH
dl1: lda CNL
 ora CNH
 beq dl2
 ldy #0
 lda (Q),y
 sta (P),y
 inc P
 bne dl3
 inc PH
dl3: inc Q
 bne dl4
 inc QH
dl4: lda CNL
 bne dl5
 dec CNH
dl5: dec CNL
 jmp dl1
dl2: lda ENL
 bne dl6
 dec ENH
dl6: dec ENL
 lda #1
 sta DIRTY
dlx: rts
; ---------------- video
at: stx $24
 sty $25
 rts
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
pnum: sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jmp S_p24
pnum16: sta S_V0
 stx S_V1
 lda #0
 sta S_V2
 jmp S_p24
; inverte w bytes na coluna XB, linha de texto YB (8 varreduras)
inv: lda #0
 sta SC
inv1: lda YB
 asl a
 asl a
 asl a
 clc
 adc SC
 tay
 lda yl,y
 clc
 adc XB
 sta P
 lda yh,y
 adc #0
 sta PH
 ldx WB
 ldy #0
inv2: lda (P),y
 eor #$7F
 sta (P),y
 iny
 dex
 bne inv2
 inc SC
 lda SC
 cmp #8
 bne inv1
 rts
curon: lda CURON
 bne cox
 lda #1
 sta CURON
 jmp curx
curoff: lda CURON
 beq cox
 lda #0
 sta CURON
curx: lda CCOL
 sta XB
 lda CROW
 sta YB
 lda #1
 sta WB
 jmp inv
cox: rts
; caixa: BX,BY = canto, BW largura, BH altura
box: ldx BX
 ldy BY
 jsr at
 lda #$AB
 jsr COUT
 ldx BW
 dex
 dex
bx1: lda #$AD
 jsr COUT
 dex
 bne bx1
 lda #$AB
 jsr COUT
 lda #1
 sta TMP
bx2: ldx BX
 lda BY
 clc
 adc TMP
 tay
 jsr at
 lda #$A1
 jsr COUT
 ldx BW
 dex
 dex
bx3: lda #$A0
 jsr COUT
 dex
 bne bx3
 lda #$A1
 jsr COUT
 inc TMP
 lda TMP
 clc
 adc #2
 cmp BH
 bcc bx2
 beq bx2
 ldx BX
 lda BY
 clc
 adc BH
 sec
 sbc #1
 tay
 jsr at
 lda #$AB
 jsr COUT
 ldx BW
 dex
 dex
bx4: lda #$AD
 jsr COUT
 dex
 bne bx4
 lda #$AB
 jmp COUT
; desenha uma linha de texto: ROWV = linha da tela, RP = inicio no buffer; avanca RP
drawrow: lda #0
 sta EOLF
 lda DC0
 sta $24
 sta CNT
 lda #0
 sta DC0
 lda ROWV
 sta $25
dr1: lda EOLF
 bne dr3
 lda RPH
 cmp ENH
 bcc dr2
 bne dr4
 lda RPL
 cmp ENL
 bcs dr4
dr2: lda RPL
 sta P
 lda RPH
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 beq dr4
 inc RPL
 bne dr5
 inc RPH
dr5: ora #$80
 jmp dr6
dr4: lda #1
 sta EOLF
dr3: lda PADN
 cmp #$FF
 beq dr3a
 lda PADN
 beq dr3x
 dec PADN
dr3a: lda #$A0
dr6: jsr COUT
 inc CNT
 lda CNT
 cmp #39
 bne dr1
 lda EOLF
 bne dr7
; linha mais longa que a tela: pula o resto
dr8: lda RPH
 cmp ENH
 bcc dr9
 bne dra
 lda RPL
 cmp ENL
 bcs dra
dr9: lda RPL
 sta P
 lda RPH
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 beq dr7
 inc RPL
 bne dr8
 inc RPH
 jmp dr8
dra: rts
dr7: lda RPH
 cmp ENH
 bcc drb
 bne dra
 lda RPL
 cmp ENL
 bcs dra
drb: inc RPL
 bne drc
 inc RPH
drc: rts
dr3x: rts
; desenha as linhas ROWV..RMAX a partir de RP
rdfrom: jsr drawrow
 inc ROWV
 lda ROWV
 cmp RMAX
 bcc rdfrom
 beq rdfrom
 rts
fullrd: lda TOL
 sta RPL
 lda TOH
 sta RPH
 lda #1
 sta ROWV
 lda #22
 sta RMAX
 jmp rdfrom
; rolagem de uma linha de texto (varreduras 8..183)
scrup: lda #8
 sta SC
su1: lda SC
 tay
 lda yl,y
 sta P
 lda yh,y
 sta PH
 lda SC
 clc
 adc #8
 tay
 lda yl,y
 sta Q
 lda yh,y
 sta QH
 ldy #39
su2: lda (Q),y
 sta (P),y
 dey
 bpl su2
 inc SC
 lda SC
 cmp #176
 bne su1
 rts
scrdn: lda #15
 sta SCL
scrdn1: lda #183
 sta SC
sd1: lda SC
 tay
 lda yl,y
 sta P
 lda yh,y
 sta PH
 lda SC
 sec
 sbc #8
 tay
 lda yl,y
 sta Q
 lda yh,y
 sta QH
 ldy #39
sd2: lda (Q),y
 sta (P),y
 dey
 bpl sd2
 dec SC
 lda SC
 cmp SCL
 bne sd1
 rts
; ---------------- barra de menu e status
menubar: ldx #0
 ldy #0
 jsr at
 lda #<mbar
 ldx #>mbar
 jmp pm
status: lda FULLST
 beq ss0
 ldx #0
 ldy #23
 jsr at
 jsr padrow
 ldx #0
 ldy #23
 jsr at
 lda #$A0
 jsr COUT
 lda HASN
 bne st1
 lda #<msem
 ldx #>msem
 jsr pm
 jmp st2
st1: ldy #0
st1a: lda FNM,y
 cmp #$A0
 beq st2
 sty TMP
 jsr COUT
 ldy TMP
 iny
 cpy #20
 bne st1a
st2: lda #0
 sta FULLST
 lda #$FF
 sta SLNL
 sta SLNH
 sta SCC
 sta SDI
ss0: jsr lineno
 cmp SLNL
 beq fq0
 jmp fq1
fq0:
 jmp fq2
fq1:
 jmp ss1
fq2:
 cpx SLNH
 bne fq3
 jmp ss2
fq3:
ss1: sta SLNL
 stx SLNH
 pha
 txa
 pha
 ldx #22
 ldy #23
 jsr at
 lda #$CC
 jsr COUT
 pla
 tax
 pla
 jsr pnum16
 ldx #28
 jsr padto
ss2: lda CCOL
 clc
 adc #1
 cmp SCC
 beq ss3
 sta SCC
 pha
 ldx #29
 ldy #23
 jsr at
 lda #$C3
 jsr COUT
 pla
 jsr pnum
 ldx #33
 jsr padto
ss3: lda DIRTY
 cmp SDI
 beq ss4
 sta SDI
 ldx #34
 ldy #23
 jsr at
 lda DIRTY
 beq ss5
 lda #$AA
 jmp COUT
ss5: lda #$A0
 jmp COUT
ss4: rts
padto: stx TMP
pt1: lda $24
 cmp TMP
 bcs pt2
 lda #$A0
 jsr COUT
 jmp pt1
pt2: rts
; numero da linha do cursor (cache incremental) -> A=lo X=hi
lineno: lda LNINV
 beq lnq
 lda #<BUF
 sta LNPL
 lda #>BUF
 sta LNPH
 lda #1
 sta LNVL
 lda #0
 sta LNVH
 sta LNINV
lnq: lda LNPH
 cmp CPH
 bcc lnf
 bne lnb
 lda LNPL
 cmp CPL
 bcc lnf
 bne lnb
 jmp lnd
lnf: lda LNPL
 sta P
 lda LNPH
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 bne lnf1
 inc LNVL
 bne lnf1
 inc LNVH
lnf1: inc LNPL
 bne lnf2
 inc LNPH
lnf2: jmp lnq
lnb: lda LNPL
 bne lnb1
 dec LNPH
lnb1: dec LNPL
 lda LNPL
 sta P
 lda LNPH
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 bne lnb2
 lda LNVL
 bne lnb3
 dec LNVH
lnb3: dec LNVL
lnb2: jmp lnq
lnd: lda LNVL
 ldx LNVH
 rts
msg: pha
 txa
 pha
 ldx #0
 ldy #23
 jsr at
 pla
 tax
 pla
 jsr pm
 lda #1
 sta MSGF
 sta FULLST
padrow: lda $24
 cmp #39
 bcs prx
 lda #$A0
 jsr COUT
 jmp padrow
prx: rts
; ---------------- sincroniza a vista com o cursor; calcula CROW/CCOL
sync: lda CPH
 cmp TOH
 bcc sy5
 bne sy1
 lda CPL
 cmp TOL
 bcc sy5
sy1: lda TOL
 sta TPL
 lda TOH
 sta TPH
 lda #1
 sta ROWC
sy2: lda TPH
 cmp CPH
 bcc sy3
 bne sy4
 lda TPL
 cmp CPL
 bcs sy4
sy3: lda TPL
 sta P
 lda TPH
 sta PH
 ldy #0
 lda (P),y
 cmp #$0D
 bne sy3a
 inc ROWC
 lda ROWC
 cmp #200
 bcs sy5
sy3a: jsr tpinc
 jmp sy2
sy4: lda ROWC
 cmp #23
 bcs sy5
 sta CROW
 jmp sy6
sy5: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda #10
 sta CNT
sy5a: lda TPL
 sta SVL
 lda TPH
 sta SVH
 lda TPH
 cmp #>BUF
 bne sy5b
 lda TPL
 beq sy5d
sy5b: jsr tpdec
 jsr ls
 dec CNT
 bne sy5a
 jmp sy5e
sy5d: lda SVL
 sta TPL
 lda SVH
 sta TPH
sy5e: lda TPL
 sta TOL
 lda TPH
 sta TOH
 jsr fullrd
 jmp sync
sy6: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda CPL
 sec
 sbc TPL
 sta CCOL
 rts
; ---------------- teclado
getkey: jsr $F01B
gk1: jsr $F043
 bcc gk1
 cmp #$F0
 bne gk2
 lda #$8B
 rts
gk2: cmp #$F1
 bne gk3
 lda #$8A
gk3: rts
; ---------------- tratamento de teclas
handle: lda KEY
 cmp #$83
 bne h1
 jmp menu
h1: cmp #$8D
 bne h2
 jmp doenter
h2: cmp #$88
 bne h2b
 jmp dobs
h2b: cmp #$87
 bne h3
 jmp doleft
h3: cmp #$95
 bne h4
 jmp doright
h4: cmp #$8B
 beq hup
 cmp #$85
 bne h5
hup: jmp doup
h5: cmp #$8A
 beq hdn
 cmp #$98
 bne h6
hdn: jmp dodown
h6: cmp #$82
 bne h7
 jmp dobs
h7: cmp #$84
 bne h8
 jmp dodel
h8: cmp #$99
 bne h9
 jmp dodelline
h9: cmp #$81
 bne ha
 jmp dols
ha: cmp #$8C
 bne hb
 jmp dole
hb: cmp #$94
 bne hc
 jmp dotop
hc: cmp #$86
 bne hd
 jmp doend
hd: cmp #$97
 bne he
 jmp dopgup
he: cmp #$9A
 bne hf
 jmp dopgdn
hf: cmp #$93
 bne hg
 jmp act_save
hg: cmp #$8F
 bne hh
 jmp act_open
hh: cmp #$8E
 bne hi
 jmp act_new
hi: cmp #$91
 bne hj
 jmp act_quit
hj: cmp #$E1
 bcc hk
 cmp #$FB
 bcs hk
 and #$DF
hk: cmp #$A0
 bcc hx
 cmp #$E0
 bcs hx
 jmp dochar
hx: rts
; caractere
dochar: sta KEY
 lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda CPL
 sec
 sbc TPL
 cmp #38
 bcc dc1
 lda #$0D
 jsr ins
 bcs dcx
 jsr rdrows
 jsr sync
dc1: lda KEY
 and #$7F
 jsr ins
 bcs dcx
 lda #0
 sta RDPAD
 lda #1
 sta RDOFF
 jmp rdone
dcx: lda #<mcheio
 ldx #>mcheio
 jmp msg

; redesenha da linha do cursor para baixo (apos CR)
rdrows: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr tpdec
 jsr ls
 lda TPL
 sta RPL
 lda TPH
 sta RPH
 lda CROW
 sta ROWV
 lda #22
 sta RMAX
 jmp rdfrom
; redesenha so a linha do cursor
rdone: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda RDPAD
 cmp #$FF
 beq rdfull
 lda CPL
 sec
 sbc RDOFF
 sta RPL
 lda CPH
 sbc #0
 sta RPH
 lda RPL
 sec
 sbc TPL
 sta DC0
 lda RDPAD
 sta PADN
 jmp rdgo
rdfull: lda TPL
 sta RPL
 lda TPH
 sta RPH
rdgo: lda CROW
 sta ROWV
 sta RMAX
 jsr rdfrom
 lda #$FF
 sta PADN
 sta RDPAD
 lda #0
 sta RDOFF
 sta DC0
 rts
doenter: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta ESVL
 lda TPH
 sta ESVH
 lda #$0D
 jsr ins
 bcs dex1
 lda CROW
 cmp #21
 bcs de2
 clc
 adc #2
 asl a
 asl a
 asl a
 sec
 sbc #1
 sta SCL
 jsr scrdn1
de2: lda ESVL
 sta RPL
 lda ESVH
 sta RPH
 lda CROW
 sta ROWV
 clc
 adc #1
 cmp #23
 bcc de3
 lda #22
de3: sta RMAX
 jmp rdfrom
dex1: lda #<mcheio
 ldx #>mcheio
 jmp msg
doleft: lda CPH
 cmp #>BUF
 bne dlf1
 lda CPL
 beq dlfx
dlf1: lda CPL
 bne dlf2
 dec CPH
dlf2: dec CPL
dlfx: rts
doright: lda CPH
 cmp ENH
 bcc dr_1
 bne drx
 lda CPL
 cmp ENL
 bcs drx
dr_1: inc CPL
 bne drx
 inc CPH
drx: rts
; ponteiro: sobe uma linha. carry setado se nao ha
pup: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta SVL
 lda TPH
 sta SVH
 lda CPL
 sec
 sbc TPL
 sta COLC
 lda TPH
 cmp #>BUF
 bne pu1
 lda TPL
 bne pu1
 sec
 rts
pu1: jsr tpdec
 jsr ls
 lda SVL
 sec
 sbc TPL
 sta CNL
 lda SVH
 sbc TPH
 sta CNH
 lda CNH
 bne pu2
 lda CNL
 sec
 sbc #1
 cmp COLC
 bcs pu2
 sta COLC
pu2: lda TPL
 clc
 adc COLC
 sta CPL
 lda TPH
 adc #0
 sta CPH
 clc
 rts
pdn: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda CPL
 sec
 sbc TPL
 sta COLC
 jsr le
 jsr tpge
 bcc pd1
 sec
 rts
pd1: jsr tpinc
 lda TPL
 sta SVL
 lda TPH
 sta SVH
 jsr le
 lda TPL
 sec
 sbc SVL
 sta CNL
 lda TPH
 sbc SVH
 sta CNH
 lda CNH
 bne pd2
 lda CNL
 cmp COLC
 bcs pd2
 sta COLC
pd2: lda SVL
 clc
 adc COLC
 sta CPL
 lda SVH
 adc #0
 sta CPH
 clc
 rts
doup: lda CROW
 sta SEL
 jsr pup
 bcs dux
 lda SEL
 cmp #1
 bne dux
 lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta TOL
 lda TPH
 sta TOH
 jsr scrdn
 lda TOL
 sta RPL
 lda TOH
 sta RPH
 lda #1
 sta ROWV
 sta RMAX
 jmp rdfrom
dux: rts
dodown: lda CROW
 sta SEL
 jsr pdn
 bcs ddx
 lda SEL
 cmp #22
 bne ddx
 lda TOL
 sta TPL
 lda TOH
 sta TPH
 jsr le
 jsr tpinc
 lda TPL
 sta TOL
 lda TPH
 sta TOH
 jsr scrup
 lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta RPL
 lda TPH
 sta RPH
 lda #22
 sta ROWV
 sta RMAX
 jmp rdfrom
ddx: rts
dobs: lda CPH
 cmp #>BUF
 bne bs1
 lda CPL
 beq bsx
bs1: lda CPL
 sta P
 lda CPH
 sta PH
 lda P
 bne bs2
 dec PH
bs2: dec P
 ldy #0
 lda (P),y
 sta SEL
 jsr doleft
 jsr del1
 lda SEL
 cmp #$0D
 beq bs3
 lda #1
 sta RDPAD
 jmp rdone
bs3: lda CROW
 cmp #1
 bne bs4
 lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta TOL
 lda TPH
 sta TOH
 jmp fullrd
bs4: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta RPL
 lda TPH
 sta RPH
 lda CROW
 sec
 sbc #1
 sta ROWV
 lda #22
 sta RMAX
 jmp rdfrom
bsx: rts
dodel: lda CPL
 sta P
 lda CPH
 sta PH
 lda CPH
 cmp ENH
 bcc dd1
 bne ddlx
 lda CPL
 cmp ENL
 bcs ddlx
dd1: ldy #0
 lda (P),y
 sta SEL
 jsr del1
 lda SEL
 cmp #$0D
 beq dd2
 lda #1
 sta RDPAD
 jmp rdone
dd2: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta RPL
 lda TPH
 sta RPH
 lda CROW
 sta ROWV
 lda #22
 sta RMAX
 jmp rdfrom
ddlx: rts
dodelline: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta SVL
 lda TPH
 sta SVH
 jsr le
 jsr tpge
 bcs dl_a
 jsr tpinc
dl_a: lda TPL
 sec
 sbc SVL
 sta CNL
 lda TPH
 sbc SVH
 sta CNH
 lda CNL
 ora CNH
 bne dl_c
 jmp dl_x
dl_c:
 lda SVL
 sta CPL
 sta P
 lda SVH
 sta CPH
 sta PH
 lda CPL
 clc
 adc CNL
 sta Q
 lda CPH
 adc CNH
 sta QH
 lda ENL
 sec
 sbc Q
 sta ESVL
 lda ENH
 sbc QH
 sta ESVH
dl_b: lda ESVL
 ora ESVH
 beq dl_d
 ldy #0
 lda (Q),y
 sta (P),y
 inc P
 bne dl_e
 inc PH
dl_e: inc Q
 bne dl_f
 inc QH
dl_f: lda ESVL
 bne dl_g
 dec ESVH
dl_g: dec ESVL
 jmp dl_b
dl_d: lda ENL
 sec
 sbc CNL
 sta ENL
 lda ENH
 sbc CNH
 sta ENH
 lda #1
 sta DIRTY
 lda SVL
 sta RPL
 lda SVH
 sta RPH
 lda CROW
 sta ROWV
 lda #22
 sta RMAX
 jmp rdfrom
dl_x: rts
dols: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta CPL
 lda TPH
 sta CPH
 rts
dole: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr le
 lda TPL
 sta CPL
 lda TPH
 sta CPH
 rts
dotop: lda #<BUF
 sta CPL
 lda #>BUF
 sta CPH
 rts
doend: lda ENL
 sta CPL
 lda ENH
 sta CPH
 rts
dopgup: lda #20
 sta NSV
pgu: jsr pup
 bcs pgx
 dec NSV
 bne pgu
pgx: jmp pgtop
dopgdn: lda #20
 sta NSV
pgd: jsr pdn
 bcs pgx
 dec NSV
 bne pgd
 jmp pgtop
pgtop: lda CPL
 sta TPL
 lda CPH
 sta TPH
 jsr ls
 lda TPL
 sta TOL
 lda TPH
 sta TOH
 jmp fullrd
; ---------------- menus
menu: lda #0
 sta MNU
mn0: lda #0
 sta ITM
mn1: jsr mdraw
 jsr mitem
mn2: jsr getkey
 cmp #$83
 beq mnclose
 cmp #$88
 beq mnl
 cmp #$95
 beq mnr
 cmp #$8B
 beq mnu
 cmp #$85
 beq mnu
 cmp #$8A
 beq mnd
 cmp #$98
 beq mnd
 cmp #$8D
 beq mnex
 jmp mn2
mnl: jsr mclose
 lda MNU
 bne mnl1
 lda #3
 sta MNU
mnl1: dec MNU
 jmp mn0
mnr: jsr mclose
 inc MNU
 lda MNU
 cmp #3
 bne mnr1
 lda #0
 sta MNU
mnr1: jmp mn0
mnu: jsr mitem
 lda ITM
 bne mnu1
 ldx MNU
 lda mcnt,x
 sta ITM
mnu1: dec ITM
 jsr mitem
 jmp mn2
mnd: jsr mitem
 inc ITM
 ldx MNU
 lda ITM
 cmp mcnt,x
 bne mnd1
 lda #0
 sta ITM
mnd1: jsr mitem
 jmp mn2
mnclose: jmp mclose
mnex: jsr mclose
 ldx MNU
 lda mbase,x
 clc
 adc ITM
 jmp doact
; seleciona a acao pelo codigo (1..12)
doact: cmp #1
 bne da2
 jmp act_new
da2: cmp #2
 bne da3
 jmp act_open
da3: cmp #3
 bne da4
 jmp act_save
da4: cmp #4
 bne da5
 jmp act_saveas
da5: cmp #5
 bne da6
 jmp act_quit
da6: cmp #6
 bne da7
 jmp dodelline
da7: cmp #7
 bne da8
 jmp dols
da8: cmp #8
 bne da9
 jmp dole
da9: cmp #9
 bne daa
 jmp dotop
daa: cmp #10
 bne dab
 jmp doend
dab: cmp #11
 bne dac
 jmp act_help
dac: jmp act_about
; inverte o titulo selecionado
mbar0: ldx MNU
 lda mtx,x
 sta XB
 lda mtw,x
 sta WB
 lda #0
 sta YB
 jmp inv
mbarx: rts
; desenha a caixa do menu MNU
mdraw: jsr mbar0
 ldx MNU
 lda mbx,x
 sta BX
 lda #1
 sta BY
 lda #25
 sta BW
 lda mcnt,x
 clc
 adc #2
 sta BH
 jsr box
 lda #0
 sta TMP
md1: ldx MNU
 lda mbx,x
 clc
 adc #1
 tax
 lda TMP
 clc
 adc #2
 tay
 jsr at
 ldx MNU
 lda mbase,x
 clc
 adc TMP
 jsr itemtxt
 inc TMP
 ldx MNU
 lda TMP
 cmp mcnt,x
 bne md1
 rts
; inverte a barra do item ITM
mitem: ldx MNU
 lda mbx,x
 clc
 adc #1
 sta XB
 lda ITM
 clc
 adc #2
 sta YB
 lda #23
 sta WB
 jmp inv
; imprime o texto do item de codigo A (1..12)
itemtxt: sec
 sbc #1
 tax
 lda itl,x
 sta S_D2L
 lda ith,x
 sta S_D2H
 jmp S_prt
; fecha a caixa: redesenha linhas 1..7 e a barra
mclose: jsr mbar0
 lda TOL
 sta RPL
 lda TOH
 sta RPH
 lda #1
 sta ROWV
 lda #8
 sta RMAX
 jmp rdfrom
; ---------------- acoes de arquivo
act_help: lda #<mh1
 ldx #>mh1
 jmp showmsg
act_about: lda #<mh2
 ldx #>mh2
 jmp showmsg
showmsg: sta SVL
 stx SVH
 lda #3
 sta BX
 lda #4
 sta BY
 lda #34
 sta BW
 lda #16
 sta BH
 jsr box
 lda #0
 sta TMP
sm1: ldx #5
 lda TMP
 clc
 adc #5
 tay
 jsr at
 lda SVL
 sta S_D2L
 lda SVH
 sta S_D2H
 jsr S_prt
 ldy #0
sm2: lda (S_D2L),y
 beq sm3
 iny
 bne sm2
sm3: iny
 tya
 clc
 adc SVL
 sta SVL
 lda SVH
 adc #0
 sta SVH
 inc TMP
 lda TMP
 cmp #13
 bne sm1
 jsr getkey
 jsr fullrd
 rts
; pergunta S/N na linha de status. A = S (carry limpo), N (carry limpo, A=N), outro = cancela (carry setado)
askyn: ldx #0
 ldy #23
 jsr at
 lda #<mpergs
 ldx #>mpergs
 jsr pm
 jsr getkey
 cmp #$D3
 beq ay1
 cmp #$F3
 beq ay1
 cmp #$CE
 beq ay2
 cmp #$EE
 beq ay2
 sec
 rts
ay1: lda #1
 clc
 rts
ay2: lda #0
 clc
 rts
; salva se houver alteracoes. carry setado = cancelar
confirmsave: lda DIRTY
 beq cs_ok
 jsr askyn
 bcs cs_x
 beq cs_ok
 lda HASN
 bne cs1
 jsr namedlg
 bcs cs_x
 lda #1
 sta HASN
cs1: jsr dosave
 bcs cs_x
cs_ok: clc
cs_x: rts
act_new: jsr confirmsave
 bcs anx
 lda #<BUF
 sta CPL
 sta TOL
 sta ENL
 lda #>BUF
 sta CPH
 sta TOH
 sta ENH
 lda #0
 sta DIRTY
 sta HASN
 jsr fullrd
anx: rts
act_quit: jsr confirmsave
 bcs aqx
 lda #1
 sta QUITF
aqx: rts
act_save: lda HASN
 bne as1
 jmp act_saveas
as1: jsr dosave
 rts
act_saveas: jsr namedlg
 bcs asx
 lda #1
 sta HASN
 jsr dosave
asx: rts
; ---- caixa de entrada do nome
namedlg: lda #4
 sta BX
 lda #10
 sta BY
 lda #32
 sta BW
 lda #4
 sta BH
 jsr box
 ldx #6
 ldy #11
 jsr at
 lda #<mnomep
 ldx #>mnomep
 jsr pm
 lda #0
 sta NLEN
nd1: ldx #6
 ldy #12
 jsr at
 lda #$BE
 jsr COUT
 jsr getkey
 cmp #$8D
 beq nd_ok
 cmp #$83
 beq fq4
 jmp fq5
fq4:
 jmp nd_cancel
fq5:
 cmp #$88
 beq nd_bs
 cmp #$E1
 bcc nd2
 cmp #$FB
 bcs nd2
 and #$DF
nd2: cmp #$A1
 bcc nd1
 cmp #$E0
 bcs nd1
 ldx NLEN
 cpx #20
 bcs nd1
 sta NIB,x
 inc NLEN
 ldx #7
 ldy #12
 jsr at
 jsr nd_show
 jmp nd1
nd_bs: lda NLEN
 beq nd1
 dec NLEN
 ldx #7
 ldy #12
 jsr at
 jsr nd_show
 lda #$A0
 jsr COUT
 jmp nd1
nd_show: ldy #0
nds1: cpy NLEN
 beq nds2
 lda NIB,y
 sty TMP
 jsr COUT
 ldy TMP
 iny
 jmp nds1
nds2: rts
nd_ok: lda NLEN
 beq fq6
 jmp fq7
fq6:
 jmp nd1
fq7:
 jsr fullrd
 ldy #0
nd3: lda #$A0
 cpy NLEN
 bcs nd4
 lda NIB,y
nd4: sta FNM,y
 iny
 cpy #20
 bne nd3
 clc
 rts
nd_cancel: jsr fullrd
 sec
 rts
; ---- caixa Abrir: lista os arquivos de dados e lote
opendlg: lda #0
 sta NFL
 lda #0
 sta TMP
od1: lda TMP
 jsr entp
 ldy #0
 lda (P),y
 beq od3
 ldy #20
 lda (P),y
 cmp #2
 beq od3
 ldx NFL
 lda TMP
 sta FIDX,x
 inc NFL
od3: inc TMP
 lda TMP
 cmp #64
 bne od1
 lda NFL
 bne od4
 lda #<mvazio
 ldx #>mvazio
 jsr msg
 sec
 rts
od4: lda #0
 sta SEL
 sta TOPI
 lda #6
 sta BX
 lda #3
 sta BY
 lda #28
 sta BW
 lda #16
 sta BH
 jsr box
 ldx #8
 ldy #4
 jsr at
 lda #<mabrir
 ldx #>mabrir
 jsr pm
 ldx #8
 ldy #17
 jsr at
 lda #<mabrir2
 ldx #>mabrir2
 jsr pm
od5: jsr odlist
 jsr odbar
od6: jsr getkey
 cmp #$83
 beq od_c
 cmp #$8D
 beq od_ok
 cmp #$8B
 beq od_u
 cmp #$85
 beq od_u
 cmp #$8A
 beq od_d
 cmp #$98
 beq od_d
 jmp od6
od_u: lda SEL
 beq od6
 jsr odbar
 dec SEL
 lda SEL
 cmp TOPI
 bcs od_u1
 sta TOPI
 jmp od5
od_u1: jsr odbar
 jmp od6
od_d: lda SEL
 clc
 adc #1
 cmp NFL
 bcs od6
 jsr odbar
 inc SEL
 lda SEL
 sec
 sbc TOPI
 cmp #11
 bcc od_d1
 inc TOPI
 jmp od5
od_d1: jsr odbar
 jmp od6
od_c: jsr fullrd
 sec
 rts
od_ok: ldx SEL
 lda FIDX,x
 jsr entp
 ldy #19
od7: lda (P),y
 sta FNM,y
 sta S_FNAME,y
 dey
 bpl od7
 jsr fullrd
 clc
 rts
; barra inversa do item SEL
odbar: lda #7
 sta XB
 lda SEL
 sec
 sbc TOPI
 clc
 adc #6
 sta YB
 lda #22
 sta WB
 jmp inv
; lista 11 itens a partir de TOPI
odlist: lda #0
 sta TMP
odl1: ldx #8
 lda TMP
 clc
 adc #6
 tay
 jsr at
 lda TMP
 clc
 adc TOPI
 cmp NFL
 bcs odl2
 tax
 lda FIDX,x
 jsr entp
 ldy #19
odl3: lda (P),y
 sta NB,y
 dey
 bpl odl3
 jmp odl4
odl2: ldy #19
odl2a: lda #$A0
 sta NB,y
 dey
 bpl odl2a
odl4: lda #0
 sta NB+20
 lda #<NB
 ldx #>NB
 jsr pm
 inc TMP
 lda TMP
 cmp #11
 bne odl1
 rts
; indice A -> (P) = entrada do diretorio
entp: pha
 and #7
 asl a
 asl a
 asl a
 asl a
 asl a
 sta P
 pla
 lsr a
 lsr a
 lsr a
 clc
 adc #>S_DIRB
 sta PH
 rts
act_open: jsr confirmsave
 bcs aox
 jsr opendlg
 bcs aox
 jmp loadfile
aox: rts
lfail: pha
 lda #0
 sta HASN
 pla
 jmp msg
; ---- carrega S_FNAME em BUF
loadfile: jsr S_ffind
 bcc lf1
 lda #<mnaoach
 ldx #>mnaoach
 jmp lfail
lf1: ldy #24
 lda (S_ENTL),y
 cmp #MAXS+1
 bcc lf2
 lda #<mgrande
 ldx #>mgrande
 jmp lfail
lf2: ldy #26
 lda (S_ENTL),y
 sta CNL
 iny
 lda (S_ENTL),y
 sta CNH
 lda #>BUF
 sta S_DPG
 jsr S_fload
 beq lf3
 lda #<mlerro
 ldx #>mlerro
 jmp lfail
lf3: lda #<BUF
 sta CPL
 sta TOL
 lda #>BUF
 sta CPH
 sta TOH
 lda CNL
 clc
 adc #<BUF
 sta ENL
 lda CNH
 adc #>BUF
 sta ENH
; normaliza: tira o bit 7 e quebra linhas com mais de 38 colunas
 lda #<BUF
 sta CPL
 lda #0
 sta COLC
lf4: lda CPH
 cmp ENH
 bcc lf5
 bne lf9
 lda CPL
 cmp ENL
 bcs lf9
lf5: lda CPL
 sta P
 lda CPH
 sta PH
 ldy #0
 lda (P),y
 and #$7F
 sta (P),y
 cmp #$0D
 bne lf6
 lda #0
 sta COLC
 jmp lf7
lf6: inc COLC
 lda COLC
 cmp #39
 bcc lf7
 lda #$0D
 jsr ins
 lda #0
 sta COLC
 jmp lf4
lf7: inc CPL
 bne lf4
 inc CPH
 jmp lf4
lf9: lda #<BUF
 sta CPL
 lda #>BUF
 sta CPH
 lda #0
 sta DIRTY
 lda #1
 sta HASN
 jmp fullrd
; ---- salva com arquivo temporario: cria ~EDIT.TMP, apaga o antigo, renomeia. carry setado = falhou
dosave: lda ENL
 sec
 sbc #<BUF
 sta CNL
 lda ENH
 sbc #>BUF
 sta CNH
 lda CNL
 ora CNH
 bne ds0
 lda #$0D
 sta BUF
 lda #1
 sta CNL
 lda #<BUF+1
 sta ENL
ds0: ldy #19
ds1: lda FNM,y
 sta S_FNAME,y
 dey
 bpl ds1
 lda #1
 sta TY
 lda #$00
 sta LDL
 lda #$08
 sta LDH
 jsr S_ffind
 bcs ds2
 ldy #20
 lda (S_ENTL),y
 sta TY
 ldy #29
 lda (S_ENTL),y
 sta LDL
 iny
 lda (S_ENTL),y
 sta LDH
 jmp ds3
ds2: jsr isbat
ds3: ldy #19
ds4: lda mtmp,y
 sta S_FNAME,y
 dey
 bpl ds4
 jsr S_fdel
 ldy #19
ds5: lda mtmp,y
 sta S_FNAME,y
 dey
 bpl ds5
 lda TY
 sta S_FTYPE
 lda LDL
 sta S_FLD0
 lda LDH
 sta S_FLD1
 lda CNL
 sta S_FLN0
 lda CNH
 sta S_FLN1
 lda #>BUF
 sta S_ESH
 jsr S_fcreate
 beq ds6
 cmp #$77
 bne ds5a
 lda #<msemesp
 ldx #>msemesp
 jsr msg
 sec
 rts
ds5a: lda #<mserro
 ldx #>mserro
 jsr msg
 sec
 rts
ds6: ldy #19
ds7: lda FNM,y
 sta S_FNAME,y
 dey
 bpl ds7
 jsr S_fdel
 ldy #19
ds8: lda mtmp,y
 sta S_FNAME,y
 dey
 bpl ds8
 jsr S_ffind
 bcs ds_e
 ldy #19
ds9: lda FNM,y
 sta (S_ENTL),y
 dey
 bpl ds9
 lda S_ENTH
 jsr S_flushpg
 bne ds_e
 lda #0
 sta DIRTY
 lda #<msalvo
 ldx #>msalvo
 jsr msg
 clc
 rts
ds_e: lda #<mserro
 ldx #>mserro
 jsr msg
 sec
 rts
; nome terminado em .BAT -> tipo 3
isbat: ldy #19
ib1: lda FNM,y
 cmp #$A0
 bne ib2
 dey
 bpl ib1
 rts
ib2: cpy #3
 bcc ibx
 cmp #$D4
 bne ibx
 lda FNM-1,y
 cmp #$C1
 bne ibx
 lda FNM-2,y
 cmp #$C2
 bne ibx
 lda FNM-3,y
 cmp #$AE
 bne ibx
 lda #3
 sta TY
ibx: rts
; ---------------- argumento da linha de comando e inicio
parsearg: ldx #0
pa1: lda LBUF,x
 cmp #$A0
 bne pa2
 inx
 jmp pa1
pa2: lda LBUF,x
 cmp #$8D
 beq parx
 cmp #$A0
 beq pa3
 inx
 cpx #60
 bcc pa2
parx: rts
pa3: lda LBUF,x
 cmp #$A0
 bne pa4
 inx
 jmp pa3
pa4: cmp #$8D
 beq parx
; "A:" ou "B:" antes do nome: troca para esse drive (o shell volta ao drive de antes quando o EDIT termina)
 lda LBUF+1,x
 cmp #$BA
 bne pa4b
 lda LBUF,x
 sec
 sbc #$C1
 cmp #2
 bcs pa4b
 sta PDRV
 txa
 pha
 lda S_DRV
 sta PODRV
 lda PDRV
 jsr S_chdrv
 beq pa4c
 lda PODRV
 jsr S_chdrv
 pla
 lda #<mnaoach
 ldx #>mnaoach
 jmp msg
pa4c: pla
 tax
 inx
 inx
 lda LBUF,x
 cmp #$A0
 beq parx
 cmp #$8D
 beq parx
pa4b: ldy #0
pa5: lda LBUF,x
 cmp #$A0
 beq pa6
 cmp #$8D
 beq pa6
 cpy #20
 bcs pa6
 sta FNM,y
 iny
 inx
 jmp pa5
pa6: cpy #20
 bcs pa7
 lda #$A0
 sta FNM,y
 iny
 jmp pa6
pa7: ldy #19
pa8: lda FNM,y
 sta S_FNAME,y
 dey
 bpl pa8
 lda #1
 sta HASN
 jsr S_ffind
 bcs pax
 jsr loadfile
pax: rts
PDRV: .byte 0
PODRV: .byte 0
start: lda #0
 sta MSGF
 lda #1
 sta LNINV
 sta FULLST
 lda #$FF
 sta PADN
 sta RDPAD
 lda #0
 sta DC0
 sta RDOFF
 jsr HOME
 lda #<BUF
 sta CPL
 sta TOL
 sta ENL
 lda #>BUF
 sta CPH
 sta TOH
 sta ENH
 lda #0
 sta DIRTY
 sta HASN
 sta QUITF
 sta CURON
 sta CROW
 sta CCOL
 sta MSGF
 ldy #19
st0: lda #$A0
 sta FNM,y
 dey
 bpl st0
 jsr parsearg
 jsr fullrd
 jsr menubar
 lda #1
 sta CROW
 jsr sync
 lda MSGF
 bne mn_loop
 jsr status
mn_loop: jsr curon
 jsr getkey
 sta KEY
 lda #0
 sta MSGF
 jsr curoff
 jsr handle
 lda QUITF
 bne ed_done
 lda KEY
 ldx #7
ml1: cmp mkinv,x
 bne ml2
 lda #1
 sta LNINV
 sta FULLST
 jmp ml3
ml2: dex
 bpl ml1
 lda KEY
 cmp #$82
 beq ml4
 cmp #$84
 beq ml4
 cmp #$99
 bne ml3
ml4: lda #1
 sta LNINV
ml3: jsr sync
 lda MSGF
 bne mn_loop
 jsr status
 jmp mn_loop
ed_done: jsr HOME
 rts
; ---------------- dados
mbar: .asc "  ARQUIVO   EDITAR   AJUDA"
 .byte 0
mpad: .asc "                                       "
 .byte 0
msem: .asc "SEM NOME"
 .byte 0
mcnt: .byte 5,5,2
mkinv: .byte $83,$93,$8F,$8E,$91,$FF,$FF,$FF
mtx: .byte 2,12,21
mbx: .byte 1,11,14
mtw: .byte 7,6,5
mbase: .byte 1,6,11
mpergs: .asc "SALVAR ALTERACOES? (S/N, CTRL-C CANCELA)"
 .byte 0
mnomep: .asc "NOME DO ARQUIVO:"
 .byte 0
mabrir: .asc "ABRIR ARQUIVO"
 .byte 0
mabrir2: .asc "ENTER ABRE   CTRL-C CANCELA"
 .byte 0
mvazio: .asc "NENHUM ARQUIVO DE TEXTO NO DISCO"
 .byte 0
mnaoach: .asc "ARQUIVO NAO ENCONTRADO"
 .byte 0
mcheio: .asc "TEXTO CHEIO"
 .byte 0
mgrande: .asc "ARQUIVO GRANDE DEMAIS (MAX 4864 BYTES)"
 .byte 0
mlerro: .asc "ERRO DE LEITURA DO DISCO"
 .byte 0
msemesp: .asc "SEM ESPACO NO DISCO. NADA FOI ALTERADO"
 .byte 0
mserro: .asc "ERRO AO SALVAR. VEJA ~EDIT.TMP"
 .byte 0
msalvo: .asc "ARQUIVO SALVO"
 .byte 0
mtmp: .asc "~EDIT.TMP           "
i1: .asc "NOVO            CTRL-N "
 .byte 0
i2: .asc "ABRIR...        CTRL-O "
 .byte 0
i3: .asc "SALVAR          CTRL-S "
 .byte 0
i4: .asc "SALVAR COMO...         "
 .byte 0
i5: .asc "SAIR            CTRL-Q "
 .byte 0
i6: .asc "APAGAR LINHA    CTRL-Y "
 .byte 0
i7: .asc "INICIO DA LINHA CTRL-A "
 .byte 0
i8: .asc "FIM DA LINHA    CTRL-L "
 .byte 0
i9: .asc "INICIO DO TEXTO CTRL-T "
 .byte 0
i10: .asc "FIM DO TEXTO    CTRL-F "
 .byte 0
i11: .asc "TECLAS                 "
 .byte 0
i12: .asc "SOBRE                  "
 .byte 0
itl: .byte <i1,<i2,<i3,<i4,<i5,<i6,<i7,<i8,<i9,<i10,<i11,<i12
ith: .byte >i1,>i2,>i3,>i4,>i5,>i6,>i7,>i8,>i9,>i10,>i11,>i12
mh1: .asc "TECLAS DO EDIT"
 .byte 0
 .asc " "
 .byte 0
 .asc "SETAS MOVEM; CTRL-G = ESQUERDA"
 .byte 0
 .asc "CTRL-K / CTRL-J  CIMA / BAIXO"
 .byte 0
 .asc "CTRL-E / CTRL-X  CIMA / BAIXO"
 .byte 0
 .asc "SETA ESQ / CTRL-B  APAGA ANTES"
 .byte 0
 .asc "CTRL-D  APAGA SOB O CURSOR"
 .byte 0
 .asc "CTRL-W / CTRL-Z  PAGINA"
 .byte 0
 .asc "CTRL-S SALVA   CTRL-O ABRE"
 .byte 0
 .asc "CTRL-N NOVO    CTRL-Q SAI"
 .byte 0
 .asc "CTRL-C  ABRE O MENU / CANCELA"
 .byte 0
 .asc "LINHAS COM ATE 38 COLUNAS"
 .byte 0
 .asc "TECLA PARA FECHAR"
 .byte 0
mh2: .asc "TK-DOS 4 EDIT V0.1"
 .byte 0
 .asc " "
 .byte 0
 .asc "TEXTO DE ATE 4864 BYTES"
 .byte 0
 .asc "40 COLUNAS, LINHAS ATE 38"
 .byte 0
 .asc "SALVA POR ARQUIVO TEMPORARIO"
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc " "
 .byte 0
 .asc "TECLA PARA FECHAR"
 .byte 0
