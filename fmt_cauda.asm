; ---- cauda do FORMAT: copiada para $0900 no inicio (ver o comeco do format.asm). So o FORMAT no proprio disco usa.
FIMP:
.org $0900
TAIL:
; antes de formatar: KBM = mapa dos setores dos arquivos mantidos, seguindo a cadeia de cada um na tabela.
; A=0 ok; cadeia quebrada = erro (nada foi apagado ainda)
kmap: ldx #69
 lda #0
kp0: sta KBM,x
 dex
 bpl kp0
 ldx #0
kp1: stx KOFF
 lda KT,x
 beq kp4
 lda KT+22,x
 sta S_TNL
 lda KT+23,x
 sta S_TNH
 lda KT+24,x
 sta KN
kp2: jsr bpos
 ora KBM,x
 sta KBM,x
 dec KN
 beq kp4
 jsr cnx
 bcc kp2
 lda #$7C
 rts
kp4: ldx KOFF
 jsr nx32
 bne kp1
 lda #0
 rts
KN: .byte 0
; tabela: setores do sistema ($FFE) e dos arquivos mantidos ficam; o resto fica livre (0)
tzap: jsr S_tinv
 lda #0
 sta S_TNL
 sta S_TNH
tz1: jsr bpos
 and KBM,x
 bne tz3
 jsr S_tget
 bne tzx
 lda S_TVH
 cmp #$0F
 bne tz2
 lda S_TVL
 cmp #$FE
 beq tz3
tz2: lda #0
 sta S_TVL
 sta S_TVH
 jsr S_tset
 bne tzx
tz3: jsr tnnx
 bcc tz1
 jmp S_tflush
tzx: rts
; ---- do livre.inc: bpos e cnx (o extras.py junta aqui)
