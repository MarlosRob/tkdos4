; CBODY - compilador COBOL para TK-DOS 4 (6502 nativo), roda na RAM sob a ROM a partir de $C200
; Parte 1: variaveis, inicio, leitura do fonte, analisador lexico
; ZP do compilador $D0-$DF (a biblioteca usa $C0-$CF; tudo $C0-$DF e salvo e restaurado)
SP_ = $D0
OP = $D2
W = $D4
W2 = $D6
KP = $D8
X0 = $DA
X1 = $DB
X2 = $DC
X3 = $DD
X4 = $DE
X5 = $DF
; tipos de simbolo (token)
T_EOF = 0
T_ID = 1
T_KW = 2
T_NUM = 3
T_STR = 4
T_PER = 5
T_LP = 6
T_RP = 7
T_PLUS = 8
T_MIN = 9
T_STAR = 10
T_SL = 11
T_POW = 12
T_EQ = 13
T_GT = 14
T_LT = 15
T_OTH = 16
T_ENDX = 17
C_ALN = 0
C_NUM = 1
C_NED = 2
C_ALP = 3
C_AED = 4
C_GRP = 5
C_FIG = 6
; variaveis ($0880-$09FF)
CSP = $0880
LLEN = $0881
LPOS = $0882
TT = $0883
TK = $0884
TL = $0885
UNG = $0886
TFIRST = $0887
PPER = $0888
LINENO = $0889
EOFF = $088B
RLENL = $088C
RLENH = $088D
SPOS = $088E
CURTRK = $088F
MYSL = $0890
MYSH = $0891
NEWLN = $0892
DBGM = $0893
CURCH = $08BE
ESIGN = $08BF
NOPS = $0894
BLKO = $0895
BLKL = $0896
BLKH = $0897
LVSP = $0898
PCLS = $0899
PLENL = $089A
PLENH = $089B
PSCL = $089C
PSGN = $089D
ELVL = $089E
EPIC = $089F
EVTY = $08A0
EVLEN = $08A1
EJUST = $08A2
EBLANK = $08A3
ESYML = $08A4
ESYMH = $08A5
LSTL = $08A6
LSTH = $08A7
DFLG = $08A8
STENDL = $08A9
STENDH = $08AA
EVDL = $08AB
EVDH = $08AC
N9 = $08AD
NXA = $08AE
NA = $08AF
NED = $08B0
AFTV = $08B1
REPL = $08B2
REPH = $08B3
ERRTK = $08B4
EVSCL = $08B5
EVNEG = $08B6
OPI = $08B7
NDST = $08B8
OVSL = $08B9
OVSH = $08BA
SVML = $08BB
SVMH = $08BC
RDPG = $08BD
SRCN = $08C0
BASEN = $08D8
BASEL = $08EC
NUMDIG = $0900
NUMN = $0914
NUMS = $0915
NUMNEG = $0916
ZCSAVE = $0920
ZMSAVE = $0940
VLEV = $0917
VINIT = $0918
VDONE = $091A
; V1.7: modulos pedidos pela fase 1 (32 SIGN LEADING/SEPARATE, 64 COMP-3); a fase 2 junta ao MODU
MODX = $09F8
PTGT = $091C
PTHRU = $091E
EUSG = $09E0
MLEN = $09E1
PARL = $09E2
PARH = $09E3
NSLOTL = $09E4
NSLOTH = $09E5
NTMP = $09E6
CURPL = $09E7
CURPH = $09E8
CURSL = $09E9
CURSH = $09EA
NSCL = $09EB
NSCH = $09EC
SUBJT = $09ED
SUBJL = $09EE
SUBJH = $09EF
RELM = $09F0
MOVF = $09F1
EXN = $09F2
ESP = $09F3
SEFL = $09F4
NA1 = $09F5
VT = $09F6
VINC = $09FC
VD = $08EE
CURFL = $0B78
CURFH = $0B79
CATL = $0B7A
CATH = $0B7B
TCHL = $0B7C
TCHH = $0B7D
X6 = $0B7E
X7 = $0B7F
C88L = $0917
TFLG = $0E30
OPSTK = $0E58
MASKB = $0E80
EXPB = $0B80
EVBUF = $0950
TDL = $09D0
TDD = $09D8
LB = $0A00
TB = $0A80
OPL = $0B00
LSTASH = $0C00
LVST = $0E00
SRCBUF = $1000
SYMT = $6000
; V1.7 CALL: tabela dos subprogramas em $6F40-$6FCF (acima das entradas de simbolo, que comecam abaixo de $6F00)
CTN = $6F40
CTM = $6F41
CTU = $6F42
CTG = $6F43
CSL = $6F45
CIX = $6F47
CTP = $6F48
CTE = $6F49
STB1 = $6F4B
STB2 = $6F51
CTEL = 14
CTO = $6F66
CTL = $6F68
CT0 = $6F70
; V2.5: programas aninhados (no mesmo fonte): NESTP = quantos PROGRAM-ID aninhados ja achados (ate 4,
; nomes de 11 letras em NSLN, no formato da tabela do CALL); NESTF = esta unidade procura o PROGRAM-ID NESTN
; (tamanho + letras) no fonte principal; DIEL/DIEH = fim dos dados copiados pelo IS INITIAL
NESTP = $6F00
NSLN = $6F01
DIEL = $6F2E
DIEH = $6F2F
NESTF = $6F31
NESTN = $6F32
; V2.5: PROGRAM-ID ... IS INITIAL: os dados voltam ao valor inicial a cada CALL
INIF = $6F3E
CTMAX = 8
SYMTE = $6FF0
; V2.0 SORT: arquivos SD (FCB de cada um), comuns as duas fases
SDN = $6FE0
SDT = $6FE1
.org $C200
; ================= inicio
cstart: tsx
 stx CSP
 ldx #31
