; ================= Parte 2: tabela de nomes, divisoes, DATA DIVISION, PICTURE
; entrada: +0 tamanho +1 nivel +2 tipo +3 escala +4,5 endereco +6,7 tamanho +8,9 descritor +10,11 aux +12 n +13 nome
; nivel $FF = paragrafo, $FE = secao
symfind: jsr hkey
 lda #<SYMT
 sta SP_
 lda #>SYMT
 sta SP_+1
sf1: ldy #0
 lda (SP_),y
 beq sfnf
 ldy #12
 lda (SP_),y
 cmp TL
 beq sfl
 eor #$40
 cmp TL
 bne sfnx
 jmp sfh
sfl: tax
 beq sfnx
 ldx #0
 ldy #13
sf2: lda (SP_),y
 cmp TB,x
 bne sfnx
 iny
 inx
 cpx TL
 bne sf2
 clc
 rts
sfnx: ldy #0
 lda (SP_),y
 clc
 adc SP_
 sta SP_
 bcc sf1
 inc SP_+1
 bne sf1
sfnf: sec
 rts
; acrescenta nome TB/TL (TL=0: sem nome) -> SP_
symadd: lda STENDL
 sta SP_
 lda STENDH
 sta SP_+1
 lda TL
 clc
 adc #13
 sta X0
 clc
 adc SP_
 sta W
 lda SP_+1
 adc #0
 sta W+1
 cmp #>SYMTE
 bcc sa1
 lda #<mtab
 ldx #>mtab
 jmp cerrn
sa1: ldy #12
 lda #0
sa2: dey
 sta (SP_),y
 bne sa2
 lda X0
 sta (SP_),y
 ldy #12
 lda TL
 sta (SP_),y
 ldx #0
sa3: cpx TL
 beq sa4
 iny
 lda TB,x
 sta (SP_),y
 inx
 bne sa3
sa4: lda W
 sta STENDL
 lda W+1
 sta STENDH
 ldy #0
 tya
 sta (W),y
 rts
; ================= utilitarios do analisador
; expkw: exige palavra reservada A
expkw: sta X5
 jsr next
 lda TT
 cmp #T_KW
 bne ek1
 lda TK
 cmp X5
 bne ek1
 rts
ek1: lda #<mesp
 ldx #>mesp
 jmp cerr
expper: jsr next
 lda TT
 cmp #T_PER
 beq ep1
 lda #<mper
 ldx #>mper
 jmp cerr
ep1: rts
; iskw: Z=1 se o simbolo atual e a palavra reservada A
iskw: tax
 lda TT
 cmp #T_KW
 bne ik1
 cpx TK
ik1: rts
; pula opcional IS
optis: jsr next
 lda #K_IS
 jsr iskw
 beq oi1
 jmp unget
oi1: rts
; ================= emissao de codigo
emit: ldy #0
 sta (OP),y
 inc OP
 bne em1
 inc OP+1
 lda OP+1
 cmp ELIM
 bcc em1
 lda #<mgrd
 ldx #>mgrd
 jmp cerrn
em1: rts
emitw: jsr emit
 txa
 jmp emit
litval: lda TT
 cmp #T_STR
 bne lv2
 lda #1
lv1: sta EVTY
 ldx #0
lv1a: cpx TL
 beq lv1b
 lda TB,x
 sta EVBUF,x
 inx
 bne lv1a
lv1b: stx EVLEN
 clc
 rts
lv2: cmp #T_NUM
 beq lvnum
 cmp #T_KW
 bne lvno
 lda TK
 cmp #K_ALL
 bne lv3
 jsr next
 lda TT
 cmp #T_STR
 ; V2.4: ALL SPACES / ALL ZEROS = a figurativa
 bne lv3
 lda #4
 bne lv1
lv3: jsr figdesc
 bcs lvno
 sta EVDL
 stx EVDH
 lda #3
 sta EVTY
 clc
 rts
lvno: sec
 rts
lvnum: jsr mknum
 lda #2
 sta EVTY
 ldx #0
lvn1: cpx NUMN
 beq lvn2
 lda NUMDIG,x
 sta EVBUF,x
 inx
 bne lvn1
lvn2: stx EVLEN
 lda NUMS
 sta EVSCL
 lda NUMNEG
 sta EVNEG
 clc
 rts
; figurativa em TK -> A/X descritor na biblioteca, C=0
figdesc: ldx #12
fd1: lda TK
 cmp figk,x
 beq fd2
 dex
 bpl fd1
 sec
 rts
fd2: lda figl,x
 pha
 lda figh,x
 tax
 pla
 clc
 rts
figk: .byte K_ZERO,K_ZEROS,K_ZEROES,K_SPACE,K_SPACES,K_HIGH_VALUE,K_HIGH_VALUES,K_LOW_VALUE,K_LOW_VALUES,K_QUOTE,K_QUOTES,K_ZERO,K_SPACE
figl: .byte <R_d_zero,<R_d_zero,<R_d_zero,<R_d_space,<R_d_space,<R_d_high,<R_d_high,<R_d_low,<R_d_low,<R_d_quote,<R_d_quote,<R_d_zero,<R_d_space
figh: .byte >R_d_zero,>R_d_zero,>R_d_zero,>R_d_space,>R_d_space,>R_d_high,>R_d_high,>R_d_low,>R_d_low,>R_d_quote,>R_d_quote,>R_d_zero,>R_d_space
; literal numerico TB -> NUMDIG (ASCII, ultimo com $40 se negativo), NUMN, NUMS, NUMNEG
mknum: lda #0
 sta NUMN
 sta NUMS
 sta NUMNEG
 sta X1
 ldx #0
mk1: cpx TL
 beq mk5
 lda TB,x
 cmp #$2D
 bne mk2
 lda #$40
 sta NUMNEG
 bne mk4
mk2: cmp #$2E
 bne mk3
 lda #1
 sta X1
 bne mk4
mk3: cmp #$30
 bcc mk4
 cmp #$3A
 bcs mk4
 ldy NUMN
 cpy #18
 bcs mkerr
 sta NUMDIG,y
 inc NUMN
 lda X1
 beq mk4
 inc NUMS
mk4: inx
 bne mk1
mk5: ldy NUMN
 beq mkerr
 lda NUMNEG
 beq mk6
 dey
 lda NUMDIG,y
 ora #$40
 sta NUMDIG,y
mk6: rts
mkerr: lda #<mnum
 ldx #>mnum
 jmp cerr
; extensao da entrada W2 (item de dados): A = numero de dimensoes, Y = posicao desse byte (Z conforme A)
gext: ldy #0
 lda (W2),y
 tay
 dey
 lda (W2),y
 rts
; inteiro de TB (ate 65535) -> X0/X1
numv16: ldx #0
numv16x: lda #0
 sta X0
 sta X1
n16a: cpx TL
 beq n16z
 lda TB,x
 sec
 sbc #$30
 cmp #10
 bcs n16e
 pha
 lda X0
 sta X2
 lda X1
 sta X3
 asl X0
 rol X1
 asl X0
 rol X1
 lda X0
 clc
 adc X2
 sta X0
 lda X1
 adc X3
 sta X1
 asl X0
 rol X1
 pla
 clc
 adc X0
 sta X0
 bcc n16b
 inc X1
n16b: inx
 jmp n16a
n16z: clc
 rts
n16e: sec
 rts
; V1.7: depois do CALL o proximo fonte: o carregador ja repos a biblioteca; volta a fase 1 e compila
gu2: lda #0
 jsr ovat
 jsr ovph1
 jmp cunit
