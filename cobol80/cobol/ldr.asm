; LDR.ASM - carregador da biblioteca COBRT.LIB (vai no inicio de todo .COM gerado e do COBOL.COM)
; $9000 JMP $9003 -> procura COBRT.LIB como o DOS procura programas, carrega na pagina LIBPG,
; confere a assinatura (versao), copia os vetores dos modulos do programa para a biblioteca e salta.
; Precisa de: LIBPG, LIBSIG (inicio da biblioteca), LIBNP (paginas da biblioteca), LIBVEC (vetores na biblioteca), S_* do DOS.
; V1.3: copia para $6800 os modulos que o compilador montou para rodar la (lmvn paginas a partir de lmvs),
; antes de carregar a biblioteca, que cobre a parte alta do arquivo .COM
ldr: ldy lmvn
 beq lc9
 lda lmvs
 sta lc2+2
 lda #$68
 sta lc3+2
lc1: ldx #0
lc2: lda $FF00,x
lc3: sta $6800,x
 inx
 bne lc2
 inc lc2+2
 inc lc3+2
 dey
 bne lc1
lc9: lda #0
 sta S_PIX
lr1: jsr S_fpent
 bmi lrnf
 bne lr1
 ldy #19
lr2: lda lnm,y
 cpy #10
 bcc lr3
 lda #$A0
lr3: sta S_FNAME,y
 dey
 bpl lr2
 jsr S_ffind
 bcs lr1
 ldy #24
 lda (S_ENTL),y
 cmp #LIBNP+1
 bcs lrver
 lda #LIBPG
 sta S_DPG
 jsr S_fload
 pha
 jsr lrdir
 pla
 bne lrnf2
 ldx #3
lv1: lda LIBSIG,x
 cmp lsig,x
 bne lrver2
 dex
 bpl lv1
 ldx #NV3-1
lv2: lda pvec,x
 sta LIBVEC,x
 dex
 bpl lv2
lgo: jmp $9000
lrnf: jsr lrdir
lrnf2: ldx #0
 beq lrm
lrver: jsr lrdir
lrver2: ldx #lmv-lmf
lrm: lda #$8D
 jsr COUT
lm1: lda lmf,x
 beq lm2
 ora #$80
 jsr COUT
 inx
 bne lm1
lm2: lda #$8D
 jmp COUT
; volta para a pasta atual (igual ao interpretador de comandos)
lrdir: lda S_CWL
 cmp S_DESL
 bne lr4
 lda S_CWH
 cmp S_DESH
 beq lrx
lr4: lda S_DESL
 ora S_DESH
 beq lr5
 ldy #19
lr6: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl lr6
 lda #1
 jsr S_fchdir
 beq lrx
lr5: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
lrx: rts
lmf: .asc "ERRO: FALTA O ARQUIVO COBRT.LIB"
 .byte 0
lmv: .asc "ERRO: COBRT.LIB DE OUTRA VERSAO"
 .byte 0
lmvs: .byte 0
lmvn: .byte 0
lnm: .asc "COBRT.LIB "
