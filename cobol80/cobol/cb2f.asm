; ================= Fase 1 (marco 4): FILE-CONTROL (SELECT) e FILE SECTION (FD)
; arquivo = entrada da tabela com nivel $FC; endereco (+4,5) = FCB de 64 bytes nos dados do programa
; FCB: 0 organizacao (bits 0-1: 0 sequencial, 1 LINE SEQUENTIAL, 2 relativo, 3 indexado; bit 6 binario; bit 7 impressora)
;      1 acesso (0 sequencial, 1 RANDOM, 2 DYNAMIC), 2-9 descritor do registro, 10-11 endereco do FILE STATUS,
;      12-19 descritor da chave (RELATIVE KEY ou RECORD KEY), 20-27 descritor do FILE-ID
FCBN = 64
FCBL: .byte 0
FCBH: .byte 0
INFD: .byte 0
FDBL: .byte 0
FDBH: .byte 0
FDML: .byte 0
FDMH: .byte 0
FDLB: .byte 0
FDID: .byte 0
FDSP: .word 0
PNDL: .byte 0
PNDH: .byte 0
; V2.4: lista pendente dos SELECT fora do codigo da fase 1 ($0C80-$0DBF, livre na fase 1; IDXB usa $0C00-$0C5F)
PNDB = $0C80
PNDE:
mfsel: .asc "SELECT INVALIDO"
 .byte 0
mfarq: .asc "ARQUIVO SEM SELECT"
 .byte 0
 .byte 0
mfdsk: .asc "INDEXED/RELATIVE REQUIRES DISK ASSIGNMENT"
 .byte 0
mfkey: .asc "INDEXED REQUIRES RECORD KEY"
 .byte 0
mfkfr: .asc "RECORD KEY FORA DO REGISTRO"
 .byte 0
mfnfd: .asc "FALTA O FD DE UM ARQUIVO"
 .byte 0
mfmuit: .asc "NOMES DEMAIS NOS ARQUIVOS"
 .byte 0
; W2 = FCB atual
fcbp: lda FCBL
 sta W2
 lda FCBH
 sta W2+1
 rts
; ---- FILE-CONTROL. SELECT ... (volta com o simbolo seguinte devolvido)
fctl: jsr fcini
 jsr expper
 jmp fc1
 ; V2.0: SELECT direto na INPUT-OUTPUT SECTION (sem FILE-CONTROL) entra aqui com o SELECT devolvido
fctls: lda PNDL
 ora PNDH
 bne fc1
 jsr fcini
 jmp fc1
fcini: lda #<PNDB
 sta PNDL
 lda #>PNDB
 sta PNDH
 rts
fc1: jsr next
 lda #K_SELECT
 jsr iskw
 beq fsel
 jmp unget
fsel: jsr next
 ; V2.4: SELECT OPTIONAL nome (aceito; o OPEN do TK-DOS 4 ja trata arquivo que falta)
 lda #<wopt
 ldx #>wopt
 jsr tcmpid
 bne fsel1
 jsr next
fsel1: lda TT
 cmp #T_ID
 beq fs0
fserr: lda #<mfsel
 ldx #>mfsel
 jmp cerr
wopt: .byte 8,$4F,$50,$54,$49,$4F,$4E,$41,$4C
fs0: jsr symadd
 ldy #1
 lda #$FC
 sta (SP_),y
 ldy #4
 lda OP
 sta FCBL
 sta (SP_),y
 iny
 lda OP+1
 sta FCBH
 sta (SP_),y
 ldy #6
 lda #FCBN
 sta (SP_),y
 jsr fcbp
 ldy #FCBN-1
 lda #0
fs0a: sta (W2),y
 dey
 bpl fs0a
 lda OP
 clc
 adc #FCBN
 sta OP
 bcc fs0b
 inc OP+1
fs0b: lda OP+1
 cmp ELIM
 bcc fs1
 jmp dngrd
; clausulas do SELECT
fs1: jsr next
 lda TT
 cmp #T_PER
 bne fs2
 jmp fsfim
fs2: cmp #T_KW
 beq fs2k
 ; V2.5: SHARING WITH ALL OTHER | NO OTHER | READ ONLY (aceito e ignorado: o TK tem um usuario so)
 cmp #T_ID
 bne fserr
 ; V2.5: ALTERNATE [RECORD] [KEY] [IS] nome [WITH DUPLICATES] (ate 2 por arquivo)
 lda #<walt
 ldx #>walt
 jsr tcmpp
 bne fs2s
 inc ALTF
 jmp fs1