cs1: lda $C0,x
 sta ZCSAVE,x
 dex
 bpl cs1
 cld
 lda #0
 sta INIF
 sta LINENO
 sta LINENO+1
 jsr ovload
 lda #<brkh
 sta $FFFE
 sta $FFFA
 lda #>brkh
 sta $FFFF
 sta $FFFB
 lda #<mban
 ldx #>mban
 jsr pstr
 lda #<R_END
 sta OP
 lda #>R_END
 sta OP+1
 jsr getarg
cunit: jsr srcopen
 lda #0
 sta REPF
 sta $0C60
 sta SYMT
 sta LVSP
 sta UNG
 sta PPER
 sta BLKO
 lda #<SYMT
 sta STENDL
 lda #>SYMT
 sta STENDH
 jsr PHBEG
 jsr PHBEG+3
cexit: ldx #31
ce1: lda ZCSAVE,x
 sta $C0,x
 dex
 bpl ce1
 jmp T_exit
brkh: lda #<mint
 ldx #>mint
 jmp cerrn
; ================= carrega COBOL.OVL (resto do compilador) na RAM sob a ROM
; procura como o interpretador de comandos procura programas: pasta atual, raiz, PATH
ovload: lda #0
 sta S_PIX
ov1: jsr T_fpent
 bmi overr
 bne ov1
 ldy #19
ov2: lda novl,y
 cpy #9
 bcc ov3
 lda #$A0
ov3: sta S_FNAME,y
 dey
 bpl ov2
 jsr T_ffind
 bcs ov1
 ldy #22
 lda (S_ENTL),y
 sta MYSL
 sta OVSL
 iny
 lda (S_ENTL),y
 sta MYSH
 sta OVSH
 ldy #24
 lda (S_ENTL),y
 cmp #OVLNP
 bne overr
ovph1: lda #OVLN1
 sta X4
 lda #>OVLBEG
 sta X5
 lda #$FF
 sta CURTRK
 jsr ovrd
 jmp restdir
; le X4 setores do arquivo (a partir de MYSL/H) para as paginas a partir de X5 (RAM sob a ROM)
ovrd: lda NRUN
 beq orv0
 lda OVI
 jsr ovat
 inc OVI
orv0: lda #$0F
 sta RDPG
 jsr rdsecp
 lda X5
 sta W+1
 lda #0
 sta W
 tay
ov5: lda $0F00,y
 sta (W),y
 iny
 bne ov5
 inc X5
 dec X4
 bne ovrd
 rts
