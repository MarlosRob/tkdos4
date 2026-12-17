; ================= erros
nsup: lda #<mnsup
 ldx #>mnsup
cerr: ldy #1
 sty ERRTK
 jmp ce0
cerrn: cpx #>mgrd
 bne cer0
 cmp #<mgrd
 bne cer0
 ldy SUBA2
 beq cer0
 ; V2.1: subprograma sozinho grande demais para o CALL do disco: como na V2.0, vai no .COM de quem o chama
 lda #<msgr
 ldx #>msgr
 jsr pstr
 lda #<msgr2
 ldx #>msgr2
 jsr pstr
 jmp cexit
cer0: ldy #0
 sty ERRTK
ce0: pha
 txa
 pha
 jsr pcr
 lda LINENO
 ora LINENO+1
 bne ce0b
 lda #<merr0
 ldx #>merr0
 jsr pstr
 jmp ce0c
ce0b: lda #<merr
 ldx #>merr
 jsr pstr
 lda LINENO
 sta X0
 lda LINENO+1
 sta X1
 jsr pdec
ce0c: lda #<mdp
 ldx #>mdp
 jsr pstr
 pla
 tax
 pla
 jsr pstr
 lda ERRTK
 beq ce2
 lda TL
 beq ce2
 lda #$A0
 jsr T_cout
 lda #$A8
 jsr T_cout
 ldy #0
ce1b: lda TB,y
 ora #$80
 jsr T_cout
 iny
 cpy TL
 beq ce1c
 cpy #30
 bne ce1b
ce1c: lda #$A9
 jsr T_cout
ce2: jsr pcr
 jmp cexit
; ================= mensagens
SUBA2: .byte 0
msgr2: .byte $8D
 .asc "NAO GRAVADO: VAI NO .COM DE QUEM O CHAMA"
 .byte $8D,0
mban: .asc "COBOL-80 PARA TK-DOS 4  V2.1"
 .byte $8D,0
mcomp: .asc "COMPILANDO "
 .byte 0
muso: .asc "USO: COBOL NOME   (LE NOME.CBL)"
 .byte 0
mnach: .asc "FONTE NAO ACHADO"
 .byte 0
mdisk: .asc "ERRO DE LEITURA DO DISCO"
 .byte 0
mint: .asc "ERRO INTERNO DO COMPILADOR"
 .byte 0
mpic: .asc "PICTURE INVALIDA"
 .byte 0
mtab: .asc "TABELA DE NOMES CHEIA"
 .byte 0
mesp: .asc "PALAVRA INESPERADA"
 .byte 0
mper: .asc "FALTA O PONTO"
 .byte 0
msgr: .byte $8D
 .asc "SUB"
mgrd: .asc "PROGRAMA GRANDE DEMAIS"
 .byte 0
mnum: .asc "LITERAL NUMERICO INVALIDO"
 .byte 0
mpars: .asc "PARAGRAFOS OU LACOS DEMAIS"
 .byte 0
mpar: .asc "ESPERAVA NOME DE PARAGRAFO"
 .byte 0
mpndef: .asc "PARAGRAFO NAO DEFINIDO"
 .byte 0
mcond: .asc "CONDICAO INVALIDA"
 .byte 0
mexpr: .asc "EXPRESSAO INVALIDA"
 .byte 0
mnsup: .asc "AINDA NAO SUPORTADO"
 .byte 0
msub: .asc "INDICE INVALIDO"
 .byte 0
msubq: .asc "QUANTIDADE DE INDICES ERRADA"
 .byte 0
mqual: .asc "QUALIFICACAO INVALIDA"
 .byte 0
mndef: .asc "NOME NAO DEFINIDO"
 .byte 0
mdup: .asc "NOME DUPLICADO"
 .byte 0
mcmd: .asc "COMANDO ESPERADO"
 .byte 0
mops: .asc "OPERANDO INVALIDO"
 .byte 0
merr: .asc "ERRO NA LINHA "
 .byte 0
merr0: .asc "ERRO"
 .byte 0
mdp: .asc ": "
 .byte 0
movl: .asc "FALTA O ARQUIVO COBOL.OVL"
 .byte 0
novl: .asc "COBOL.OVL"
