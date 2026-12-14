; TK-DOS 4 - etapa 2b - estagio 2 (carregado em $1100 pelo boot1)
; RWTS novo: leitura de TRILHA INTEIRA (16 setores na ordem em que passam sob a cabeca) + decodificacao 6&2 depois.
; Disco 1 (slot 1 fixo). Somente leitura nesta etapa.
COUT = $FDED
HOME = $FC58
QL = $06
QH = $07
RL = $08
RH = $09
D1L = $1A
D1H = $1B
D2L = $1C
D2H = $1D
D3L = $1E
D3H = $1F
HT = $0300
TGT = $0301
TRKW = $0302
SECT = $0303
TMP = $0304
PREV = $0305
CNTR = $0306
ERR = $0307
HDR = $0308
GOT = $0309
ACC = $030A
BADN = $030B
TOTOK = $030C
WRONG = $030E
NIBL = $030F
NIBH = $0310
PSEED = $0311
FREEL = $0314
FREEH = $0315
EIDX = $0316
V0 = $0317
V1 = $0318
V2 = $0319
T0 = $031A
T1 = $031B
PZ = $031C
DSTH = $031D
ESH = $031E
SLO = $0330
SHI = $0331
NSEC = $0332
CSLO = $0333
CSHI = $0334
RUN = $0335
MODE = $0336
REML = $0337
DPG = $0338
FIDX = $0339
TMPB = $033A
FTYPE = $033B
FLD0 = $033C
FLD1 = $033D
FLN0 = $033E
FLN1 = $033F
FNAME = $0340
CN0 = $0354
CN1 = $0355
ACC2 = $0356
OKS = $0357
KIDX = $0358
FSLO = $0359
FSHI = $035A
BCNT = $035B
DRV = $035C
ENTL = $FA
ENTH = $FB
CMPL = $FC
CMPH = $FD
CMQL = $FE
CMQH = $FF
DIRB = $7600
BMAP = $7500
SYST = 17
WSEC = $0312
SEEN = $0320
WSRC = $7000
WTW = $7100
WBUF = $7200
.org $1100
start: cld
 jsr HOME
 lda #<msg1
 sta D2L
 lda #>msg1
 sta D2H
 jsr prt
 lda #0
 jsr drvsel
 lda #0
 sta TOTOK
 sta PSEED
 lda #1
 sta TRKW
nt: jsr seek
 lda #<msg2
 sta D2L
 lda #>msg2
 sta D2H
 jsr prt
 jsr rdchk
 bcs rderr
 jsr rdout
 inc TRKW
 lda TRKW
 cmp #4
 bne nt
 lda #91
 sta PSEED
 lda #20
 sta TRKW
nw: jsr seek
 jsr wrtrk
 bcs rderr
 lda #<msg8
 sta D2L
 lda #>msg8
 sta D2H
 jsr prt
 jsr rdchk
 bcs rderr
 jsr rdout
 inc TRKW
 lda TRKW
 cmp #22
 bne nw
alldone: lda TOTOK
 cmp #80
 bne falha
 lda #<msg5
 sta D2L
 lda #>msg5
 sta D2H
 jsr prt
 jsr fsinit
 beq fi1
 jmp rderr
fi1: jsr fstest
 beq fi2
 jmp rderr
fi2: jmp fin
falha: lda #<msg6
 sta D2L
 lda #>msg6
 sta D2H
 jsr prt
 jmp fin
rderr: sta ERR
 lda #<msg7
 sta D2L
 lda #>msg7
 sta D2H
 jsr prt
 lda ERR
 lsr a
 lsr a
 lsr a
 lsr a
 jsr phx
 lda ERR
 and #$0F
 jsr phx
 lda #$8D
 jsr COUT
fin: lda $C098
fin2: jmp fin2
phx: ora #$B0
 cmp #$BA
 bcc phx1
 adc #6
phx1: jmp COUT
pnum: ldx #$B0
pn0: cmp #10
 bcc pn1
 sec
 sbc #10
 inx
 jmp pn0
pn1: pha
 cpx #$B0
 beq pn2
 txa
 jsr COUT
pn2: pla
 ora #$B0
 jmp COUT
prt: ldy #0
pr1: lda (D2L),y
 beq pr2
 jsr COUT
 iny
 bne pr1
pr2: rts
; ---- atraso: A = milissegundos (aprox., 1.02 MHz)
msw: sta CNTR
m1: ldy #204
m2: dey
 bne m2
 dec CNTR
 bne m1
 rts
; ---- A = drive (0/1): seleciona, espera o motor e recalibra o braco
drvsel: sta DRV
 tax
 lda $C09A,x
 jsr mon
 jmp recal
; ---- versao l: liga o motor do drive selecionado. Se ele estava parado, espera 1 s ate pegar velocidade.
; Como o RWTS do DOS 3.3: o motor parado deixa o dado lido sempre igual; girando, o dado muda.
mon: lda $C09E
 lda $C09C
 ldy #8
