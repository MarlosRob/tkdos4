; BASICDOS.SYS - comandos de disco do TK-DOS 4 dentro do BASIC do TK2000 (PRINT CHR$(4)"COMANDO")
; Mora em $8000-$9FFF (HIMEM baixa para $7800; variaveis e buffers em $7800-$7AFF). Os buffers do nucleo de disco ficam na RAM sob a ROM
; ($C200-$FFFF, $C05B liga a RAM, $C05A volta a ROM): precisa de TK2000 com 64K.
; Arquivo sequencial: um aberto por vez, buffer em $A000-$BFFF (pagina 2 da alta resolucao), ate 8K.
; Carregado pelo EXIT do shell em $A000; as primeiras instrucoes (relocaveis) copiam tudo para $8000.
K87 = 0
CSWL = $36
CSWH = $37
KSWL = $38
KSWH = $39
PROMPT = $33
CBUF = $7900
ZPS = $7860
OMODE = $7870
CAP = $7871
CLEN = $7872
DDRV = $7873
EATCR = $7874
BNC = $7875
REMLO = $7876
REMHI = $7877
SRCL = $7878
SRCH = $7879
FOPEN = $787A
BUFV = $787B
DIRTY = $787C
FPL = $787D
FPH = $787E
FEL = $787F
FEH = $7880
CHR = $7881
SVX = $7882
SVY = $7883
XSVX = $7884
XSVY = $7885
ARGAL = $7886
ARGAH = $7887
ARGLL = $7888
ARGLH = $7889
HASA = $788A
HASL = $788B
INITF = $788C
TAH = $788D
CURD = $788E
HTS = $788F
HTV = $7891
ZSW = $7893
LCNT = $7894
QAI = $7895
QV = $7896
NUMLO = $7897
NUMHI = $7898
NDIG = $7899
TQL = $789A
TQH = $789B
ERRC = $789C
QLZ = $789D
NDRV = $789E
QNS = $789F
QJL = $78A0
QJH = $78A1
CIX = $78A2
CATF = $78A3
RCH = $78A4
LKV = $78A5
FLK = $78A6
RCL = $78A7
RCLH = $78A8
FOPN = $78B0
NNEW = $78D8
OLDN = $78EC
; ---- copiador relocavel: roda em $A000 e copia $A000-$BFFF para $8000-$9FFF
 ldy #0
 sty $06
 sty $08
 lda #$A0
 sta $07
 lda #$80
 sta $09
 ldx #32
Qcp: lda ($06),y
 sta ($08),y
 iny
 bne Qcp
 inc $07
 inc $09
 dex
 bne Qcp
 jmp Qinst
; ---- ganchos de saida (CSW) e entrada (KSW). A partida a frio do BASIC grava 3 em $87FF (teste de memoria):
; a primeira coisa de cada gancho e pôr de volta o byte certo.
Qcout: pha
 lda #K87
 sta $87FF
 pla
 sta CHR
 stx SVX
 sty SVY
 jmp Qco2
Qkin: lda #K87
 sta $87FF
 stx SVX
 sty SVY
 jmp Qki2
Qret: lda CHR
 ldx SVX
 ldy SVY
 rts
Qpass: lda CHR
 ldx SVX
 ldy SVY
 jmp (OCSW)
OCSW: .word $FDF0
OKSW: .word $FD0F
Qco2: lda CAP
 bne Qcap
 lda EATCR
 beq Qco3
 lda CHR
 cmp #$8D
 bne Qco3
 lda #0
 sta EATCR
 lda RCH
 sta $24
 jmp Qret
Qco3: lda CHR
 and #$7F
 cmp #$04
 beq Qcst
 lda TAH
 bne Qrdo
 lda OMODE
 cmp #1
 bne Qco4
 jmp Qwch
Qco4: cmp #2
 bne Qpass
; leitura de arquivo (ou RUN digitado pelo DOS): some o eco e o sinal de pronto do GETLN ($FD3D-$FD9F)
Qrdo: tsx
 lda $0102,x
 cmp #$CE
 bne Qrd1
; o "?" do INPUT (JSR $CE7F em $CEE9; a letra sai pelo JSR $FDED em $CE89) tambem some, como no DOS 3.3
 lda $0101,x
 cmp #$8B
 bne Qpass
 lda $0104,x
 cmp #$CE
 bne Qpass
 lda $0103,x
 cmp #$EB
 beq Qret
 bne Qpass
Qrd1: cmp #$FD
 bne Qpass
 lda $0101,x
 cmp #$3C
 bcc Qpass
 cmp #$A0
 bcs Qpass
 bcc Qret
Qcst: lda #1
 sta CAP
 lda #0
 sta CLEN
 beq Qret
Qcap: lda CHR
 cmp #$8D
 bne Qca1
 jmp Qexe
Qca1: and #$7F
 cmp #$04
 beq Qcst
 ldx CLEN
 cpx #120
 bcs Qret
 ora #$80
 sta CBUF,x
 inc CLEN
 bne Qret
; ---- WRITE: grava a letra no buffer ($0D no fim da linha, sem bit 7, como o EDIT)
Qwch: lda CHR
 and #$7F
 cmp #$0D
 beq Qw1
 cmp #$20
 bcc Qwr
Qw1: pha
 lda FPH
 cmp #$C0
 bcs Qwfl
 sta Qwsm+2
 lda FPL
 sta Qwsm+1
 pla
Qwsm: sta $A000
 inc FPL
 bne Qw2
 inc FPH
Qw2: lda FPH
 cmp FEH
 bcc Qwr
 bne Qw3
 lda FPL
 cmp FEL
 bcc Qwr
Qw3: lda FPL
 sta FEL
 lda FPH
 sta FEH
Qwr: jmp Qret
Qwfl: pla
 lda #17
 jmp Qerr
