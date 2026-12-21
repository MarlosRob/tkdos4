; ---- modulo FST: ligacao do programa com a biblioteca de arquivos COBFIL.LIB (marco 4)
; JSR r_fio / .byte op / .word fcb / .byte flags / extras
;  op 0 OPEN (.byte modo 1 INPUT 2 OUTPUT 3 I-O 4 EXTEND), 1 CLOSE, 2 READ (.word into),
;  4 WRITE (.word registro, .word from, .word avanco), 5 REWRITE (.word registro, .word from),
;  6 DELETE, 7 START (.byte 0 =, 1 >, 2 >=)
;  flags: bit0 NEXT, bit1 tem AT END/INVALID KEY, bit2 BEFORE, bit3 AFTER, bit4 PAGE
; depois: FEX = 1 se a frase AT END / INVALID KEY deve rodar
FLIB = $1000
FEX = $1001
FOP = $1002
FFL = $1003
FCBA = $1004
FINTO = $1006
FFROM = $1008
FADV = $100A
FRD = $100C
FCND = $100E
FST = $100F
FMODE = $1010
FLOP = $1011
FNAV = $1012
FCNT = $1014
FZS = $1020
FMSG = $1040
FPZ = $E4
LBASE = $C200
F_ORG = 0
F_ACC = 1
F_RA = 2
F_ST = 10
F_KD = 12
F_ID = 20
F_MODE = 28
F_RN = 59
F_WL = 61
F_SK = 63
r_fio: jsr getp
 ldx #11
fz1: lda FPZ,x
 sta FZS,x
 dex
 bpl fz1
 jsr nxb
 sta FOP
 jsr nxw
 sta FCBA
 stx FCBA+1
 jsr nxb
 sta FFL
 lda #0
 sta FEX
 sta FINTO
 sta FINTO+1
 sta FFROM
 sta FFROM+1
 sta FADV
 sta FADV+1
 sta FMODE
 sta FCND
 lda FOP
 bne fi1
 jsr nxb
 sta FMODE
 jmp fi9
fi1: cmp #2
 bne fi2
 jsr nxw
 sta FINTO
 stx FINTO+1
 ; V2.5: READ ... KEY IS chave alternativa (bits 4-5) vai para o COBFIL pelo F_SK
 lda FFL
 and #$30
 sta FCND
 jmp fi9
fi2: cmp #4
 beq fi2a
 cmp #5
 bne fi4
fi2a: jsr nxw
 sta FRD
 stx FRD+1
 jsr nxw
 sta FFROM
 stx FFROM+1
 lda FOP
 cmp #4
 bne fi9
 jsr nxw
 sta FADV
 stx FADV+1
 jmp fi9
fi4: cmp #7
 bne fi9
 jsr nxb
 sta FCND
fi9: jsr fsetp
 ; WRITE/REWRITE ... FROM
 lda FFROM
 ora FFROM+1
 beq fi10
 lda FFROM
 sta D1
 lda FFROM+1
 sta D1+1
 lda FRD
 sta D2
 lda FRD+1
 sta D2+1
 jsr mvcore
fi10: jsr fsetp
 ldy #F_ORG
 lda (FPZ),y
 bpl fdisk
 jmp fprn
; ---- arquivo em disco
fdisk: lda FLIB
 bne fd1
 jsr ldlib
 jsr fsetp
fd1: lda FOP
 cmp #4
 bcc fd2
 cmp #6
 bcs fd2
 ; tamanho do registro gravado
 lda FRD
 sta D1
 lda FRD+1
 sta D1+1
 ldy #2
 lda (D1),y
 pha
 iny
 lda (D1),y
 ldy #F_WL+1
 sta (FPZ),y
 pla
 dey
 sta (FPZ),y
fd2: lda FCND
 ldy #F_SK
 sta (FPZ),y
 ; relativo com RELATIVE KEY: numero do registro vem do campo
 jsr frkey
 bcc fd3
 jsr fkd1
 jsr valint
 bcc fd2a
 lda #0
 sta SBV
 sta SBV+1
fd2a: jsr fsetp
 ldy #F_RN
 lda SBV
 sta (FPZ),y
 iny
 lda SBV+1
 sta (FPZ),y
 ; operacao da biblioteca
fd3: lda FOP
 cmp #2
 bne fd4
 ldy #F_ORG
 lda (FPZ),y
 and #3
 cmp #2
 bcc fd4
 ldy #F_ACC
 lda (FPZ),y
 beq fd4
 cmp #2
 bne fd3a
 lda FFL
 lsr a
 bcs fd4
fd3a: lda #3
 bne fd5
