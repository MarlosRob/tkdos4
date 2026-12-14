; ================= tabelas (marco 3): enderecos com indices
SBQ = $0FD0
SBN = $0FD2
SBV = $0FD3
SBS = $0FD5
SBC = $0FD7
SBO = $0FD9
SBD = $0FDB
SBW = $0FDD
; JSR r_sub / .word din / .word base / .byte n / n x (.word desc, desloc, passo, qtd)
r_sub: jsr getp
 jsr nxw
 sta SBD
 stx SBD+1
 jsr nxw
 sta SBQ
 stx SBQ+1
 jsr nxb
 sta SBN
rsb1: jsr nxw
 sta D1
 stx D1+1
 jsr nxw
 sta SBO
 stx SBO+1
 jsr nxw
 sta SBS
 stx SBS+1
 jsr nxw
 sta SBC
 stx SBC+1
 jsr unpack
 jsr accint
 bcs rsber
 lda SBV
 clc
 adc SBO
 sta SBV
 lda SBV+1
 adc SBO+1
 sta SBV+1
 bmi rsber
 ora SBV
 beq rsber
 lda SBC
 cmp SBV
 lda SBC+1
 sbc SBV+1
 bcc rsber
 lda SBV
 bne rsb2
 dec SBV+1
rsb2: dec SBV
rsb3: lda SBV
 ora SBV+1
 beq rsb5
 lsr SBV+1
 ror SBV
 bcc rsb4
 lda SBQ
 clc
 adc SBS
 sta SBQ
 lda SBQ+1
 adc SBS+1
 sta SBQ+1
rsb4: asl SBS
 rol SBS+1
 jmp rsb3
rsb5: dec SBN
 bne rsb1
 lda SBD
 sta P2
 lda SBD+1
 sta P2+1
 ldy #0
 lda SBQ
 sta (P2),y
 iny
 lda SBQ+1
 sta (P2),y
 jmp retp
rsber: lda #<msbe
 ldx #>msbe
 jmp rterr
msbe: .asc "ERRO: INDICE FORA DO LIMITE"
 .byte 0
; valor inteiro (0..65535) de ACC -> SBV ; C=1 se negativo ou grande demais
accint: lda ASGN
 bne aier
 ldx #0
ai1: lda ACC,x
 bne aier
 inx
 cpx #13
 bne ai1
 lda #0
 sta SBV
 sta SBV+1
ai2: asl SBV
 rol SBV+1
 bcs aier
 lda SBV
 sta SBW
 lda SBV+1
 sta SBW+1
 asl SBV
 rol SBV+1
 bcs aier
 asl SBV
 rol SBV+1
 bcs aier
 lda SBV
 clc
 adc SBW
 sta SBV
 lda SBV+1
 adc SBW+1
 sta SBV+1
 bcs aier
 lda SBV
 clc
 adc ACC,x
 sta SBV
 bcc ai3
 inc SBV+1
 beq aier
ai3: inx
 cpx #18
 bne ai2
 clc
 rts
aier: sec
 rts