mo1: lda $C09C
 pha
 pla
 pha
 pla
 cmp $C09C
 bne mo2
 dey
 bne mo1
mo2: php
 lda $C099
 plp
 bne mo3
 ldx #4
dvw: lda #250
 jsr msw
 dex
 bne dvw
mo3: rts
; ---- versao l: desliga o motor no fim de cada leitura ou gravacao (A e os indicadores Z e N ficam como estavam)
moff: pha
 lda $C098
 pla
 rts
; ---- A = drive: seleciona e monta o volume (A=0 ok)
chdrv: jsr drvsel
 jmp fsmount
; ---- recalibra: 80 meias-trilhas para baixo ate o batente
recal: lda #80
 sta HT
 lda #0
 sta TGT
 jmp sk
; ---- posiciona na trilha TRKW (meia-trilha = 2*trilha)
seek: jsr mon
 lda TRKW
 asl a
 sta TGT
 cmp HT
 beq skr
sk: lda HT
 cmp TGT
 beq skd
 bcc skup
 sec
 sbc #1
 and #3
 asl a
 tay
 lda $C091,y
 lda #15
 jsr msw
 lda HT
 and #3
 asl a
 tay
 lda $C090,y
 lda #5
 jsr msw
 dec HT
 jmp sk
skup: clc
 adc #1
 and #3
 asl a
 tay
 lda $C091,y
 lda #15
 jsr msw
 lda HT
 and #3
 asl a
 tay
 lda $C090,y
 lda #5
 jsr msw
 inc HT
 jmp sk
skd: lda #25
 jsr msw
skr: rts
; ---- leitura de nibble com contagem para tempo limite
rdnib: lda $C09C
 bpl rdnib
 rts
rdfld: lda $C09C
 bpl rdfld
 sec
 rol a
 sta TMP
rf2: lda $C09C
 bpl rf2
 and TMP
 rts
; ---- le a trilha TRKW inteira (bruto) em $4000+setor*$200. Retorna A=0 ok, $22 cabecalho/tempo.
rdtrack: jsr mon
 jsr rdt0
 jmp moff
rdt0: lda #0
 sta GOT
 sta HDR
 sta WRONG
 ldx #15
rz: sta SEEN,x
 dex
 bpl rz
 jsr prr
 nop
 nop
 nop
ra: lda GOT
 cmp #16
 bne ra1
 lda #0
 rts
ra1: inc HDR
 lda HDR
 cmp #150
 bcc ra2
 lda #$22
 rts
ra2: ldx #0
ra2a: lda $C09C
 bpl ra2a
 cmp #$D5
 beq ra3
 inx
 bne ra2a
 inc NIBH
 lda NIBH
 cmp #$60
 bcc ra2a
 jmp tmo
ra2t: inc NIBL
 bne ra2c
 inc NIBH
ra2c: ldy NIBH
 cpy #$60
 bcs tmo
 jmp ra2
ra3: jsr rdnib
 cmp #$AA
 bne ra2t
 jsr rdnib
 cmp #$96
 bne ra2t
 jsr rdfld
 sta PREV
 jsr rdfld
 sta CNTR
 jsr rdfld
 sta SECT
 jsr rdfld
 eor SECT
 eor CNTR
 eor PREV
 bne rjn
 lda CNTR
 cmp TRKW
 beq okt
 inc WRONG
 lda WRONG
 cmp #48
 bcs tmo
 and #7
 bne rjn
 lda CNTR
 cmp #35
 bcs rjn
 asl a
 sta HT
 jsr seek
 jmp ra
tmo: lda #$22
 rts
rjn: jmp ra
okt: lda SECT
 cmp #16
 bcs rjn
 tax
 lda SEEN,x
 bne rjn
 lda SECT
 asl a
 clc
 adc #$40
 sta QH
 adc #1
 sta RH
 lda #0
 sta QL
 sta RL
 lda #40
 sta TMP
rd1: jsr rdnib
rj: cmp #$D5
 beq rd2
 dec TMP
 bne rd1
 jmp ra
; como o RWTS do DOS 3.3: se D5 nao vier seguido de AA AD, o nibble lido volta a ser testado e a busca continua (limite TMP)
rd2: jsr rdnib
 cmp #$AA
 bne rj
 jsr rdnib
 cmp #$AD
 bne rj
 ldy #0
la: lda $C09C
 bpl la
 sta (RL),y
 iny
 cpy #86
 bne la
 ldy #0
lb: lda $C09C
 bpl lb
 sta (QL),y
 iny
 bne lb
lc: lda $C09C
 bpl lc
 ldy #86
 sta (RL),y
 ldx SECT
 lda #1
 sta SEEN,x
 inc GOT
 lda #0
 sta NIBL
 sta NIBH
 jmp ra