fs2s: lda #<wshar
 ldx #>wshar
 jsr tcmpp
 bne fserr
fsh1: jsr next
 lda TT
 cmp #T_ID
 beq fsh1
 cmp #T_KW
 bne fsh9
 lda TK
 cmp #K_WITH
 beq fsh1
 cmp #K_ALL
 beq fsh1
 cmp #K_NO
 beq fsh1
 cmp #K_OTHER
 beq fsh1
 cmp #K_READ
 beq fsh1
fsh9: jsr unget
 jmp fs1
wshar: .byte 7,$53,$48,$41,$52,$49,$4E,$47
walt: .byte 9,$41,$4C,$54,$45,$52,$4E,$41,$54,$45
ALTF: .byte 0
fs2k: lda TK
 cmp #K_ASSIGN
 bne fs3
 jsr next
 lda #K_TO
 jsr iskw
 bne fs2a
 jsr next
fs2a: lda TT
 ; V1.4: ASSIGN TO NOME (nome externo, sem aspas) vale como ASSIGN TO 'NOME'
 cmp #T_ID
 bne fs2c
 lda #T_STR
 sta TT
fs2c: cmp #T_STR
 bne fs2b
 ; ASSIGN TO 'NOME': o nome vale como VALUE OF FILE-ID (COBOL-85)
 jsr litval
 bcs fs2e
 lda EVTY
 cmp #1
 bne fs2e
 jsr fidst
 jmp fs1
fs2e: jmp fserr
fs2b: lda #K_DISK
 jsr iskw
 beq fs1
 lda #K_PRINTER
 jsr iskw
 bne fserr
 jsr fcbp
 ldy #0
 lda (W2),y
 ora #$80
 sta (W2),y
 jmp fs1
fs3: cmp #K_ORGANIZATION
 bne fs4
 jsr optis
 jsr next
 ; iskw nao preserva X: o valor fica em X0 antes de cada teste
 lda #0
 sta X0
 lda #K_SEQUENTIAL
 jsr iskw
 beq fs3s
 lda #2
 sta X0
 lda #K_RELATIVE
 jsr iskw
 beq fs3s
 lda #3
 sta X0
 lda #K_INDEXED
 jsr iskw
 beq fs3s
 lda #K_LINE
 jsr iskw
 bne fserr
 lda #K_SEQUENTIAL
 jsr expkw
 lda #1
 sta X0
fs3s: jsr fcbp
 ldy #0
 lda (W2),y
 and #$FC
 ora X0
 sta (W2),y
 jmp fs1
fs4: cmp #K_ACCESS
 bne fs5
 jsr next
 lda #K_MODE
 jsr iskw
 beq fs4a
 jsr unget
fs4a: jsr optis
 jsr next
 lda #0
 sta X0
 lda #K_SEQUENTIAL
 jsr iskw
 beq fs4s
 inc X0
 lda #K_RANDOM
 jsr iskw
 beq fs4s
 inc X0
 lda #K_DYNAMIC
 jsr iskw
 beq fs4s
 jmp fserr
fs4s: jsr fcbp
 lda X0
 ldy #1
 sta (W2),y
 jmp fs1
fs5: ldx #2
 cmp #K_RELATIVE
 beq fs5a
 ldx #3
 cmp #K_RECORD
 bne fs6
fs5a: stx X5
 lda ALTF
 beq fs5x
 jsr fsalt
fs5x: jsr next
 lda #K_KEY
 jsr iskw
 beq fs5b
 ; V2.4: RECORD DELIMITER [IS] x: ignorado (o TK-DOS 4 grava linhas com fim de linha)
 lda #K_DELIMITER
 jsr iskw
 bne fs5c
 jsr optis
 jsr next
 jmp fs1
fs5c: jsr unget
fs5b: lda X5
 jmp fsnam
fs6: cmp #K_FILE
 bne fs7
 lda #K_STATUS
 jsr expkw
 lda #1
fsnam: sta X5
 jsr optis
 jsr next
 lda TT
 cmp #T_ID
 beq fs6a
 jmp fserr
