; V2.4: variaveis de cada chamada fora do modulo ($02C0-$02E6, fim da pagina 2: o buffer da linha do
; ACCEPT so usa o comeco dela, e a funcao nunca roda no meio de um ACCEPT); o modulo fica menor sem as relocacoes
FMX = $02C0
FAD = $02C1
FAC = $02C3
FAS = $02C5
FAO = $02C7
FAB = $02C8
FYL = $02DB
FYH = $02DC
FMM = $02DD
FDD = $02DE
FNL = $02DF
FNH = $02E0
FQL = $02E1
FQH = $02E2
FR = $02E3
FLL = $02E4
FLH = $02E5
NVN = $02E7
NVI = $02E8
NVD = $02E9
NVF = $02EA
NVY = $02EB
FDE = $02EC
FLP = $02E6
SRB = $02CA
SRN = $02CC
SRS = $02CE
SRO = $02D0
SRK = $02D1
SRD = $02D2
SRI = $02D3
SRJ = $02D5
SRP = $02D7
SRA = $02D9
; ---- modulo FN (V1.4): FUNCTION em contas. r_calc codigo 11, depois o numero da funcao:
; 1 INTEGER (maior inteiro <= topo), 2 MOD (a b -> a - b*INTEGER(a/b)), 3 RANDOM (empilha 0 <= r < 1),
; 4 ORD (.word descritor: empilha codigo do 1o caractere + 1), 5 INTEGER-OF-DATE (topo AAAAMMDD -> dias desde 31/12/1600)
r_fn: jsr nxb
 cmp #1
 beq fnint
 cmp #2
 beq fnmod
 cmp #3
 bne rfn1
 jmp fnrnd
rfn1: cmp #4
 bne rfn3
 jmp fnord
rfn3: cmp #11
 beq fnrem
 cmp #12
 bne rfn4
 jmp fnnum
rfn4: cmp #13
 bne rfn5
 jmp fnrsd
; V2.4: 14 MAX e 15 MIN (dois do topo), 16 ALL (tabela inteira), 23 CHAR (topo - 1), 24 DATE-OF-INTEGER
rfn5: cmp #14
 bcc rfn2
 cmp #16
 bcc fnmx
 bne rfn6
 jmp fnall
rfn6: cmp #17
 bne rfn6b
 jmp fnsrt
rfn6b: cmp #23
 bne rfn7
 jmp fnch
rfn7: cmp #24
 bne rfn8
 jmp fndoi
rfn8: cmp #25
 bne rfn9
 jmp fnmean
rfn9: cmp #26
 bne fnsqr
 jmp fnspm
rfn2: jmp fniod
; V2.3: REM (a b -> a - b*trunc(a/b), sinal do dividendo)
fnrem: jsr fndup
 jsr fndup
 jsr cdiv
 jsr setp
 jsr fni2
 jsr cmul
 jmp csub
; piso do topo: zera a fracao; negativo com fracao soma 1 ao modulo
fnint: jsr setp
 ldy #0
 lda (Q1),y
 beq fni2
 ldy #19
fni1: lda (Q1),y
 bne fni3
 iny
 cpy #37
 bne fni1
 beq fni2
fni3: ldy #18
fni4: lda (Q1),y
 clc
 adc #1
 cmp #10
 bcc fni5
 lda #0
 sta (Q1),y
 dey
 bne fni4
 beq fni2
fni5: sta (Q1),y
fni2: ldy #19
 lda #0
fni6: sta (Q1),y
 iny
 cpy #37
 bne fni6
 jmp nzs1
; a b -> a b a b -> a b q -> a b piso(q) -> a b*piso(q) -> a - b*piso(q)
fnmod: jsr fndup
 jsr fndup
 jsr cdiv
 jsr fnint
 jsr cmul
 jmp csub
; copia o segundo da pilha para um novo topo
fndup: jsr setp
 lda Q2
 sta Q3
 lda Q2+1
 sta Q3+1
 jsr fnpsh
 ldy #36