; 3 bytes livres: mantem todos os enderecos do estagio 2 iguais aos da versao anterior (programas .COM chamam por endereco)
 nop
 nop
 nop
; ---- decodifica o setor fisico SECT (bruto em $4000+SECT*$200) para $6000+SECT*$100. A=0 ok, $33 erro.
decode: lda SECT
 asl a
 clc
 adc #$40
 sta QH
 clc
 adc #1
 sta RH
 lda #0
 sta QL
 sta RL
 lda DSTH
 sta D1H
 sta D2H
 sta D3H
 lda #0
 sta D1L
 lda #86
 sta D2L
 lda #172
 sta D3L
 ldy #0
 sty PREV
dA: lda (RL),y
 tax
 lda DEN-$80,x
 bmi dbad
 eor PREV
 sta PREV
 sta (RL),y
 iny
 cpy #86
 bne dA
 ldy #0
dB: lda (QL),y
 tax
 lda DEN-$80,x
 bmi dbad
 eor PREV
 sta PREV
 asl a
 asl a
 sta (D1L),y
 iny
 bne dB
 ldy #86
 lda (RL),y
 tax
 lda DEN-$80,x
 bmi dbad
 eor PREV
 bne dbad
 ldy #0
dC: lda (RL),y
 sta TMP
 and #3
 tax
 lda swp,x
 ora (D1L),y
 sta (D1L),y
 lda TMP
 lsr a
 lsr a
 and #3
 tax
 lda swp,x
 ora (D2L),y
 sta (D2L),y
 cpy #84
 bcs dC2
 lda TMP
 lsr a
 lsr a
 lsr a
 lsr a
 and #3
 tax
 lda swp,x
 ora (D3L),y
 sta (D3L),y
dC2: iny
 cpy #86
 bne dC
 lda #0
 rts
dbad: lda #$33
 rts
swp: .byte 0,2,1,3
; ---- confere o setor decodificado contra o padrao de teste. A=0 igual.
verify: jsr base
 lda SECT
 clc
 adc #$60
 sta D1H
 lda #0
 sta D1L
 tay
vl: tya
 eor ACC
 cmp (D1L),y
 bne vbad
 lda ACC
 clc
 adc #7
 sta ACC
 iny
 bne vl
 lda #0
 rts
vbad: lda #1
 rts
base: lda #0
 ldx TRKW
v1: clc
 adc #37
 dex
 bne v1
 ldx SECT
 beq v3
v2: clc
 adc #11
 dex
 bne v2
v3: clc
 adc PSEED
 sta ACC
 rts
msg1: .asc "TK-DOS 4 - TESTE DO RWTS"
 .byte $8D,0
msg2: .asc "TRILHA "
 .byte 0
msg3: .asc ": "
 .byte 0
msg4: .asc "/16"
 .byte $8D,0
msg5: .asc "RWTS LE+ESCREVE OK 80/80"
 .byte $8D,0
msg6: .asc "RWTS FALHOU"
 .byte $8D,0
msg7: .asc "ERRO "
 .byte 0
msg8: .asc "ESCRITA "
 .byte 0
rdchk: lda #0
 sta NIBL
 sta NIBH
 jsr rdtrack
 beq rc1
 sec
 rts
rc1: lda #0
 sta BADN
 sta SECT
rc2: lda SECT
 clc
 adc #$60
 sta DSTH
 jsr decode
 bne rc3
 jsr verify
 beq rc4
rc3: inc BADN
rc4: inc SECT
 lda SECT
 cmp #16
 bne rc2
 clc
 rts
rdout: lda TRKW
 jsr pnum
 lda #<msg3
 sta D2L
 lda #>msg3
 sta D2H
 jsr prt
 lda #16
 sec
 sbc BADN
 pha
 clc
 adc TOTOK
 sta TOTOK
 pla
 jsr pnum
 lda #<msg4
 sta D2L
 lda #>msg4
 sta D2H
 jmp prt
wrtrk: lda #$70
 sta ESH
 lda #0
 sta SECT
wt1: jsr gen
 jsr encode
 jsr wrsec
 beq wt2
 sec
 rts
wt2: inc SECT
 lda SECT
 cmp #16
 bne wt1
 clc
 rts
gen: jsr base
 lda #<WSRC
 sta D1L
 lda #>WSRC
 sta D1H
 ldy #0
g1: tya
 eor ACC
 sta (D1L),y
 lda ACC
 clc
 adc #7
 sta ACC
 iny
 bne g1
 rts
encode: lda #0
 sta D1L
 lda ESH
 sta D1H
 sta D2H
 sta D3H
 lda #86
 sta D2L
 lda #172
 sta D3L
 ldy #0
