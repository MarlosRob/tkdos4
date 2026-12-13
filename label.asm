; LABEL.COM - mostra ou grava o nome do disco (ate 11 letras). LABEL [A:|B:] [NOME]
LBUF = $0200
ARG = $0364
LAB = $7410
DD = $03D0
CUR = $03D1
.org $9000
 lda S_DRV
 sta CUR
 sta DD
 ldx ARG
lb1: lda LBUF,x
 cmp #$A0
 bne lb2
 inx
 jmp lb1
lb2: lda LBUF+1,x
 cmp #$BA
 bne lb4
 lda LBUF,x
 sec
 sbc #$C1
 cmp #2
 bcc lb2b
 jmp lbu
lb2b: sta DD
 inx
 inx
lb3: lda LBUF,x
 cmp #$A0
 bne lb4
 inx
 jmp lb3
lb4: txa
 pha
 lda DD
 cmp CUR
 beq lb5
 jsr S_chdrv
 beq lb5
 pla
 lda CUR
 jsr S_chdrv
 lda #<mdv
 ldx #>mdv
 jmp pm
lb5: pla
 tax
 lda LBUF,x
 cmp #$8D
 beq show
 ldy #0
 lda #0
lb6: sta LAB,y
 iny
 cpy #16
 bne lb6
 ldy #0
lb7: lda LBUF,x
 cmp #$8D
 beq lb8
 cpy #11
 bcs lb8
 sta LAB,y
 iny
 inx
 jmp lb7
lb8: lda #$74
 jsr S_flushpg
 bne lbe
 jsr prn
 jmp lbx
lbe: lda #<mer
 ldx #>mer
 jsr pm
 jmp lbx
show: jsr prn
lbx: lda DD
 cmp CUR
 beq lbd
 lda CUR
 jsr S_chdrv
lbd: rts
lbu: lda #<mus
 ldx #>mus
 jmp pm
prn: lda #<mv
 ldx #>mv
 jsr pm
 lda LAB
 beq prn1
 lda #<LAB
 ldx #>LAB
 jsr pm
prn1: lda #$8D
 jmp S_COUT
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
mv: .asc "VOLUME "
 .byte 0
mdv: .asc "DISCO ILEGIVEL NESTE DRIVE"
 .byte $8D,0
mer: .asc "ERRO AO GRAVAR O NOME"
 .byte $8D,0
mus: .asc "USO: LABEL [A:|B:] [NOME]"
 .byte $8D,0