fnd1: lda (Q3),y
 sta (Q1),y
 dey
 bpl fnd1
 rts
; novo topo zerado (Q1)
fnpsh: lda DSP
 bne fnp0
 sta OVF
fnp0: cmp #8
 bcc fnp1
 lda #<mstk
 ldx #>mstk
 jmp rterr
fnp1: inc DSP
fnpz: jsr setp
 ldy #36
 lda #0
fnp2: sta (Q1),y
 dey
 bpl fnp2
 rts
; RANDOM: 9 casas decimais; gerador xorshift de 16 bits (a 1a vez mistura o relogio do TK-DOS)
FSDL: .byte $E1
FSDH: .byte $AC
FSDK: .byte 0
fnrnd: lda FSDK
 bne frn0
 inc FSDK
 lda $8006
 eor FSDL
 sta FSDL
 lda $8007
 eor FSDH
 ora #1
 sta FSDH
frn0: jsr fnpsh
 ldy #19
frn1: sty U7
 jsr fnxs
 ; digito = (byte * 10) / 256
 sta U1
 lda #0
 sta U2
 lda U1
 asl a
 rol U2
 sta U3
 lda U2
 sta U4
 lda U3
 asl a
 rol U2
 asl a
 rol U2
 clc
 adc U3
 lda U2
 adc U4
 ldy U7
 sta (Q1),y
 iny
 cpy #28
 bne frn1
 rts
fnxs: lda FSDH
 lsr a
 lda FSDL
 ror a
 eor FSDH
 sta FSDH
 ror a
 eor FSDL
 sta FSDL
 eor FSDH
 sta FSDH
 rts
; ORD(campo): codigo do 1o caractere + 1
fnord: jsr nxw
 sta D1
 stx D1+1
 jsr ld1
 ldy #0
 lda (P1),y
 sta U1
 jsr fnpsh
 lda U1
 clc
 adc #1
 sta BIN
 lda #0
 adc #0
 sta BIN+1
 lda #0
 sta BIN+2
 sta BIN+3
 jmp fnput
; BIN -> digitos inteiros do topo (Q1)
fnput: jsr bin2d
 jsr setp
 ldx #9
 ldy #18
fpu1: lda DGT,x
 sta (Q1),y
 dey
 dex
 bpl fpu1
 jmp nzs1
; ---- INTEGER-OF-DATE
fcuml: .byte 0,31,59,90,120,151,181,212,243,273,48,78
; 2 digitos do topo a partir de Y -> A
fn2d: lda (Q1),y
 asl a
 sta U1
 asl a
 asl a
 clc
 adc U1
 iny
 clc
 adc (Q1),y
 rts
fniod: ldy #11
 ldx #15
 jsr fdgb
 lda BIN
 sta FYL
 lda BIN+1
 sta FYH
 jsr fn2d
 sta FMM
 iny
 jsr fn2d
 sta FDD
 ; confere: ano >= 1601, mes 1-12, dia 1-31 (senao o resultado e zero)
 lda FYL
 cmp #<1601
 lda FYH
 sbc #>1601
 bcc fiz
 lda FMM
 beq fiz
 cmp #13
 bcs fiz
 lda FDD
 beq fiz
 cmp #32
 bcc fio2
fiz: jsr fbz
 jmp fnpz
; BIN = digitos do topo de Y ate X-1
fdgb: stx FDE
 jsr fbz
fdg1: sty U7
 lda (Q1),y
 jsr bmul10
 jsr setp
 ldy U7
 iny
 cpy FDE
 bne fdg1
 rts
fbz: jsr setp
 lda #0
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 rts
fio2: ; bissexto(ano)?
 lda #0
 sta FLP
 lda FYL
 and #3
 bne fio4
 lda FYL
 sta FNL
 lda FYH
 sta FNH
 jsr fd100
 lda FR
 bne fio3
 lda FQL
 and #3
 bne fio4
