; FORMAT.COM - apaga todos os dados do disco (mantem o sistema, WILD, XCOPY, CHKDSK, SCANDISK, DISKCOPY e FORMAT), pede o nome do disco
COUT = $FDED
HOME = $FC58
SCAN = $F043
WAITREL = $F01B
TT = $03D0
SYT = $03D1
SL0 = $03D2
SL1 = $03D3
SD0 = $03D4
SD1 = $03D5
PCT = $03D6
PCV = $03DA
TGT = $03DB
CUR = $03DC
KT = $0800
NMB = $08E0
P1 = $08F4
P2 = $08F5
NS = $08F6
KI = $08F7
LBUF = $0200
ARG = $0364
.org $9000
; a cauda (rotinas so do FORMAT no proprio disco) vem no fim do arquivo e roda em $0900 (TAIL):
; copia antes de carregar o TKDOS4.SYS em $A000. No outro drive o $0900 vira lote de copia (exn), mas la a cauda nao e usada.
 ldx #0
tc0: lda FIMP,x
 sta TAIL,x
 inx
 cpx #<FIMT-TAIL
 bne tc0
 lda S_DRV
 sta CUR
 sta TGT
 ldx ARG
fp1: lda LBUF,x
 cmp #$A0
 bne fp2
 inx
 jmp fp1
fp2: cmp #$8D
 beq fp9
 lda LBUF+1,x
 cmp #$BA
 bne fpu
 lda LBUF,x
 sec
 sbc #$C1
 cmp #2
 bcs fpu
 sta TGT
 jmp fp9
fpu: lda #<mus
 ldx #>mus
 jmp pm0
fp9: jsr S_fsmount
 beq fv1
 lda #<mvi
 ldx #>mvi
 jmp pm0
fv1: jsr ssys
 jsr S_ffind
 bcc fv2
 lda #<mns
 ldx #>mns
 jmp pm0
fv2: ldy #20
 lda (S_ENTL),y
 sta SYT
 ldy #26
 lda (S_ENTL),y
 sta SL0
 iny
 lda (S_ENTL),y
 sta SL1
 ldy #29
 lda (S_ENTL),y
 sta SD0
 iny
 lda (S_ENTL),y
 sta SD1
 lda SL1
 cmp #13
 bcc fv3
 lda #<mns
 ldx #>mns
 jmp pm0
fv3: lda #$A0
 sta S_DPG
 jsr S_fload
 beq fv4
 lda #<mler
 ldx #>mler
 jmp pm0
; le a trilha 0 do disco do sistema antes da confirmacao (o disco pode ser trocado depois)
fv4: lda #0
 sta ERRS
 sta ERRH
 sta ASL
 sta ASH
 sta NOVA
 lda #16
 sta CNT
 lda #$B0
 sta DPG
 jsr rdr
 lda ERRS
 ora ERRH
 beq fv4a
 lda #<mlt
 ldx #>mlt
 jmp pm0
; copia do superbloco e da 1a pagina do diretorio, logo depois de montar: diz depois se o disco foi trocado
; (versao o: a pagina $7500 e a janela da tabela e muda com o uso; o superbloco tem o nome do disco)
fv4a: jsr S_fsmount
 ldx #0
fvc: lda $7400,x
 sta $AD00,x
 lda $7600,x
 sta $AE00,x
 inx
 bne fvc
 ldx #0
kl0: stx KI
 lda ktl,x
 pha
 ldx #>nwil
 lda KI
 asl a
 asl a
 asl a
 asl a
 asl a
 tay
 pla
 jsr keep1
 ldx KI
 inx
 cpx #7
 bne kl0
 jsr HOME
 ldx #12
 ldy #1
 jsr at
 lda #<mtit
 ldx #>mtit
 jsr pm
 lda #$A0
 jsr COUT
 lda TGT
 clc
 adc #$C1
 jsr COUT
 lda #$BA
 jsr COUT
 ldy #4
 lda #<mw1
 ldx #>mw1
 jsr apm
 ldy #6
 lda #<mw2
 ldx #>mw2
 jsr apm
 lda TGT
 cmp CUR
 bne fw3
 ldy #8
 lda #<mw4
 ldx #>mw4
 jsr apm
