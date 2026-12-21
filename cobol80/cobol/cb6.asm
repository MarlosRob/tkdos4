; ================= Parte 6 (marco 4): OPEN CLOSE READ WRITE REWRITE DELETE START
; gera JSR r_fio / .byte op / .word FCB / .byte flags / extras ; depois, se ha AT END/INVALID KEY:
;   LDA FEX / BNE +3 / JMP fim / comandos / fim:
FEX = $1001
FFLI = 3
FOPM: .byte 0
FPHR: .byte 0
mfnom: .asc "NOME DE ARQUIVO ESPERADO"
 .byte 0
mfreg: .asc "REGISTRO DE ARQUIVO ESPERADO"
 .byte 0
; op A + FCB do arquivo no simbolo seguinte + flags 0
fhead: pha
 jsr tpres
 pla
 jsr tpb
 jsr next
 lda TT
 cmp #T_ID
 bne fhe
 jsr symfind
 bcs fhe
 ldy #1
 lda (SP_),y
 cmp #$FC
 bne fhe
fhfcb: ldy #4
 lda (SP_),y
 jsr tpb
 ldy #5
 lda (SP_),y
 jsr tpb
 lda #0
 jmp tpb
fhe: lda #<mfnom
 ldx #>mfnom
 jmp cerr
; registro: operando 0; acha o arquivo cujo registro tem o mesmo endereco
frhead: pha
 jsr next
 lda TT
 cmp #T_ID
 bne fre
 jsr operand
 bcs fre
 ldy #4
 lda (SP_),y
 sta X2
 iny
 lda (SP_),y
 sta X3
 lda #<SYMT
 sta SP_
 lda #>SYMT
 sta SP_+1
qfr1: ldy #0
 lda (SP_),y
 beq fre
 iny
 lda (SP_),y
 cmp #$FC
 bne qfr2
 ldy #4
 lda (SP_),y
 sta W
 iny
 lda (SP_),y
 sta W+1
 ldy #2
 lda (W),y
 cmp X2
 bne qfr2
 iny
 lda (W),y
 cmp X3
 beq qfr3
qfr2: ldy #0
 lda (SP_),y
 clc
 adc SP_
 sta SP_
 bcc qfr1
 inc SP_+1
 jmp qfr1
qfr3: jsr tpres
 pla
 jsr tpb
 jsr fhfcb
 lda #0
 jmp tpx
fre: lda #<mfreg
 ldx #>mfreg
 jmp cerr
; liga bits A nas flags
fflag: ora TPV+FFLI
 sta TPV+FFLI
 rts
; AT END / END / INVALID [KEY] (FPHR=1) ou NOT AT END / NOT INVALID KEY (FPHR=2): marca a frase (bit 1)
fphrase: lda #0
 sta FPHR
 lda #1
 sta FPN
 jsr next
 lda #K_NOT
 jsr iskw
 bne qfp1
 lda #2
 sta FPN
 jsr next
 jsr fphk
 beq qfp3
 jmp slerr
qfp1: jsr fphk
 bne qfp9
qfp3: lda FPN
 sta FPHR
 lda #2
 jmp fflag
qfp9: jmp unget
; fphk: simbolo atual; Z=1 se era AT END / END / INVALID [KEY] (consumido)
fphk: lda #K_AT
 jsr iskw
 bne qfk2
 lda #K_END
 jmp expkw
qfk2: lda #K_END
 jsr iskw
 beq qfk4
 lda #K_INVALID
 jsr iskw
 bne qfk5
 jsr next
 lda #K_KEY
 jsr iskw
 beq qfk4
 jsr unget
qfk4: lda #0
qfk5: rts
; chamada e frase: LDA FEX / BNE (BEQ se NOT) +3 / JMP L1 / comandos / [JMP L2 / L1: comandos NOT] / L1|L2:
femit: lda #8
 jsr usem
 lda #<R_r_fio
 ldx #>R_r_fio
 jsr tpemit
 lda FPHR
 bne qfe1
 lda #K_END_READ
 jmp fend
qfe1: lda #$AD
 jsr emit
 lda #<FEX
 ldx #>FEX
 jsr emitw
 lda #$D0
 ldx FPHR
 cpx #2
 bne qfe2
 lda #$F0