fio3: lda FMM
 cmp #3
 bcc fio4
 inc FLP
fio4: ; L(ano-1) = n/4 - n/100 + n/400
 lda FYL
 sec
 sbc #1
 sta FNL
 sta FLL
 lda FYH
 sbc #0
 sta FNH
 sta FLH
 lsr FLH
 ror FLL
 lsr FLH
 ror FLL
 jsr fd100
 lda FLL
 sec
 sbc FQL
 sta FLL
 lda FLH
 sbc FQH
 sta FLH
 lsr FQH
 ror FQL
 lsr FQH
 ror FQL
 lda FLL
 clc
 adc FQL
 sta FLL
 lda FLH
 adc FQH
 sta FLH
 ; menos L(1600) = 388
 lda FLL
 sec
 sbc #<388
 sta FLL
 lda FLH
 sbc #>388
 sta FLH
 ; BIN = 365 * (ano - 1601): BIN = 0, U0-U2 = ano-1601, multiplicador 365 em U3/U4
 lda FYL
 sec
 sbc #<1601
 sta U0
 lda FYH
 sbc #>1601
 sta U1
 lda #0
 sta U2
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 lda #<365
 sta U3
 lda #>365
 sta U4
fim1: lsr U4
 ror U3
 bcc fim2
 lda BIN
 clc
 adc U0
 sta BIN
 lda BIN+1
 adc U1
 sta BIN+1
 lda BIN+2
 adc U2
 sta BIN+2
fim2: asl U0
 rol U1
 rol U2
 lda U3
 ora U4
 bne fim1
 ; + L + dias antes do mes + bissexto + dia
 ldx FMM
 dex
 lda FLL
 clc
 adc fcuml,x
 sta FLL
 lda FLH
 adc #0
 cpx #9
 bcc fcu1
 adc #0
fcu1: sta FLH
 lda FLL
 clc
 adc FLP
 sta FLL
 bcc fim3
 inc FLH
fim3: lda FLL
 clc
 adc FDD
 sta FLL
 bcc fim4
 inc FLH
fim4: lda BIN
 clc
 adc FLL
 sta BIN
 lda BIN+1
 adc FLH
 sta BIN+1
 bcc fim5
 inc BIN+2
fim5: jsr setp
 ldy #36
 lda #0
fim6: sta (Q1),y
 dey
 bpl fim6
 jmp fnput
; FNL/FNH / 100 -> FQL/FQH, resto FR
fd100: lda #0
 sta FQL
 sta FQH
fdv1: lda FNL
 sec
 sbc #100
 tax
 lda FNH
 sbc #0
 bcc fdv9
 sta FNH
 stx FNL
 inc FQL
 bne fdv1
 inc FQH
 jmp fdv1
fdv9: lda FNL
 sta FR
 rts
; V2.3: RANDOM(semente): a semente vira o estado do gerador; tira a semente da pilha e empilha o sorteio
fnrsd: jsr setp
 lda #0
 sta FSDL
 sta FSDH
 ldy #36
frs1: lda (Q1),y
 eor FSDL
 asl a
 sta FSDL
 lda FSDH
 rol a
 adc (Q1),y
 sta FSDH
 dey
 bne frs1
 lda FSDL
 ora FSDH
 bne frs2
 inc FSDL
frs2: lda #1
 sta FSDK
 ldy #36
 lda #0
frs3: sta (Q1),y
 dey
 bpl frs3
 jsr fnrnd
 jmp cadd
; V2.3: NUMVAL(campo): espacos, sinal (- ou CR/DB), digitos com ponto decimal -> numero
fnnum: jsr nxw
 sta D1
 stx D1+1
 jsr ld1
 jsr fnpsh
 lda #0
 sta NVN
 sta NVI
 sta NVF
 ldy #0
nva1: cpy LN
 beq nva3
 lda (P1),y
 and #$7F
 cmp #$2E
 beq nva3
 cmp #$30
 bcc nva2
 cmp #$3A
 bcs nva2
 inc NVI
