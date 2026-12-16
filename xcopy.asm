; XCOPY.COM - faz todo COPY: entre drives A: e B:, com pasta, curinga ou nome de pasta no destino (chamado pelo COPY do shell)
LBUF = $0200
ARG = $0364
COUT = $FDED
SD = $03D0
DD = $03D1
CUR = $03D2
NL = $03D3
TMPD = $03D4
FT = $03D5
FSL = $03D6
FSH = $03D7
FNS = $03D8
FL0 = $03D9
FL1 = $03DA
FLD0 = $03DB
FLD1 = $03DC
DSL = $03DD
DSH = $03DE
REM = $03DF
CK = $03E0
DONE = $03E1
TOT = $03E2
SWP = $03EC
WILD = $03C7
WIDX = $03C8
NM = $03C9
NCP = $03CA
NSK = $03CB
WC = $03CC
PNX = $03CD
BI = $03CE
LPL = $03CF
LPH = $03ED
LST = $6000
MV = $03EF
SCAN = $F043
WAITREL = $F01B

.org $9000
 lda S_DRV
 sta CUR
 ldx ARG
 jsr pe
 jsr pn
 bcc x1
 jmp usage
x1: sta SD
 lda EXF
 sta EXS
 cpy #0
 bne x1b
 jmp usage
x1b: lda #<SFOL
 sta S_D2L
 lda #>SFOL
 sta S_D2H
 jsr psplit
 lda S_FNAME
 cmp #$A0
 bne x1c
 lda #$AA
 sta S_FNAME
 lda #$AE
 sta S_FNAME+1
 lda #$AA
 sta S_FNAME+2
x1c: ldy #19
x2: lda S_FNAME,y
 sta SNAME,y
 dey
 bpl x2
 jsr iscon
 lda #0
 sta WILD
 ldy #19
xw: lda SNAME,y
 sta PAT,y
 dey
 bpl xw
 jsr wnorm
 jsr wany
 bcc xw2
 inc WILD
xw2: ldx PNX
 jsr pe
 jsr pn
 bcc x3
; sem destino: copia para a pasta atual do drive atual, com o mesmo nome
 lda LBUF,x
 cmp #$8D
 bne xdu
 lda CONF
 beq xdf
xdu: jmp usage
xdf: lda #$A0
 ldy #19
xd1: sta S_FNAME,y
 dey
 bpl xd1
 lda #0
 sta EXF
 lda CUR
x3: sta DD
 lda EXF
 sta EXD
 lda #<DFOL
 sta S_D2L
 lda #>DFOL
 sta S_D2H
 jsr psplit
 lda S_FNAME
 cmp #$A0
 beq x3a
; destino sem barra: com curinga o nome e a pasta; ".." e a raiz
 lda DFOL
 cmp #1
 bne x3n
 lda WILD
 bne x3v
 lda S_FNAME
 cmp #$AE
 bne x4
 lda S_FNAME+1
 cmp #$AE
 bne x4
 lda S_FNAME+2
 cmp #$A0
 bne x4
x3v: ldy #19
x3u: lda S_FNAME,y
 sta DFOL,y
 dey
 bpl x3u
 jmp x3a
x3n: lda WILD
 beq x4
; com curinga e destino /NOME (pasta na raiz): o nome e a pasta (versao h)
 lda DFOL
 beq x3v
 jmp usage
x3a:
 ldy #19
x5: lda SNAME,y
 sta S_FNAME,y
 dey
 bpl x5
x4: ldy #19
x6: lda S_FNAME,y
 sta DNAME,y
 dey
 bpl x6
; --- aviso de discos
 lda #0
 sta SWP
; COPY CON: so o destino conta (sem troca de disco); FSL/FSH invalidos para a comparacao do "existe"
 lda CONF
 beq xc0
 lda DD
 sta SD
 lda #$FF
 sta FSL
 sta FSH