; troca a fase 1 (DATA DIVISION) pela fase 2 (PROCEDURE DIVISION) e segue em dproc
gproc: lda #1
 sta INPH2
 lda MYSL
 sta SVML
 lda MYSH
 sta SVMH
 lda #OVLN1
 jsr ovat
 lda #OVLN2
 sta X4
 lda #>PHBEG
 sta X5
 jsr ovrd
 lda #OVLN1+OVLN2+MODNS
 jsr ovat
 lda #OVLN3
 sta X4
 lda #P3PG
 sta X5
 jsr ovrd
 lda SVML
 sta MYSL
 lda SVMH
 sta MYSH
 jmp PHBEG
overr: jsr restdir
 lda #<movl
 ldx #>movl
 jsr pstr
 jsr pcr
 jmp cexit
; volta para a pasta atual (igual ao interpretador de comandos)
restdir: lda S_CWL
 cmp S_DESL
 bne rd1
 lda S_CWH
 cmp S_DESH
 beq rdx
rd1: lda S_DESL
 ora S_DESH
 beq rd2
 ldy #19
rd3: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl rd3
 lda #1
 jsr T_fchdir
 beq rdx
rd2: lda #0
 jsr T_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
rdx: rts
; ================= saida de texto
pstr: sta W2
 stx W2+1
 ldy #0
ps1: lda (W2),y
 beq ps2
 jsr T_cout
 iny
 bne ps1
ps2: rts
pcr: lda #$8D
 jmp T_cout
; numero 16 bits em X0/X1 -> decimal
pdec: lda #0
 sta X3
 ldy #4
pd1: ldx #0
pd2: lda X0
 sec
 sbc p10l,y
 sta X2
 lda X1
 sbc p10h,y
 bcc pd3
 sta X1
 lda X2
 sta X0
 inx
 jmp pd2
pd3: txa
 bne pd4
 lda X3
 bne pd4
 cpy #0
 bne pd5
pd4: lda #1
 sta X3
 txa
 ora #$B0
 jsr T_cout
pd5: dey
 bpl pd1
 rts
p10l: .byte 1,10,100,232,16
p10h: .byte 0,0,0,3,39
; ================= argumento: COBOL NOME[.EXT]
getarg: ldx #0
ga1: lda $0200,x
 cmp #$A0
 bne ga2
 inx
 jmp ga1
ga2: lda $0200,x
 cmp #$8D
 beq gaerr
 cmp #$A0
 beq ga3
 inx
 cpx #80
 bcc ga2
gaerr: lda #<muso
 ldx #>muso
 jmp cerrn
ga3: lda $0200,x
 cmp #$A0
 bne ga4
 inx
 jmp ga3
ga4: cmp #$8D
 beq gaerr
 ldy #0
 sty X0
ga5: lda $0200,x
 cmp #$A0
 beq ga6
 cmp #$8D
 beq ga6
 cpy #16
 bcs ga6
 ora #$80
 cmp #$E1
 bcc ga5a
 and #$DF
ga5a: sta SRCN,y
 cmp #$AE
 bne ga5b
 sty X0
 inc X0
ga5b: iny
 inx
 jmp ga5
ga6: sty X1
 ; base = ate o ponto (ou tudo)
 ldx X0
 beq ga7
 dex
 stx BASEL
 jmp ga8
ga7: sty BASEL
 ; sem extensao: acrescenta .CBL
 ldx #0
ga7a: lda mcbl,x
 sta SRCN,y
 iny
 inx
 cpx #4
 bne ga7a
 sty X1
ga8: ldy X1
 lda #$A0
ga9: cpy #20
 bcs ga10
 sta SRCN,y
 iny
 jmp ga9
ga10: ldy #0
gb1: cpy BASEL
 beq gb2
 lda SRCN,y
 sta BASEN,y
 iny
 jmp gb1
gb2: ldx #0
gb3: lda mcom,x
 sta BASEN,y
 iny
 inx
 cpx #4
 bne gb3
 lda #$A0
gb4: cpy #20
 bcs gb5
 sta BASEN,y
 iny
 jmp gb4
gb5: rts
mcbl: .asc ".CBL"
mcom: .asc ".COM"
; ================= abre o fonte (leitura setor a setor)
srcopen: ldy #19
so1: lda SRCN,y
 sta S_FNAME,y
 dey
 bpl so1
 jsr T_ffind
 bcc so2
 lda #<mnach
 ldx #>mnach
 jmp cerrn