nva2: iny
 bne nva1
nva3: lda NVI
 cmp #19
 bcc nvb0
 lda #18
 sta NVI
nvb0: lda #19
 sec
 sbc NVI
 sta NVD
 ldy #0
nvb1: cpy LN
 beq nvb9
 lda (P1),y
 and #$7F
 cmp #$2D
 beq nvng
 cmp #$43
 beq nvng
 cmp #$44
 beq nvng
 cmp #$2E
 bne nvb2
 lda #19
 sta NVD
 sta NVF
 bne nvb5
nvb2: cmp #$30
 bcc nvb5
 cmp #$3A
 bcs nvb5
 and #$0F
 sty NVY
 ldy NVD
 cpy #37
 bcs nvb4
 ldx NVF
 bne nvb3
 cpy #19
 bcs nvb4
nvb3: sta (Q1),y
 inc NVD
nvb4: ldy NVY
 jmp nvb5
nvng: lda #$FF
 sta NVN
nvb5: iny
 bne nvb1
nvb9: ldy #0
 lda NVN
 sta (Q1),y
 jmp nzs1
; ================= V2.4
; MAX (A=14) / MIN (A=15) dos dois do topo: fica um so
fnmx: sta FMX
 jsr setp
 ldy #0
 lda (Q1),y
 cmp (Q2),y
 beq fmx2
 lda (Q1),y
 beq fmxg
 bne fmxs
fmx2: iny
 lda (Q1),y
 cmp (Q2),y
 bne fmx3
 cpy #36
 bne fmx2
 beq fmxs
fmx3: ldy #0
 lda (Q1),y
 beq fmx4
 bcs fmxs
 bcc fmxg
fmx4: bcs fmxg
; topo menor (ou igual): MAX fica com o segundo
fmxs: lda FMX
 cmp #14
 beq fmxa
 bne fmxb
fmxg: lda FMX
 cmp #14
 bne fmxa
fmxb: ldy #36
fmxc: lda (Q1),y
 sta (Q2),y
 dey
 bpl fmxc
fmxa: dec DSP
 rts
; ALL: .word descritor do 1o elemento / .word qtd / .word passo / .byte conta (2 soma, 14 MAX, 15 MIN)
; empilha o 1o e junta os outros um a um; o endereco do descritor volta ao que era
fnall: ldx #0
fal0: jsr nxb
 sta FAD,x
 inx
 cpx #7
 bne fal0
 jsr fadp
 ldy #0
 lda (Q3),y
 sta FAB
 iny
 lda (Q3),y
 sta FAB+1
 jsr cpshd
fa1: lda FAC
 bne fa2
 dec FAC+1
fa2: dec FAC
 lda FAC
 ora FAC+1
 beq fa9
 jsr fadp
 ldy #0
 lda (Q3),y
 clc
 adc FAS
 sta (Q3),y
 iny
 lda (Q3),y
 adc FAS+1
 sta (Q3),y
 jsr cpshd
 lda FAO
 cmp #2
 bne fa3
 jsr cadd
 clv
 bvc fa1
fa3: jsr fnmx
 clv
 bvc fa1
fa9: jsr fadp
 ldy #0
 lda FAB
 sta (Q3),y
 iny
 lda FAB+1
 sta (Q3),y
 rts
fadp: lda FAD
 sta Q3
 sta D1
 lda FAD+1
 sta Q3+1
 sta D1+1
 rts
; CHAR(n): o caractere de ordem n = codigo n-1 (tira 1 da parte inteira do topo)
fnch: jsr setp
 ldy #18
fch1: lda (Q1),y
 sec
 sbc #1
 bcs fch2
 lda #9
 sta (Q1),y
 dey
 bne fch1
 rts
fch2: sta (Q1),y
 rts
