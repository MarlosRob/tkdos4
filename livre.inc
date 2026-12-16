; ---- livre.inc (versao o): espaco livre do TK4FS, igual para todos os programas.
; Disco antigo (assinatura $54): bit do mapa em S_BMAP (1 = livre). Disco novo ($D4): entrada da tabela = 0.
; isfr: setor S_TNL/S_TNH livre? C=1 livre, C=0 ocupado (erro ao ler a tabela conta como ocupado)
isfr: lda S_TFMT
 cmp #$D4
 beq if5
 jsr bpos
 and S_BMAP,x
 beq if6
 sec
 rts
if5: jsr S_tget
 bne if6
 lda S_TVL
 ora S_TVH
 bne if6
 sec
 rts
if6: clc
 rts
; tnnx: TN = TN+1; C=1 quando passa do ultimo setor (559)
tnnx: inc S_TNL
 bne tnn1
 inc S_TNH
tnn1: lda S_TNH
 cmp #2
 bcc tnn9
 lda S_TNL
 cmp #$30
tnn9: rts
; cfree: conta os setores livres em S_FREEL/S_FREEH
cfree: lda #0
 sta S_FREEL
 sta S_FREEH
 sta S_TNL
 sta S_TNH
cfr1: jsr isfr
 bcc cfr2
 inc S_FREEL
 bne cfr2
 inc S_FREEH
cfr2: jsr tnnx
 bcc cfr1
 rts
; bpos: posicao do setor TN num mapa de bits de 70 bytes: X = byte, A = bit
bpos: lda S_TNH
 sta LVT
 lda S_TNL
 lsr LVT
 ror a
 lsr LVT
 ror a
 lsr LVT
 ror a
 tax
 lda S_TNL
 and #7
 tay
 lda #1
bp1: dey
 bmi bp2
 asl a
 bne bp1
bp2: rts
; cnx: TN = setor seguinte do arquivo. Disco antigo: TN+1. Novo: a entrada da tabela (valida de 1 a 559). C=1 cadeia quebrada
cnx: lda S_TFMT
 cmp #$D4
 beq cn5
 jmp tnnx
cn5: jsr S_tget
 bne cn9
 lda S_TVH
 cmp #2
 bcc cn6
 bne cn9
 lda S_TVL
 cmp #$30
 bcs cn9
cn6: lda S_TVL
 ora S_TVH
 beq cn9
 lda S_TVL
 sta S_TNL
 lda S_TVH
 sta S_TNH
 clc
 rts
cn9: sec
 rts
LVT: .byte 0