qfe2: jsr emit
 lda #3
 jsr emit
 lda #0
 tax
 jsr ejch
 pha
 txa
 pha
 jsr stlist
 lda FPHR
 cmp #2
 beq qfe4
 jsr next
 lda #K_NOT
 jsr iskw
 bne qfe3
 jsr next
 jsr fphk
 beq qfe5
 jmp slerr
qfe3: jsr unget
qfe4: lda #K_END_READ
 jsr fend
 pla
 tax
 pla
 jmp patch
qfe5: pla
 sta FT2
 pla
 sta FT1
 lda #0
 tax
 jsr ejch
 pha
 txa
 pha
 lda FT1
 ldx FT2
 jsr patch
 jsr stlist
 jmp qfe4
; fim opcional: END-READ (A) ou END-WRITE/REWRITE/DELETE/START
fend: jsr next
 lda #K_END_READ
 jsr iskw
 beq qfd9
 lda #K_END_WRITE
 jsr iskw
 beq qfd9
 ; V2.0: END-RETURN (o RETURN vira READ)
 lda TT
 cmp #T_ENDX
 bne qfd8
 lda TK
 cmp #K_RETURN
 beq qfd9
qfd8: jmp unget
qfd9: rts
FPN: .byte 0
FT1: .byte 0
FT2: .byte 0
; pula palavras opcionais da lista em A/X (terminada em 0)
fskip: sta W
 stx W+1
qfk0: jsr next
 lda TT
 cmp #T_KW
 bne qfk9
 ldy #0
qfk1: lda (W),y
 beq qfk9
 cmp TK
 beq qfk0
 iny
 bne qfk1
qfk9: jmp unget
; ---- OPEN modo arquivo... [modo arquivo...]
sopen: jsr next
 ldx #4
qso1: lda TK
 cmp fmodk-1,x
 beq qso2
 dex
 bne qso1
 jmp slerr
qso2: stx FOPM
 jsr next
 lda TT
 cmp #T_ID
 beq qso3
 jmp slerr
qso3: jsr unget
qso4: jsr next
 lda TT
 cmp #T_ID
 bne qso5
 jsr unget
 lda #0
 jsr fhead
 lda FOPM
 jsr tpb
 lda #0
 sta FPHR
 jsr femit
 lda #<fwnr
 ldx #>fwnr
 jsr fskip
 jmp qso4
qso5: cmp #T_KW
 bne qso6
 ldx #4
qso5a: lda TK
 cmp fmodk-1,x
 beq qso2
 dex
 bne qso5a
qso6: jmp unget
fmodk: .byte K_INPUT,K_OUTPUT,K_I_O,K_EXTEND
fwnr: .byte K_WITH,K_NO,K_LOCK,0
; ---- CLOSE arquivo... [WITH LOCK|NO REWIND]
sclose: jsr next
 lda TT
 cmp #T_ID
 bne qsc9
 jsr unget
 lda #1
 jsr fhead
 lda #0
 sta FPHR
 jsr femit
 lda #<fwnr
 ldx #>fwnr
 jsr fskip
 jmp sclose
qsc9: jmp unget
; ---- READ arquivo [NEXT] [RECORD] [INTO campo] [KEY IS nome] [AT END | INVALID KEY ...]
sread: lda #2
 jsr fhead
 jsr next
 lda #K_NEXT
 jsr iskw
 bne qsr1
 lda #1
 jsr fflag
 jsr next
qsr1: lda #K_RECORD
 jsr iskw
 beq qsr2
 jsr unget
qsr2: jsr next
 lda #K_INTO
 jsr iskw
 bne qsr3
 jsr topnd
 jmp qsr4
qsr3: jsr unget
 jsr tpz
qsr4: jsr next
 lda #K_KEY
 jsr iskw
 bne qsr5
 jsr optis
 jsr next
 ; V2.5: READ ... KEY IS chave alternativa: numero da chave nos bits 4-5 das flags
 jsr akey
 jsr fflag
 jmp qsr6
qsr5: jsr unget
qsr6: jsr fphrase
 jmp femit