; DATE-OF-INTEGER(n): dias desde 31/12/1600 -> AAAAMMDD
fndoi: ldy #1
 ldx #19
 jsr fdgb
 lda #<1601
 sta FYL
 lda #>1601
 sta FYH
 ; anos: tira 365/366 enquanto sobrar mais que o ano
fdo2: jsr fleap
 lda #<365
 clc
 adc FLP
 sta FLL
 lda #>365
 adc #0
 sta FLH
 jsr fdcmp
 bcs fdo3
 jsr fdsub
 inc FYL
 bne fdo2
 inc FYH
 bne fdo2
 ; meses
fdo3: lda #1
 sta FMM
fdo4: ldx FMM
 lda fmdl-1,x
 cpx #2
 bne fdo5
 clc
 adc FLP
fdo5: sta FLL
 lda #0
 sta FLH
 jsr fdcmp
 bcs fdo6
 jsr fdsub
 inc FMM
 lda FMM
 cmp #13
 bcc fdo4
fdo6: lda BIN
 sta FDD
 ; topo = AAAAMMDD (posicoes 11-18)
 jsr setp
 ldy #36
 lda #0
fdo7: sta (Q1),y
 dey
 bpl fdo7
 ldy #11
 ldx #3
fdo8: lda #0
 sta FR
fdo9: lda FYL
 sec
 sbc fdpl,x
 sta FNL
 lda FYH
 sbc fdph,x
 bcc fdo10
 sta FYH
 lda FNL
 sta FYL
 inc FR
 bne fdo9
fdo10: lda FR
 sta (Q1),y
 iny
 dex
 bpl fdo8
 lda FMM
 jsr fdo2d
 lda FDD
fdo2d: ldx #0
fd2a: cmp #10
 bcc fd2b
 sbc #10
 inx
 bne fd2a
fd2b: pha
 txa
 sta (Q1),y
 iny
 pla
 sta (Q1),y
 iny
 rts
; C=1 se BIN > FLL/FLH (sobra mais dias que o periodo)
fdcmp: lda FLL
 cmp BIN
 lda FLH
 sbc BIN+1
 lda #0
 sbc BIN+2
 rts
fdsub: lda BIN
 sec
 sbc FLL
 sta BIN
 lda BIN+1
 sbc FLH
 sta BIN+1
 lda BIN+2
 sbc #0
 sta BIN+2
 rts
; FLP = 1 se o ano FYL/FYH e bissexto
fleap: lda #0
 sta FLP
 lda FYL
 and #3
 bne flp9
 lda FYL
 sta FNL
 lda FYH
 sta FNH
 jsr fd100
 lda FR
 bne flp1
 lda FQL
 and #3
 bne flp9
flp1: inc FLP
flp9: rts
fmdl: .byte 31,28,31,30,31,30,31,31,30,31,30,31
fdpl: .byte 1,10,100,<1000
fdph: .byte 0,0,0,>1000
; SORT de tabela: .word base / .word qtd / .word passo / .byte deslocamento, tamanho da chave, 0 sobe 1 desce
; insercao com troca dos vizinhos (Q1 = elemento j-1, Q2 = elemento j)
fnsrt: ldx #0
srl0: jsr nxb
 sta SRB,x
 inx
 cpx #9
 bne srl0
 lda #1
 sta SRI
 lda #0
 sta SRI+1
 lda SRB
 clc
 adc SRS
 sta SRP
 lda SRB+1
 adc SRS+1
 sta SRP+1
sr1: lda SRI
 cmp SRN
 lda SRI+1
 sbc SRN+1
 bcc sr2
 rts
sr2: lda SRI
 sta SRJ
 lda SRI+1
 sta SRJ+1
 lda SRP
 sta Q2
 lda SRP+1
 sta Q2+1
sr3: lda SRJ
 ora SRJ+1
 beq sr8
 lda Q2
 sec
 sbc SRS
 sta Q1
 lda Q2+1
 sbc SRS+1
 sta Q1+1
 ; compara as chaves de Q1 e Q2
 ldy SRO
 ldx SRK
