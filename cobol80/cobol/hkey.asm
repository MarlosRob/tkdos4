; V2.2: tabela de nomes com chave. Este bloco fica no MESMO endereco (PHBEG+6)
; nas fases 1 e 2; a busca da area comum chama hkey e sfh por ele.
HKA = $0F80
HKB = $0F82
; chave do nome TB/TL, da ultima letra para a primeira (usa X e Y):
; A = troca(rol16(A) xor letra) ; B = troca(rol16(B) + A)   troca = inverte os 2 bytes
hkey: lda #0
 ldy #3
hk0: sta HKA,y
 dey
 bpl hk0
 ldx TL
 beq hk9
hk1: lda HKA+1
 asl a
 rol HKA
 rol HKA+1
 lda HKA
 eor TB-1,x
 ldy HKA+1
 sty HKA
 sta HKA+1
 lda HKB+1
 asl a
 rol HKB
 rol HKB+1
 clc
 lda HKB
 adc HKA
 tay
 lda HKB+1
 adc HKA+1
 sta HKB
 sty HKB+1
 dex
 bne hk1
hk9: rts
; entrada guardada em chave (+13..+16): compara com HKA/HKB
sfh: ldy #16
 ldx #3
sfh1: lda (SP_),y
 cmp HKA,x
 bne sfh9
 dey
 dex
 bpl sfh1
 clc
 rts
sfh9: jmp sfnx
