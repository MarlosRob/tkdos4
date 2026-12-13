; ---- curinga: * e ? (compartilhado por XCOPY e WILD). PAT = padrao de 20 bytes (alto bit, preenchido com $A0)
; wnorm: padrao com curinga e sem '.' ganha ".*" (como "*" = "*.*")
wnorm: ldx #0
wn1: lda PAT,x
 cmp #$AE
 beq wnx
 inx
 cpx #20
 bcc wn1
wn2: ldx #0
wn3: lda PAT,x
 cmp #$AA
 beq wn4
 cmp #$BF
 beq wn4
 inx
 cpx #20
 bcc wn3
wnx: rts
wn4: ldx #0
wn5: lda PAT,x
 cmp #$A0
 beq wn6
 inx
 cpx #19
 bcc wn5
 rts
wn6: lda #$AE
 sta PAT,x
 lda #$AA
 sta PAT+1,x
 rts
; wany: C=1 se o padrao tem * ou ?
wany: ldx #0
wa1: lda PAT,x
 cmp #$AA
 beq wa2
 cmp #$BF
 beq wa2
 inx
 cpx #20
 bcc wa1
 clc
 rts
wa2: sec
 rts
; wmatch: nome em (S_CMPL),y contra PAT. C=1 casa
wmatch: ldx #0
 ldy #0
 jsr wpart
 bcs wm1
 rts
wm1: cpx #20
 bcs wm3
 lda PAT,x
 cmp #$AE
 beq wm2
 inx
 jmp wm1
wm2: inx
wm3: cpy #20
 bcs wm5
 lda (S_CMPL),y
 cmp #$AE
 beq wm4
 iny
 jmp wm3
wm4: iny
wm5: jmp wpart
wpart: cpx #20
 bcs wpe
 lda PAT,x
 cmp #$AA
 beq wyes
 cmp #$A0
 beq wpe
 cmp #$AE
 beq wpe
 sta WC
 cpy #20
 bcs wno
 lda (S_CMPL),y
 cmp #$A0
 beq wno
 cmp #$AE
 beq wno
 lda WC
 cmp #$BF
 beq wadv
 lda (S_CMPL),y
 cmp WC
 bne wno
wadv: inx
 iny
 jmp wpart
wpe: cpy #20
 bcs wyes
 lda (S_CMPL),y
 cmp #$A0
 beq wyes
 cmp #$AE
 beq wyes
wno: clc
 rts
wyes: sec
 rts
; wall: C=1 se o padrao e "*.*"
wall: lda PAT
 cmp #$AA
 bne wal1
 lda PAT+1
 cmp #$AE
 bne wal1
 lda PAT+2
 cmp #$AA
 bne wal1
 lda PAT+3
 cmp #$A0
 bne wal1
 sec
 rts
wal1: clc
 rts
; ler nome: X = indice em LBUF. Sai: C=1 sem nome (fim); A=drive, Y=tamanho, FNAME preenchido
pn: lda LBUF,x
 cmp #$A0
 bne pn2
 inx
 jmp pn
pn2: cmp #$8D
 bne pn3
 sec
 rts
pn3: lda CUR
 sta TMPD
 lda LBUF+1,x
 cmp #$BA
 bne pn4
 lda LBUF,x
 sec
 sbc #$C1
 cmp #2
 bcc pn3b
 sec
 rts
pn3b: sta TMPD
 inx
 inx
pn4: ldy #0
pn5: lda LBUF,x
 cmp #$A0
 beq pn6
 cmp #$8D
 beq pn6
 cpy #20
 bcs pn7
 sta S_FNAME,y
 iny
pn7: inx
 jmp pn5
pn6: sty NL
 lda #$A0
pn8: cpy #20
 bcs pn9
 sta S_FNAME,y
 iny
 jmp pn8
pn9: ldy NL
 stx PNX
 lda TMPD
 clc
 rts
; ---- pastas. psplit: S_FNAME = PASTA\NOME -> pasta em (S_D2L) (byte0: 1 = sem pasta, 0 = raiz), NOME em S_FNAME
psplit: jsr pnrm
 jmp psn
; pnrm: "/PASTA/NOME" vira "PASTA/NOME"; "/NOME" fica (raiz)
pnrm: lda S_FNAME
 cmp #$AF
 bne pnx
; barra no inicio = raiz; se ha outra barra depois, tira a primeira e separa PASTA/NOME (pastas so tem um nivel)
 ldx #1
pq1: lda S_FNAME,x
 cmp #$AF
 beq pq2
 inx
 cpx #20
 bne pq1
 beq pnx
pq2: ldx #0
pq3: lda S_FNAME+1,x
 sta S_FNAME,x
 inx
 cpx #19
 bne pq3
 lda #$A0
 sta S_FNAME+19
pnx: rts
; npath: como S_fpath, aceitando "/PASTA/NOME"
npath: jsr pnrm
 jmp S_fpath
psn: ldx #0
ps1: lda S_FNAME,x
 cmp #$AF
 beq ps2
 inx
 cpx #20
 bne ps1
 lda #1
 ldy #0
 sta (S_D2L),y
 rts
ps2: stx PSX
 ldy #0
ps3: cpy PSX
 bcs ps4
 lda S_FNAME,y
 sta (S_D2L),y
 iny
 bne ps3
ps4: lda #$A0
ps5: cpy #20
 bcs ps6
 sta (S_D2L),y
 iny
 jmp ps5
ps6: lda PSX
 bne ps7
 tay
 sta (S_D2L),y
ps7: ldx PSX
 inx
 ldy #0
ps8: cpx #20
 bcs ps9
 lda S_FNAME,x
 sta S_FNAME,y
 iny
 inx
 jmp ps8
ps9: lda #$A0
psa: cpy #20
 bcs psb
 sta S_FNAME,y
 iny
 jmp psa
psb: rts
; entf: entra na pasta guardada em (S_D2L); X = drive do nome. A=0 ok
entf: ldy #0
 lda (S_D2L),y
 beq ef9
 cmp #1
 bne efd
 cpx CUR
 bne ef9
 lda S_DESL
 ora S_DESH
 beq ef9
 ldy #19
efc: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl efc
 bmi ef2
; pasta ".." e a raiz (as pastas so tem um nivel)
efd: cmp #$AE
 bne ef1
 iny
 lda (S_D2L),y
 dey
 cmp #$AE
 beq ef9
ef1: lda (S_D2L),y
 sta S_FNAME,y
 iny
 cpy #20
 bne ef1
ef2: lda #1
 jmp S_fchdir
ef9: lda #0
 rts