fw3: ldy #10
 lda #<mw3
 ldx #>mw3
 jsr apm
fk1: jsr WAITREL
fk2: jsr SCAN
 bcc fk2
 cmp #$D3
 beq go
 cmp #$CE
 beq fcan
 cmp #$83
 bne fk1
fcan: ldy #12
 lda #<mcan
 ldx #>mcan
 jmp apm
go: jsr HOME
 ldx #12
 ldy #1
 jsr at
 lda #<mtit
 ldx #>mtit
 jsr pm
 lda #$A0
 jsr COUT
 lda TGT
 clc
 adc #$C1
 jsr COUT
 lda #$BA
 jsr COUT
 ldy #4
 lda #<mfor
 ldx #>mfor
 jsr apm
 ldy #14
 lda #<mnd
 ldx #>mnd
 jsr apm
 ldx #1
 ldy #8
 jsr at
 lda #$A8
 jsr COUT
 ldx #36
 ldy #8
 jsr at
 lda #$A9
 jsr COUT
; disco de destino diferente do atual: formata em baixo nivel e grava boot + sistema
 jsr frame
 lda TGT
 cmp CUR
 beq gl1
 jmp rm1
; mesmo drive: o disco ainda e o mesmo da partida? (superbloco e diretorio iguais)
gl1: jsr S_fsmount
 bne gnov
 ldx #0
gcm: lda $7400,x
 cmp $AD00,x
 bne gnov
 lda $7600,x
 cmp $AE00,x
 bne gnov
 inx
 bne gcm
 beq zloc
; outro disco: formata o disco todo e grava o sistema que esta na memoria
gnov: inc NOVA
 jmp rm1
; disco antigo: passa para o formato novo antes (tcvt), assim a cadeia de cada arquivo mantido esta na tabela
zloc: jsr S_tcvt
 bne zlx
 jsr kmap
 beq zl0
zlx: jmp ferr
; zera a pagina de origem
zl0: ldy #0
 lda #0
zl: sta $B000,y
 iny
 bne zl
 lda #1
 sta TT
 jsr fbar
tl: lda TT
 cmp #17
 beq tskip
 sta S_TRKW
 jsr S_seek
 lda #0
 sta S_SECT
sl: jsr inkeep
 bcs fo1
 lda #$B0
 sta S_ESH
 jsr S_encode
 jsr S_wrsec
 beq fo1
 jmp ferr
fo1:
 inc S_SECT
 lda S_SECT
 cmp #16
 bne sl
tskip: inc TT
 lda TT
 jsr fbar
 lda TT
 cmp #35
 bne tl
; refaz o sistema de arquivos
 ldy #12
 lda #<mfs
 ldx #>mfs
 jsr apm
; sistema de arquivos vazio (o mesmo do disco novo: mkvol), com o nome do disco de antes; depois a tabela (tcvt)
 ldx #15
fl1: lda $7410,x
 sta KBM+$80,x
 dex
 bpl fl1
 jsr mkvol
 bne fzx
 ldx #15
fl2: lda KBM+$80,x
 sta $7410,x
 dex
 bpl fl2
 lda #$D4
 sta $7400
 lda #$74
 jsr S_flushpg
 bne fzx
 jsr tzap
 beq mksys
fzx: jmp ferr
mksys: jsr ssys
 lda #$A0
 sta S_ESH
 lda SYT
 sta S_FTYPE
 lda SD0
 sta S_FLD0
 lda SD1
 sta S_FLD0+1
 lda SL0
 sta S_FLN0
 lda SL1
 sta S_FLN0+1
 jsr S_fcreate
 beq fo3
 jmp ferr
fo3: jsr extras
 beq fo3a
 cmp #$FE
 beq fx9c
 jmp ferr