so2: ldy #22
 lda (S_ENTL),y
 sta MYSL
 iny
 lda (S_ENTL),y
 sta MYSH
 ldy #26
 lda (S_ENTL),y
 sta RLENL
 iny
 lda (S_ENTL),y
 sta RLENH
 lda #0
 sta SPOS
 sta EOFF
 sta LLEN
 sta LPOS
 sta LINENO
 sta LINENO+1
 lda #$FF
 sta CURTRK
 lda #<mcomp
 ldx #>mcomp
 jsr pstr
 ldy #0
so3: lda SRCN,y
 cmp #$A0
 beq so4
 jsr T_cout
 iny
 cpy #20
 bne so3
so4: jmp pcr
; proximo caractere do fonte em A; C=1 no fim
getc: lda MACF
 bne gcm
gc0: lda RLENL
 ora RLENH
 bne gc1
 lda CPYLV
 bne gccp
 sec
 rts
; V2.0: texto gerado pelo compilador (SORT, constantes do SD) lido antes do resto do fonte
gcm: lda MACP
 cmp MACE
 bne gcm1
 lda MACP+1
 cmp MACE+1
 bne gcm1
 lda #0
 sta MACF
 lda #LIBPG
 sta ELIM
 lda MACL
 sta LINENO
 lda MACL+1
 sta LINENO+1
 jmp gc0
gcm1: .byte $AD
MACP: .word 0
 inc MACP
 bne gcm2
 inc MACP+1
gcm2: clc
 rts
MACF: .byte 0
; V2.0: pagina limite do codigo (fica em MBUFP enquanto o texto gerado e lido)
ELIM: .byte LIBPG
MACE: .word 0
MACL: .word 0
; V1.4: fim do arquivo do COPY: volta ao fonte e entrega um fim de linha
gccp: jsr cprst
 lda #$0D
 clc
 rts
gc1: ldx SPOS
 bne gc2
 jsr rdsec
gc2: ldx SPOS
 lda SRCBUF,x
 inc SPOS
 pha
 lda RLENL
 bne gc3
 dec RLENH
gc3: dec RLENL
 pla
 clc
 rts
; le o proximo setor do arquivo para SRCBUF (trilha inteira so quando muda)
rdsec: lda #>SRCBUF
 sta RDPG
rdsecp: lda MYSH
 bpl rp0
 and #$7F
 sta MYSH
 jsr nxsec
rp0: lda MYSL
 lsr a
 lsr a
 lsr a
 lsr a
 sta X0
 lda MYSH
 asl a
 asl a
 asl a
 asl a
 ora X0
 cmp CURTRK
 beq rs2
 sta CURTRK
 sta S_TRKW
 jsr T_seek
 lda #0
 sta S_NIBL
 sta S_NIBH
 jsr T_rdtrack
 bne rserr
rs2: lda MYSL
 and #15
 sta S_SECT
 lda RDPG
 sta S_DSTH
 jsr T_decode
 bne rserr
; versao o: bit 7 de MYSH = avancar para o proximo setor da cadeia antes da proxima leitura
 lda MYSH
 ora #$80
 sta MYSH
 rts
; MYS = proximo setor da cadeia (disco antigo: MYS+1)
nxsec: lda MYSL
 sta S_TNL
 lda MYSH
 sta S_TNH
 lda S_TWW
 sta TWSV
 ldx #<S_tget
 ldy #>S_tget
 jsr dosgo
 bne rserr
 jsr twchk
 lda S_TVL
 sta MYSL
 lda S_TVH
 sta MYSH
 rts
; V1.9: lista de trechos seguidos do COBOL.OVL (ate NRMX), montada uma vez pela fase 1 (mkrun, em cb2).
; Assim ovat nao anda a cadeia na tabela a cada banco: a trilha 17 nao e relida e a trilha guardada continua valendo.
NRMX = 6
NRUN: .byte 0
OVI: .byte 0
RSL: .byte 0,0,0,0,0,0
RSH: .byte 0,0,0,0,0,0
RN: .byte 0,0,0,0,0,0
; MYS = setor A do COBOL.OVL: pela lista de trechos; sem lista, pela cadeia
ovat: sta OVI
 ldx NRUN
 beq ovsl
 ldx #0
ova1: cmp RN,x
 bcc ova2
 sbc RN,x
 inx
 cpx NRUN
 bcc ova1
 lda OVI
 jmp ovsl
