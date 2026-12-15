; ---- modulo DAT: ACCEPT FROM DATE/DAY/TIME
; ---- ACCEPT campo FROM DATE/DAY/TIME: JSR r_date / .word campo / .byte 0 DATE (AAMMDD), 1 DAY (AADDD), 2 TIME (HHMMSSCC), 3 DATE YYYYMMDD, 4 DAY YYYYDDD
; relogio do TK-DOS 4 em $8006: +0 seg, +1 min, +2 hora, +3 dia, +4 mes, +5 ano-1980
r_date: jsr getp
 jsr nxw
 sta D2
 stx D2+1
 jsr nxb
 sta IX3
 ldx #0
 ; V1.6: 5 = DAY-OF-WEEK (1 segunda ... 7 domingo)
 cmp #5
 bne dwn
 sta DWF
 jmp xdt1
dwn:
 ; V1.4: 3 = DATE YYYYMMDD, 4 = DAY YYYYDDD: seculo antes do ano
 cmp #3
 bcc dtn
 lda CLKB+5
 cmp #20
 lda #19
 bcc dty
 lda #20
dty: jsr xdd2
 lda IX3
 sec
 sbc #3
 sta IX3
dtn: lda IX3
 cmp #2
 beq dt3
 lda CLKB+5
 clc
 adc #80
 cmp #100
 bcc dt0
 sbc #100
dt0: jsr xdd2
 lda IX3
 bne xdt1
 lda CLKB+4
 jsr xdd2
 lda CLKB+3
 jsr xdd2
 jmp dt9
xdt1: lda CLKB+3
 sta IW
 lda #0
 sta IW+1
 ldy CLKB+4
dt1a: dey
 beq dt2
 lda dtdm-1,y
 clc
 adc IW
 sta IW
 bcc dt1b
 inc IW+1
dt1b: cpy #2
 bne dt1a
 lda CLKB+5
 and #3
 bne dt1a
 inc IW
 bne dt1a
 inc IW+1
 jmp dt1a
dt2: lda DWF
 bne dwk
 jsr xdd3
 jmp dt9
; 1/1/1980 foi terca: dia = ((dia do ano + ano + (ano+3)/4) mod 7) + 1, ano contado de 1980
dwk: lda #0
 sta DWF
 lda CLKB+5
 clc
 adc #3
 lsr a
 lsr a
 clc
 adc CLKB+5
 clc
 adc IW
 sta IW
 bcc dwk1
 inc IW+1
dwk1: lda IW
 sec
 sbc #7
 tay
 lda IW+1
 sbc #0
 bcc dwk2
 sta IW+1
 sty IW
 jmp dwk1
dwk2: lda IW
 clc
 adc #$31
 sta IBUF,x
 inx
 jmp dt9
DWF: .byte 0
dt3: lda CLKB+2
 jsr xdd2
 lda CLKB+1
 jsr xdd2
 lda CLKB
 jsr xdd2
 lda #0
 jsr xdd2
dt9: stx T0
 jmp racc2
xdd2: ldy #$30
dd2a: cmp #10
 bcc dd2b
 sbc #10
 iny
 jmp dd2a
dd2b: pha
 tya
 sta IBUF,x
 inx
 pla
 ora #$30
 sta IBUF,x
 inx
 rts
xdd3: ldy #$30
dd3a: lda IW+1
 bne dd3s
 lda IW
 cmp #100
 bcc dd3b
dd3s: lda IW
 sec
 sbc #100
 sta IW
 lda IW+1
 sbc #0
 sta IW+1
 iny
 jmp dd3a
dd3b: tya
 sta IBUF,x
 inx
 lda IW
 jmp xdd2
dtdm: .byte 31,28,31,30,31,30,31,31,30,31,30,31