; ---- entrada
Qki2: lda INITF
 beq Qk1
 jsr Qinit1
; guarda a coluna do cursor: o Enter lido do arquivo some (EATCR), e a ROM ($FC99, chamada pelo GETLN em $FD8B)
; deixa o cursor na coluna 39 ao limpar a linha; o Enter comido devolve a coluna guardada
Qk1: lda $24
 sta RCH
 lda TAH
 beq Qk2
 tax
 lda Qtahs-1,x
 inc TAH
 cmp #$8D
 bne Qkr
 ldx #0
 stx TAH
 ldx #1
 stx EATCR
Qkr: ldx SVX
 ldy SVY
 rts
; no sinal de pronto do BASIC (modo direto) o READ/WRITE param: o arquivo continua aberto
Qk2: lda PROMPT
 cmp #$BE
 bne Qk3
 lda OMODE
 beq Qk3
 cmp #4
 beq Qk3
 lda #3
 sta OMODE
Qk3: lda OMODE
 cmp #2
 beq Qkrd
 cmp #4
 beq Qkrd
Qk3x: ldx SVX
 ldy SVY
 jmp (OKSW)
Qkrd: lda FPL
 cmp FEL
 lda FPH
 sbc FEH
 bcs Qkeo
 lda FPL
 sta Qrsm+1
 lda FPH
 sta Qrsm+2
Qrsm: lda $A000
 inc FPL
 bne Qkr2
 inc FPH
Qkr2: and #$7F
 cmp #$0D
 beq Qkcr
 cmp #$20
 bcc Qkrd
 cmp #$60
 bcc Qkr3
 and #$5F
Qkr3: ora #$80
 bne Qkr
; fim do arquivo do EXEC: solta o arquivo e volta ao teclado
Qkeo: lda OMODE
 cmp #4
 bne Qeof
 lda #0
 sta OMODE
 sta FOPEN
 sta BUFV
 jmp Qk3x
; o Enter lido some do eco no READ (modo 2), mas aparece no EXEC (modo 4)
Qkcr: lda OMODE
 lsr a
 and #1
 sta EATCR
 lda #$8D
 bne Qkr
Qeof: lda #5
 jmp Qerr
Qtahs: .asc "RUN"
 .byte $8D
; ---- primeira entrada depois da partida do BASIC: HIMEM $7800 e, se veio do FORMAT, devolve o programa
Qinit1: lda #0
 sta INITF
 sta $73
 sta $6F
 sta $71
 lda #$78
 sta $74
 sta $70
 sta $72
 bit $C05B
 ldx #3
Qin1: lda $C200,x
 cmp Qsigr,x
 bne Qin9
 dex
 bpl Qin1
 lda #0
 sta $C203
 lda $C22E
 sta DDRV
 lda $C22C
 sta REMLO
 lda $C22D
 sta REMHI
 lda #$C3
 sta Qisr+2
 lda #$08
 sta Qids+2
 ldx REMHI
 inx
 ldy #0
Qisr: lda $C300,y
Qids: sta $0800,y
 iny
 bne Qisr
 inc Qisr+2
 inc Qids+2
 dex
 bne Qisr
 lda REMLO
 sta $69
 sta $6B
 sta $6D
 sta $AF
 lda REMHI
 clc
 adc #$08
 sta $6A
 sta $6C
 sta $6E
 sta $B0
 lda #$01
 sta $67
 lda #$08
 sta $68
Qin9: bit $C05A
 rts
Qsigf: .byte $D4,$CB,$C2,$C6
Qsigr: .byte $D4,$CB,$C2,$D2
; ---- instalacao (vinda do EXIT do shell) e entrada de RESET
Qinst: cld
 lda #0
 sta FOPEN
 sta OMODE
 sta HTV
 sta HTV+1
 lda $035C
 and #1
 sta DDRV
 sta CURD
 tax
 lda $0300
 sta HTS,x
 lda #1
 sta HTV,x
 lda #<Qrent
 sta $03F2
 lda #>Qrent
 sta $03F3
 eor #$A5
 sta $03F4
Qrent: cld
 bit $C05A
 lda #<Qcout
 sta CSWL
 lda #>Qcout
 sta CSWH
 lda #<Qkin
 sta KSWL
 lda #>Qkin
 sta KSWH
 lda #0
 sta CAP
 sta TAH
 sta EATCR
 sta ZSW
 sta BNC
 sta FOPEN
 sta OMODE
 lda #1
 sta INITF
 jmp $E442
; ---- troca a pagina zero do BASIC pela do DOS (16 bytes), guarda A X Y
Qzsw: pha
 txa
 pha
 tya
 pha
 ldx #15
Qz1: ldy Qzl,x
 lda $0000,y
 pha
 lda ZPS,x
 sta $0000,y
 pla
 sta ZPS,x
 dex
 bpl Qz1
 lda ZSW
 eor #1
 sta ZSW
 pla
 tay
 pla
 tax
 pla
 rts
Qzl: .byte $06,$07,$08,$09,$1A,$1B,$1C,$1D,$1E,$1F,$FA,$FB,$FC,$FD,$FE,$FF
; ---- escreve A na tela a partir de um comando (ROM ligada so durante a escrita)
Qout: pha
 txa
 pha
 tya
 pha
 tsx
 lda $0103,x
 jsr Qzsw
 bit $C05A
 jsr $FDED
 bit $C05B
 jsr Qzsw
 pla
 tay
 pla
 tax
 pla
 rts
Qkey: jsr Qzsw
 bit $C05A
 jsr $FD0C
 bit $C05B
 jmp Qzsw
; A/X = texto terminado em 0
Qmsg: sta Qms1+1
 stx Qms1+2
 ldy #0
Qms1: lda $FFFF,y
 beq Qms2
 jsr Qout
 iny
 bne Qms1
Qms2: rts
Qcr: lda #$8D
 jmp Qout