xc0:
; mesmo drive na origem e no destino = mesmo disco, sem pedir troca (como no MS-DOS)
 lda SD
 cmp DD
 bne p1
 jmp p3
p1: lda EXS
 ora EXD
 bne p1a
 lda #0
 sta SWP
 jmp p3
p1a: lda #0
 ldx SD
 jsr xins
 bcc p2
 jmp cancel
p2: lda SWP
 bne p3
 lda #1
 ldx DD
 jsr xins
 bcc p3
 jmp cancel
p3: lda SD
 jsr S_chdrv
 beq x7z
 lda SD
 jmp bad
x7z: lda S_TFMT
 sta TFS
x7: lda CONF
 beq x7b
 jmp y1
x7b: lda #<SFOL
 sta S_D2L
 lda #>SFOL
 sta S_D2H
 ldx SD
 jsr entf
 beq x7a
 jmp pnaoc
x7a: lda WILD
 beq x7n
 jsr blist
 lda NM
 bne x7w
 jmp nofile
x7w: lda #0
 sta WIDX
 sta NCP
 sta NSK
wl: jsr wget
x7n: ldy #19
x8: lda SNAME,y
 sta S_FNAME,y
 dey
 bpl x8
 jsr S_ffind
 bcc x9
 jmp nofile
x9: ldy #20
 lda (S_ENTL),y
 sta FT
 ldy #22
 lda (S_ENTL),y
 sta FSL
 iny
 lda (S_ENTL),y
 sta FSH
 iny
 lda (S_ENTL),y
 sta FNS
 ldy #26
 lda (S_ENTL),y
 sta FL0
 iny
 lda (S_ENTL),y
 sta FL1
 ldy #29
 lda (S_ENTL),y
 sta FLD0
 iny
 lda (S_ENTL),y
 sta FLD1
 lda FNS
 bne y1
 jmp vazio
; --- destino
y1: lda SWP
 beq y1b
 lda #1
 ldx DD
 jsr xins
 bcc y1b
 jmp cancel
y1b: lda DD
 jsr S_chdrv
 beq y2
 cmp #$11
 bne y1c
 lda #<mnd1
 ldx #>mnd1
 jmp efim
y1c: lda #1
 sta SCRH
 lda DD
 jsr askfmt
 bcc y1f
 jmp cancel
y1f: jsr HOME
 ldx #0
 ldy #4
 jsr at
 lda #<mfo
 ldx #>mfo
 jsr pm
 jsr frame
 jsr llfmt
 bcc y1g
 cmp #$55
 bne yge
 jmp prot
yge: jmp errgrav
y1g: jsr mkvol
 beq y1h
 jmp errgrav
y1h: lda DD
 jsr S_chdrv
 beq y2
 lda DD
 jmp bad
y2: lda #<DFOL
 sta S_D2L
 lda #>DFOL
 sta S_D2H
 ldx DD
 jsr entf
 beq y2a
 jmp pnaoc
y2a: ldy #19
y3: lda DNAME,y
 sta S_FNAME,y
 dey
 bpl y3
 jsr S_ffind
 bcs y4
; destino sem barra que e uma pasta existente: copia para dentro dela
 ldy #20
 lda (S_ENTL),y
 cmp #4
 bne yex
; pasta atual (1) ou raiz (0, destino "/PASTA")
 lda DFOL
 cmp #2
 bcs yex
 ldy #19
yf1: lda DNAME,y
 sta DFOL,y
 lda SNAME,y
 sta DNAME,y
 dey
 bpl yf1
 jmp y2
yex: jmp existe
y4: lda CONF
 beq y4b
 jmp conin
y4b: jsr S_ffree
 bcc y5
 jmp cheio
y5: lda FNS
 sta S_NSEC
 jsr S_falloc
 bcc y6
 jmp semesp
y6: lda S_SLO
 sta DSL
 sta DS0L
 lda S_SHI
 sta DSH
 sta DS0H
 lda #1
 sta ALC
 lda S_TFMT
 sta TFD
