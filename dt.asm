; DATE.COM / TIME.COM (mesmo fonte, MODE=0 data, MODE=1 hora) - relogio do TK-DOS 4
; O relogio vive no shell (CLK = $8006) e so anda enquanto o DOS espera tecla.
LBUF = $0200
ARG = $0364
COUT = $FDED
CLK = $8006
RDL = $8003
PL = 1
PH = $FC
NUL = $03E0
NUH = $03E1
VD = $03E2
VM = $03E3
VYL = $03E4
VYH = $03E5
TL = $03E6
TH = $03E7
DL = $03E8
DH = $03E9
SS = $03EA
FA = $03EB
.org $9000
 lda #MODE
 bne gotime
 jmp dodate
gotime: jmp dotime
pm: sta S_D2L
 stx S_D2H
 jmp S_prt
; ---- A = valor 0..99 -> duas letras
pr2: ldx #$B0
p21: cmp #10
 bcc p22
 sbc #10
 inx
 bne p21
p22: pha
 txa
 jsr COUT
 pla
 ora #$B0
 jmp COUT
; ---- le numero decimal em LBUF,x -> NUL/NUH. C=1 se nao ha digito
getnum: lda #0
 sta NUL
 sta NUH
 ldy #0
gn1: lda LBUF,x
 sec
 sbc #$B0
 cmp #10
 bcs gn9
 pha
 asl NUL
 rol NUH
 lda NUL
 sta TL
 lda NUH
 sta TH
 asl NUL
 rol NUH
 asl NUL
 rol NUH
 lda NUL
 clc
 adc TL
 sta NUL
 lda NUH
 adc TH
 sta NUH
 pla
 clc
 adc NUL
 sta NUL
 bcc gn2
 inc NUH
gn2: inx
 iny
 cpy #5
 bcc gn1
 sec
 rts
gn9: cpy #0
 beq gn8
 clc
 rts
gn8: sec
 rts
; ---- um separador (/ - . :) em LBUF,x
sep: lda LBUF,x
 cmp #$AF
 beq sp1
 cmp #$AD
 beq sp1
 cmp #$AE
 beq sp1
 cmp #$BA
 beq sp1
 sec
 rts
sp1: inx
 clc
 rts
; ---- pula espacos
skp: lda LBUF,x
 cmp #$A0
 bne skx
 inx
 bne skp
skx: rts
; ---- le a linha: X = inicio (vazio -> Z=1)
getline: jsr RDL
 ldx #0
 jsr skp
 lda LBUF,x
 cmp #$8D
 rts
argx: ldx ARG
 jsr skp
 lda LBUF,x
 cmp #$8D
 rts
; ---- A = dias do mes VM (1..12) do ano yy em CLK+5 ou VYL
dim: .byte 31,28,31,30,31,30,31,31,30,31,30,31
cum: .word 0,31,59,90,120,151,181,212,243,273,304,334
; ================= DATE
dodate: jsr showd
 lda #0
 sta FA
 jsr argx
 beq dd1
 inc FA
 jmp dd2
dd1: lda #<mnd
 ldx #>mnd
 jsr pm
 jsr getline
 beq ddx
dd2: jsr pdate
 bcc ddok
 lda #<mid
 ldx #>mid
 jsr pm
 lda FA
 bne ddx
 jmp dd1
ddok: lda VD
 sta CLK+3
 lda VM
 sta CLK+4
 lda VYL
 sta CLK+5
 jsr showd
ddx: rts
; analisa dd/mm/aaaa em LBUF,x. C=1 invalido. Grava VD,VM,VYL(=ano-1980)
pdate: jsr getnum
 bcs pdb1
 lda NUH
 bne pdb1
 lda NUL
 sta VD
 jsr sep
 bcs pdb1
 jsr getnum
 bcs pdb1
 lda NUH
 bne pdb1
 lda NUL
 sta VM
 jsr sep
 bcs pdb1
 jsr getnum
 bcs pdb1
 jmp pdc
pdb1: sec
 rts
pdc: jsr skp
 lda LBUF,x
 cmp #$8D
 bne pdbad
 lda NUL
 sec
 sbc #$BC
 sta VYL
 lda NUH
 sbc #7
 bcc pdbad
 bne pdbad
 lda VYL
 cmp #120
 bcs pdbad
 lda VM
 beq pdbad
 cmp #13
 bcs pdbad
 tax
 lda dim-1,x
 cpx #2
 bne pd2
 pha
 lda VYL
 and #3
 bne pd3
 pla
 lda #29
 pha
pd3: pla
pd2: sta TL
 lda VD
 beq pdbad
 cmp TL
 beq pdok
 bcs pdbad
pdok: clc
 rts
pdbad: sec
 rts
; mostra "DATA ATUAL: DIA-DA-SEMANA DD/MM/AAAA"
showd: lda #<mda
 ldx #>mda
 jsr pm
 ; dias desde 01/01/1980
 lda #0
 sta DL
 sta DH
 ldx CLK+5
 beq sd2