; ---- erro: codigo em A (5 fim dos dados, 6 nao achado, 8 disco, 9 cheio, 11 sintaxe, 12 ja existe,
; 13 tipo, 14 memoria, 15 nao aberto, 16 outro aberto, 17 maior que 8K). Com ONERR vai para o GOTO.
Qerr: sta ERRC
 lda #0
 sta CAP
 sta TAH
 sta EATCR
 sta BNC
; erro: READ/WRITE param (arquivo continua aberto); o EXEC termina
 lda OMODE
 beq Qe0
 ldx #3
 cmp #4
 bne Qe0x
 ldx #0
 stx FOPEN
 stx BUFV
Qe0x: stx OMODE
Qe0: lda ZSW
 beq Qe1
 jsr Qzsw
Qe1: bit $C05A
 bit $D8
 bpl Qe2
 ldx ERRC
 jmp $C701
Qe2: jsr $CE20
 jsr $CE7F
 ldx #0
Qe3: lda Qemsg,x
 cmp #$FF
 beq Qe8
 cmp ERRC
 beq Qe5
Qe4: inx
 lda Qemsg,x
 bne Qe4
 inx
 bne Qe3
Qe5: inx
 lda Qemsg,x
 beq Qe8
 jsr $FDED
 jmp Qe5
Qe8: jmp $C719
Qemsg: .byte 5
 .asc "FIM DOS DADOS"
 .byte 0,6
 .asc "ARQUIVO NAO ENCONTRADO"
 .byte 0,8
 .asc "ERRO DE DISCO"
 .byte 0,9
 .asc "DISCO CHEIO"
 .byte 0,10
 .asc "ARQUIVO TRAVADO"
 .byte 0,11
 .asc "COMANDO DE DISCO INVALIDO"
 .byte 0,12
 .asc "NOME JA EXISTE"
 .byte 0,13
 .asc "TIPO DE ARQUIVO ERRADO"
 .byte 0,14
 .asc "MEMORIA INSUFICIENTE"
 .byte 0,15
 .asc "ARQUIVO NAO ESTA ABERTO"
 .byte 0,16
 .asc "OUTRO ARQUIVO JA ESTA ABERTO"
 .byte 0,17
 .asc "ARQUIVO MAIOR QUE 8K"
 .byte 0,$FF
; codigo de erro do nucleo (A) -> erro do BASICDOS
Qdkerr: cmp #$88
 beq Qdk6
 cmp #$89
 beq Qdk13
 cmp #$77
 beq Qdk9
 cmp #$78
 beq Qdk9
 lda #8
 jmp Qerr
Qdk6: lda #6
 jmp Qerr
Qdk9: lda #9
 jmp Qerr
Qdk13: lda #13
 jmp Qerr
Qe10: lda #10
 jmp Qerr
Qe11: lda #11
 jmp Qerr
Qe13: lda #13
 jmp Qerr
Qe14: lda #14
 jmp Qerr
Qe6: lda #6
 jmp Qerr
; ---- executa o comando guardado em CBUF
Qexe: lda #0
 sta CAP
; comando de disco: READ/WRITE param; o EXEC (modo 4) continua
 lda OMODE
 beq Qx0
 cmp #4
 beq Qx0
 lda #3
 sta OMODE
Qx0: lda SVX
 sta XSVX
 lda SVY
 sta XSVY
 ldx CLEN
 lda #$8D
 sta CBUF,x
 jsr Qzsw
 bit $C05B
 ldx #0
 jsr Qskp
 lda CBUF,x
 cmp #$8D
 bne Qx1
 jmp Qdone
Qx1: stx QV
 lda #<Qctab
 sta QL
 lda #>Qctab
 sta QH
Qm1: ldy #0
 lda (QL),y
 bne Qm1a
 jmp Qe11
Qm1a: ldx QV
Qm2: lda (QL),y
 beq Qm3
 cmp CBUF,x
 bne Qm6
 inx
 iny
 bne Qm2
Qm3: lda CBUF,x
 cmp #$A0
 beq Qm4
 cmp #$8D
 bne Qm6
Qm4: stx QAI
 iny
 lda (QL),y
 sta QJL
 iny
 lda (QL),y
 sta QJH
 jmp (QJL)
Qm6: lda (QL),y
 beq Qm7
 iny
 bne Qm6
Qm7: iny
 iny
 iny
 tya
 clc
 adc QL
 sta QL
 bcc Qm1
 inc QH
 jmp Qm1
Qdone: lda #0
 sta BNC
 lda ZSW
 beq Qd1
 jsr Qzsw
Qd1: bit $C05A
 ldx XSVX
 ldy XSVY
 lda #$8D
 rts
Qctab: .asc "CATALOG"
 .byte 0
 .word Qcat
 .asc "SAVE"
 .byte 0
 .word Qsave
 .asc "LOAD"
 .byte 0
 .word Qload
 .asc "RUN"
 .byte 0
 .word Qrun
 .asc "BSAVE"
 .byte 0
 .word Qbsav
 .asc "BLOAD"
 .byte 0
 .word Qblod
 .asc "BRUN"
 .byte 0
 .word Qbrun
 .asc "DELETE"
 .byte 0
 .word Qdel
 .asc "RENAME"
 .byte 0
 .word Qren
 .asc "OPEN"
 .byte 0
 .word Qopen
 .asc "READ"
 .byte 0
 .word Qread
 .asc "WRITE"
 .byte 0
 .word Qwrit
 .asc "APPEND"
 .byte 0
 .word Qappd
 .asc "CLOSE"
 .byte 0
 .word Qclos
 .asc "FORMAT"
 .byte 0
 .word Qfmt
 .asc "LOCK"
 .byte 0
 .word Qlock
 .asc "UNLOCK"
 .byte 0
 .word Qunlk
 .asc "VERIFY"
 .byte 0
 .word Qver
 .asc "EXEC"
 .byte 0
 .word Qexec
 .byte 0