fs6a: lda X5
 jsr padd
 jsr fsqual
 jmp fs1
fs7: cmp #K_RESERVE
 bne fs8
 jsr next
 jsr next
 lda #K_AREA
 jsr iskw
 beq fs7a
 lda #K_AREAS
 jsr iskw
 beq fs7a
 jsr unget
fs7a: jmp fs1
fs8: cmp #K_WITH
 bne fs8e
 ; WITH DUPLICATES
 jsr next
 jmp fs1
fs8e: jmp fserr
; V2.5: chave alternativa: liga o bit 5 da organizacao, cria a extensao de 23 bytes (endereco em FCB+18,19:
; +0 indice ativo, +1 chave de referencia, +2 quantas, 2 x 10 bytes: tamanho, endereco, e o resto para o COBFIL)
fsalt: lsr ALTF
 jsr fcbp
 ldy #0
 lda (W2),y
 and #$20
 bne fsa2
 lda (W2),y
 ora #$20
 sta (W2),y
 ldy #18
 lda OP
 sta (W2),y
 iny
 lda OP+1
 sta (W2),y
 ldy #22
 lda #0
fsa1: sta (OP),y
 dey
 bpl fsa1
 lda OP
 clc
 adc #23
 sta OP
 bcc fsa2
 inc OP+1
 ; (o limite de memoria e conferido no proximo campo alocado)
fsa2: ldy #18
 lda (W2),y
 sta W
 iny
 lda (W2),y
 sta W+1
 ldy #2
 lda (W),y
 cmp #2
 bcs fsa9
 adc #1
 sta (W),y
 adc #4
 sta X5
 rts
fsa9: jmp fserr
; fim do SELECT: conferencias
fsfim: jsr fcbp
 ldy #0
 lda (W2),y
 and #3
 cmp #2
 bcc fsf9
 lda (W2),y
 bpl fsf1
 lda #<mfdsk
 ldx #>mfdsk
 jmp cerr
fsf1: lda (W2),y
 and #3
 cmp #3
 bne fsf9
 ; indexado precisa de RECORD KEY: procura na lista pendente
 lda #<PNDB
 sta W
 lda #>PNDB
 sta W+1
fsf2: lda W
 cmp PNDL
 lda W+1
 sbc PNDH
 bcs fsf8
 ldy #0
 lda (W),y
 cmp FCBL
 bne fsf3
 iny
 lda (W),y
 cmp FCBH
 bne fsf3
 iny
 lda (W),y
 and #$7F
 cmp #3
 beq fsf9
fsf3: ldy #3
 lda (W),y
 clc
 adc #4
 tax
 ldy #2
 lda (W),y
 bpl fsf4
 ; V2.0: pula tambem o qualificador [n][nome]
 txa
 tay
 txa
 sec
 adc (W),y
 tax
fsf4: txa
 clc
 adc W
 sta W
 bcc fsf2
 inc W+1
 jmp fsf2
fsf8: lda #<mfkey
 ldx #>mfkey
 jmp cerr
fsf9: jmp fc1
; V2.0: nome OF|IN qualificador no SELECT (RECORD KEY IS X OF Y): o tipo ganha o bit 7 e o qualificador vai depois do nome
FQPL: .byte 0
FQPH: .byte 0
FQF: .byte 0
FQAL: .byte 0
FQAH: .byte 0
FQN: .fill 32,0
FNB: .fill 32,0
fsqual: lda W
 sta FQPL
 lda W+1
 sta FQPH
 jsr next
 lda #K_OF
 jsr iskw
 beq fq1
 lda #K_IN
 jsr iskw
 beq fq1
 jmp unget
fq1: jsr next
 lda TT
 cmp #T_ID
 beq fq2
 jmp fserr
fq2: lda PNDL
 clc
 adc TL
 tax
 lda PNDH
 adc #0
 tay
 inx
 bne fq3
 iny
fq3: cpx #<PNDE
 tya
 sbc #>PNDE
 bcc fq4
 lda #<mfmuit
 ldx #>mfmuit
 jmp cerr
fq4: lda FQPL
 sta W
 lda FQPH
 sta W+1
 ldy #2
 lda (W),y
 ora #$80
 sta (W),y
 lda PNDL
 sta W
 lda PNDH
 sta W+1
 ldy #0
 lda TL
 sta (W),y