e1: lda (D1L),y
 and #3
 tax
 lda swp,x
 sta TMP
 lda (D2L),y
 and #3
 tax
 lda swp,x
 asl a
 asl a
 ora TMP
 sta TMP
 cpy #84
 bcs e2
 lda (D3L),y
 and #3
 tax
 lda swp,x
 asl a
 asl a
 asl a
 asl a
 ora TMP
 sta TMP
e2: lda TMP
 sta WTW,y
 iny
 cpy #86
 bne e1
 ldy #0
 sty PREV
e3: lda WTW,y
 sta TMP
 eor PREV
 tax
 lda TRT,x
 sta WBUF+3,y
 lda TMP
 sta PREV
 iny
 cpy #86
 bne e3
 lda #$59
 sta D2L
 lda #$72
 sta D2H
 ldy #0
e4: lda (D1L),y
 lsr a
 lsr a
 sta TMP
 eor PREV
 tax
 lda TRT,x
 sta (D2L),y
 lda TMP
 sta PREV
 iny
 bne e4
 ldx PREV
 lda TRT,x
 sta $7359
 lda #$DE
 sta $735A
 lda #$AA
 sta $735B
 lda #$EB
 sta $735C
 lda #$D5
 sta $7200
 lda #$AA
 sta $7201
 lda #$AD
 sta $7202
 rts
; ---- escreve o setor fisico SECT da trilha TRKW (so o campo de dados, como o DOS 3.3). A=0 ok, $44 nao achou, $55 protegido.
wrsec: jsr mon
 jsr wrs0
 jmp moff
wrs0: lda #0
 sta D3L
 sta NIBL
 sta NIBH
 sta HDR
 lda #$73
 sta D3H
 jsr prw
 nop
 nop
 nop
w0: inc HDR
 lda HDR
 cmp #100
 bcc w1
 lda #$44
 rts
w1: ldx #0
w1a: lda $C09C
 bpl w1a
 cmp #$D5
 beq w2
 inx
 bne w1a
 inc NIBH
 lda NIBH
 cmp #$60
 bcc w1a
 jmp wtmo
w1t: inc NIBL
 bne w1c
 inc NIBH
w1c: ldy NIBH
 cpy #$60
 bcs wtmo
 jmp w1
wtmo: lda #$44
 rts
w2: jsr rdnib
 cmp #$AA
 bne w1t
 jsr rdnib
 cmp #$96
 bne w1t
 jsr rdfld
 sta PREV
 jsr rdfld
 sta CNTR
 jsr rdfld
 sta WSEC
 jsr rdfld
 eor WSEC
 eor CNTR
 eor PREV
 bne w0j
 lda CNTR
 cmp TRKW
 bne w0j
 lda WSEC
 cmp SECT
 bne w0j
 jsr rdnib
 jsr rdnib
 jsr rdnib
 jsr rdnib
 jsr rdnib
 jmp wcore
w0j: jmp w0
msgok: .asc " LIDO OK"
 .byte $8D,0
msger: .asc " ERRO"
 .byte $8D,0
msgfs: .asc "FS OK: CRIA LE APAGA REUSA"
 .byte $8D,0
msgfb: .asc "FS FALHOU"
 .byte $8D,0
msgre: .asc "REUSOU SETOR "
 .byte 0
sbd: .byte $54,$4B,$34,1,$30,2,1,2
vname: .asc "TKDOS4"
bitm: .byte 1,2,4,8,16,32,64,128
; ---- presenca de dados no drive (antes de procurar campo): liga leitura e espera um nibble (bit 7) por 4 x 65536 leituras (~2,8 s).
; Versao h: era ~22 ms. O SDisk II (firmware Nishida, sdisk2.c writeBack/writeBackSub) guarda 5 setores gravados e, na 5a
; gravacao, salva os 5 no cartao SD dentro da interrupcao, sem mandar nibble ao TK; isso pode passar de 22 ms.
; O RWTS do DOS 3.3 nao tem esse limite (espera o bit 7 sem contar). Chamadores zeram HDR antes; HDR e o contador de fora.
; Sem nenhum nibble (drive ausente ou sem disco girando): descarta o retorno e sai da rotina chamadora com A=$11 (Z=0).
prw: lda #$11
 .byte $2C
prr: lda #$11
 pha
 lda $C09E
 lda $C09C
 ldx #0
 ldy #0
pb1: lda $C09C
 bmi pbok
 dex
 bne pb1
 dey
 bne pb1
 inc HDR
 lda HDR
 cmp #4
 bne pb1
 pla
 tax
 pla
 pla
 txa
 rts
pbok: lda #0
 sta HDR
 pla
 rts
 .fill 6,0
.page
wcore: lda $C09D
 lda $C09E
 bpl wok
 jmp wprot
wok: ldx #$10
 ldy #0
 lda #$FF
 sta $C08F,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 pha
 pla
 cmp $00
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 pha
 pla
 cmp $00
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 pha
 pla
 cmp $00
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 pha
 pla
 cmp $00
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 pha
 pla
 cmp $00
 cmp $00