; ---- analise: pula espacos em CBUF,x
Qskp: lda CBUF,x
 cmp #$A0
 bne Qsk9
 inx
 bne Qskp
Qsk9: rts
; drive opcional "A:" ou "B:" em CBUF,x -> NDRV (sem ele: DDRV)
Qgdrv: lda DDRV
 sta NDRV
 lda CBUF+1,x
 cmp #$BA
 bne Qgd9
 lda CBUF,x
 cmp #$C1
 beq Qgda
 cmp #$C2
 beq Qgdb
 jmp Qe11
Qgda: lda #0
 beq Qgdc
Qgdb: lda #1
Qgdc: sta NDRV
 inx
 inx
Qgd9: rts
; nome do arquivo (A:/B: e PASTA/ opcionais) -> FNAME com espacos ate 20; para na virgula ou no fim
Qgnam: ldx QAI
 jsr Qskp
 stx QNS
 jsr Qgdrv
 ldy #0
Qg2: lda CBUF,x
 cmp #$8D
 beq Qg4
 cmp #$AC
 beq Qg4
 cpy #20
 bcs Qgerr
 sta FNAME,y
 iny
 inx
 bne Qg2
Qg4: stx QAI
Qg5: cpy #0
 beq Qgerr
 lda FNAME-1,y
 cmp #$A0
 bne Qg6
 dey
 jmp Qg5
Qg6: lda #$A0
Qg7: cpy #20
 beq Qg8
 sta FNAME,y
 iny
 bne Qg7
Qg8: lda NDRV
 sta DDRV
 rts
Qgerr: jmp Qe11
; fim do comando (so espacos ate o fim)
Qend: ldx QAI
 jsr Qskp
 lda CBUF,x
 cmp #$8D
 bne Qgerr
 rts
; ,A<num> ,L<num>  ($hex ou decimal)
Qopts: lda #0
 sta HASA
 sta HASL
Qop1: ldx QAI
 jsr Qskp
 lda CBUF,x
 cmp #$8D
 beq Qop9
 cmp #$AC
 bne Qgerr
 inx
 jsr Qskp
 lda CBUF,x
 inx
 cmp #$C1
 beq Qopa
 cmp #$D2
 beq Qopa
 cmp #$CC
 bne Qgerr
 jsr Qnum
 lda NUMLO
 sta ARGLL
 lda NUMHI
 sta ARGLH
 lda #1
 sta HASL
 bne Qop1
Qopa: jsr Qnum
 lda NUMLO
 sta ARGAL
 lda NUMHI
 sta ARGAH
 lda #1
 sta HASA
 bne Qop1
Qop9: rts
Qnum: stx QAI
 lda #0
 sta NUMLO
 sta NUMHI
 sta NDIG
 lda CBUF,x
 cmp #$A4
 beq Qnh
Qnd: lda CBUF,x
 sec
 sbc #$B0
 cmp #10
 bcs Qnend
 pha
 asl NUMLO
 rol NUMHI
 lda NUMLO
 sta TQL
 lda NUMHI
 sta TQH
 asl NUMLO
 rol NUMHI
 asl NUMLO
 rol NUMHI
 lda NUMLO
 clc
 adc TQL
 sta NUMLO
 lda NUMHI
 adc TQH
 sta NUMHI
 pla
 clc
 adc NUMLO
 sta NUMLO
 bcc Qnd1
 inc NUMHI
Qnd1: inc NDIG
 inx
 jmp Qnd
Qnh: inx
Qnh1: lda CBUF,x
 sec
 sbc #$B0
 cmp #10
 bcc Qnh2
 cmp #$11
 bcc Qnend
 cmp #$17
 bcs Qnend
 sbc #7
Qnh2: ldy #4
Qnh3: asl NUMLO
 rol NUMHI
 dey
 bne Qnh3
 ora NUMLO
 sta NUMLO
 inc NDIG
 inx
 jmp Qnh1
Qnend: stx QAI
 lda NDIG
 beq Qnbad
 rts
Qnbad: jmp Qe11
; ---- drive A (0/1): seleciona; so recalibra o braco se a posicao dele nao e conhecida
Qdsel: cmp CURD
 beq Qds8
 pha
 ldx CURD
 lda HT
 sta HTS,x
 pla
 sta CURD
 tax
 lda HTV,x
 beq Qds5
 lda HTS,x
 sta HT
Qds8: sta DRV
 lda CURD
 sta DRV
 tax
 lda $C09A,x
 rts
Qds5: lda #1
 sta HTV,x
 txa
 jmp drvsel
; monta o drive do nome e entra na pasta (PASTA/NOME)
Qprep: lda DDRV
 jsr Qdsel
 jsr fsmount
 bne Qpr9
 jsr fpath
 bne Qpr9
 rts
Qpr9: jmp Qdkerr
; ---- CATALOG [A:|B:][PASTA]
Qcat: ldx QAI
 jsr Qskp
 jsr Qgdrv
 lda NDRV
 sta DDRV
 lda #0
 sta CATF
 lda CBUF,x
 cmp #$8D
 beq Qcn0
 jsr Qgnam
 inc CATF
 ldx QAI
Qcn0: stx QAI
 jsr Qend
 lda DDRV
 jsr Qdsel
 jsr fsmount
 bne Qpr9
 lda CATF
 beq Qcn1
 lda #1
 jsr fchdir
 bne Qpr9
Qcn1:
 jsr Qcr
 lda #<Qmdk
 ldx #>Qmdk
 jsr Qmsg
 lda DDRV
 clc
 adc #$C1
 jsr Qout
 lda #$BA
 jsr Qout
 lda CATF
 beq Qcn3
 ldy #0