fq5: cpy TL
 beq fq6
 lda TB,y
 iny
 sta (W),y
 bne fq5
fq6: iny
 tya
 clc
 adc PNDL
 sta PNDL
 bcc fq7
 inc PNDH
fq7: rts
; acha TB/TL cujo ascendente se chama FQN; C=0 achou (SP_)
qfind: ldx TL
 stx FNB
qf0: lda TB-1,x
 sta FNB,x
 dex
 bne qf0
 ldx FQN
 stx TL
qf1: lda FQN,x
 sta TB-1,x
 dex
 bne qf1
 jsr symfind
 bcs qf9
 lda SP_
 sta FQAL
 lda SP_+1
 sta FQAH
 ldx FNB
 stx TL
qf2: lda FNB,x
 sta TB-1,x
 dex
 bne qf2
 jsr symfind
 bcs qf9
qf5: lda SP_
 sta W2
 lda SP_+1
 sta W2+1
qf6: ldy #1
 lda (W2),y
 cmp #50
 bcc qf6b
 cmp #77
 bne qf8
qf6b: jsr gext
 asl a
 asl a
 sta X0
 tya
 sec
 sbc X0
 tay
 dey
 lda (W2),y
 tax
 dey
 lda (W2),y
 sta W2
 stx W2+1
 cpx #0
 beq qf8
 cmp FQAL
 bne qf6
 cpx FQAH
 bne qf6
 clc
 rts
qf8: jsr sfnx
 bcc qf5
qf9: rts
; nome pendente (TB/TL) para o FCB atual, tipo A (1 STATUS, 2 RELATIVE KEY, 3 RECORD KEY, 4 FILE-ID)
padd: pha
 lda PNDL
 sta W
 clc
 adc TL
 tax
 lda PNDH
 sta W+1
 adc #0
 tay
 txa
 clc
 adc #4
 bcc pa0
 iny
pa0: cmp #<PNDE
 tya
 sbc #>PNDE
 bcc pa1
 lda #<mfmuit
 ldx #>mfmuit
 jmp cerr
pa1: ldy #0
 lda FCBL
 sta (W),y
 iny
 lda FCBH
 sta (W),y
 iny
 pla
 sta (W),y
 iny
 lda TL
 sta (W),y
 ldx #0
pa2: cpx TL
 beq pa3
 iny
 lda TB,x
 sta (W),y
 inx
 jmp pa2
pa3: iny
 tya
 clc
 adc PNDL
 sta PNDL
 bcc pa4
 inc PNDH
pa4: rts
; ---- FILE SECTION: FD ... e os registros 01
fsec: lda #K_SECTION
 jsr expkw
 jsr expper
fx1: jsr next
 lda #K_FD
 jsr iskw
 bne fx2
 jsr fdent
 jmp fx1
fx2: lda TT
 cmp #T_ID
 bne fx2n
 lda #<ssd
 ldx #>ssd
 jsr tcmpp
 bne fx2n
 inc SDFL
 jsr fdent
 lda #0
 sta SDFL
 jmp fx1
fx2n: lda TT
 cmp #T_NUM
 bne fx3
 lda INFD
 beq fx3
 jsr dentry
 jmp fx1
fx3: jsr unget
 jmp fdend
; FD nome clausulas .
fdent: jsr fdend
 jsr next
 lda TT
 cmp #T_ID
 bne fde1
 jsr symfind
 bcs fde1
 ldy #1
 lda (SP_),y
 cmp #$FC
 beq fde2
fde1: lda #<mfarq
 ldx #>mfarq
 jmp cerr
fde2: lda SP_
 sta FDSP
 lda SP_+1
 sta FDSP+1
 ldy #4
 lda (SP_),y
 sta FCBL
 iny
 lda (SP_),y
 sta FCBH
 lda SDFL
 beq fde3
 jsr sdreg
fde3:
 lda #0
 sta FDLB
 sta FDID
fdc1: jsr next
 lda TT
 cmp #T_PER
 beq fdc9
 cmp #T_KW
 bne fdc1
 lda TK
 cmp #K_STANDARD
 bne fdc2
 lda #1
 sta FDLB
 bne fdc1
fdc2: cmp #K_OMITTED
 bne fdc3
 lda #2
 sta FDLB
 bne fdc1