w1l: lda WBUF,y
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 pha
 pla
 iny
 bne w1l
w2l: lda (D3L),y
 sta $C08D,x
 cmp $C08C,x
 pha
 pla
 nop
 nop
 iny
 cpy #93
 bne w2l
 pha
 pla
 pha
 pla
 nop
 nop
 nop
 lda $C09E
 lda $C09C
 lda #0
 rts
wprot: lda $C09C
 lda #$55
 rts
tn4: .asc "DELTA               "
ftab: .byte $E8,$03,$80
 .byte $B8,$0B,$84
 .byte $94,$11,$90
zfill: lda #0
 ldy #0
zf: sta WSRC,y
 iny
 bne zf
 rts
wr1: jsr encode
 jmp wrsec
; ---- formata o volume novo na trilha 17: superbloco (0), mapa de livres (1), diretorio plano vazio (2-9)
fsinit: lda #SYST
 sta TRKW
 jsr seek
 lda #$70
 sta ESH
 jsr zfill
 ldx #7
sb1: lda sbd,x
 sta WSRC,x
 dex
 bpl sb1
 lda #8
 sta WSRC+8
 ldx #5
sn1: lda vname,x
 sta WSRC+16,x
 dex
 bpl sn1
 lda #0
 sta SECT
 jsr wr1
 bne fserr
 jsr zfill
 ldx #69
 lda #$FF
bm1: sta WSRC,x
 dex
 bpl bm1
 lda #0
 sta WSRC
 sta WSRC+1
 sta WSRC+34
 sta WSRC+35
 lda #1
 sta SECT
 jsr wr1
 bne fserr
 jsr zfill
 lda #2
 sta SECT
fd0: jsr wr1
 bne fserr
 inc SECT
 lda SECT
 cmp #10
 bne fd0
 lda #0
fserr: rts
; ---- monta o volume: le a trilha 17 e decodifica os setores 0-9 em $7400+setor*$100
fsmount: lda #0
 sta CWL
 sta CWH
 lda #SYST
 sta TRKW
 jsr seek
 lda #0
 sta NIBL
 sta NIBH
 jsr rdtrack
 beq fm1
 rts
fm1: lda #0
 sta SECT
fm2: lda SECT
 clc
 adc #$74
 sta DSTH
 jsr decode
 bne fmer
 inc SECT
 lda SECT
 cmp #10
 bne fm2
 lda #10
 sta SECT
 lda #$7E
 sta DSTH
 jsr decode
 beq fj1
 lda #0
 sta $7E00
 lda #$EE
 sta $7E01
fj1: lda #11
 sta SECT
 lda #$7F
 sta DSTH
 jsr decode
 beq fj2
 lda #0
 sta $7F00
 lda #$EE
 sta $7F01
fj2: lda $7400
 cmp #$54
 bne fmer
 lda #0
 rts
fmer: lda #$66
 rts
; ---- (SHI:SLO) -> X = byte do mapa, Y = bit
bmcalc: lda SHI
 sta TMPB
 lda SLO
 lsr TMPB
 ror a
 lsr TMPB
 ror a
 lsr TMPB
 ror a
 tax
 lda SLO
 and #7
 tay
 rts
; ---- procura NSEC setores livres seguidos. Sai: SLO/SHI = inicio, carry limpo; carry setado se nao ha.
falloc: lda #0
 sta RUN
 sta SLO
 sta SHI
fa1: jsr bmcalc
 lda bitm,y
 and BMAP,x
 beq fa2
 lda RUN
 bne fa3
 lda SLO
 sta CSLO
 lda SHI
 sta CSHI
fa3: inc RUN
 lda RUN
 cmp NSEC
 beq fafd
 jmp fa4
fa2: lda #0
 sta RUN
fa4: inc SLO
 bne fa5
 inc SHI
fa5: lda SHI
 cmp #2
 bcc fa1
 bne fano
 lda SLO
 cmp #$30
 bcc fa1
fano: sec
 rts
fafd: lda CSLO
 sta SLO
 lda CSHI
 sta SHI
 clc
 rts
; ---- marca NSEC setores a partir de SLO/SHI: MODE 0 = usado, 1 = livre
bmrun: lda NSEC
 sta BCNT
br0: jsr bmcalc
 lda MODE
 bne br1
 lda bitm,y
 eor #$FF
 and BMAP,x
 jmp br2
br1: lda bitm,y
 ora BMAP,x
br2: sta BMAP,x
 inc SLO
 bne br3
 inc SHI
br3: dec BCNT
 bne br0
 rts
; ---- procura FNAME no diretorio. Sai: ENT = entrada, carry limpo; carry setado se nao achou.
ffind: lda #<DIRB
 sta ENTL
 lda #>DIRB
 sta ENTH
 lda #64
 sta FIDX