Qcn2: lda FNAME,y
 cmp #$A0
 beq Qcn3
 sty QNS
 jsr Qout
 ldy QNS
 iny
 cpy #20
 bne Qcn2
Qcn3: jsr Qcr
 jsr Qcr
 lda #0
 sta LCNT
 sta CIX
 lda #<DIRB
 sta CMPL
 lda #>DIRB
 sta CMPH
Qct1: ldy #0
 lda (CMPL),y
 beq Qct5
 ldx #$A0
 ldy #21
 lda (CMPL),y
 beq Qctu
 ldx #$AA
Qctu: txa
 jsr Qout
 ldy #20
 lda (CMPL),y
 cmp #8
 bcc Qct2
 lda #0
Qct2: tax
 lda Qtyl,x
 jsr Qout
 lda #$A0
 jsr Qout
 ldy #24
 lda (CMPL),y
 sta NUMLO
 lda #0
 sta NUMHI
 jsr Qpd3
 lda #$A0
 jsr Qout
 ldy #0
Qct3: lda (CMPL),y
 jsr Qout
 iny
 cpy #20
 bne Qct3
 jsr Qcr
 inc LCNT
 lda LCNT
 cmp #18
 bcc Qct5
 lda #0
 sta LCNT
 lda #<Qmtc
 ldx #>Qmtc
 jsr Qmsg
 jsr Qkey
 jsr Qcr
Qct5: lda CMPL
 clc
 adc #32
 sta CMPL
 bcc Qct6
 inc CMPH
Qct6: inc CIX
 lda CIX
 cmp #64
 bcc Qct1
 lda #0
 sta NUMLO
 sta NUMHI
 ldx #69
Qfr1: lda TFMT
 cmp #$54
 bne Qfr4
Qfr5: lda BMAP,x
Qfr2: lsr a
 bcc Qfr3
 inc NUMLO
 bne Qfr3
 inc NUMHI
Qfr3: tay
 bne Qfr2
 dex
 bpl Qfr5
 bmi Qfr9
Qfr4: lda #0
 sta TNL
 sta TNH
Qfr6: jsr tget
 bne Qfr9
 lda TVL
 ora TVH
 bne Qfr7
 inc NUMLO
 bne Qfr7
 inc NUMHI
Qfr7: inc TNL
 bne Qfr8
 inc TNH
Qfr8: lda TNH
 cmp #2
 bcc Qfr6
 lda TNL
 cmp #$30
 bcc Qfr6
Qfr9:
 jsr Qcr
 jsr Qpd3
 lda #<Qmlv
 ldx #>Qmlv
 jsr Qmsg
 jsr Qcr
 jmp Qdone
; versao o: pagina do setor SECT (A) da trilha 17 na montagem: 0-9 -> $F6-$FF; 10-11 (diario do DEFRAG) -> $E2-$E3
Qfmpg: clc
 adc #$F6
 bcc Qfmz
 adc #$E1
Qfmz: rts
Qtyl: .asc "?TCLPBM?"
Qmdk: .asc "DISCO "
 .byte 0
Qmtc: .asc "PRESSIONE UMA TECLA"
 .byte 0
Qmlv: .asc " SETORES LIVRES"
 .byte 0
; numero NUMHI:NUMLO (ate 999) com 3 posicoes
Qpd3: lda #0
 sta QLZ
 ldx #0
Qpda: ldy #0
Qpdb: lda NUMLO
 sec
 sbc Qdv,x
 pha
 lda NUMHI
 sbc #0
 bcc Qpdc
 sta NUMHI
 pla
 sta NUMLO
 iny
 jmp Qpdb
Qpdc: pla
 tya
 bne Qpdd
 lda QLZ
 bne Qpdd
 cpx #2
 beq Qpdd
 lda #$A0
 bne Qpde
Qpdd: sta QLZ
 tya
 ora #$B0
Qpde: jsr Qout
 inx
 cpx #3
 bne Qpda
 rts
Qdv: .byte 100,10,1
; ---- SAVE nome (programa BASIC, tipo 5)
Qsave: jsr Qgnam
 jsr Qend
 jsr Qprep
 jsr ffind
 bcs Qsv1
 ldy #20
 lda (ENTL),y
 cmp #5
 beq Qsv0
 jmp Qe13
Qsv0: jsr Qlkc
 jsr fdel
 bne Qsv9
Qsv1: lda #5
 sta FTYPE
 lda #0
 sta FLD0
 lda #$08
 sta FLD1
 lda $AF
 sta FLN0
 lda $B0
 sec
 sbc #$08
 sta FLN1
 lda #$08
 sta ESH
 lda #0
 sta BNC
 jsr fcreate
 bne Qsv9
 jmp Qdone
Qsv9: jmp Qdkerr
; ---- LOAD nome / RUN nome
Qrun: lda #1
 bne Qld0
Qload: lda #0
Qld0: pha
 lda OMODE
 cmp #4
 beq Qld0x
 jsr Qacls
Qld0x:
 jsr Qgnam
 jsr Qend
 jsr Qprep
 jsr ffind
 bcc Qld1
 jmp Qe6
Qld1: ldy #20
 lda (ENTL),y
 cmp #5
 beq Qld2
 jmp Qe13
Qld2: ldy #24
 lda (ENTL),y
 cmp #$78
 bcc Qld3
 jmp Qe14
Qld3: ldy #26
 lda (ENTL),y
 sta REMLO
 iny
 lda (ENTL),y
 sta REMHI
 lda #$08
 sta DPG
 lda #0
 sta BNC
 jsr fload
 beq Qld4
 jmp Qdkerr
Qld4: lda REMLO
 sta $69
 sta $6B
 sta $6D
 sta $AF
 lda REMHI
 clc
 adc #$08
 sta $6A
 sta $6C
 sta $6E
 sta $B0
 lda #$01
 sta $67
 lda #$08
 sta $68
 lda $73
 sta $6F
 lda $74
 sta $70
 jsr Qzsw
 bit $C05A
 pla
 sta TAH
 ldx #$FB
 txs
 jmp $C72B