; mesmo disco (mesmo drive, sem troca): o falloc pode ter convertido a origem tambem
 lda SD
 cmp DD
 bne y6b
 lda SWP
 bne y6b
 lda TFD
 sta TFS
y6b:
 lda FNS
 sta REM
 sta TOT
 lda #0
 sta DONE
 sta ERRS
 sta ERRH
 jsr S_HOME
 lda #1
 sta SCRH
 lda #<mtit
 ldx #>mtit
 jsr pm
 lda SD
 cmp DD
 beq ytt
 lda #<mtd
 ldx #>mtd
 jsr pm
ytt: lda #$8D
 jsr COUT
 lda WILD
 beq y7
 jsr wshow
y7:
; --- laco de copia em blocos de ate 26 setores (buffer em $A600-$BFFF; o programa precisa terminar antes de $A600)
cl: lda REM
 cmp #27
 bcc c1
 lda #26
c1: sta CK
 lda SWP
 beq c1a
 lda #0
 ldx SD
 jsr xins
 bcc c1s
 jmp cancel
c1s: lda SD
 jsr S_drvsel
 jmp c1b
c1a: lda SD
 jsr sel
c1b: jsr sidS
 lda FSL
 sta XPL
 lda FSH
 sta XPH
 jsr mkl
 beq c1c
 jmp errleit
c1c: lda XPL
 sta FSL
 lda XPH
 sta FSH
 lda #0
 sta XRW
 jsr xrun
 lda ERRS
 ora ERRH
 beq c2
 jmp errleit
c2: lda SWP
 beq c2a
 lda #1
 ldx DD
 jsr xins
 bcc c2s
 jmp cancel
c2s: lda DD
 jsr S_drvsel
 jmp c2b
c2a: lda DD
 jsr sel
c2b: jsr sidD
 lda DSL
 sta XPL
 lda DSH
 sta XPH
 jsr mkl
 bne c2e
 lda XPL
 sta DSL
 lda XPH
 sta DSH
 lda #1
 sta XRW
 jsr xrun
 beq c5
c2e: jmp errgrav
c5: lda DONE
 clc
 adc CK
 sta DONE
 jsr prog
 lda REM
 sec
 sbc CK
 sta REM
 beq cl9
 jmp cl
cl9:
; --- metadados no destino (buffers do volume de destino continuam validos; a cadeia ja foi reservada pelo falloc)
 lda DD
 jsr sel
 jsr sidD
 lda DS0L
 sta S_SLO
 sta FSL
 lda DS0H
 sta S_SHI
 sta FSH
 jsr S_ffree
 bcc d1
 jmp cheio
d1: ldy #0
d2: lda DNAME,y
 sta (S_ENTL),y
 iny
 cpy #20
 bne d2
 lda FT
 sta (S_ENTL),y
 iny
 lda #0
 sta (S_ENTL),y
 iny
 lda FSL
 sta (S_ENTL),y
 iny
 lda FSH
 sta (S_ENTL),y
 iny
 lda TOT
 sta (S_ENTL),y
 iny
 lda #0
 sta (S_ENTL),y
 iny
 lda FL0
 sta (S_ENTL),y
 iny
 lda FL1
 sta (S_ENTL),y
 iny
 lda #0
 sta (S_ENTL),y
 iny
 lda FLD0
 sta (S_ENTL),y
 iny
 lda FLD1
 sta (S_ENTL),y
 lda #1
 jsr S_flush1
 bne egt
 lda S_ENTH
 jsr S_flushpg
 bne egt
 lda #0
 sta ALC
 jsr mvdel
 lda WILD
 bne wnext
 jsr sysk
 lda CUR
 jsr S_chdrv
 lda MV
 bne okm
 lda #<mok
 ldx #>mok
 jmp pm
okm: lda #<mmv
 ldx #>mmv
 jmp pm
; MOVE: apaga a origem depois da copia gravada (o TKDOS4.SYS fica)
mvdel: lda MV
 beq mqx
 ldy #0