ff1: ldy #0
 lda (ENTL),y
 beq ff3
ff2: lda (ENTL),y
 cmp FNAME,y
 bne ff3
 iny
 cpy #20
 bne ff2
 clc
 rts
ff3: lda ENTL
 clc
 adc #32
 sta ENTL
 bcc ff4
 inc ENTH
ff4: dec FIDX
 bne ff1
 sec
 rts
; ---- procura entrada livre (primeiro byte 0)
ffree: lda #<DIRB
 sta ENTL
 lda #>DIRB
 sta ENTH
 lda #64
 sta FIDX
fr1: ldy #0
 lda (ENTL),y
 beq frok
 lda ENTL
 clc
 adc #32
 sta ENTL
 bcc fr2
 inc ENTH
fr2: dec FIDX
 bne fr1
 sec
 rts
frok: clc
 rts
; ---- grava no volume a pagina A (setor = A - $74 da trilha 17)
flushpg: sta ESH
 cmp #$76
 bcc fpr
 cmp #$7E
 bcs fpr
 lda CWL
 ora CWH
 beq fpr
 lda ESH
 sec
 sbc #$76
 clc
 adc CWL
 sta ACC2
 lda CWH
 adc #0
 sta TMPB
 lda ACC2
 lsr a
 lsr a
 lsr a
 lsr a
 sta SECT
 lda TMPB
 asl a
 asl a
 asl a
 asl a
 ora SECT
 sta TRKW
 lda ACC2
 and #15
 sta SECT
 jmp fpw
fpr: lda ESH
 sec
 sbc #$74
 sta SECT
 lda #SYST
 sta TRKW
fpw: jsr seek
 jsr encode
 jmp wrsec
; ---- cria arquivo: FNAME, FTYPE, FLD0/1, FLN0/1 (bytes), ESH = pagina de origem. A=0 ok.
fcreate: lda FLN1
 sta NSEC
 lda FLN0
 beq fc0
 inc NSEC
fc0: jsr falloc
 bcc fc1
 lda #$77
 rts
fc1: lda SLO
 sta FSLO
 lda SHI
 sta FSHI
 lda #0
 sta MODE
 jsr bmrun
 lda FSLO
 sta SLO
 lda FSHI
 sta SHI
 lda NSEC
 sta REML
fc2: lda SLO
 and #15
 sta SECT
 lda SHI
 asl a
 asl a
 asl a
 asl a
 sta TMPB
 lda SLO
 lsr a
 lsr a
 lsr a
 lsr a
 ora TMPB
 sta TRKW
 jsr seek
 jsr encode
 jsr wrsec
 beq fc3
 rts
fc3: inc ESH
 inc SLO
 bne fc4
 inc SHI
fc4: dec REML
 bne fc2
 jsr ffree
 bcc fc5
 lda #$78
 rts
fc5: ldy #0
fc6: lda FNAME,y
 sta (ENTL),y
 iny
 cpy #20
 bne fc6
 lda FTYPE
 sta (ENTL),y
 iny
 lda #0
 sta (ENTL),y
 iny
 lda FSLO
 sta (ENTL),y
 iny
 lda FSHI
 sta (ENTL),y
 iny
 lda NSEC
 sta (ENTL),y
 iny
 lda #0
 sta (ENTL),y
 iny
 lda FLN0
 sta (ENTL),y
 iny
 lda FLN1
 sta (ENTL),y
 iny
 lda #0
 sta (ENTL),y
 iny
 lda FLD0
 sta (ENTL),y
 iny
 lda FLD1
 sta (ENTL),y
 lda #1
 jsr flush1
 bne fcx
 lda ENTH
 jsr flushpg
fcx: rts
flush1: lda #>BMAP
 jmp flushpg
; ---- carrega FNAME para a pagina DPG. A=0 ok.
fload: jsr ffind
 bcc fl0
 lda #$88
 rts
fl0: ldy #22
 lda (ENTL),y
 sta CSLO
 iny
 lda (ENTL),y
 sta CSHI
 ldy #24
 lda (ENTL),y
 sta REML
fl1: lda CSLO
 lsr a
 lsr a
 lsr a
 lsr a
 sta TMPB
 lda CSHI
 asl a
 asl a
 asl a
 asl a
 ora TMPB
 sta TRKW
 jsr seek
 lda #0
 sta NIBL
 sta NIBH
 jsr rdtrack
 bne flx
 lda CSLO
 and #15
 sta SECT
fl2: lda DPG
 sta DSTH
 jsr decode
 bne flx
 inc DPG
 inc CSLO
 bne fl3
 inc CSHI
fl3: dec REML
 beq fldn
 inc SECT
 lda SECT
 cmp #16
 bne fl2
 jmp fl1