; cancelado numa troca: monta o disco que esta no drive (o diretorio na memoria era o do outro disco)
fx9c: jsr S_fsmount
 ldy #14
 jsr clr
 ldy #12
 jsr clr
 lda #<mcn
 ldx #>mcn
 jmp pm
fo3a: jsr rdlab
 jsr conta
 jsr tocur
 lda #<mok
 ldx #>mok
 jsr pm
; resumo: total, ocupado e livre
 lda #$30
 ldx #$02
 jsr pby
 lda #<ms1
 ldx #>ms1
 jsr pm
 lda #$30
 sec
 sbc S_FREEL
 pha
 lda #$02
 sbc S_FREEH
 tax
 pla
 jsr pby
 lda #<ms2
 ldx #>ms2
 jsr pm
 lda S_FREEL
 ldx S_FREEH
 jsr pby
 lda #<ms3
 ldx #>ms3
 jsr pm
; como no MS-DOS: tamanho da unidade de alocacao (1 setor) e quantas estao livres
 lda #1
 ldx #0
 jsr pby
 lda #<ms4
 ldx #>ms4
 jsr pm
 lda S_FREEL
 sta S_V0
 lda S_FREEH
 sta S_V1
 lda #0
 sta S_V2
 jsr S_p24
 lda #<ms5
 ldx #>ms5
 jsr pm
 lda #<mnm3
 ldx #>mnm3
 jsr pm
 lda #<NMB
 ldx #>NMB
 jsr pm
 lda #$8D
 jmp COUT
; nome do disco (gravado onde o LABEL grava). ENTER ou CTRL-C mantem o nome atual
rdlab: ldy #12
 jsr clr
 lda #<mnm
 ldx #>mnm
 jsr pm
 ldy #13
 jsr clr
 lda #<mnm2
 ldx #>mnm2
 jsr pm
 lda #<$7410
 ldx #>$7410
 jsr pm
 ldy #14
 jsr clr
 lda #$BF
 jsr COUT
 lda #0
 sta NS
rb1: jsr WAITREL
rb2: jsr SCAN
 bcc rb2
 cmp #$8D
 beq rb8
 cmp #$83
 beq rb9
 cmp #$88
 bne rb3
 ldy NS
 beq rb1
 dec NS
 lda #$88
 jsr COUT
 lda #$A0
 jsr COUT
 lda #$88
 jsr COUT
 jmp rb1
rb3: cmp #$E1
 bcc rb4
 cmp #$FB
 bcs rb1
 and #$DF
rb4: cmp #$A0
 bcc rb1
 cmp #$E0
 bcs rb1
 ldy NS
 cpy #11
 bcs rb1
 sta NMB,y
 inc NS
 jsr COUT
 jmp rb1
rb8: ldy NS
 beq rb9
 ldx #15
 lda #0
rbz: sta $7410,x
 dex
 bpl rbz
 ldy #0
rbc: lda NMB,y
 sta $7410,y
 iny
 cpy NS
 bne rbc
 lda #$74
 jsr S_flushpg
rb9: ldx #11
rbk: lda $7410,x
 sta NMB,x
 dex
 bpl rbk
 ldy #12
 jsr clr
 ldy #13
 jsr clr
 ldy #14
; apaga a linha Y e deixa o cursor no inicio dela
clr: sty IROW
 ldx #0
 jsr at
 lda #39
 sta P2
cl1: lda #$A0
 jsr COUT
 dec P2
 bne cl1
 ldx #0
 ldy IROW
 jmp at
; setores (A=baixo X=alto) em bytes, com ponto de milhar
pby: sta S_V1
 stx S_V2
 lda #0
 sta S_V0
 jmp S_p24
; setores livres do disco montado (mapa de bits)
conta: lda #0
 sta S_FREEL
 sta S_FREEH
 sta S_TNL
 sta S_TNH
ct1: jsr S_tget
 bne ct2
 lda S_TVL
 ora S_TVH
 bne ct2
 inc S_FREEL
 bne ct2
 inc S_FREEH
ct2: jsr tnnx
 bcc ct1
 rts