mq1: lda SNAME,y
 cmp sysn,y
 bne mq2
 iny
 cpy #10
 bne mq1
 lda WILD
 bne mqx
 sta MV
mqx: rts
mq2: lda SD
 jsr S_chdrv
 bne mqe
 lda #<SFOL
 sta S_D2L
 lda #>SFOL
 sta S_D2H
 ldx SD
 jsr entf
 bne mqe
 ldy #19
mq3: lda SNAME,y
 sta S_FNAME,y
 dey
 bpl mq3
 jsr S_fdel
 beq mqx
mqe: pla
 pla
 lda #<mmd
 ldx #>mmd
 jmp efim
egt: jmp errgrav
wnext: inc NCP
 jmp wnx2
wskip: inc NSK
wnx2: inc WIDX
 lda WIDX
 cmp NM
 bcs wfin
 lda SWP
 beq wn9
 lda #0
 ldx SD
 jsr xins
 bcc wn9
 jmp cancel
wn9: lda SD
 jsr S_chdrv
 beq wn9z
 lda SD
 jmp bad
wn9z: lda S_TFMT
 sta TFS
wn10: lda #<SFOL
 sta S_D2L
 lda #>SFOL
 sta S_D2H
 ldx SD
 jsr entf
 beq wn11
 jmp pnaoc
wn11: jmp wl
wfin: jsr sysk
 lda CUR
 jsr S_chdrv
 ldx #0
 ldy #6
 jsr at
 lda NCP
 jsr pnum
 lda MV
 bne wfm
 lda #<mnc
 ldx #>mnc
 jsr pm
 jmp wfn
wfm: lda #<mnm
 ldx #>mnm
 jsr pm
wfn:
 lda NSK
 beq wf1
 jsr pnum
 lda #<mns
 ldx #>mns
 jsr pm
wf1: rts
; lista dos arquivos do volume montado que casam com PAT
blist: lda #0
 sta NM
 sta BI
 lda #<LST
 sta LPL
 lda #>LST
 sta LPH
bl1: lda BI
 lsr a
 lsr a
 lsr a
 clc
 adc #>S_DIRB
 sta S_CMPL+1
 lda BI
 and #7
 asl a
 asl a
 asl a
 asl a
 asl a
 sta S_CMPL
 ldy #0
 lda (S_CMPL),y
 beq bl3
 ldy #20
 lda (S_CMPL),y
 cmp #4
 beq bl3
 jsr wmatch
 bcc bl3
 lda LPL
 sta S_ENTL
 lda LPH
 sta S_ENTH
 ldy #19
bl2: lda (S_CMPL),y
 sta (S_ENTL),y
 dey
 bpl bl2
 lda LPL
 clc
 adc #20
 sta LPL
 bcc bl2a
 inc LPH
bl2a: inc NM
bl3: inc BI
 lda BI
 cmp #64
 bcc bl1
 rts
; nome WIDX da lista -> SNAME e DNAME
wget: lda #<LST
 sta S_ENTL
 lda #>LST
 sta S_ENTH
 ldx WIDX
 beq wg2
wg1: lda S_ENTL
 clc
 adc #20
 sta S_ENTL
 bcc wg1a
 inc S_ENTH
wg1a: dex
 bne wg1
wg2: ldy #19
wg3: lda (S_ENTL),y
 sta SNAME,y
 sta DNAME,y
 dey
 bpl wg3
 rts
; mostra o nome e n DE N
wshow: ldx #0
 ldy #1
 jsr at
 ldy #0
wsh1: lda SNAME,y
 jsr COUT
 iny
 cpy #20
 bne wsh1
 ldx #0
 ldy #2
 jsr at
 lda WIDX
 clc
 adc #1
 jsr pnum
 lda #$AF
 jsr COUT
 lda NM
 jsr pnum
 lda #$8D
 jmp COUT
; --- COPY CON: origem CON (sem pasta) = teclado
iscon: ldx #0
 lda SFOL
 cmp #1
 bne isc9
 ldy #19