ova2: clc
 adc RSL,x
 sta MYSL
 lda RSH,x
 adc #0
 sta MYSH
 rts
ovsl: tax
 lda OVSL
 sta S_CSLO
 lda OVSH
 sta S_CSHI
 lda S_TWW
 sta TWSV
 stx X0
 ldx #<S_fsec
 ldy #>S_fsec
 jsr dosgo1
 bne rserr
 ; S_fsec anda a cadeia do comeco e pode ler a tabela mais de uma vez (janela 0 -> 1 -> 0):
 ; o numero da janela pode voltar ao mesmo e a trilha bruta guardada ja nao vale. Le a trilha de novo sempre.
 lda #$FF
 sta CURTRK
 lda S_CSLO
 sta MYSL
 lda S_CSHI
 sta MYSH
 rts
;se a janela da tabela mudou, a trilha bruta em $4000 foi trocada: le a trilha de novo
twchk: lda S_TWW
 cmp TWSV
 beq twc9
 lda #$FF
 sta CURTRK
twc9: rts
TWSV: .byte 0
; chama a rotina do DOS no endereco Y:X pelo trampolim geral (A passa direto)
dosgo: stx T_gov
 sty T_gov+1
 jmp T_go
; idem, com X = X0 na entrada da rotina
dosgo1: stx T_gov
 sty T_gov+1
 ldx X0
 jmp T_go
rserr: lda #$FF
 sta CURTRK
 lda #<mdisk
 ldx #>mdisk
 jmp cerrn
; ================= linha do fonte
rdline: lda #0
 sta LLEN
 lda EOFF
 beq rl0
 sec
 rts
rl0: jsr getc
 bcs rleof
 and #$7F
 cmp #$0D
 beq rlend
 cmp #$0A
 beq rl0
 cmp #$09
 bne rl1
 lda #$20
rl1: cmp #$20
 bcc rl0
 ldx LLEN
 cpx #126
 bcs rl0
 sta LB,x
 inc LLEN
 jmp rl0
rleof: lda #1
 sta EOFF
 lda LLEN
 bne rlend
 sec
 rts
rlend: ldx LLEN
 lda #0
 sta LB,x
 inc LINENO
 bne rle2
 inc LINENO+1
rle2: clc
 rts
; nova linha util: pula comentarios; formato fixo se comeca com 6 digitos
; V1.4: linha que comeca com COPY abre o arquivo do COPY (so na fase 1)
nline: jsr nlin
 bcs nlr
 lda CPYLV
 ora INPH2
 bne nlcc
 ldx LPOS
nls: lda LB,x
 cmp #$20
 bne nlc
 inx
 bne nls
nlc: ldy #0
nlc1: lda LB,x
 cmp mcopy,y
 bne nlcc
 inx
 iny
 cpy #5
 bne nlc1
 jmp cpopen
nlcc: clc
nlr: rts
mcopy: .byte $43,$4F,$50,$59,$20
CPYLV: .byte 0
DPCH: .byte $2E
INPH2: .byte 0
FREEM: .byte 0
nlin: jsr rdline
 bcc nl0
 rts
nl0: lda #0
 sta LPOS
 lda LLEN
 beq nlok
 cmp #7
 bcc nlfree
 ; V2.4: espaco e 6 digitos (numero de sequencia uma coluna para a direita): tira o espaco
 lda LB
 cmp #$20
 bne nl0b
 ldx #6
nl0a: lda LB,x
 cmp #$30
 bcc nl0b
 cmp #$3A
 bcs nl0b
 dex
 bne nl0a
nl0s: lda LB+1,x
 sta LB,x
 inx
 cpx LLEN
 bne nl0s
 dec LLEN
nl0b:
 ; V1.8: letra nas colunas 1-6 numa linha anterior = fonte em formato livre
 lda FREEM
 bne nlfree
 ldx #0
 ldy #0
nl1: lda LB,x
 cmp #$20
 bne nl1d
 tya
 ora #1
 tay
 bne nl1n
nl1d: cmp #$30
 bcc nlfree
 cmp #$3A
 bcs nl1l
 ; V1.8: digito depois de espaco = formato livre (nivel 01 recuado)
 tya
 and #1
 bne nlfree
 tya
 ora #2
 tay
