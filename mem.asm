; MEM.COM - mapa de memoria do TK-DOS 4 (fixo, conforme o projeto; NAO mede uso em tempo real)
PL = $03D2
PH = $03D3
.org $9000
 lda #<mm
 sta PL
 lda #>mm
 sta PH
nx: lda PL
 sta S_D2L
 lda PH
 sta S_D2H
 ldy #0
 lda (S_D2L),y
 beq fim
 jsr S_prt
 lda PL
 sta S_D2L
 lda PH
 sta S_D2H
 ldy #0
a1: lda (S_D2L),y
 beq a2
 iny
 bne a1
a2: iny
 tya
 clc
 adc PL
 sta PL
 bcc nx
 inc PH
 jmp nx
fim: rts
mm:
 .asc "MAPA DE MEMORIA DO TK-DOS 4"
 .byte $8D,0
 .asc "0000-01FF PAGINA ZERO E PILHA"
 .byte $8D,0
 .asc "0200-02FF LINHA DE COMANDO"
 .byte $8D,0
 .asc "0300-03EF VARIAVEIS DO DOS/PROGR."
 .byte $8D,0
 .asc "0400-07FF SISTEMA (MONITOR)"
 .byte $8D,0
 .asc "0800-10FF LIVRE (FORMAT USA 0900)"
 .byte $8D,0
 .asc "1100-1FFF ESTAGIO 2 DO DOS"
 .byte $8D,0
 .asc "2000-3FFF TELA GRAFICA 1"
 .byte $8D,0
 .asc "4000-5FFF BUFFER DE LEITURA DISCO"
 .byte $8D,0
 .asc "6000-6FFF LIVRE P/ PROGRAMAS"
 .byte $8D,0
 .asc "7000-7FFF VOLUME: MAPA E DIRETORIO"
 .byte $8D,0
 .asc "8000-89FF SHELL (TKDOS4.SYS)"
 .byte $8D,0
 .asc "8A00-8FFF BUFFER DE LOTE (.BAT)"
 .byte $8D,0
 .asc "9000-A3FF PROGRAMAS .COM"
 .byte $8D,0
 .asc "A400-BFFF BUFFER XCOPY / TELA 2"
 .byte $8D,0
 .asc "C000-C0FF ENTRADA E SAIDA"
 .byte $8D,0
 .asc "C100-FFFF ROM (RAM 16K SOB ELA: NAO"
 .byte $8D,0
 .asc "        USADA PELO DOS)"
 .byte $8D,0
 .asc "MAPA FIXO; NAO MEDE O USO REAL"
 .byte $8D,0
 .byte 0