NOVA: .byte 0
; volta ao drive do sistema se o destino era outro (fim normal e erro) e posiciona a linha 12
tocur: lda TGT
 cmp CUR
 beq tc1
 lda CUR
 jsr S_chdrv
tc1: ldx #0
 ldy #12
 jmp at
; X = X+32 (proxima entrada da tabela KT), Z=1 no fim (224)
nx32: txa
 clc
 adc #32
 tax
 cpx #224
 rts
ferr2: pla
; qualquer erro: volta ao drive do sistema (como no fim normal), para o B: com disco ruim nao prender o shell
; antes de voltar ao drive do sistema: mostra na linha 16, em hexadecimal, o estado da ultima operacao de disco:
; drive, trilha pedida, setor, cabecalhos lidos, setores lidos, trilhas erradas, tempo esgotado (alto)
ferr: ldx #0
 ldy #16
 jsr at
 ldy #6
fe0: ldx eadr,y
 lda $0300,x
 pha
 lsr a
 lsr a
 lsr a
 lsr a
 jsr S_phx
 pla
 and #15
 jsr S_phx
 lda #$A0
 jsr COUT
 dey
 bpl fe0
 jsr tocur
 lda #<mer
 ldx #>mer
 jmp pm
eadr: .byte $10,$0E,$09,$08,$03,$02,$5C
; linha Y, coluna 0, mensagem A/X
apm: sty $25
 ldy #0
 sty $24
 jmp pm
pm0: jsr pm
 rts
; (versao k: tirado daqui um trecho que nunca era executado, sem rotulo usado e depois de rts)
rm1: lda TGT
 jsr S_drvsel
 lda #0
 jsr probe
 cmp #$11
 bne rm1a
 lda CUR
 jsr S_chdrv
 ldy #12
 lda #<mnd1
 ldx #>mnd1
 jmp apm
rm1a: jsr llfmt
 bcc rm2
 jmp ferr
rm2: lda #0
 sta ASL
 sta ASH
 lda #16
 sta CNT
 lda #$B0
 sta DPG
 jsr wrr
 beq rm3
 jmp ferr
rm3: ldy #12
 lda #<mfs
 ldx #>mfs
 jsr apm
 jsr mkvol
 beq rm4
 jmp ferr
rm4: lda TGT
 jsr S_chdrv
 beq rm5
 jmp ferr
rm5: jmp mksys
snm: .asc "TKDOS4.SYS"
 .byte 0
nwil: .asc "WILD.COM"
 .byte 0
nxcp: .asc "XCOPY.COM"
 .byte 0
nchk: .asc "CHKDSK.COM"
 .byte 0
nscd: .asc "SCANDISK.COM"
 .byte 0
ndcp: .asc "DISKCOPY.COM"
 .byte 0
nfmt: .asc "FORMAT.COM"
 .byte 0
nbds: .asc "BASICDOS.SYS"
 .byte 0
ktl: .byte <nwil,<nxcp,<nchk,<nscd,<ndcp,<nfmt,<nbds
ndos: .asc "DOS"
 .byte 0
; ---- arquivos mantidos alem do sistema: WILD.COM e XCOPY.COM (sem eles DIR, CD, MD, DEL e COPY com
; curinga, pasta ou drive nao funcionam no disco formatado). KT guarda a entrada de diretorio (32 bytes) de cada um;
; primeiro byte 0 = nao existe no disco de origem.
ssys: lda #<snm
 ldx #>snm
; A/X = nome terminado em 0; copia para S_FNAME com espacos ate 20
setnm: sta snm1+1
 stx snm1+2
 ldy #0
snm1: lda $FFFF,y
 beq snm2
 sta S_FNAME,y
 iny
 bne snm1
snm2: lda #$A0
snm3: cpy #20
 beq snm4
 sta S_FNAME,y
 iny
 bne snm3
snm4: rts
; A/X = nome, Y = posicao em KT: guarda a entrada do arquivo, se existir e tiver setores.
; Procura na raiz e, se nao achar, na pasta DOS (KT+31 = 1). Volta sempre para a raiz.
keep1: sty KOFF
 jsr setnm
 ldx KOFF
 lda #0
 sta KT,x
 sta KT+31,x
 jsr S_ffind
 bcc k1c0
 ldy #19
