; ================= V1.6: troca de pedacos. Comandos raros ficam em bancos lidos do COBOL.OVL
; para a janela WINB..$BFFF quando aparecem (cabecalho do banco: K_comando/.word rotina... 0).
; Um comando dentro de outro (READ ... AT END INSPECT ...) volta a carregar o banco de fora ao terminar.
BANK: .byte 0
BKW: .byte 0
BKA: .byte 0
BKP: .byte 0
BKML: .byte 0
BKMH: .byte 0
; C=0 se TK e comando de um banco (numero em BKW)
bkfind: ldx #0
bkf1: lda bktok,x
 beq bkf9
 cmp TK
 beq bkf2
 inx
 bne bkf1
bkf2: lda bkno,x
 sta BKW
 clc
 rts
bkf9: sec
 rts
bkst: jsr resetops
; V2.3: bkst2 = sem zerar a lista de operandos (FUNCTION no meio de um comando)
bkst2: lda BANK
 pha
 lda BKW
 jsr bkld
 ldx #0
bks1: lda WINB,x
 cmp TK
 beq bks2
 inx
 inx
 inx
 bne bks1
bks2: lda WINB+1,x
 sta W
 lda WINB+2,x
 sta W+1
 jsr bkjw
 sta BKA
 php
 pla
 sta BKP
 pla
 jsr bkld
 lda BKP
 pha
 lda BKA
 plp
 rts
bkjw: jmp (W)
; carrega o banco A (0 = nenhum: fica o que esta)
bkld: tax
 beq bkl9
 cpx BANK
 beq bkl9
 stx BANK
 lda MYSL
 sta BKML
 lda MYSH
 sta BKMH
 lda bkoff-1,x
 jsr ovat
 ldx BANK
 lda bkns-1,x
 sta X4
 lda #>WINB
 sta X5
 ; V1.7: a decodificacao estraga a trilha guardada; banco novo sempre le a trilha de novo
 lda #$FF
 sta CURTRK
 jsr ovrd
 lda BKML
 sta MYSL
 lda BKMH
 sta MYSH
bkl9: rts