; ---- BSAVE nome,A<end>,L<tam>
Qbsav: jsr Qgnam
 jsr Qopts
 lda HASA
 and HASL
 bne Qbs1
 jmp Qe11
Qbs1: jsr Qrng
 jsr Qprep
 jsr ffind
 bcs Qbs3
 ldy #20
 lda (ENTL),y
 cmp #4
 beq Qbs2
 cmp #5
 bne Qbs4
Qbs2: jmp Qe13
Qbs4: jsr Qlkc
 jsr fdel
 bne Qbs9
Qbs3: lda #6
 sta FTYPE
 lda ARGAL
 sta FLD0
 sta SRCL
 lda ARGAH
 sta FLD1
 sta SRCH
 lda ARGLL
 sta FLN0
 sta REMLO
 lda ARGLH
 sta FLN1
 sta REMHI
 lda #1
 sta BNC
 jsr fcreate
 bne Qbs9
 jmp Qdone
Qbs9: jmp Qdkerr
; endereco+tamanho: tamanho > 0 e fim ate $C000
Qrng: lda ARGLL
 ora ARGLH
 beq Qrn9
 lda ARGAL
 clc
 adc ARGLL
 sta TQL
 lda ARGAH
 adc ARGLH
 sta TQH
 bcs Qrn9
 lda TQL
 cmp #1
 lda TQH
 sbc #$C0
 bcs Qrn9
 rts
Qrn9: jmp Qe14
; ---- BLOAD nome[,A<end>] / BRUN nome[,A<end>]
Qbrun: lda #1
 bne Qbl0
Qblod: lda #0
Qbl0: pha
 jsr Qgnam
 jsr Qopts
 jsr Qprep
 jsr ffind
 bcc Qbl1
 jmp Qe6
Qbl1: ldy #20
 lda (ENTL),y
 cmp #4
 beq Qbl2
 cmp #5
 bne Qbl3
Qbl2: jmp Qe13
Qbl3: ldy #26
 lda (ENTL),y
 sta ARGLL
 iny
 lda (ENTL),y
 sta ARGLH
 lda HASA
 bne Qbl4
 ldy #29
 lda (ENTL),y
 sta ARGAL
 iny
 lda (ENTL),y
 sta ARGAH
Qbl4: jsr Qrng
; nao pode cair em cima do BASICDOS ($7800-$9FFF): inicio < $A000 e fim > $7800
 lda ARGAH
 cmp #$A0
 bcs Qbl5
 lda TQH
 cmp #$78
 bcc Qbl5
 bne Qbl4e
 lda TQL
 beq Qbl5
Qbl4e: jmp Qe14
Qbl5: lda ARGAL
 sta SRCL
 lda ARGAH
 sta SRCH
 lda ARGLL
 sta REMLO
 lda ARGLH
 sta REMHI
 lda #1
 sta BNC
 jsr fload
 beq Qbl6
 jmp Qdkerr
Qbl6: pla
 bne Qbl7
 jmp Qdone
Qbl7: lda ARGAL
 sta Qbjs+1
 lda ARGAH
 sta Qbjs+2
 lda #0
 sta BNC
 jsr Qzsw
 bit $C05A
Qbjs: jsr $FFFF
 ldx XSVX
 ldy XSVY
 lda #$8D
 rts
; ---- DELETE nome
Qdel: jsr Qgnam
 jsr Qend
 jsr Qprep
 jsr ffind
 bcc Qde1
 jmp Qe6
Qde1: jsr Qlkc
 ldy #20
 lda (ENTL),y
 cmp #4
 bne Qde2
 jmp Qe13
Qde2: jsr fdel
 bne Qde9
 jmp Qdone
Qde9: jmp Qdkerr
; ---- RENAME velho,novo (novo sem drive e sem pasta)
Qren: jsr Qgnam
 ldx QAI
 lda CBUF,x
 cmp #$AC
 beq Qrn1
 jmp Qe11
Qrn1: inx
 stx QAI
 ldy #19
Qrn2: lda FNAME,y
 sta OLDN,y
 dey
 bpl Qrn2
 lda DDRV
 pha
 jsr Qgnam
 jsr Qend
 pla
 cmp DDRV
 beq Qrn3
 sta DDRV
 jmp Qe11
Qrn3: ldy #19
Qrn4: lda FNAME,y
 cmp #$AF
 bne Qrn4a
 jmp Qe11
Qrn4a: sta NNEW,y
 lda OLDN,y
 sta FNAME,y
 dey
 bpl Qrn4
 jsr Qprep
 ldy #19
Qrn5: lda FNAME,y
 sta OLDN,y
 lda NNEW,y
 sta FNAME,y
 dey
 bpl Qrn5
 jsr ffind
 bcs Qrn6
 lda #12
 jmp Qerr
Qrn6: ldy #19
Qrn7: lda OLDN,y
 sta FNAME,y
 dey
 bpl Qrn7
 jsr ffind
 bcc Qrn8
 jmp Qe6
Qrn8: jsr Qlkc
 ldy #19
Qrnc: lda NNEW,y
 sta (ENTL),y
 dey
 bpl Qrnc
Qflpg: lda ENTH
 jsr flushpg
 bne Qrne
 jmp Qdone
Qrne: jmp Qdkerr
; ---- arquivos sequenciais
; guarda o nome do OPEN (texto como foi digitado) em FOPN
Qsvn: ldy #0
 ldx QNS
Qsv2: cpx QAI
 beq Qsv3
 lda CBUF,x
 cmp #$A0
 beq Qsv3
 sta FOPN,y
 inx
 iny
 cpy #39
 bcc Qsv2
Qsv3: lda #$8D
 sta FOPN,y
 rts