sr4: lda (Q1),y
 cmp (Q2),y
 bne sr5
 iny
 dex
 bne sr4
 beq sr8
sr5: ; C=1: Q1 > Q2
 lda #0
 rol a
 eor SRD
 beq sr8
 ; troca os dois elementos
 lda Q1
 sta SRA
 lda Q1+1
 sta SRA+1
 lda SRS
 sta U2
 lda SRS+1
 sta U3
 ldy #0
sr6: lda (Q1),y
 tax
 lda (Q2),y
 sta (Q1),y
 txa
 sta (Q2),y
 iny
 bne sr6a
 inc Q1+1
 inc Q2+1
sr6a: lda U2
 bne sr6b
 dec U3
sr6b: dec U2
 lda U2
 ora U3
 bne sr6
 ; desce: o elemento j agora e o antigo j-1
 lda SRA
 sta Q2
 lda SRA+1
 sta Q2+1
 lda SRJ
 bne sr7
 dec SRJ+1
sr7: dec SRJ
 clv
 bvc sr3
sr8: inc SRI
 bne sr9
 inc SRI+1
sr9: lda SRP
 clc
 adc SRS
 sta SRP
 lda SRP+1
 adc SRS+1
 sta SRP+1
 clv
 bvc sr1
; ================= V2.5
; MEAN: 11,25,n: o topo (soma) dividido por n
fnmean: jsr nxb
 pha
 jsr fnbz
 pla
 sta BIN
 jsr fnpsh
 jsr fnput
 jmp cdiv
; SECONDS-PAST-MIDNIGHT: 11,26: hora*3600 + minuto*60 + segundo do relogio do TK-DOS 4 ($8006)
fnspm: jsr fnbz
 ldx $8008
 lda #<3600
 ldy #>3600
 jsr fnsa
 ldx $8007
 lda #60
 ldy #0
 jsr fnsa
 ldx #1
 lda $8006
 ldy #0
 jsr fnsa
 jsr fnpsh
 jmp fnput
; BIN += (Y,A) * X
fnsa: cpx #0
 beq fns9
 sta FQL
 sty FQH
fns1: lda BIN
 clc
 adc FQL
 sta BIN
 lda BIN+1
 adc FQH
 sta BIN+1
 bcc fns2
 inc BIN+2
fns2: dex
 bne fns1
fns9: rts
fnbz: lda #0
 sta BIN
 sta BIN+1
 sta BIN+2
 sta BIN+3
 rts
; SQRT: 11,28: raiz do topo pelo metodo de Newton, x = (x + a/x) / 2, comecando em 10^(metade dos digitos inteiros)
fnsqr: jsr setp
 ldy #1
fsq1: lda (Q1),y
 bne fsq2
 iny
 cpy #19
 bne fsq1
 ; parte inteira zero: comeca em 1
 ldy #18
fsq2: tya
 eor #$FF
 sec
 adc #20
 lsr a
 sta FQL
 jsr fnbz
 lda #1
 sta BIN
fsq3: dec FQL
 bmi fsq4
 jsr fsx10
 jmp fsq3
fsq4: jsr fnpsh
 jsr fnput
 ; zero: a raiz e zero (evita dividir por zero)
 jsr setp
 ldy #36
fsq5: lda (Q2),y
 bne fsq6
 dey
 bne fsq5
 dec DSP
 rts
fsq6: lda #10
 sta FQH
fsq7: jsr fndup
 jsr fndup
 jsr cdiv
 jsr cadd
 jsr fnbz
 lda #2
 sta BIN
 jsr fnpsh
 jsr fnput
 jsr cdiv
 dec FQH
 bne fsq7
 ; tira o a de baixo: copia o topo para o segundo
fsq9: jsr setp
 ldy #36
fsq8: lda (Q1),y
 sta (Q2),y
 dey
 bpl fsq8
 dec DSP
 rts
; BIN = BIN * 10
fsx10: lda #0
 jmp bmul10