isc1: lda SNAME,y
 cmp ncon,y
 bne isc9
 dey
 bpl isc1
 inx
isc9: stx CONF
 rts
ncon: .byte $C3,$CF,$CE
 .fill 17,$A0
CONF: .byte 0
; le o teclado ate CTRL-Z e grava como texto (tipo 1, carga $0800, linhas com $0D), como o EDIT
; buffer $A600-$BFFF (26 paginas); CTRL-C cancela; seta para a esquerda apaga dentro da linha
conin: lda #0
 sta FL0
 sta FL1
 sta NL
cn0: jsr ccur
cn1: jsr WAITREL
cn2: jsr SCAN
 bcc cn2
 cmp #$83
 bne cn3
 lda #$C3
 jsr cnec
 jmp cancel
cn3: cmp #$9A
 beq cnz
 cmp #$88
 beq cnb
 cmp #$8D
 beq cncr
 cmp #$A0
 bcc cn1
 jsr cput
 bcs cn1
 jsr COUT
 inc NL
 jmp cn0
cncr: jsr cput
 bcs cn1
 lda #$A0
 jsr COUT
 lda #$8D
 jsr COUT
 lda #0
 sta NL
 jmp cn0
cnb: lda NL
 beq cn1
 dec NL
 lda FL0
 bne cnb1
 dec FL1
cnb1: dec FL0
 lda #$A0
 jsr COUT
 lda #$88
 jsr COUT
 jsr COUT
 jmp cn0
cnz: lda #$DA
 jsr cnec
 lda FL0
 ora FL1
 bne cnw
 jmp cancel
cnw: ldy #19
cnw1: lda DNAME,y
 sta S_FNAME,y
 dey
 bpl cnw1
 lda #1
 sta S_FTYPE
 lda #0
 sta S_FLD0
 lda #8
 sta S_FLD1
 lda FL0
 sta S_FLN0
 lda FL1
 sta S_FLN1
 lda #$A6
 sta S_ESH
 jsr S_fcreate
 beq cnok
 cmp #$77
 bne cnw2
 jmp semesp
cnw2: cmp #$78
 bne cnw3
 jmp cheio
cnw3: jmp errgrav
cnok: lda #<mok
 ldx #>mok
 jmp efim
; cursor "_" na posicao atual (o proximo caractere escreve por cima)
ccur: lda #$DF
 jsr COUT
 lda #$88
 jmp COUT
; mostra ^ e a letra em A, e muda de linha
cnec: pha
 lda #$DE
 jsr COUT
 pla
 jsr COUT
 lda #$8D
 jmp COUT
; guarda A (sem o bit 7) no buffer; carry ligado = buffer cheio. Devolve A como veio.
cput: pha
 lda FL1
 cmp #$1A
 bcs cpf
 adc #$A6
 sta cst+2
 pla
 pha
 and #$7F
 ldx FL0
cst: sta $A600,x
 inc FL0
 bne cp1
 inc FL1
cp1: pla
 clc
 rts
cpf: pla
 rts
PAT: .fill 20,$A0
mnc: .asc " ARQUIVO(S) COPIADO(S)"
 .byte $8D,0
mns: .asc " PULADO(S): JA EXISTEM NO DESTINO"
 .byte $8D,0
; ---- erros (sempre voltam ao drive de origem do comando)
cancel: jsr libr
 lda #<mcn
 ldx #>mcn
 jmp efim
prot: lda #<mpt
 ldx #>mpt
 jmp efim
errleit: jsr libr
 lda #<mel
 ldx #>mel
 jmp efim
errgrav: jsr libr
 lda #<meg
 ldx #>meg
 jmp efim
nofile: lda #<mnf
 ldx #>mnf
 jmp efim
vazio: lda WILD
 beq vz1
 jmp wskip
vz1: lda #<mvz
 ldx #>mvz
 jmp efim