fldn: lda #0
flx: rts
; ---- pasta atual. A=0: raiz; A<>0: pasta de nome FNAME (dentro da raiz). A=0 ok, $88 nao existe, $89 nao e pasta
fchdir: pha
 jsr fsmount
 bne fcde
 pla
 beq fcdx2
 jsr ffind
 bcc fcd1
 lda #$88
 rts
fcd1: ldy #20
 lda (ENTL),y
 cmp #4
 beq fcd2
 lda #$89
 rts
fcd2: ldy #22
 lda (ENTL),y
 sta SLO
 iny
 lda (ENTL),y
 sta SHI
 lda #$76
 sta DPG
 jsr fload
 bne fcdx2
 lda SLO
 sta CWL
 lda SHI
 sta CWH
 lda #0
 rts
fcde: tax
 pla
 txa
fcdx2: rts
; ---- caminho PASTA/NOME em FNAME: entra na pasta e deixa so NOME em FNAME. "\NOME" = raiz. Sem barra: nada muda. A=0 ok
fpath: ldx #0
fp1: lda FNAME,x
 cmp #$AF
 beq fp2
 inx
 cpx #20
 bne fp1
 lda #0
 rts
fp2: stx TMPB
 ldy #0
 inx
fp3: cpx #20
 bcs fp4
 lda FNAME,x
 sta TMPN,y
 iny
 inx
 jmp fp3
fp4: lda #$A0
fp5: cpy #20
 bcs fp6
 sta TMPN,y
 iny
 jmp fp5
fp6: ldx TMPB
 lda #$A0
fp7: cpx #20
 bcs fp8
 sta FNAME,x
 inx
 jmp fp7
fp8: lda TMPB
 beq fp9
 lda #1
fp9: jsr fchdir
 bne fpe
 ldy #19
fpa: lda TMPN,y
 sta FNAME,y
 dey
 bpl fpa
 lda #0
fpe: rts
; ---- PATH: proximo lugar de busca de programa. A=0 pasta pronta (DIRB), 1 pula, $FF fim. PIX: 0 pasta atual, 1 raiz, $80.. entradas do PATH (20 B cada)
fpent: lda PIX
 bmi fpp
 bne fpr1
 inc PIX
 lda CWL
 ora CWH
 beq fps
fpok: lda #0
 rts
fpr1: lda #$80
 sta PIX
 lda CWL
 ora CWH
 beq fpok
 lda #0
 jsr fchdir
 beq fpok
fps: lda #1
 rts
fpp: cmp #$BC
 bcs fpf
 and #$7F
 tax
 lda PIX
 clc
 adc #20
 sta PIX
 lda PTHN,x
 beq fpf
 ldy #0
fpq: lda PTHN,x
 sta FNAME,y
 inx
 iny
 cpy #20
 bne fpq
 lda #1
 jsr fchdir
 bne fps
 lda #0
 rts
fpf: lda #$FF
 rts
PIX: .byte 0
PTHN: .fill 60,0
CWL: .byte 0
CWH: .byte 0
DESL: .byte 0
DESH: .byte 0
CWN: .fill 20,$A0
TMPN: .fill 20,$A0
; ---- apaga FNAME: libera os setores e zera a entrada
fdel: jsr ffind
 bcc fx0
 lda #$88
 rts
fx0: ldy #22
 lda (ENTL),y
 sta SLO
 iny
 lda (ENTL),y
 sta SHI
 ldy #24
 lda (ENTL),y
 sta NSEC
 lda #1
 sta MODE
 jsr bmrun
 ldy #0
 tya
 sta (ENTL),y
 lda #1
 jsr flush1
 bne fxx
 lda ENTH
 jsr flushpg
fxx: rts
; ---- compara CN0/CN1 bytes entre (CMPL) e (CMQL). A=0 igual.
cmpmem: ldy #0
cm1: lda CN1
 ora CN0
 beq cmok
 lda (CMPL),y
 cmp (CMQL),y
 bne cmbad
 iny
 bne cm2
 inc CMPH
 inc CMQH
cm2: lda CN0
 bne cm3
 dec CN1
cm3: dec CN0
 jmp cm1
cmok: lda #0
 rts
cmbad: lda #1
 rts
; ---- enche $8000-$A1FF com padrao
genmem: lda #0
 sta CMPL
 lda #$80
 sta CMPH
gm0: lda #3
 ldx CMPH
gb: clc
 adc #11
 dex
 bne gb
 sta ACC2
 ldy #0
gl: lda ACC2
 sta (CMPL),y
 clc
 adc #5
 sta ACC2
 iny
 bne gl
 inc CMPH
 lda CMPH
 cmp #$A2
 bne gm0
 rts
; ---- copia 20 bytes de (D2L) para FNAME
cpname: ldy #19
cn1: lda (D2L),y
 sta FNAME,y
 dey
 bpl cn1
 rts