fd4: lda FOP
fd5: sta FLOP
 ldx FMODE
 sta $C05B
 jsr LBASE+3
 sta $C05A
 sta FST
 jsr fsetp
 lda FST
 bne fd9
 ; sucesso: READ INTO, numero do registro relativo de volta no campo
 lda FOP
 cmp #2
 bne fd6
 lda FINTO
 ora FINTO+1
 beq fd6
 jsr fsetp
 lda FPZ
 clc
 adc #F_RA
 sta D1
 lda FPZ+1
 adc #0
 sta D1+1
 lda FINTO
 sta D2
 lda FINTO+1
 sta D2+1
 jsr mvcore
fd6: lda FOP
 cmp #2
 beq fd7
 cmp #4
 bne fd9
fd7: jsr fsetp
 jsr frkey
 bcc fd9
 jsr fsetp
 ldy #F_RN+1
 lda (FPZ),y
 tax
 dey
 lda (FPZ),y
 pha
 jsr fkd1
 lda D1
 sta D2
 lda D1+1
 sta D2+1
 pla
 jsr fstint
fd9: jmp fstat
; ---- impressora (tela)
fprn: lda FOP
 bne fp1
 ; OPEN
 ldy #F_MODE
 lda (FPZ),y
 bne fp92
 lda FMODE
 sta (FPZ),y
 jmp fp0
fp1: cmp #1
 bne fp2
 ldy #F_MODE
 lda (FPZ),y
 beq fp92
 lda #0
 sta (FPZ),y
 jmp fp0
fp2: cmp #4
 bne fp92
 ldy #F_MODE
 lda (FPZ),y
 beq fp92
 ; quantas linhas avancar
 lda #1
 sta FNAV
 lda #0
 sta FNAV+1
 lda FADV
 ora FADV+1
 beq fp3
 lda FADV
 sta D1
 lda FADV+1
 sta D1+1
 jsr valint
 lda SBV
 sta FNAV
 lda SBV+1
 sta FNAV+1
 bcc fp3
 lda #1
 sta FNAV
 lda #0
 sta FNAV+1
fp3: lda FFL
 and #4
 bne fp5
 ; AFTER (ou sem ADVANCING): avanca e escreve
 lda FFL
 and #16
 beq fp4
 jsr $FC58
 jmp fp6
fp4: lda $24
 bne fp4a
 jsr fdnav
fp4a: jsr fcrs
fp6: jsr fprec
 jmp fp0
 ; BEFORE: escreve e avanca (na tela, comeca em linha nova se a atual tem texto)
fp5: lda $24
 beq fp5b
 lda #$8D
 jsr COUT
fp5b: jsr fprec
 lda FFL
 and #16
 beq fp5a
 lda #$8D
 jsr COUT
 jmp fp0
fp5a: jsr fcrs
fp0: lda #0
 beq fp9
fp92: lda #$92
fp9: sta FST
 jmp fstat
fdnav: lda FNAV
 ora FNAV+1
 beq fdn9
 lda FNAV
 bne fdn1
 dec FNAV+1
fdn1: dec FNAV
fdn9: rts
fcrs: lda FNAV
 ora FNAV+1
 beq fcr9
 lda #$8D
 jsr COUT
 jsr fdnav
 jmp fcrs
fcr9: rts
; escreve o registro (sem os espacos do fim)
fprec: lda FRD
 sta D1
 lda FRD+1
 sta D1+1
 ldy #0
 lda (D1),y
 sta P1
 iny
 lda (D1),y
 sta P1+1
 iny
 lda (D1),y
 sta FCNT
 iny
 lda (D1),y
 beq fr1
 lda #255
 sta FCNT
fr1: ldy FCNT
 beq fr9
 dey
 lda (P1),y
 and #$7F
 cmp #$20
 bne fr2
 dec FCNT
 jmp fr1
fr2: ldy #0
fr3: cpy FCNT
 beq fr9
 lda (P1),y
 ora #$80
 jsr COUT
 iny
 bne fr3
fr9: rts
; ---- estado: FILE STATUS, frase, erro de execucao
fstat: jsr fsetp
 ldy #F_ST
 lda (FPZ),y
 sta P1
 iny
 lda (FPZ),y
 sta P1+1
 ora P1
 beq fs1
 lda FST
 lsr a
 lsr a
 lsr a
 lsr a
 ora #$30
 ldy #0
 sta (P1),y
 lda FST
 and #15
 ora #$30
 iny
 sta (P1),y
fs1: lda FST
 beq fsok
 and #$F0
 cmp #$10
 beq fs2
 cmp #$20
 bne fs3
fs2: lda FFL
 and #2
 beq fs3
 lda #1
 sta FEX
 bne fsok
fs3: lda $1019
 beq fs3n
 ; V1.7: USE AFTER ERROR (DECLARATIVES) no modulo mod_dcl; so volta se nao achou o USE
 jsr v_r_fuse
fs3n: lda P1
 ora P1+1
 bne fsok
 jmp ferr
fsok: jsr frzp
 jmp retp
frzp: ldx #11
fz2: lda FZS,x
 sta FPZ,x
 dex
 bpl fz2
 rts