k1s: lda S_FNAME,y
 sta NMB,y
 dey
 bpl k1s
 lda #<ndos
 ldx #>ndos
 jsr setnm
 lda #1
 jsr S_fchdir
 bne k1x
 ldy #19
k1t: lda NMB,y
 sta S_FNAME,y
 dey
 bpl k1t
 jsr S_ffind
 bcs k1r
 ldx KOFF
 lda #1
 sta KT+31,x
 jsr k1c0
k1r: lda #0
 jmp S_fchdir
k1c0: ldy #24
 lda (S_ENTL),y
 beq k1x
 ldy #0
 ldx KOFF
k1c: lda (S_ENTL),y
 sta KT,x
 inx
 iny
 cpy #31
 bne k1c
k1x: rts
; formatacao no proprio disco: C=1 se o setor TT/S_SECT pertence a um arquivo mantido (nao e apagado)
inkeep: lda TT
 lsr a
 lsr a
 lsr a
 lsr a
 sta S_TNH
 lda TT
 asl a
 asl a
 asl a
 asl a
 ora S_SECT
 sta S_TNL
 jsr bpos
 and KBM,x
 cmp #1
 rts
; depois de gravar o sistema: no proprio disco devolve a entrada (o arquivo ficou no lugar);
; em outro drive le o arquivo do drive atual para $A000 e grava no disco novo. A=0 ok.
extras: lda NOVA
 bne exn
 lda TGT
 cmp CUR
 bne exn
 ldx #0
ex1: stx KOFF
 lda KT,x
 bne ex1a
 jmp ex9
ex1a: jsr S_ffree
 bcs exf
 ldx KOFF
 ldy #0
ex2: lda KT,x
 sta (S_ENTL),y
 inx
 iny
 cpy #31
 bne ex2
 lda #0
 sta (S_ENTL),y
 lda S_ENTL+1
 jsr S_flushpg
 bne exf
 jmp ex9
exf: lda #$FF
 rts
ex9: ldx KOFF
 jsr nx32
 beq ex10
 jmp ex1
ex10: lda #0
 rts
exe:
enf: lda #$FF
 rts
enc: lda #$FE
 rts
; disco novo ou outro drive: as ferramentas vem do disco do sistema em lotes.
; Cada lote usa $A000-$BFFF e $0900-$10FF (livres depois da formatacao).
; KT+21: 0 = falta copiar, $FF = copiado, outro = pagina onde esta neste lote.
exn: ldx #0
ez0: lda #0
 sta KT+21,x
 lda KT+24,x
 cmp #33
 bcc ez1
 lda #$FF
 sta KT+21,x
ez1: jsr nx32
 bne ez0
; ainda falta algum?
eb: ldx #0
eb0: lda KT,x
 beq eb0n
 lda KT+21,x
 beq eb2
eb0n: jsr nx32
 bne eb0
 lda #0
 rts
eb2: lda #$A0
 sta P1
 lda #$09
 sta P2
 lda NOVA
 beq en1
 lda #2
 ldx CUR
 jsr insk
 bcs enc
en1: lda CUR
 jsr S_chdrv
 beq en1c
 jmp enf
en1c: ldx #0
en2: stx KOFF
 lda KT,x
 beq en3
 lda KT+21,x
 bne en3
 lda KT+24,x
 sta NS
 lda P1
 clc
 adc NS
 cmp #$C1
 bcs en2r
 lda P1
 sta PGN
 adc NS
 sta P1
 jmp en2l
en2r: lda P2
 clc
 adc NS
 cmp #$12
 bcs en3
 lda P2
 sta PGN
 adc NS
 sta P2
en2l: ldx KOFF
 lda PGN
 sta KT+21,x
 lda KT+31,x
 beq en2n
 lda #<ndos
 ldx #>ndos
 jsr setnm
 lda #1
 jsr S_fchdir
 beq en2j
 jmp enf