sd1: lda DL
 clc
 adc #$6D
 sta DL
 lda DH
 adc #1
 sta DH
 dex
 bne sd1
sd2: lda CLK+5
 clc
 adc #3
 lsr a
 lsr a
 clc
 adc DL
 sta DL
 bcc sd3
 inc DH
sd3: lda CLK+4
 asl a
 tax
 lda cum-2,x
 clc
 adc DL
 sta DL
 lda cum-1,x
 adc DH
 sta DH
 lda CLK+3
 clc
 adc DL
 sta DL
 bcc sd4
 inc DH
sd4: lda CLK+4
 cmp #3
 bcc sd5
 lda CLK+5
 and #3
 bne sd5
 inc DL
 bne sd5
 inc DH
sd5: lda DL
 clc
 adc #1
 sta DL
 bcc sd6
 inc DH
sd6: ; DL/DH = dias desde 1980 (1/1/1980 = 2 -> terca) ; dia da semana = DL/DH mod 7
sd7: lda DL
 sec
 sbc #7
 tax
 lda DH
 sbc #0
 bcc sd8
 sta DH
 stx DL
 jmp sd7
sd8: lda DL
 asl a
 tax
 lda wdt,x
 pha
 lda wdt+1,x
 tax
 pla
 jsr pm
 lda #$A0
 jsr COUT
 lda CLK+3
 jsr pr2
 lda #$AF
 jsr COUT
 lda CLK+4
 jsr pr2
 lda #$AF
 jsr COUT
 lda CLK+5
 cmp #20
 bcs sd9
 lda #$B1
 jsr COUT
 lda #$B9
 jsr COUT
 lda CLK+5
 clc
 adc #80
 jmp sda
sd9: lda #$B2
 jsr COUT
 lda #$B0
 jsr COUT
 lda CLK+5
 sec
 sbc #20
sda: jsr pr2
 lda #$8D
 jmp COUT
wdt: .word wd0,wd1,wd2,wd3,wd4,wd5,wd6
; ================= TIME
dotime: jsr showt
 lda #0
 sta FA
 jsr argx
 beq dt1
 inc FA
 jmp dt2
dt1: lda #<mnt
 ldx #>mnt
 jsr pm
 jsr getline
 beq dtx
dt2: jsr ptime
 bcc dtok
 lda #<mit
 ldx #>mit
 jsr pm
 lda FA
 bne dtx
 jmp dt1
dtok: lda VD
 sta CLK+2
 lda VM
 sta CLK+1
 lda SS
 sta CLK
 lda #PL
 sta CLK+6
 lda #PH
 sta CLK+7
 jsr showt
dtx: rts
; hh:mm[:ss] -> VD=hh VM=mm SS=ss. C=1 invalido
ptime: jsr getnum
 bcs ptbad
 lda NUH
 bne ptbad
 lda NUL
 cmp #24
 bcs ptbad
 sta VD
 jsr sep
 bcs ptbad
 jsr getnum
 bcs ptbad
 lda NUH
 bne ptbad
 lda NUL
 cmp #60
 bcs ptbad
 sta VM
 lda #0
 sta SS
 lda LBUF,x
 cmp #$8D
 beq ptok
 cmp #$A0
 beq ptok
 jsr sep
 bcs ptbad
 jsr getnum
 bcs ptbad
 lda NUH
 bne ptbad
 lda NUL
 cmp #60
 bcs ptbad
 sta SS
ptok: jsr skp
 lda LBUF,x
 cmp #$8D
 bne ptbad
 clc
 rts
ptbad: sec
 rts
showt: lda #<mta
 ldx #>mta
 jsr pm
 lda CLK+2
 jsr pr2
 lda #$BA
 jsr COUT
 lda CLK+1
 jsr pr2
 lda #$BA
 jsr COUT
 lda CLK
 jsr pr2
 lda #$8D
 jmp COUT
mda: .asc "DATA ATUAL: "
 .byte 0
mta: .asc "HORA ATUAL: "
 .byte 0
mnd: .asc "NOVA DATA (DD/MM/AAAA) OU ENTER: "
 .byte 0
mnt: .asc "NOVA HORA (HH:MM:SS) OU ENTER: "
 .byte 0
mid: .asc "DATA INVALIDA"
 .byte $8D,0
mit: .asc "HORA INVALIDA"
 .byte $8D,0
wd0: .asc "DOMINGO"
 .byte 0
wd1: .asc "SEGUNDA"
 .byte 0
wd2: .asc "TERCA"
 .byte 0
wd3: .asc "QUARTA"
 .byte 0
wd4: .asc "QUINTA"
 .byte 0
wd5: .asc "SEXTA"
 .byte 0
wd6: .asc "SABADO"
 .byte 0