; o nome dado e o do arquivo aberto? (sem nome: sim) C=0 sim
Qsame: ldx QAI
 jsr Qskp
 lda CBUF,x
 cmp #$8D
 beq Qsm8
 ldy #0
Qsm1: lda CBUF,x
 cmp #$A0
 beq Qsm2
 cmp #$AC
 beq Qsm3
 cmp FOPN,y
 bne Qsm9
 cmp #$8D
 beq Qsm8
 inx
 iny
 bne Qsm1
Qsm2: jsr Qskp
 lda CBUF,x
 cmp #$8D
 beq Qsm3
 cmp #$AC
 bne Qsm9
Qsm3: lda FOPN,y
 cmp #$8D
 bne Qsm9
Qsm8: stx QAI
 clc
 rts
Qsm9: sec
 rts
; nome do arquivo aberto -> FNAME e monta o disco dele
Qreop: lda QAI
 pha
 lda DDRV
 pha
 ldy #0
Qro1: lda FOPN,y
 sta CBUF+$80,y
 iny
 cmp #$8D
 bne Qro1
 lda #$80
 sta QAI
 jsr Qgnam
 jsr Qprep
 pla
 sta DDRV
 pla
 sta QAI
 rts
; arquivo de texto? (nao achado: C=1; pasta ou programa: erro 13)
Qtxt: lda #0
 sta FLK
 jsr ffind
 bcs Qtx9
 ldy #20
 lda (ENTL),y
 cmp #4
 beq Qtxe
 cmp #5
 beq Qtxe
 iny
 lda (ENTL),y
 sta FLK
 clc
Qtx9: rts
Qtxe: jmp Qe13
; carrega o arquivo aberto no buffer $A000 (se ainda nao carregado)
Qldb: lda BUFV
 bne Qlb9
 jsr Qreop
 lda #$A0
 sta FPH
 sta FEH
 lda #0
 sta FPL
 sta FEL
 jsr Qtxt
 bcs Qlb8
 ldy #24
 lda (ENTL),y
 cmp #33
 bcc Qlb1
 lda #17
 jmp Qerr
Qlb1: ldy #26
 lda (ENTL),y
 sta FEL
 iny
 lda (ENTL),y
 clc
 adc #$A0
 sta FEH
 lda #$A0
 sta DPG
 lda #0
 sta BNC
 jsr fload
 beq Qlb8
 jmp Qdkerr
Qlb8: lda #1
 sta BUFV
Qlb9: rts
Qopen: jsr Qgnam
 lda FOPEN
 beq Qop2
 jsr Qsvn2
 bcc Qop3
 lda #16
 jmp Qerr
Qop2: jsr Qsvn
Qop3: jsr Qopts
 ldx #0
 ldy #0
 lda HASL
 beq Qop4
 ldx ARGLL
 ldy ARGLH
Qop4: stx RCL
 sty RCLH
 jsr Qprep
 jsr Qtxt
 lda #1
 sta FOPEN
 lda #0
 sta BUFV
 sta DIRTY
 sta FPL
 sta FEL
 lda #$A0
 sta FPH
 sta FEH
 lda #3
 sta OMODE
 jmp Qdone
; OPEN de novo: o nome tem de ser o mesmo
Qsvn2: lda QAI
 pha
 lda QNS
 sta QAI
 jsr Qsame
 pla
 sta QAI
 rts
Qchkf: lda FOPEN
 beq Qck9
 jsr Qsame
 bcs Qck9
 rts
Qck9: lda #15
 jmp Qerr
Qread: jsr Qchkf
 jsr Qopts
 jsr Qldb
 jsr Qpos
 lda #0
 sta EATCR
 lda #2
 sta OMODE
 jmp Qdone
Qwrit: jsr Qchkf
 jsr Qopts
 lda HASA
 beq Qwsq
 jsr Qldb
 jsr Qpos
; registro depois do fim: completa com Enter (registro vazio)
Qwp1: lda FEL
 cmp FPL
 lda FEH
 sbc FPH
 bcs Qwr1
 lda FEL
 sta Qwpm+1
 lda FEH
 sta Qwpm+2
 lda #$8D
Qwpm: sta $A000
 inc FEL
 bne Qwp1
 inc FEH
 bne Qwp1
Qwsq: lda BUFV
 bne Qwr1
 lda #1
 sta BUFV
 lda #0
 sta FPL
 sta FEL
 lda #$A0
 sta FPH
 sta FEH
Qwr1: lda FLK
 beq Qwr2
 jmp Qe10
Qwr2: lda #1
 sta DIRTY
 sta OMODE
 jmp Qdone
Qappd: lda FOPEN
 bne Qap1
 jsr Qgnam
 jsr Qend
 jsr Qsvn
 jsr Qprep
 jsr Qtxt
 lda #1
 sta FOPEN
 lda #0
 sta BUFV
 sta DIRTY
 beq Qap2
Qap1: jsr Qchkf
Qap2: jsr Qldb
 lda FEL
 sta FPL
 lda FEH
 sta FPH
 jmp Qwr1
Qclos: lda FOPEN
 beq Qcl9
 jsr Qchkf
 jsr Qflsh
Qcl9: jmp Qdone
; fecha o arquivo aberto: grava se foi escrito
Qacls: lda FOPEN
 beq Qfl9
Qflsh: lda DIRTY
 beq Qfl8
 jsr Qreop
 jsr Qtxt
 bcs Qfl1
 jsr fdel
 bne Qfle
Qfl1: lda FEL
 sta FLN0
 lda FEH
 sec
 sbc #$A0
 sta FLN1
 ora FLN0
 beq Qfl8
 lda #1
 sta FTYPE
 lda #0
 sta FLD0
 lda #$08
 sta FLD1
 lda #$A0
 sta ESH
 lda #0
 sta BNC
 jsr fcreate
 bne Qfle