en2j: ldx KOFF
en2n: jsr knm
 lda PGN
 sta S_DPG
 jsr S_fload
 beq en2k
 jmp enf
en2k: ldx KOFF
 lda KT+31,x
 beq en3
 lda #0
 jsr S_fchdir
en3: ldx KOFF
 jsr nx32
 beq zb1
 jmp en2
zb1:
 lda NOVA
 beq en4
 lda #1
 ldx CUR
 jsr insk
 bcc zb2
 jmp enc
zb2:
en4: lda TGT
 jsr S_chdrv
 bne enz
 ldx #0
en5: stx KOFF
 lda KT,x
 beq en6
 lda KT+21,x
 beq en6
 cmp #$FF
 beq en6
 jsr knm
 lda KT+20,x
 sta S_FTYPE
 lda KT+26,x
 sta S_FLN0
 lda KT+27,x
 sta S_FLN0+1
 lda KT+29,x
 sta S_FLD0
 lda KT+30,x
 sta S_FLD0+1
 lda KT+21,x
 sta S_ESH
 jsr S_fcreate
 bne enz
 ldx KOFF
 lda #$FF
 sta KT+21,x
en6: ldx KOFF
 jsr nx32
 bne en5
 jmp eb
enfj: jmp enf
enz: lda #$FF
 rts
; nome da entrada KOFF -> S_FNAME (X volta = KOFF)
knm: ldy #0
kn1: lda KT,x
 sta S_FNAME,y
 inx
 iny
 cpy #20
 bne kn1
 ldx KOFF
 rts
PGN: .byte 0
KBM = $AF00
KOFF: .byte 0
LL: .byte 0
LH: .byte 0
DL: .byte 0
mus: .asc "USO: FORMAT [A:|B:]"
 .byte $8D,0
mtit: .asc "TK-DOS 4 FORMAT"
 .byte 0
mw1: .asc "APAGA TODOS OS ARQUIVOS DO DISCO"
 .byte 0
mw2: .asc "(MANTEM SISTEMA E FERRAMENTAS)"
 .byte 0
mw3: .asc "CONFIRMA? (S/N)"
 .byte 0
mw4: .asc "PARA OUTRO DISCO, TROQUE-O AGORA"
 .byte 0
ms1: .asc " BYTES NO DISCO"
 .byte $8D,0
ms2: .asc " BYTES OCUPADOS PELO SISTEMA"
 .byte $8D,0
ms3: .asc " BYTES LIVRES"
 .byte $8D,0
ms4: .asc " BYTES EM CADA UNIDADE DE ALOCACAO"
 .byte $8D,0
ms5: .asc " UNIDADES DE ALOCACAO DISPONIVEIS"
 .byte $8D,0
mlt: .asc "ERRO AO LER A TRILHA 0"
 .byte $8D,0
mcan: .asc "FORMAT CANCELADO"
 .byte $8D,0
mfor: .asc "FORMATANDO O DISCO"
 .byte 0
mnd: .asc "NAO DESLIGUE ATE TERMINAR"
 .byte 0
mfs: .asc "GRAVANDO O SISTEMA DE ARQUIVOS "
 .byte 0
mnm: .asc "NOME DO DISCO (ATE 11 LETRAS)"
 .byte 0
mnm2: .asc "ENTER MANTEM: "
 .byte 0
mnm3: .asc "NOME DO DISCO: "
 .byte 0
mok: .asc "FORMATACAO CONCLUIDA"
 .byte $8D,0
mer: .asc "ERRO NA FORMATACAO. USE SCANDISK"
 .byte $8D,0
mcn: .asc "CANCELADO: FALTAM FERRAMENTAS"
 .byte $8D,0
mvi: .asc "VOLUME ILEGIVEL"
 .byte $8D,0
mns: .asc "TKDOS4.SYS NAO ENCONTRADO"
 .byte $8D,0
mler: .asc "ERRO AO LER TKDOS4.SYS"
 .byte $8D,0