nl1n: inx
 cpx #6
 bne nl1
 ; V1.8: 3 ou mais digitos e depois espacos (00100  ) = numero de sequencia curto
 cpy #3
 bne nl1q
 lda LB+2
 cmp #$30
 bcc nl1q
 cmp #$3A
 bcs nl1q
 ldy #2
nl1q:
 lda LB+6
 cmp #$2A
 beq nlin
 cmp #$2F
 beq nlin
 ; V1.5: Y=1 so espacos, 2 so digitos (numero de sequencia), 3 misturado = formato livre
 ; colunas 1-6 em branco (formato fixo da internet): so e fixo se a coluna 7 tambem for espaco
 cpy #3
 beq nlfree
 ; V1.7: linha D (coluna 7): so vale com WITH DEBUGGING MODE
 cmp #$44
 bne nlnd
 cpy #2
 beq nld
 ldx LB+7
 cpx #$20
 bne nlfree
nld: ldx DBGM
 beq nlin
 bne nlfix
nlnd: cpy #2
 beq nlfix
 cmp #$2D
 beq nlfix
 cmp #$20
 bne nlfree
nlfix: lda #7
 sta LPOS
 lda LLEN
 cmp #73
 bcc nlok
 ; V2.4: comando que passa da coluna 72 (colunas 72 e 73 ocupadas) continua ate a coluna 80
 lda LB+71
 cmp #$20
 beq nlf72
 lda LB+72
 cmp #$20
 beq nlf72
 lda LLEN
 cmp #81
 bcc nlok
 lda #80
 bne nlfs
nlf72: lda #72
nlfs: sta LLEN
 ; V2.0: linha cujo primeiro caractere (fora da coluna 7) e * (sem >) e comentario; $SET e diretiva ignorada
nlok: ldx LPOS
nlk1: cpx LLEN
 bcs nlk9
 lda LB,x
 inx
 cmp #$20
 beq nlk1
 cmp #$24
 beq nlkc
 cmp #$2A
 bne nlk9
 lda LB,x
 cmp #$3E
 beq nlk9
nlkc: jmp nlin
nlk9: clc
 rts
nl1l: and #$DF
 cmp #$41
 bcc nlfree
 cmp #$5B
 bcs nlfree
 lda #1
 sta FREEM
nlfree: lda LB
 cmp #$2F
 beq nlkc
 jmp nlok
; ================= analisador lexico: next -> TT, TK, TB/TL, TFIRST
unget: lda #1
 sta UNG
 rts
next: lda UNG
 beq nx0
 lda #0
 sta UNG
 rts
nx0: lda PPER
 beq nx1
 lda #0
 sta PPER
 sta TFIRST
 sta TL
 lda #T_PER
 sta TT
 rts
nx1: ldx LPOS
nx2: cpx LLEN
 bcc nx3
 jsr nline
 bcs nxeof
 lda #1
 sta NEWLN
 ldx LPOS
 jmp nx2
nxeof: lda #T_EOF
 sta TT
 lda #0
 sta TL
 rts
nx3: stx TPOS
 lda LB,x
 cmp #$20
 beq nxsk
 cmp #$2C
 beq nxsk
 cmp #$3B
 beq nxsk
 ; V1.5: >> diretiva (>>SOURCE FREE etc.) ignorada ate o fim da linha
 cmp #$3E
 bne nxg
 lda LB+1,x
 cmp #$3E
 bne nx4
 ldx LLEN
 jmp nx2
nxg:
 ; V1.4: *> comentario ate o fim da linha
 cmp #$2A
 bne nx4
 lda LB+1,x
 cmp #$3E
 bne nx4
 ldx LLEN
 jmp nx2
nxsk: inx
 jmp nx2
nx4: stx LPOS
 lda NEWLN
 sta TFIRST
 lda #0
 sta NEWLN
 sta TL
 lda LB,x
 cmp #$22
 beq jstr
 cmp #$27
 beq jstr
 cmp #$2D
 bne nx4b
 jmp nxsg
nx4b: jsr wchr
 bcs nx5
 jmp word
jstr: jmp str
nx5: cmp #$2E
 bne nx6
 jsr nxdig
 bcs nxper
 ldy #0
 jmp numsc
nxper: inc LPOS
 lda #T_PER
 sta TT
 rts
nx6: cmp #$2B
 beq nxsg
 cmp #$2D
 bne nx7
