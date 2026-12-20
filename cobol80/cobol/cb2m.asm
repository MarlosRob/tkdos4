; V2.0: mensagens usadas so na fase 1 (sairam da parte A para dar lugar)
mnome: .asc "NOME DO PROGRAMA INVALIDO"
 .byte 0
mfim: .asc "FONTE TERMINOU ANTES DA HORA"
 .byte 0
mdiv: .asc "DIVISAO ESPERADA"
 .byte 0
msec: .asc "SECAO ESPERADA"
 .byte 0
mnivel: .asc "NUMERO DE NIVEL INVALIDO"
 .byte 0
mclau: .asc "CLAUSULA INVALIDA"
 .byte 0
mlit: .asc "LITERAL INVALIDO"
 .byte 0
mniv2: .asc "GRUPOS ANINHADOS DEMAIS"
 .byte 0
mpic77: .asc "FALTA A PICTURE"
 .byte 0
musg: .asc "COMP SO EM ITEM NUMERICO"
 .byte 0
mdig: .asc "MAIS DE 18 DIGITOS"
 .byte 0
mocc: .asc "OCCURS INVALIDO"
 .byte 0
mocc3: .asc "OCCURS: NO MAXIMO 3 NIVEIS"
 .byte 0
mred: .asc "REDEFINES INVALIDO"
 .byte 0
; V2.0: getpic saiu da parte A (so a fase 1 usa)
; PICTURE: pega o texto cru ate o espaco; ponto/virgula final vira separador
getpic: jsr gpraw
 lda TL
 cmp #2
 bne gp0
 lda TB
 cmp #$49
 bne gp0
 lda TB+1
 cmp #$53
 bne gp0
 jsr gpraw
gp0: rts
gpraw: ldx LPOS
gp1: cpx LLEN
 bcc gp2
 jsr nline
 bcs gperr
 ldx LPOS
 jmp gp1
gp2: lda LB,x
 cmp #$20
 bne gp3
 inx
 jmp gp1
gp3: ldy #0
gp4: cpx LLEN
 bcs gp5
 lda LB,x
 cmp #$20
 beq gp5
 cmp #$61
 bcc gp4a
 and #$DF
gp4a: sta TB,y
 iny
 inx
 cpy #60
 bcc gp4
gp5: stx LPOS
 dey
 lda TB,y
 cmp #$2E
 beq gp6
 cmp #$2C
 beq gp6a
 cmp #$3B
 beq gp6a
 iny
 jmp gp7
gp6: lda #1
 sta PPER
gp6a: 
gp7: sty TL
 lda #T_OTH
 sta TT
 rts
gperr: lda #<mpic
 ldx #>mpic
 jmp cerrn
; ================= V2.0 SORT: SD = arquivo indexado de trabalho; a chave (Z9Kn) fica na WORKING-STORAGE
ssd: .byte 2,$53,$44
SDFL: .byte 0
SDIJ: .byte 0
msdm: .asc "SD DEMAIS (MAXIMO 2)"
 .byte 0
sdreg: ldx SDN
 cpx #2
 bcc sr1
 lda #<msdm
 ldx #>msdm
 jmp cerr
sr1: txa
 asl a
 tax
 lda FCBL
 sta SDT,x
 lda FCBH
 sta SDT+1,x
 inc SDN
 jsr fcbp
 ldy #0
 lda (W2),y
 ora #3
 sta (W2),y
 iny
 lda #2
 sta (W2),y
 lda #$5A
 sta TB
 lda #$39
 sta TB+1
 lda #$4B
 sta TB+2
 lda SDN
 ora #$30
 sta TB+3
 lda #4
 sta TL
 lda #3
 jmp padd
; Z=1 se o FCB FCBL/FCBH e de um SD
issd: ldx SDN
 beq is9
 txa
 asl a
 tax
is1: dex
 dex
 bmi is9
 lda SDT,x
 cmp FCBL
 bne is1
 lda SDT+1,x
 cmp FCBH
 bne is1
 lda #0
 rts
is9: lda #1
 rts
; primeira secao de dados depois dos SD: gera os itens escondidos de cada SD
sdws: lda SDN
 beq swr
 lda SDIJ
 bne swr
 inc SDIJ
 jsr minit
 jsr swrc
sw0: lda #0
 sta MDIG
sw1: inc MDIG
 lda MDIG
 ora #$30
 sta MDIG
 lda #<tsdw
 ldx #>tsdw
 jsr mstr
 lda MDIG
 and #$0F
 sta MDIG
 cmp SDN
 bcc sw1
 jmp mgo
; V2.3: RETURN-CODE (77 S9(4) COMP) gerado no inicio da primeira WORKING-STORAGE/LOCAL-STORAGE
swr: lda RCIJ
 bne sw9
 jsr minit
 jsr swrc
 jmp mgo
swrc: lda RCIJ
 bne sw9
 inc RCIJ
 lda #<trcw
 ldx #>trcw
 jmp mstr
sw9: rts
RCIJ: .byte 0
trcw: .asc "77 RETURN-CODE PIC S9(4) COMP.|"
 .byte 0
; V2.0: SD sem WORKING-STORAGE (o fonte vai da FILE SECTION para a PROCEDURE ou LINKAGE):
; gera "WORKING-STORAGE SECTION." com os itens escondidos antes da palavra atual. C=1 se gerou
sdpr: lda SDN
 beq sp9
 lda SDIJ
 bne sp9
 inc SDIJ
 jsr unget
 jsr minit
 lda #<twsh
 ldx #>twsh
 jsr mstr
 jsr swrc
 jsr sw0
 sec
 rts
sp9: clc
 rts
twsh: .asc "WORKING-STORAGE SECTION.|"
 .byte 0
tsdw: .asc "01 Z9K#.|02 Z9A# PIC X(40).|02 Z9S# PIC 9(4).|01 Z9E# PIC 9.|01 Z9D#.|02 Z9N# PIC 9(9).|"
 .byte 0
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
