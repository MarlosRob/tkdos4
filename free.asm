; FREE.COM - espaco do volume: FREE [A:|B:]  (somente leitura)
LBUF = $0200
ARGV = $0364
COUT = $FDED
LAB = $7410
DIRB = $7600
CUR = $03D2
TGT = $03D3
BT = $03D4
FL = $03D5
FH = $03D6
RL = $03D7
RH = $03D8
ML = $03D9
MH = $03DA
CNT = $03DB
NA = $03DC
NP = $03DD
.org $9000
 lda S_DRV
 sta CUR
 sta TGT
 ldx ARGV
f0: lda LBUF,x
 cmp #$A0
 bne f1
 inx
 bne f0
f1: lda LBUF+1,x
 cmp #$BA
 bne f2
 lda LBUF,x
 sec
 sbc #$C1
 cmp #2
 bcc fk
 jmp fu
fk: sta TGT
f2: lda TGT
 cmp CUR
 beq f3
 jsr S_chdrv
 beq f4
 lda #<mdv
 ldx #>mdv
 jsr pm
 jmp fsair
f3: lda #0
 jsr S_fchdir
f4: ldx #0
 txa
f5: sta FL,x
 inx
 cpx #8
 bne f5
 sta NA
 sta NP
 lda #0
 sta S_TNL
 sta S_TNH
b1: jsr isfr
 bcc b4
 inc FL
 bne b3
 inc FH
b3: inc RL
 bne b3a
 inc RH
b3a: lda RH
 cmp MH
 bcc b5
 bne b6
 lda RL
 cmp ML
 bcc b5
 beq b5
b6: lda RL
 sta ML
 lda RH
 sta MH
 jmp b5
b4: lda #0
 sta RL
 sta RH
b5: jsr tnnx
 bcc b1
 lda #<DIRB
 sta S_CMPL
 lda #>DIRB
 sta S_CMPH
 lda #64
 sta CNT
c1: ldy #0
 lda (S_CMPL),y
 beq c3
 ldy #20
 lda (S_CMPL),y
 cmp #4
 bne c2
 inc NP
 jmp c3
c2: inc NA
c3: lda S_CMPL
 clc
 adc #32
 sta S_CMPL
 bcc c4
 inc S_CMPH
c4: dec CNT
 bne c1
 lda #<m1
 ldx #>m1
 jsr pm
 lda #<LAB
 ldx #>LAB
 jsr pm
 lda #$8D
 jsr COUT
 lda #<m2
 ldx #>m2
 jsr pm
 lda #0
 sta S_V0
 lda #$30
 sta S_V1
 lda #2
 sta S_V2
 jsr S_p24
 lda #<mb
 ldx #>mb
 jsr pm
 lda #<m3
 ldx #>m3
 jsr pm
 sec
 lda #$30
 sbc FL
 sta S_V1
 lda #2
 sbc FH
 sta S_V2
 lda #0
 sta S_V0
 jsr S_p24
 lda #<mb
 ldx #>mb
 jsr pm
 lda #<m4
 ldx #>m4
 jsr pm
 lda #0
 sta S_V0
 lda FL
 sta S_V1
 lda FH
 sta S_V2
 jsr S_p24
 lda #<mb
 ldx #>mb
 jsr pm
; disco novo (tabela de alocacao): um arquivo usa qualquer setor livre, entao o maior bloco seguido nao conta
 lda S_TFMT
 cmp #$D4
 beq b7
 lda #<m5
 ldx #>m5
 jsr pm
 lda #0
 sta S_V0
 lda ML
 sta S_V1
 lda MH
 sta S_V2
 jsr S_p24
 lda #<mb
 ldx #>mb
 jsr pm
b7:
 lda NA
 jsr pnum
 lda #<m6
 ldx #>m6
 jsr pm
 lda NP
 jsr pnum
 lda #<m7
 ldx #>m7
 jsr pm
fsair: lda TGT
 cmp CUR
 beq fx
 lda CUR
 jsr S_chdrv
fx: rts
fu: lda #<mus
 ldx #>mus
 jmp pm
pnum: sta S_V0
 lda #0
 sta S_V1
 sta S_V2
 jmp S_p24
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
m1: .asc "VOLUME "
 .byte 0
m2: .asc "TOTAL        "
 .byte 0
m3: .asc "USADO        "
 .byte 0
m4: .asc "LIVRE        "
 .byte 0
m5: .asc "MAIOR BLOCO  "
 .byte 0
mb: .asc " BYTES"
 .byte $8D,0
m6: .asc " ARQUIVO(S), "
 .byte 0
m7: .asc " PASTA(S) NA RAIZ"
 .byte $8D,0
mdv: .asc "DISCO ILEGIVEL NESTE DRIVE"
 .byte $8D,0
mus: .asc "USO: FREE [A:|B:]"
 .byte $8D,0