Qfl8: lda #0
 sta FOPEN
 sta OMODE
 sta DIRTY
 sta BUFV
Qfl9: rts
Qfle: pha
 lda #0
 sta FOPEN
 sta OMODE
 sta DIRTY
 sta BUFV
 pla
 jmp Qdkerr
; ---- FORMAT [A:|B:]: guarda o programa na RAM sob a ROM e reinicia o DOS, que roda o FORMAT
; dele e volta ao BASIC pelo EXIT com o programa de volta
Qfmt: jsr Qacls
 ldx QAI
 jsr Qskp
 jsr Qgdrv
 stx QAI
 jsr Qend
 lda $B0
 sec
 sbc #$08
 cmp #61
 bcc Qfm1
 jmp Qe14
Qfm1: sta $C22D
 lda $AF
 sta $C22C
 lda DDRV
 sta $C22E
 ldx #39
Qfm2: lda Qfcm,x
 sta $C204,x
 dex
 bpl Qfm2
 lda NDRV
 clc
 adc #$C1
 sta $C20B
 lda #$08
 sta Qfs+2
 lda #$C3
 sta Qfd+2
 ldx $C22D
 inx
 ldy #0
Qfs: lda $0800,y
Qfd: sta $C300,y
 iny
 bne Qfs
 inc Qfs+2
 inc Qfd+2
 dex
 bne Qfs
 ldx #3
Qfm3: lda Qsigf,x
 sta $C200,x
 dex
 bpl Qfm3
 jsr Qzsw
 bit $C05A
 lda #0
 sta $03F4
 jmp $FA62
; ---- LOCK nome / UNLOCK nome: byte 21 da entrada do diretorio (0 = livre)
Qlock: lda #1
 .byte $2C
Qunlk: lda #0
 sta LKV
 jsr Qgnam
 jsr Qend
 jsr Qprep
 jsr ffind
 bcc Qlk1
 jmp Qe6
Qlk1: ldy #21
 lda LKV
 sta (ENTL),y
 jmp Qflpg
; arquivo travado: DELETE, RENAME, SAVE e BSAVE por cima dele dao ARQUIVO TRAVADO
Qlkc: ldy #21
 lda (ENTL),y
 beq Qlk9
 jmp Qe10
Qlk9: rts
; ---- VERIFY nome: le todos os setores e confere a soma de cada um, sem gravar na memoria
Qver: jsr Qgnam
 jsr Qend
 jsr Qprep
 jsr ffind
 bcc Qvr1
 jmp Qe6
Qvr1: lda #0
 sta REMLO
 sta REMHI
 lda #1
 sta BNC
 jsr fload
 bne Qvr9
 jmp Qdone
Qvr9: jmp Qdkerr
; ---- EXEC nome: o arquivo de texto entra como se fosse digitado (usa o mesmo buffer do OPEN)
Qexec: lda FOPEN
 beq Qxc1
 lda #16
 jmp Qerr
Qxc1: jsr Qgnam
 jsr Qend
 jsr Qsvn
 jsr Qprep
 jsr Qtxt
 bcc Qxc2
 jmp Qe6
Qxc2: lda #1
 sta FOPEN
 lda #0
 sta BUFV
 sta DIRTY
 jsr Qldb
 lda #4
 sta OMODE
 jmp Qdone
; ---- ,R n: posicao = n x tamanho do registro (OPEN ,L); passa de 8K = ARQUIVO MAIOR QUE 8K
Qpos: lda HASA
 beq Qps9
 lda RCL
 ora RCLH
 bne Qps1
 jmp Qe11
Qps1: lda #0
 sta TQL
 sta TQH
 ldx #16
Qps2: asl TQL
 rol TQH
 bcs Qpsf
 asl ARGAL
 rol ARGAH
 bcc Qps3
 lda TQL
 clc
 adc RCL
 sta TQL
 lda TQH
 adc RCLH
 sta TQH
 bcs Qpsf
Qps3: dex
 bne Qps2
 lda TQH
 cmp #$20
 bcs Qpsf
 adc #$A0
 sta FPH
 lda TQL
 sta FPL
Qps9: rts
Qpsf: lda #17
 jmp Qerr
; linha do comando (20 bytes) e nome da pasta DOS (20 bytes): o shell entra nela para achar o FORMAT.COM
Qfcm: .asc "FORMAT A:"
 .byte $8D,0,0,0,0,0,0,0,0,0,0
 .asc "DOS                 "
; ---- ganchos do nucleo: BLOAD/BSAVE passam pela pagina $7A00
Qflhk: lda BNC
 bne Qfl1x
 lda DPG
 sta DSTH
 jmp decode
Qfl1x: lda #$7A
 sta DSTH
 jsr decode
 bne Qflx
 lda SRCL
 sta Qfdm+1
 lda SRCH
 sta Qfdm+2
 ldy #0
Qfl2: lda REMHI
 bne Qfl3
 cpy REMLO
 bcs Qfl4
Qfl3: lda $7A00,y
Qfdm: sta $FFFF,y
 iny
 bne Qfl2
Qfl4: inc SRCH
 jsr Qrem
 lda #0
Qflx: rts
Qrem: lda REMHI
 beq Qrm1
 dec REMHI
 rts
Qrm1: lda #0
 sta REMLO
 rts
Qfchk: lda BNC
 beq Qfc9
 lda SRCL
 sta Qfsm+1
 lda SRCH
 sta Qfsm+2
 ldy #0
Qfc1: lda REMHI
 bne Qfsm
 cpy REMLO
 bcc Qfsm
 lda #0
 beq Qfc2
Qfsm: lda $FFFF,y
Qfc2: sta $7A00,y
 iny
 bne Qfc1
 inc SRCH
 jsr Qrem
 lda #$7A
 sta ESH
Qfc9: jmp encode
;@CORE@