fdc3: cmp #K_FILE_ID
 bne fdc4
 inc FDID
 jsr optis
 jsr next
 lda TT
 cmp #T_ID
 bne fdc3a
 lda #4
 jsr padd
 jmp fdc1
fdc3a: jsr litval
 bcs fdc3e
 lda EVTY
 cmp #1
 beq fdc3b
fdc3e: jmp dcerr
fdc3b: jsr fidst
 jmp fdc1
; literal em EVBUF -> dados do programa; FCB+20,21 endereco, +22 tamanho
fidst: jsr fcbp
 ldy #20
 lda OP
 sta (W2),y
 iny
 lda OP+1
 sta (W2),y
 iny
 lda EVLEN
 sta (W2),y
 ldy #0
fdc3c: cpy EVLEN
 beq fdc3d
 lda EVBUF,y
 sta (OP),y
 iny
 bne fdc3c
fdc3d: tya
 clc
 adc OP
 sta OP
 bcc fdc3f
 inc OP+1
fdc3f: rts
fdc4: cmp #K_CODE_SET
 bne fdc4b
 ; V1.7: CODE-SET IS nome: aceito e ignorado (o TK so usa ASCII)
 jsr optis
 jsr next
 jmp fdc1
fdc4b: ldx #fdokn-1
fdc4a: cmp fdok,x
 beq fdc1
 dex
 bpl fdc4a
 jmp dcerr
fdok: .byte K_LABEL,K_RECORD,K_RECORDS,K_IS,K_ARE,K_VALUE,K_OF,K_BLOCK,K_CONTAINS,K_CHARACTERS,K_TO,K_DATA
 ; V2.0: RECORDING MODE, RECORD VARYING IN SIZE FROM .. TO .. DEPENDING ON, LINAGE (aceitos e ignorados)
 .byte K_MODE,K_VARYING,K_IN,K_SIZE,K_FROM,K_DEPENDING,K_ON,K_LINAGE,K_LINES,K_AT,K_TOP,K_BOTTOM,K_FOOTING,K_WITH
fdoke:
fdokn = fdoke-fdok
; fim das clausulas: disco exige FILE-ID e LABEL RECORD STANDARD
fdc9: lda SDFL
 bne fdc9b
 jsr fcbp
 ldy #0
 lda (W2),y
 bmi fdc9b
 lda FDID
 bne fdc9a
 ldy #22
 lda (W2),y
 bne fdc9a
 ; V2.3: sem VALUE OF FILE-ID nem ASSIGN 'nome': o arquivo no disco tem o nome do FD (ate 15 letras)
 lda FDSP
 sta W
 lda FDSP+1
 sta W+1
 ldy #12
 lda (W),y
 cmp #16
 bcc fdcn1
 lda #15
fdcn1: sta EVLEN
 ldx #0
fdcn2: cpx EVLEN
 beq fdcn3
 iny
 lda (W),y
 sta EVBUF,x
 inx
 bne fdcn2
fdcn3: jsr fidst
fdc9a:
 ; V2.0: LABEL RECORDS OMITTED num arquivo de disco e aceito (COBOL-85 trata como STANDARD)
fdc9b: lda OP
 sta FDBL
 lda OP+1
 sta FDBH
 lda #0
 sta FDML
 sta FDMH
 lda #1
 sta INFD
 rts
; novo registro 01 no FD: todos comecam no mesmo endereco
fdrec: lda INFD
 beq fr9
 lda ELVL
 cmp #1
 bne fr9
fdmax: lda OP
 sec
 sbc FDBL
 tax
 lda OP+1
 sbc FDBH
 cmp FDMH
 bcc fr1
 bne fr0
 cpx FDML
 bcc fr1
fr0: stx FDML
 sta FDMH
fr1: lda FDBL
 sta OP
 lda FDBH
 sta OP+1
fr9: rts
; fim do FD: o registro tem o maior tamanho
fdend: lda INFD
 beq fe9
 jsr closeall
 jsr fdmax
 lda FDML
 ora FDMH
 bne fe1
 lda #<mfnfd
 ldx #>mfnfd
 jmp cerr
fe1: lda OP
 clc
 adc FDML
 sta OP
 lda OP+1
 adc FDMH
 sta OP+1
 jsr fcbp
 ldy #2
 lda FDBL
 sta (W2),y
 iny
 lda FDBH
 sta (W2),y
 iny
 lda FDML
 sta (W2),y
 iny
 lda FDMH
 sta (W2),y
 lda #0
 sta INFD