; destino ja existe: o mesmo arquivo da origem nao pode; senao pergunta se substitui (como no MS-DOS)
existe: lda SD
 cmp DD
 bne ex2
 ldy #22
 lda (S_ENTL),y
 cmp FSL
 bne ex2
 iny
 lda (S_ENTL),y
 cmp FSH
 bne ex2
 lda WILD
 beq ex1
 jmp wskip
ex1: lda #<msm
 ldx #>msm
 jmp efim
ex2: lda #<msu
 ldx #>msu
 jsr pm
 jsr WAITREL
ex3: jsr SCAN
 bcc ex3
 pha
 jsr COUT
 lda #$8D
 jsr COUT
 pla
 cmp #$D3
 beq ex4
 lda WILD
 beq ex5
 jmp wskip
ex5: jmp cancel
ex4: jsr S_fdel
 beq ex6
 jmp errgrav
ex6: jmp y4
cheio: lda #<mch
 ldx #>mch
 jmp efim
semesp: lda #<mse
 ldx #>mse
 jmp efim
usage: lda #<mus
 ldx #>mus
 jmp pm
bad: lda #<mdv
 ldx #>mdv
efim: pha
 txa
 pha
 jsr sysk
 lda CUR
 jsr S_chdrv
 pla
 tax
 pla
 jmp pm
; aviso de troca de disco: antes da tela de copia (SCRH=0) sai logo abaixo do prompt
xins: pha
 lda SCRH
 bne xi1
 pla
 ora #$80
 jmp insk
xi1: pla
 jmp insk
SCRH: .byte 0
; pede o disco do sistema de volta (so com um drive)
sysk: lda SWP
 beq syk1
 lda #2
 ldx CUR
 jsr xins
syk1: rts
; ---- formato da tabela do lado em uso (origem/destino) e janela esquecida ao trocar de disco
sidS: lda TFS
 jmp sid
sidD: lda TFD
sid: sta S_TFMT
 lda SD
 cmp DD
 bne sid1
 lda SWP
 beq sidx
sid1: jmp S_tinv
sidx: rts
; ---- XLL/XLH = CK setores da cadeia que comeca em XPH:XPL; XPH:XPL = setor seguinte. A=0 ok, $7C cadeia quebrada
mkl: ldx #0
ml1: lda XPH
 bne ml2
 lda XPL
 cmp #16
 bcc mlb
 bcs ml3
ml2: cmp #2
 bcc ml3
 bne mlb
 lda XPL
 cmp #$30
 bcs mlb
ml3: lda XPL
 sta XLL,x
 sta S_TNL
 lda XPH
 sta XLH,x
 sta S_TNH
 stx XLX
 jsr S_tget
 bne mlx
 lda S_TVL
 sta XPL
 lda S_TVH
 sta XPH
 ldx XLX
 inx
 cpx CK
 bne ml1
 lda #0
mlx: rts
mlb: lda #$7C
 rts
; ---- le (XRW=0) ou grava (XRW=1) os CK setores de XLL/XLH nas paginas $A6.., em trechos seguidos. A=0 ok
xrun: ldx #0
xr1: lda XLL,x
 sta ASL
 lda XLH,x
 sta ASH
 txa
 clc
 adc #$A6
 sta DPG
 ldy #1
xr2: inx
 cpx CK
 beq xr3
 lda XLL-1,x
 clc
 adc #1
 sta XTM
 lda XLH-1,x
 adc #0
 cmp XLH,x
 bne xr3
 lda XTM
 cmp XLL,x
 bne xr3
 iny
 bne xr2
xr3: sty CNT
 stx XLX
 lda XRW
 bne xr4
 jsr rdr
 jmp xr5
xr4: jsr wrr
 bne xrx
xr5: ldx XLX
 cpx CK
 bne xr1
 lda #0