nxsg: jsr nxdig
 bcc nxsg2
 ; '.' seguido de digito tambem vale
 lda LB+1,x
 cmp #$2E
 bne nxop
 inx
 jsr nxdig
 dex
 bcs nxop
nxsg2: lda LB,x
 sta TB
 inx
 ldy #1
 jmp numsc
nxop: ldx LPOS
 lda LB,x
 inc LPOS
 ldy #T_PLUS
 cmp #$2B
 beq nxt
 ldy #T_MIN
nxt: sty TT
 rts
nx7: inc LPOS
 ldy #T_LP
 cmp #$28
 beq nxt
 ldy #T_RP
 cmp #$29
 beq nxt
 ldy #T_SL
 cmp #$2F
 beq nxt
 ldy #T_EQ
 cmp #$3D
 beq nxt
 ldy #T_GT
 cmp #$3E
 beq nxt
 ldy #T_LT
 cmp #$3C
 beq nxt
 ldy #T_STAR
 cmp #$2A
 bne nx8
 ldx LPOS
 cpx LLEN
 bcs nxt
 lda LB,x
 cmp #$2A
 bne nxt
 inc LPOS
 ldy #T_POW
 jmp nxt
nx8: ldy #T_OTH
 jmp nxt
; C=0 se LB[x+1] (dentro da linha) e digito
nxdig: inx
 cpx LLEN
 bcs nd1
 lda LB,x
 dex
 cmp #$30
 bcc nd2
 cmp #$3A
 bcs nd2
 clc
 rts
nd1: dex
nd2: sec
 rts
; caractere de palavra? C=0 e A em maiuscula
wchr: cmp #$61
 bcc wc1
 cmp #$7B
 bcs wcno
 and #$DF
 clc
 rts
wc1: cmp #$2D
 beq wcok
 ; V2.3: # e _ tambem fazem parte de nomes (GnuCOBOL, Micro Focus)
 cmp #$5F
 beq wcok
 cmp #$23
 beq wcok
 cmp #$30
 bcc wcno
 cmp #$3A
 bcc wcok
 cmp #$41
 bcc wcno
 cmp #$5B
 bcs wcno
wcok: clc
 rts
wcno: sec
 rts
; palavra ou numero inteiro
word: ldy #0
wd1: lda LB,x
 jsr wchr
 bcs wd2
 cpy #63
 bcs wd1b
 sta TB,y
 iny
wd1b: inx
 cpx LLEN
 bcc wd1
wd2: stx LPOS
 sty TL
 ; so digitos?
 ldx #0
wd3: lda TB,x
 cmp #$30
 bcc wdw
 cmp #$3A
 bcs wdw
 inx
 cpx TL
 bne wd3
 ; inteiro: parte decimal?
 ldx LPOS
 cpx LLEN
 bcs wdn
 lda LB,x
 cmp DPCH
 bne wdn
 jsr nxdig
 bcs wdn
 ldy TL
 jmp numsc
wdn: lda #T_NUM
 sta TT
 rts
wdw: jsr kwlook
 bcs wdid
 sta TK
 lda #T_KW
 sta TT
 rts
wdid: ldx TL
 cpx #6
 bne wdi2
zgb1: lda TB-1,x
 cmp mgob-1,x
 bne wdi2
 dex
 bne zgb1
 ; V1.5: GOBACK = STOP RUN
 inc GBF
 lda #K_STOP
 sta TK
 lda #T_KW
 sta TT
 rts
wdi2: ; V2.0: palavras fora da tabela: ORGANISATION, INITIALISE (grafia inglesa), SORT MERGE RELEASE RETURN
; entrada: tamanho, letras de tras para frente, codigo; 0 no fim
 ldx #0
wa1: lda watb,x
 beq wa9
 tay
 inx
 cmp TL
 bne wa5
wa2: lda watb,x
 cmp TB-1,y
 bne wa4
 inx
 dey
 bne wa2
 lda watb,x
 sta TK
 lda #T_KW
 sta TT
 rts
wa4: tya
wa5: stx WAT
 sec
 adc WAT
 tax
 jmp wa1