fe9: rts
; item COMP/COMP-3 num registro: arquivo binario (registros de tamanho fixo)
fdbin: lda INFD
 beq fb9
 lda EUSG
 beq fb9
 jsr fcbp
 ldy #0
 lda (W2),y
 ora #$40
 sta (W2),y
fb9: rts
; ---- fim da DATA DIVISION: resolve os nomes pendentes e confere os FD
fres: lda PNDL
 ora PNDH
 bne fr10
 rts
fr10: lda #<PNDB
 sta KP
 lda #>PNDB
 sta KP+1
fr11: lda KP
 cmp PNDL
 lda KP+1
 sbc PNDH
 bcc fr12
 jmp frfd
fr12: ldy #0
 lda (KP),y
 sta FCBL
 iny
 lda (KP),y
 sta FCBH
 iny
 lda (KP),y
 sta X4
 iny
 lda (KP),y
 sta TL
 ldx #0
fr13: cpx TL
 beq fr14
 iny
 lda (KP),y
 sta TB,x
 inx
 jmp fr13
fr14: iny
 lda #0
 sta FQF
 lda X4
 bpl fr14c
 and #$7F
 sta X4
 inc FQF
 lda (KP),y
 sta FQN
 ldx #0
fr14b: cpx FQN
 beq fr14d
 iny
 lda (KP),y
 sta FQN+1,x
 inx
 bne fr14b
fr14d: iny
fr14c: tya
 clc
 adc KP
 sta KP
 bcc fr15
 inc KP+1
fr15: lda FQF
 beq fr15a
 jsr qfind
 jmp fr15b
fr15a: jsr symfind
fr15b: bcc fr16
 lda #<mndef
 ldx #>mndef
 jmp cerrn
fr16: jsr fcbp
 lda X4
 cmp #1
 bne fr17
 ldy #4
 lda (SP_),y
 ldy #10
 sta (W2),y
 ldy #5
 lda (SP_),y
 ldy #11
 sta (W2),y
 jmp fr11
fr17: jsr mkdd
 ldx #12
 lda X4
 cmp #5
 bcs fral
 cmp #4
 bne fr18
 ldx #20
fr18: ldy #0
 lda (W2),y
 and #$20
 sta X0
 txa
 tay
 ldx #0
fr19: lda TDD,x
 sta (W2),y
 iny
 inx
 cpx #8
 beq fr19x
 ; V2.5: com chave alternativa, FCB+18,19 guarda a extensao (o RECORD KEY copia so 6 bytes)
 cpy #18
 bne fr19
 lda X0
 beq fr19
fr19x:
 lda X4
 cmp #3
 bne fr11j
 ; RECORD KEY dentro do registro (o SD guarda a chave fora do registro)
 jsr issd
 beq fr11j
 ldy #2
 lda TDD
 cmp (W2),y
 iny
 lda TDD+1
 sbc (W2),y
 bcc frkx
 lda TDD
 clc
 adc TDD+2
 sta X0
 lda TDD+1
 adc TDD+3
 sta X1
 ldy #2
 lda (W2),y
 ldy #4
 clc
 adc (W2),y
 sta X2
 ldy #3
 lda (W2),y
 ldy #5
 adc (W2),y
 sta X3
 lda X2
 cmp X0
 lda X3
 sbc X1
 bcc frkx
fr11j: jmp fr11
; V2.5: chave alternativa 1/2 (tipo 5/6): tamanho e endereco na extensao
fral: ldy #18
 lda (W2),y
 sta W
 iny
 lda (W2),y
 sta W+1
 ldy #3
 lda X4
 lsr a
 bcs fra1
 ldy #13
fra1:
 lda TDD+2
 sta (W),y
 iny
 lda TDD
 sta (W),y
 iny
 lda TDD+1
 sta (W),y
 jmp fr11
frkx: lda #<mfkfr
 ldx #>mfkfr
 jmp cerrn
; todo arquivo em disco precisa de FD (registro com tamanho)
frfd: lda #<SYMT
 sta SP_
 lda #>SYMT
 sta SP_+1