fsetp: lda FCBA
 sta FPZ
 lda FCBA+1
 sta FPZ+1
 rts
; D1 = descritor da chave dentro do FCB
fkd1: lda FCBA
 clc
 adc #F_KD
 sta D1
 lda FCBA+1
 adc #0
 sta D1+1
 rts
; C=1 se relativo com RELATIVE KEY
frkey: ldy #F_ORG
 lda (FPZ),y
 and #3
 cmp #2
 bne frk0
 ldy #F_KD
 lda (FPZ),y
 iny
 ora (FPZ),y
 beq frk0
 sec
 rts
frk0: clc
 rts
; erro de arquivo sem FILE STATUS: "ARQUIVO nome ERRO nn"
ferr: ldx #0
 ldy #0
fe1: lda fem1,y
 beq fe2
 sta FMSG,x
 inx
 iny
 bne fe1
fe2: jsr fsetp
 ldy #F_ID
 lda (FPZ),y
 sta P1
 iny
 lda (FPZ),y
 sta P1+1
 iny
 lda (FPZ),y
 sta FCNT
 iny
 lda (FPZ),y
 beq fe2a
 lda #20
 sta FCNT
fe2a: lda FCNT
 cmp #21
 bcc fe2b
 lda #20
 sta FCNT
fe2b: ldy #0
fe3: cpy FCNT
 beq fe4
 lda (P1),y
 and #$7F
 cmp #$20
 beq fe4
 ora #$80
 sta FMSG,x
 inx
 iny
 bne fe3
fe4: ldy #0
fe5: lda fem2,y
 beq fe6
 sta FMSG,x
 inx
 iny
 bne fe5
fe6: lda FST
 lsr a
 lsr a
 lsr a
 lsr a
 ora #$B0
 sta FMSG,x
 inx
 lda FST
 and #15
 ora #$B0
 sta FMSG,x
 inx
 lda #0
 sta FMSG,x
 jsr frzp
 lda #<FMSG
 ldx #>FMSG
 jmp rterr
fem1: .asc "ERRO NO ARQUIVO "
 .byte 0
fem2: .asc ": ESTADO "
 .byte 0
; ---- carrega COBFIL.LIB na RAM sob a ROM (procura como o DOS procura programas)
ldlib: lda #0
 sta S_PIX
ll1: jsr S_fpent
 bmi llerr
 bne ll1
 ldy #19
ll2: lda flnm,y
 cpy #10
 bcc ll3
 lda #$A0
ll3: sta S_FNAME,y
 dey
 bpl ll2
 jsr S_ffind
 bcs ll1
 ldy #24
 lda (S_ENTL),y
 cmp #40
 bcs llerr
 lda #>LBASE
 sta S_DPG
 sta $C05B
 jsr S_fload
 sta $C05A
 pha
 jsr frdir
 pla
 bne llerr
 ; confere que a RAM sob a ROM existe (TK2000 de 64K)
 sta $C05B
 lda LBASE
 cmp #$4C
 bne ll64
 lda LBASE+3
 cmp #$4C
 bne ll64
 lda LBASE+6
 cmp #$4C
 bne ll64
 jsr LBASE
 sta $C05A
 lda #1
 sta FLIB
 rts
ll64: sta $C05A
 lda #<fem64
 ldx #>fem64
 jmp flerr
llerr: jsr frdir
 lda #<femlb
 ldx #>femlb
flerr: pha
 txa
 pha
 jsr frzp
 pla
 tax
 pla
 jmp rterr
femlb: .asc "ERRO: FALTA O ARQUIVO COBFIL.LIB"
 .byte 0
fem64: .asc "ERRO: ARQUIVOS PRECISAM DE TK2000 COM 64K"
 .byte 0
flnm: .asc "COBFIL.LIB"
; volta para a pasta atual (igual ao interpretador de comandos)
frdir: lda S_CWL
 cmp S_DESL
 bne fr4
 lda S_CWH
 cmp S_DESH
 beq frx
fr4: lda S_DESL
 ora S_DESH
 beq fr5
 ldy #19
fr6: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl fr6
 lda #1
 jsr S_fchdir
 beq frx
fr5: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
frx: rts
; ---- fim do programa: fecha os arquivos abertos
r_fend: ldx #11
fz3: lda FPZ,x
 sta FZS,x
 dex
 bpl fz3
 sta $C05B
 jsr LBASE+6
 sta $C05A
 jsr frzp
 rts
; grava o inteiro A(lo)/X(hi) no campo do descritor D2
fstint: sta BIN
 stx BIN+1
 lda #0
 sta BIN+2
 sta BIN+3
 sta ASGN
 ldx #35
fsi0: sta ACC,x
 dex
 bpl fsi0
 jsr bin2d
 ldx #9
fsi1: lda DGT,x
 sta ACC+8,x
 dex
 bpl fsi1
 jmp pack