WAT: .byte 0
TPOS: .byte 0
watb:
 .byte 12,$4E,$4F,$49,$54,$41,$53,$49,$4E,$41,$47,$52,$4F,K_ORGANIZATION
 .byte 10,$45,$53,$49,$4C,$41,$49,$54,$49,$4E,$49,K_INITIALIZE
 .byte 4,$54,$52,$4F,$53,K_SORT
 .byte 5,$45,$47,$52,$45,$4D,K_MERGE
 .byte 7,$45,$53,$41,$45,$4C,$45,$52,K_RELEASE
 .byte 6,$4E,$52,$55,$54,$45,$52,K_RETURN
 .byte 0
wa9: jmp (WHOOK)
; V1.6: a fase 2 troca WHOOK para reconhecer END-ADD, END-DISPLAY ...
WHOOK: .word wdi3
wdi3: lda #T_ID
 sta TT
 rts
mgob: .byte $47,$4F,$42,$41,$43,$4B
; V2.3 RENAMES (usado pela fase 1): nome atual -> SP_; A/X = endereco, X4/X5 = fim; C=1 se nao e nome definido
GBF: .byte 0
; V2.4: o fonte tem REPOSITORY (funcoes do usuario)
REPF: .byte 0
; numero: X em LB, Y em TB: digitos [. digitos]
numsc: lda #0
 sta X0
ns1: cpx LLEN
 bcs ns3
 lda LB,x
 cmp DPCH
 bne ns2
 lda X0
 bne ns3
 jsr nxdig
 bcs ns3
 lda #1
 sta X0
 lda #$2E
 jmp ns2b
ns2: cmp #$30
 bcc ns3
 cmp #$3A
 bcs ns3
ns2b: cpy #40
 bcs ns2c
 sta TB,y
 iny
ns2c: inx
 jmp ns1
ns3: stx LPOS
 sty TL
 lda #T_NUM
 sta TT
 rts
; literal entre aspas (aspas dobradas = uma aspa)
str: sta X0
 inx
 ldy #0
st1: cpx LLEN
 bcs stcont
 lda LB,x
 cmp X0
 bne st2
 inx
 cpx LLEN
 bcs stend
 lda LB,x
 cmp X0
 bne stend
st2: cpy #120
 bcs st3
 sta TB,y
 iny
st3: inx
 jmp st1
stend: stx LPOS
 sty TL
 lda #T_STR
 sta TT
 rts
; V1.4: literal sem aspas de fechamento no fim da linha: se a linha seguinte e continuacao
; (coluna 7 = '-'), completa com espacos ate a coluna 72 e continua depois da aspa da linha nova
stcont: lda LLEN
 sta SCLL
 tya
 pha
 lda X0
 pha
 jsr nline
 pla
 sta X0
 pla
 tay
 bcs scx
 lda LB+6
 cmp #$2D
 bne scx
scp: lda SCLL
 cmp #72
 bcs sc2
 cpy #120
 bcs sc2
 lda #$20
 sta TB,y
 iny
 inc SCLL
 bne scp
sc2: ldx #7
sc3: cpx LLEN
 bcs stend
 lda LB,x
 inx
 cmp X0
 bne sc3
 jmp st1
scx: lda #1
 sta NEWLN
 ldx LPOS
 jmp stend
SCLL: .byte 0
; palavra reservada? TB/TL -> A = codigo, C=0
kwlook: lda TL
 cmp #2
 bcc kwnf
 lda TB
 sec
 sbc #$41
 bcc kwnf
 cmp #26
 bcs kwnf
 asl a
 tax
 lda KWIDX,x
 sta KP
 lda KWIDX+1,x
 sta KP+1
 lda KWIDX+2,x
 sta X2
 lda KWIDX+3,x
 sta X3
kl1: lda KP
 cmp X2
 bne kl2
 lda KP+1
 cmp X3
 beq kwnf
kl2: ldy #0
 ldx #1
kl3: lda (KP),y
 and #$7F
 cmp TB,x
 bne klsk
 inx
 lda (KP),y
 bmi kl4
 iny
 cpx TL
 bcc kl3
 jmp klsk
kl4: cpx TL
 bne klsk
 iny
 lda (KP),y
 clc
 rts
klsk: lda (KP),y
 bmi kl5
 iny
 jmp klsk
kl5: iny
 iny
 tya
 clc
 adc KP
 sta KP
 bcc kl1
 inc KP+1
 jmp kl1
kwnf: sec
 rts