xrx: rts
; ---- erro ou cancelamento depois do falloc: devolve a cadeia reservada (com troca de disco fica para o CHKDSK)
libr: lda ALC
 beq lbx
 lda #0
 sta ALC
 lda SWP
 bne lbx
 lda DD
 jsr sel
 jsr sidD
 lda DS0L
 sta S_SLO
 lda DS0H
 sta S_SHI
 lda TOT
 sta S_NSEC
 jmp S_ffreec
lbx: rts
XLL: .fill 26,0
XLH: .fill 26,0
XPL: .byte 0
XPH: .byte 0
TFS: .byte 0
TFD: .byte 0
DS0L: .byte 0
DS0H: .byte 0
ALC: .byte 0
XRW: .byte 0
XLX: .byte 0
XTM: .byte 0
; troca de drive sem remontar (so se mudou)
sel: cmp S_DRV
 beq selx
 jmp S_drvsel
selx: rts
; progresso: DONE/TOT setores
prog: ldx #0
 ldy #3
 jsr at
 lda #<mpg
 ldx #>mpg
 jsr pm
 lda DONE
 sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jsr S_p24
 lda #$AF
 jsr COUT
 lda TOT
 sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jsr S_p24
 lda #$8D
 jmp COUT
pe: lda LBUF,x
 cmp #$A0
 bne pe1
 inx
 jmp pe
pe1: ldy #0
 lda LBUF+1,x
 cmp #$BA
 bne pe2
 iny
pe2: sty EXF
 rts
pnaoc: lda #<mpa
 ldx #>mpa
 jmp efim
EXF: .byte 0
EXS: .byte 0
EXD: .byte 0
PSX: .byte 0
SFOL: .fill 20,$A0
DFOL: .fill 20,$A0
mpa: .asc "PASTA NAO ENCONTRADA"
 .byte $8D,0
SNAME: .fill 20,$A0
DNAME: .fill 20,$A0
mfo: .asc "FORMATANDO O DISCO"
 .byte 0
mcn: .asc "COPIA CANCELADA"
 .byte $8D,0
mpt: .asc "DISCO PROTEGIDO CONTRA GRAVACAO"
 .byte $8D,0
mtit: .asc "COPIANDO"
 .byte 0
mtd: .asc " ENTRE DRIVES"
 .byte 0
mpg: .asc "SETORES "
 .byte 0
msu: .asc "O ARQUIVO JA EXISTE NO DESTINO. SUBSTITUIR? (S/N) "
 .byte 0
msm: .asc "NAO DA PARA COPIAR UM ARQUIVO SOBRE ELE MESMO"
 .byte $8D,0
mmv: .asc "ARQUIVO MOVIDO"
 .byte $8D,0
mnm: .asc " ARQUIVO(S) MOVIDO(S)"
 .byte $8D,0
mmd: .asc "COPIADO, MAS A ORIGEM NAO FOI APAGADA"
 .byte $8D,0
sysn: .asc "TKDOS4.SYS"
mok: .asc "ARQUIVO COPIADO"
 .byte $8D,0
mel: .asc "ERRO DE LEITURA NA ORIGEM - NADA FOI GRAVADO NO DIRETORIO"
 .byte $8D,0
meg: .asc "ERRO DE GRAVACAO NO DESTINO"
 .byte $8D,0
mnf: .asc "ARQUIVO NAO ENCONTRADO"
 .byte $8D,0
mvz: .asc "ARQUIVO VAZIO"
 .byte $8D,0
mex: .asc "O ARQUIVO JA EXISTE NO DESTINO"
 .byte $8D,0
mch: .asc "DIRETORIO DO DESTINO CHEIO"
 .byte $8D,0
mse: .asc "SEM ESPACO NO DESTINO"
 .byte $8D,0
mdv: .asc "DISCO ILEGIVEL NESTE DRIVE"
 .byte $8D,0
mus: .asc "USO: COPY [A:|B:]ORIGEM [A:|B:][DESTINO]"
 .byte $8D
 .asc "     COPY CON [A:|B:]ARQUIVO (CTRL-Z GRAVA)"
 .byte $8D,0
