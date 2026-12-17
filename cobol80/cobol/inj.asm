; ================= V2.0: texto gerado pelo compilador, lido pelo lexico antes do resto do fonte
; (getc le de MACP a MACE). O texto fica nas 8 paginas abaixo da biblioteca (LIBPG-8..LIBPG-1),
; livres enquanto o programa nao chega perto do tamanho maximo.
MBUFP = LIBPG-8
; comeca um texto novo
minit: lda OP+1
 cmp #MBUFP-1
 bcc mi1
 lda #<mgrd
 ldx #>mgrd
 jmp cerrn
mi1: lda #0
 sta MW
 lda #MBUFP
 sta MW+1
 sta ELIM
 lda #0
 sta MCOL
; fim de linha + 7 espacos (formato fixo ou livre)
mnl: lda #$0D
 jsr mpc
 lda #0
 sta MCOL
 ldx #7
mnl1: lda #$20
 jsr mpc
 dex
 bne mnl1
 rts
; um caractere; espaco depois da coluna 60 vira fim de linha
mxput: cmp #$20
 bne mpc
 ldy MCOL
 cpy #40
 bcc mpc
 jmp mnl
mpc: .byte $8D
MW: .word $0000
 inc MCOL
 inc MW
 bne mpc1
 inc MW+1
 pha
 lda MW+1
 cmp #LIBPG
 bcc mpc0
 lda #<mgrd
 ldx #>mgrd
 jmp cerrn
mpc0: pla
mpc1: rts
; texto A/X terminado em 0
mstr: sta MS+1
 stx MS+2
 ldy #0
ms1: sty MSY
MS: lda $FFFF,y
 beq ms9
 and #$7F
 cmp #$7C
 bne ms3
 jsr mnl
 jmp ms4
ms3: cmp #$23
 bne ms2
 lda MDIG
ms2: jsr mxput
ms4:
 ldy MSY
 iny
 bne ms1
ms9: rts
; nome do simbolo SP_ (+12 tamanho, +13 letras), com espaco antes
mnam: lda #$20
 jsr mxput
 ldy #12
 lda (SP_),y
 sta MSN
 beq mnf
 cmp #$40
 bcs mnf
 ldy #13
mn1: lda (SP_),y
 jsr mpc
 iny
 dec MSN
 bne mn1
 rts
; registro sem nome (FILLER): o texto gerado precisaria dele
mnf: lda #<mndef
 ldx #>mndef
 jmp cerrn
; numero A (0-255) em decimal
mxnum: ldx #0
 ldy #$2F
 sec
mnu1: iny
 sbc #100
 bcs mnu1
 adc #100
 cpy #$30
 beq mnu2
 pha
 tya
 jsr mpc
 pla
 ldx #1
mnu2: ldy #$2F
 sec
mnu3: iny
 sbc #10
 bcs mnu3
 adc #10
 cpx #0
 bne mnu4
 cpy #$30
 beq mnu5
mnu4: pha
 tya
 jsr mpc
 pla
mnu5: ora #$30
 jmp mpc
; fecha o texto: junta o resto da linha atual (com a palavra ja lida, se houve unget) e liga a leitura
mgo: jsr mnl
 lda UNG
 beq mg2
 lda TT
 cmp #T_PER
 beq mg1
 ldx TPOS
 bpl mg3
mg1: lda #$2E
 jsr mpc
 jmp mg2a
mg2: lda PPER
 beq mg2a
 lda #$2E
 jsr mpc
mg2a: ldx LPOS
mg3:
mg4: cpx LLEN
 bcs mg5
 lda LB,x
 jsr mpc
 inx
 bne mg4
mg5: lda #$0D
 jsr mpc
 lda #0
 sta MACP
 lda #MBUFP
 sta MACP+1
 lda MW
 sta MACE
 lda MW+1
 sta MACE+1
 lda LINENO
 sta MACL
 lda LINENO+1
 sta MACL+1
 lda #0
 sta UNG
 sta PPER
 lda LLEN
 sta LPOS
 lda #1
 sta MACF
 rts
MCOL: .byte 0
MSY: .byte 0
MSN: .byte 0
MDIG: .byte 0