; ---- teste do sistema de arquivos
fstest: jsr genmem
 jsr fsmount
 beq ft1
 rts
ft1: lda #0
 sta KIDX
 sta OKS
ft2: jsr setrow
 jsr cpname
 lda #1
 sta FTYPE
 lda #0
 sta FLD0
 lda #8
 sta FLD1
 jsr fcreate
 beq ft3
 rts
ft3: inc KIDX
 lda KIDX
 cmp #3
 bne ft2
 lda #0
 sta KIDX
ft4: jsr setrow
 jsr cpname
 lda #$A4
 sta DPG
 jsr fload
 beq ft5
 rts
ft5: lda #0
 sta CMPL
 sta CMQL
 lda #$A4
 sta CMPH
 lda ESH
 sta CMQH
 lda FLN0
 sta CN0
 lda FLN1
 sta CN1
 jsr cmpmem
 bne ft6
 inc OKS
 lda #<msgok
 sta D1L
 lda #>msgok
 sta D1H
 jmp ft7
ft6: lda #<msger
 sta D1L
 lda #>msger
 sta D1H
ft7: ldy #0
ft8: lda FNAME,y
 cmp #$A0
 beq ft9
 jsr COUT
 iny
 cpy #20
 bne ft8
ft9: lda D1L
 sta D2L
 lda D1H
 sta D2H
 jsr prt
 inc KIDX
 lda KIDX
 cmp #3
 bne ft4
 lda #<tn2
 sta D2L
 lda #>tn2
 sta D2H
 jsr cpname
 jsr ffind
 ldy #22
 lda (ENTL),y
 sta FSLO
 jsr fdel
 beq ft10
 rts
ft10: lda #<tn4
 sta D2L
 lda #>tn4
 sta D2H
 jsr cpname
 lda #1
 sta FTYPE
 lda #$D0
 sta FLN0
 lda #7
 sta FLN1
 lda #$80
 sta ESH
 jsr fcreate
 beq ft11
 rts
ft11: lda #<msgre
 sta D2L
 lda #>msgre
 sta D2H
 jsr prt
 lda FSLO
 jsr pnum
 lda #$8D
 jsr COUT
 lda OKS
 cmp #3
 bne ft12
 lda #<msgfs
 sta D2L
 lda #>msgfs
 sta D2H
 jsr prt
 lda #0
 rts
ft12: lda #<msgfb
 sta D2L
 lda #>msgfb
 sta D2H
 jsr prt
 lda #$99
 rts
; ---- ponteiro para a linha KIDX da tabela: D2 = nome, FLN0/1 = bytes, ESH = origem
setrow: lda KIDX
 asl a
 clc
 adc KIDX
 tax
 lda ftab,x
 sta FLN0
 lda ftab+1,x
 sta FLN1
 lda ftab+2,x
 sta ESH
 lda KIDX
 asl a
 asl a
 asl a
 asl a
 sta TMPB
 lda KIDX
 asl a
 asl a
 clc
 adc TMPB
 clc
 adc #<tn1
 sta D2L
 lda #>tn1
 adc #0
 sta D2H
 rts
tn1: .asc "ALFA                "
tn2: .asc "BETA                "
tn3: .asc "GAMA                "
p24: lda #0
 sta PZ
 ldx #0
p24l: ldy #0
p24s: sec
 lda V0
 sbc PT0,x
 sta T0
 lda V1
 sbc PT1,x
 sta T1
 lda V2
 sbc PT2,x
 bcc p24d
 sta V2
 lda T1
 sta V1
 lda T0
 sta V0
 iny
 jmp p24s
p24d: tya
 bne pp
 lda PZ
 bne pp
 cpx #5
 bne pq
pp: lda #1
 sta PZ
 tya
 ora #$B0
 jsr COUT
 cpx #2
 bne pq
 lda #$AE
 jsr COUT
pq: inx
 cpx #6
 bne p24l
 rts
PT0: .byte $A0,$10,$E8,$64,$0A,$01
PT1: .byte $86,$27,$03,$00,$00,$00
PT2: .byte $01,$00,$00,$00,$00,$00
; ---- entrada de producao: monta o volume, carrega TKDOS4.SYS em $8000 e salta
bootmain: jsr HOME
 lda #<msgb
 sta D2L
 lda #>msgb
 sta D2H
 jsr prt
 lda #0
 jsr drvsel
 jsr fsmount
 bne bmer
 lda #<sysn
 sta D2L
 lda #>sysn
 sta D2H
 jsr cpname
 lda #$80
 sta DPG
 jsr fload
 bne bmer
 jmp $8000
bmer: jsr pnum
 lda #<msger
 sta D2L
 lda #>msger
 sta D2H
 jsr prt
bmh: jmp bmh
msgb: .asc "TK-DOS 4"
 .byte $8D,0
sysn: .asc "TKDOS4.SYS          "