; ---- WRITE registro [FROM campo] [BEFORE|AFTER [ADVANCING] n [LINE|LINES] | PAGE] [INVALID KEY ...]
swrite: lda #4
 jsr frhead
 jsr ffrom
 jsr next
 lda #K_BEFORE
 jsr iskw
 bne qsw0
 lda #4
 bne qsw1
qsw0: lda #K_AFTER
 jsr iskw
 bne qsw5
 lda #8
qsw1: jsr fflag
 jsr next
 lda #K_ADVANCING
 jsr iskw
 beq qsw2
 jsr unget
qsw2: jsr next
 lda #K_PAGE
 jsr iskw
 bne qsw3
 lda #16
 jsr fflag
 jsr tpz
 jmp qsw6
qsw3: jsr operand
 bcc qsw3a
 jmp opinv
qsw3a: jsr tpo
 lda #<flnl
 ldx #>flnl
 jsr fskip
 jmp qsw6
qsw5: jsr unget
 jsr tpz
qsw6: jsr fphrase
 jmp femit
flnl: .byte K_LINE,K_LINES,0
; [FROM campo]
ffrom: jsr next
 lda #K_FROM
 jsr iskw
 bne qff1
 jmp topnd
qff1: jsr unget
 jmp tpz
; ---- REWRITE registro [FROM campo] [INVALID KEY ...]
srewr: lda #5
 jsr frhead
 jsr ffrom
 jsr fphrase
 jmp femit
; ---- DELETE arquivo [RECORD] [INVALID KEY ...]
sdelt: lda #6
 jsr fhead
 jsr next
 lda #K_RECORD
 jsr iskw
 beq qsd1
 jsr unget
qsd1: jsr fphrase
 jmp femit
; ---- START arquivo [KEY IS {= | EQUAL TO | > | GREATER THAN | NOT < | NOT LESS THAN} nome] [INVALID KEY ...]
sstart: lda #7
 jsr fhead
 lda #0
 sta FOPM
 jsr next
 lda #K_KEY
 jsr iskw
 bne qst9
 jsr optis
 jsr next
 lda #K_NOT
 jsr iskw
 bne qst1
 lda #2
 sta FOPM
 jsr next
qst1: lda TT
 cmp #T_GT
 beq qst2
 lda #K_GREATER
 jsr iskw
 bne qst3
qst2: lda #1
 sta FOPM
; V2.3: aceita tambem >= e GREATER THAN OR EQUAL TO (= NOT LESS THAN)
qst3: jsr next
 lda TT
 cmp #T_EQ
 beq qst4
 cmp #T_KW
 bne qstk
 lda TK
 cmp #K_EQUAL
 beq qst4
 ldx #3
qst5: cmp fthan,x
 beq qst3
 dex
 bpl qst5
; V2.5: chave alternativa: numero da chave nos bits 4-5 da condicao
qstk: jsr akey
 ora FOPM
 sta FOPM
; V2.5: chave qualificada (KEY >= nome OF registro): o OF/IN e o nome de cima sao pulados
qst8: jsr next
 lda #K_OF
 jsr iskw
 beq qst8b
 lda #K_IN
 jsr iskw
 bne qst9
qst8b: jsr next
 jmp qst8
qst4: lda FOPM
 cmp #1
 bne qst3
 inc FOPM
 bne qst3
qst9: jsr unget
qst10: lda FOPM
 jsr tpb
 jsr fphrase
 jmp femit
fthan: .byte K_THAN,K_TO,K_OR,K_IS,0
; V2.5: A = $10/$20 se o simbolo atual e a chave alternativa 1/2 do arquivo (FCB em TPV+1,2), senao 0
akey: jsr symfind
 bcs ak0
 lda TPV+1
 sta W
 lda TPV+2
 sta W+1
 ldy #0
 lda (W),y
 and #$23
 cmp #$23
 bne ak0
 ldy #19
 lda (W),y
 tax
 dey
 lda (W),y
 sta W
 stx W+1
 ldx #$10
 ldy #4
ak1: lda (W),y
 iny
 sty X0
 ldy #4
 cmp (SP_),y
 bne ak2
 ldy X0
 lda (W),y
 ldy #5
 cmp (SP_),y
 bne ak2
 txa
 rts
ak2: cpx #$20
 beq ak0
 ldx #$20
 ldy #14
 bne ak1
ak0: lda #0
 rts