ff1: ldy #0
 lda (SP_),y
 beq ff9
 iny
 lda (SP_),y
 cmp #$FC
 bne ff2
 ldy #4
 lda (SP_),y
 sta W2
 iny
 lda (SP_),y
 sta W2+1
 ldy #4
 lda (W2),y
 iny
 ora (W2),y
 bne ff2
 lda #<mfnfd
 ldx #>mfnfd
 jmp cerrn
ff2: ldy #0
 lda (SP_),y
 clc
 adc SP_
 sta SP_
 bcc ff1
 inc SP_+1
 jmp ff1
ff9: rts
; ================= V1.4: COPY nome. (arquivo nome, nome.CPY ou nome.CBL no disco)
; entra com X = posicao em LB depois de "COPY "
cpopen: lda LB,x
 cmp #$20
 bne cpo1
 inx
 bne cpopen
cpo1: cmp #$22
 beq cpo1q
 cmp #$27
 bne cpo2
cpo1q: inx
cpo2: ldy #0
 sty CPDOT
cpo3: lda LB,x
 beq cpo4
 cmp #$20
 beq cpo4
 cmp #$22
 beq cpo4
 cmp #$27
 beq cpo4
 cmp #$2E
 bne cpo3a
 ; ponto: fim do comando se vier depois espaco ou fim da linha
 lda LB+1,x
 beq cpo4
 cmp #$20
 beq cpo4
 lda #$2E
 sta CPDOT
cpo3a: cpy #16
 bcs cpbad
 ora #$80
 sta S_FNAME,y
 iny
 inx
 bne cpo3
cpo4: cpy #0
 beq cpbad
 sty CPNL
 lda #0
 sta CPTRY
cpo5: ldy CPNL
 lda #$A0
cpo5a: cpy #20
 bcs cpo6
 sta S_FNAME,y
 iny
 bne cpo5a
cpo6: jsr T_ffind
 bcc cpok
 ; nao achou: tenta .CPY e .CBL se o nome nao tem ponto
 lda CPDOT
 bne cpnf
 ldx CPTRY
 cpx #8
 bcs cpnf
 ldy CPNL
cpo7: lda mcpext,x
 sta S_FNAME,y
 iny
 inx
 txa
 and #3
 bne cpo7
 stx CPTRY
 lda #$A0
cpo7a: cpy #20
 bcs cpo6
 sta S_FNAME,y
 iny
 bne cpo7a
cpnf: lda #<mcpna
 ldx #>mcpna
 jmp cerrn
cpbad: lda #<mcpbd
 ldx #>mcpbd
 jmp cerrn
; achou: guarda o estado do fonte e passa a ler o arquivo do COPY
cpok: lda MYSL
 sta CPSV
 lda MYSH
 sta CPSV+1
 lda RLENL
 sta CPSV+2
 lda RLENH
 sta CPSV+3
 lda SPOS
 sta CPSV+4
 lda LINENO
 sta CPSV+5
 lda LINENO+1
 sta CPSV+6
 ldy #22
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
 sta LINENO
 sta LINENO+1
 lda #$FF
 sta CURTRK
 lda #1
 sta CPYLV
 jmp nline
; fim do arquivo do COPY: volta ao fonte no ponto em que estava
cprst: lda #0
 sta CPYLV
 lda CPSV+2
 sta RLENL
 lda CPSV+3
 sta RLENH
 ; a linha que fecha o COPY soma 1: volta um
 lda CPSV+5
 sec
 sbc #1
 sta LINENO
 lda CPSV+6
 sbc #0
 sta LINENO+1
 lda CPSV
 sta MYSL
 lda CPSV+1
 sta MYSH
 lda #$FF
 sta CURTRK
 lda CPSV+4
 sta SPOS
 beq cpr9
 ; o setor em uso ja foi lido: le o mesmo de novo (tira o aviso de avancar)
 lda MYSH
 and #$7F
 sta MYSH
 jsr rdsec
 lda CPSV+4
 sta SPOS
cpr9: rts
mcpext: .byte $AE,$C3,$D0,$D9,$AE,$C3,$C2,$CC
mcpna: .asc "COPY: ARQUIVO NAO ACHADO"
 .byte 0
mcpbd: .asc "COPY INVALIDO"
 .byte 0
CPDOT: .byte 0
CPNL: .byte 0
CPTRY: .byte 0
CPSV: .byte 0,0,0,0,0,0,0
