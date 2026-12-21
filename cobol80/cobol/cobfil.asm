; ================= COBFIL.LIB: arquivos do COBOL-80 no TK-DOS 4 (marco 4)
; roda na RAM sob a ROM ($C200), chamada pelo modulo mod_fst com $C05B ligado.
; usa so o estagio 2 do DOS (S_...) e a RAM principal; nunca chama a ROM.
; entrada: $C200 finit, $C203 fcall (A = operacao, X = modo do OPEN, FP = FCB), $C206 fclall, $C209 fxcal (V2.1)
; saida de fcall: A = estado (BCD: $00, $10, $21, $22, $23, $24, $30, $34, $44, $91, $92, $93, $94)
FP = $E4
BP = $E6
MP = $E8
IP = $EA
JP = $EC
CN = $EE
; ---- FCB (64 bytes, no programa)
F_ORG = 0
F_ACC = 1
F_RA = 2
F_RL = 4
F_ST = 10
F_KD = 12
F_KL = 14
F_ID = 20
F_MODE = 28
F_SS = 29
F_NS = 31
F_LEN = 32
F_POS = 34
F_CS = 36
F_DT = 37
F_BUF = 38
F_ENT = 39
F_FL = 41
F_LP = 42
F_LL = 44
F_NR = 46
F_FH = 48
F_IB = 50
F_NI = 52
F_ES = 54
F_SZ = 55
F_KO = 57
F_RN = 59
F_WL = 61
F_SK = 63
POOLMX = $FF
 jmp finit
 jmp fcall
 jmp fclall
 jmp fxcal
; ---- variaveis
OPENT: .fill 16,0
PEND: .word 0
TRKC: .byte $FF
; V2.1: topo do reservatorio (pagina); o CALL do disco guarda os quadros de cima para baixo a partir daqui
PLIM: .byte $FF
DECD: .fill 16,0
SPS: .byte 0
OPC: .byte 0
XR: .byte 0
CUR: .word 0
WB: .byte 0
FULL: .byte 0
SN: .word 0
SV: .word 0
RL: .byte 0
BS: .word 0
BL: .byte 0
TB: .byte 0
TL0: .byte 0
TL1: .byte 0
MA: .word 0
MB: .word 0
MR: .word 0
LO: .word 0
HI: .word 0
MID: .word 0
CAX: .byte 0
CLX: .byte 0
SLT: .word 0
HDR: .fill 16,0
NEWF: .byte 0
ONS: .byte 0
OSL: .byte 0
OLDS: .word 0
CNT: .byte 0
LN: .byte 0
LCF: .word 0
LCN: .byte 0
LCS: .word 0
TWS: .byte 0
KEEP: .byte 0
PGX: .byte 0
bitm: .byte 1,2,4,8,16,32,64,128
finit: ldx #15
 lda #0
fi1: sta OPENT,x
 dex
 bpl fi1
 lda #<poolb
 sta PEND
 lda #>poolb
 sta PEND+1
 lda #$FF
 sta TRKC
 sta PLIM
 rts
; ---- despacho: tabela de enderecos-1
fcall: sta OPC
 stx XR
 jsr fcw
 ; V2.5: o FCB volta sempre com o indice principal ativo (tambem depois de erro)
 pha
 lda #0
 jsr act
 pla
 rts
fcw: tsx
 stx SPS
 ldy #F_ORG
 lda (FP),y
 and #3
 cmp #2
 lda #$24
 bcs fc1
 lda #$34
fc1: sta FULL
 lda OPC
 asl a
 tax
 lda optab+1,x
 pha
 lda optab,x
 pha
 rts
optab: .word fopen-1,fclose-1,fread-1,frdk-1,fwrite-1,frewr-1,fdelt-1,fstart-1
; erro: volta direto para quem chamou fcall com A = estado
er92: lda #$92
thr: ldx SPS
 txs
 rts
ioerr: lda #$FF
 sta TRKC
 lda #$30
 jmp thr
; ---- organizacao: A = 0 sequencial, 2 relativo, 3 indexado
gorg: ldy #F_ORG
 lda (FP),y
 and #3
 cmp #1
 bne go1
 lda #0
; Z tem que refletir A: sem isto o sequencial (0) saia com Z=0 e caia no caminho do relativo
go1: and #3
 rts
; ---- setor A do arquivo -> TRKW/SECT
; versao o (TK-DOS 4 com tabela de alocacao): segue a cadeia do arquivo; guarda o ultimo setor achado
; para nao andar a cadeia do comeco a cada setor
lsec: sta LN
 lda FP
 cmp LCF
 bne ls1
 lda FP+1
 cmp LCF+1
 bne ls1
 lda LN
 cmp LCN
 bcc ls1
 sec
 sbc LCN
 tax
 lda LCS
 sta S_CSLO
 lda LCS+1
 sta S_CSHI
 jmp ls2
ls1: ldy #F_SS
 lda (FP),y
 sta S_CSLO
 iny
 lda (FP),y
 sta S_CSHI
 ldx LN
ls2: lda S_TWW
 ; 2 ou mais passos na cadeia: a tabela pode ser lida e voltar a mesma janela; marca para ler a trilha de novo
 cpx #2
 bcc ls2a
 lda #$FE
ls2a: sta TWS
 jsr S_fsec
 beq ls3
 jmp ioerr
ls3: lda S_TWW
 cmp TWS
 beq ls4
 ; a janela da tabela foi lida pela trilha bruta: a trilha guardada nao vale mais
 lda #$FF
 sta TRKC
ls4: lda FP
 sta LCF
 lda FP+1
 sta LCF+1
 lda LN
 sta LCN
 lda S_CSLO
 sta LCS
 sta TL0
 lda S_CSHI
 sta LCS+1
 sta TL1
 lda TL0
 and #15
 sta S_SECT
 lda TL1
 asl a
 asl a
 asl a
 asl a
 sta TB
 lda TL0
 lsr a
 lsr a
 lsr a
 lsr a
 ora TB
 sta S_TRKW
 rts
; le o setor A do arquivo para a pagina X
rdp: stx PGX
 jsr lsec
 ; lsec pode ler a janela da tabela (muda DSTH): pagina de destino depois
 lda PGX
 sta S_DSTH
 lda S_TRKW
 cmp TRKC
 bne rp1
 ldx S_SECT
 lda DECD,x
 beq rp2
rp1: jsr S_seek
 lda #0
 sta S_NIBL
 sta S_NIBH
 jsr S_rdtrack
 bne ioerr
 lda S_TRKW
 sta TRKC
 ldx #15
 lda #0
rp1a: sta DECD,x
 dex
 bpl rp1a
 ; rdtrack usa SECT como rascunho: refaz o setor pedido
 lda TL0
 and #15
 sta S_SECT
rp2: jsr S_decode
 bne ioerr
 ; decode altera o bruto: este setor so pode ser decodificado uma vez
 ldx S_SECT
 lda #1
 sta DECD,x
 rts
; grava o setor A do arquivo a partir da pagina X
wrp: stx PGX
 jsr lsec
 lda PGX
 sta S_ESH
 jsr S_seek
 jsr S_encode
 jsr S_wrsec
 bne ioerr
 lda S_TRKW
 cmp TRKC
 bne wp1
 lda #$FF
 sta TRKC
wp1: rts
; pagina do buffer -> BP
gbuf: ldy #F_BUF
 lda (FP),y
 sta BP+1
 lda #0
 sta BP
 rts
; ---- garante o setor A do arquivo no buffer
getsec: ldy #F_CS
 cmp (FP),y
 beq gs9
 pha
 jsr flush
 pla
 ldy #F_CS
 sta (FP),y
 ldy #F_LEN+1
 cmp (FP),y
 bcc gsrd
 bne gsz
 dey
 lda (FP),y
 beq gsz
 ldy #F_CS
 lda (FP),y
gsrd: pha
 ldy #F_BUF
 lda (FP),y
 tax
 pla
 jmp rdp
gsz: jsr gbuf
 lda #0
 tay
gz1: sta (BP),y
 iny
 bne gz1
gs9: rts
flush: ldy #F_DT
 lda (FP),y
 beq fl9
 lda #0
 sta (FP),y
 ldy #F_BUF
 lda (FP),y
 tax
 ldy #F_CS
 lda (FP),y
 jmp wrp
fl9: rts
; ---- cursor de bytes: rdc le em CUR, wrc grava em CUR (CUR avanca)
rdc: lda CUR+1
 jsr getsec
 jsr gbuf
 ldy CUR
 lda (BP),y
 inc CUR
 bne rc1
 inc CUR+1
rc1: rts
wrc: sta WB
 lda CUR+1
 jsr ensure
 lda CUR+1
wc1: jsr getsec
 jsr gbuf
 ldy CUR
 lda WB
 sta (BP),y
 ldy #F_DT
 lda #1
 sta (FP),y
 inc CUR
 bne wc2
 inc CUR+1
wc2: ldy #F_LEN+1
 lda CUR+1
 cmp (FP),y
 bcc wc9
 bne wc8
 dey
 lda CUR
 cmp (FP),y
 bcc wc9
wc8: ldy #F_LEN
 lda CUR
 sta (FP),y
 iny
 lda CUR+1
 sta (FP),y
wc9: rts
; ---- campo de 16 bits do FCB: ldw Y -> A/X ; stw Y <- A/X
ldw: lda (FP),y
 pha
 iny
 lda (FP),y
 tax
 pla
 rts
stw: sta (FP),y
 iny
 txa
 sta (FP),y
 rts
; CUR <- campo Y
curf: jsr ldw
 sta CUR
 stx CUR+1
 rts
; campo Y <- CUR
fcur: lda CUR
 ldx CUR+1
 jmp stw
; ---- copia CN bytes: arquivo (CUR) -> (MP) ; (MP) -> arquivo
rdrec: lda CN
 ora CN+1
 beq rr9
 jsr rdc
 ldy #0
 sta (MP),y
 jsr imp
 jmp rdrec
rr9: rts
wrrec: lda CN
 ora CN+1
 beq rr9
 ldy #0
 lda (MP),y
 jsr wrc
 jsr imp
 jmp wrrec
imp: inc MP
 bne ip1
 inc MP+1
ip1: lda CN
 bne ip2
 dec CN+1
ip2: dec CN
 rts
; MP <- endereco do registro, CN <- tamanho
mprec: ldy #F_RA
 jsr ldw
 sta MP
 stx MP+1
 ldy #F_RL
 jsr ldw
 sta CN
 stx CN+1
 rts
; ---- multiplicacao 16 x 16 -> MR (C=1 se passou de 16 bits)
mul16: lda #0
 sta MR
 sta MR+1
 ldx #16
ml1: asl MR
 rol MR+1
 bcs mlo
 asl MB
 rol MB+1
 bcc ml2
 lda MR
 clc
 adc MA
 sta MR
 lda MR+1
 adc MA+1
 sta MR+1
 bcs mlo
ml2: dex
 bne ml1
 clc
mlo: rts
; ---- deslocamento da vaga SLT (base 0) -> CUR = 16 + SLT * tamanho
soff: lda SLT
 sta MA
 lda SLT+1
 sta MA+1
 ldy #F_SZ
 jsr ldw
 sta MB
 stx MB+1
 jsr mul16
 bcs sofl
 lda MR
 clc
 adc #16
 sta CUR
 lda MR+1
 adc #0
 sta CUR+1
 bcs sofl
 rts
sofl: lda FULL
 jmp thr
; ================= versao o: o arquivo cresce pela tabela de alocacao do TK-DOS 4
; garante a pagina A do arquivo (F_NS > A): reserva o que falta mais ate 7 de folga (o CLOSE devolve a sobra)
; e liga ao fim da cadeia. Disco cheio de verdade ($77) -> estado FULL
ensure: ldy #F_NS
 cmp (FP),y
 bcc en9
 sta TB
 cmp #255
 beq enf
 lda #254
 sec
 sbc TB
 cmp #7
 bcc en0
 lda #7
en0: sec
 adc TB
 ldy #F_NS
 sec
 sbc (FP),y
 sta CNT
 sta S_NSEC
 jsr S_falloc
 bcc en1
 cmp #$77
 beq enf
 jmp ioerr
enf: lda #$FF
 sta TRKC
 lda FULL
 jmp thr
en1: lda #$FF
 sta TRKC
 ldy #F_NS
 lda (FP),y
 bne en2
 ldy #F_SS
 lda S_SLO
 sta (FP),y
 iny
 lda S_SHI
 sta (FP),y
 jmp en3
en2: lda S_SLO
 sta SV
 lda S_SHI
 sta SV+1
 ldy #F_NS
 lda (FP),y
 sec
 sbc #1
 jsr lsec
 lda TL0
 sta S_TNL
 lda TL1
 sta S_TNH
 lda SV
 sta S_TVL
 lda SV+1
 sta S_TVH
 jsr S_tset
 bne enio
 jsr S_tflush
 bne enio
 lda #$FF
 sta TRKC
en3: ldy #F_NS
 lda (FP),y
 clc
 adc CNT
 sta (FP),y
en9: rts
enio: jmp ioerr
; esquece o ultimo setor achado (arquivo novo ou reaberto no mesmo FCB)
lcinv: lda #0
 sta LCF
 sta LCF+1
 rts
; setores em uso = (LEN + 255) / 256 -> A
usec: ldy #F_LEN
 lda (FP),y
 cmp #1
 iny
 lda (FP),y
 adc #0
 rts
; ================= nome: F_ID -> S_FNAME
mkname: ldy #F_ID
 jsr ldw
 sta MP
 stx MP+1
 ldy #F_ID+2
 jsr ldw
 sta CN
 txa
 beq mn0
 lda #20
 sta CN
mn0: ldx #0
 ldy #0
mn1: cpy CN
 bcs mn3
 cpx #20
 bcs mn3
 lda (MP),y
 and #$7F
 cmp #$20
 beq mn3
 cmp #$61
 bcc mn2
 cmp #$7B
 bcs mn2
 and #$DF
mn2: ora #$80
 sta S_FNAME,x
 inx
 iny
 bne mn1
mn3: cpx #0
 bne mn4
 lda #$30
 jmp thr
mn4: lda #$A0
mn5: cpx #20
 bcs mn6
 sta S_FNAME,x
 inx
 bne mn5
mn6: rts
; ================= OPEN (X = 1 INPUT, 2 OUTPUT, 3 I-O, 4 EXTEND)
fopen: ldy #F_MODE
 lda (FP),y
 beq fo0
 jmp er92
fo0: ldx #0
fo1: lda OPENT+1,x
 beq fo2
 inx
 inx
 cpx #16
 bne fo1
 lda #$93
 jmp thr
fo2: stx OSL
 jsr lcinv
 lda #0
 ldy #F_LEN
fo3: sta (FP),y
 iny
 cpy #F_KO
 bne fo3
 lda OSL
 lsr a
 ora #$60
 ldy #F_BUF
 sta (FP),y
 ldy #F_CS
 lda #$FF
 sta (FP),y
 ; tamanho da vaga e da entrada do indice
 jsr gorg
 cmp #2
 bcc fo4
 ldy #F_RL
 jsr ldw
 sta MA
 stx MA+1
 jsr gorg
 cmp #3
 beq fo3a
 inc MA
 bne fo3a
 inc MA+1
fo3a: ldy #F_SZ
 lda MA
 ldx MA+1
 jsr stw
 ldy #F_KL
 lda (FP),y
 clc
 adc #2
 ldy #F_ES
 sta (FP),y
 ldy #F_KD
 lda (FP),y
 sec
 ldy #F_RA
 sbc (FP),y
 pha
 ldy #F_KD+1
 lda (FP),y
 ldy #F_RA+1
 sbc (FP),y
 tax
 pla
 ldy #F_KO
 jsr stw
fo4: jsr mkname
 lda XR
 cmp #2
 beq fonew
 jsr S_ffind
 bcc foold
 lda XR
 cmp #4
 beq fonew
 lda #$91
 jmp thr
foold: ldy #F_ENT
 lda S_ENTL
 ldx S_ENTH
 jsr stw
 ldy #22
 lda (S_ENTL),y
 ldx #F_SS
 jsr cpe
 ldy #23
 lda (S_ENTL),y
 ldx #F_SS+1
 jsr cpe
 ldy #24
 lda (S_ENTL),y
 ldx #F_NS
 jsr cpe
 ldy #26
 lda (S_ENTL),y
 ldx #F_LEN
 jsr cpe
 ldy #27
 lda (S_ENTL),y
 ldx #F_LEN+1
 jsr cpe
 jsr gorg
 bne fohd
 lda XR
 cmp #4
 bne fowr
 ldy #F_LEN
 jsr ldw
 ldy #F_POS
 jsr stw
 jmp fowr
fohd: jsr rdhdr
fowr: jmp fodn
fonew: jsr S_ffind
 bcs fon1
 jsr S_fdel
 bne fioe
fon1: jsr S_ffree
 bcc fon2
 lda #$30
 jmp thr
fioe: jmp ioerr
fon2: ldy #F_ENT
 lda S_ENTL
 ldx S_ENTH
 jsr stw
 jsr gorg
 beq fon3
 ldy #F_LEN
 lda #16
 sta (FP),y
 ldy #F_IB
 lda PEND
 ldx PEND+1
 jsr stw
fon3: lda #0
 ldy #F_NS
 sta (FP),y
 ; entrada nova no diretorio (na memoria; grava no CLOSE)
 ldy #F_ENT
 jsr ldw
 sta IP
 stx IP+1
 ldy #31
 lda #0
fon4: sta (IP),y
 dey
 bpl fon4
 ldy #19
fon5: lda S_FNAME,y
 sta (IP),y
 dey
 bpl fon5
 ldy #20
 lda #1
 sta (IP),y
fodn: ldx OSL
 lda FP
 sta OPENT,x
 lda FP+1
 sta OPENT+1,x
 lda XR
 ldy #F_MODE
 sta (FP),y
 jsr xopen
 lda #0
 rts
; byte A -> FCB,X
cpe: pha
 txa
 tay
 pla
 sta (FP),y
 rts
; ---- cabecalho de relativo/indexado: le 16 bytes, confere e carrega o indice
rdhdr: ldy #F_LEN+1
 lda (FP),y
 bne rh0
 dey
 lda (FP),y
 cmp #16
 bcs rh0
 lda #$94
 jmp thr
rh0: lda #0
 sta CUR
 sta CUR+1
 ldx #0
rh1: stx CAX+0
 jsr rdc
 ldx CAX
 sta HDR,x
 inx
 cpx #16
 bne rh1
 ; HDR: +0 'R'/'I', +1 'L'/'X', +2,3 tam. registro, +4 tam. chave, +5,6 pos. chave, +7,8 vagas, +9,10 livres, +11,12 indice
 jsr gorg
 cmp #3
 lda #$52
 ldx #$4C
 bcc rh2
 lda #$49
 ldx #$58
rh2: cmp HDR
 bne rhbad
 cpx HDR+1
 bne rhbad
 ldy #F_RL
 lda (FP),y
 cmp HDR+2
 bne rhbad
 iny
 lda (FP),y
 cmp HDR+3
 bne rhbad
 ldy #F_NR
 lda HDR+7
 ldx HDR+8
 jsr stw
 ldy #F_FH
 lda HDR+9
 ldx HDR+10
 jsr stw
 ldy #F_NI
 lda HDR+11
 ldx HDR+12
 jsr stw
 ; LEN logico = 16 + vagas * tamanho
 ldy #F_NR
 jsr ldw
 sta SLT
 stx SLT+1
 jsr soff
 lda CUR
 pha
 lda CUR+1
 pha
 jsr gorg
 cmp #3
 bne rh9
 jsr rhix
rh9: pla
 sta CUR+1
 pla
 sta CUR
 ldy #F_LEN
 jmp fcur
rhbad: lda #$94
 jmp thr
rhix: ldy #F_KL
 lda (FP),y
 cmp HDR+4
 bne rhbad
 ; carrega o indice (NI * ES bytes a partir de CUR) no fim do reservatorio
 ldy #F_IB
 lda PEND
 ldx PEND+1
 jsr stw
 jsr nibs
 lda PEND
 sta IP
 clc
 adc CN
 sta MA
 lda PEND+1
 sta IP+1
 adc CN+1
 bcs rhfu
 cmp PLIM
 bcs rhfu
 sta MA+1
rh5: lda CN
 ora CN+1
 beq rh6
 jsr rdc
 ldy #0
 sta (IP),y
 inc IP
 bne rh5a
 inc IP+1
rh5a: lda CN
 bne rh5b
 dec CN+1
rh5b: dec CN
 jmp rh5
rh6: lda MA
 sta PEND
 lda MA+1
 sta PEND+1
 rts
rhfu: lda #$93
 jmp thr
; CN <- NI * ES (bytes do indice)
nibs: ldy #F_NI
 jsr ldw
 sta MA
 stx MA+1
 ldy #F_ES
 lda (FP),y
 sta MB
 lda #0
 sta MB+1
 jsr mul16
 lda MR
 sta CN
 lda MR+1
 sta CN+1
 rts
; ================= CLOSE
fclose: ldy #F_MODE
 lda (FP),y
 bne fcl0
 jmp er92
fcl0: cmp #2
 bcs fcl1
 jmp fcl8
fcl1: jsr gorg
 beq fcl5
 ; relativo/indexado: indice depois das vagas e cabecalho
 ldy #F_NR
 jsr ldw
 sta SLT
 stx SLT+1
 jsr soff
 jsr gorg
 cmp #3
 bne fcl3
 jsr nibs
 ldy #F_IB
 jsr ldw
 sta MP
 stx MP+1
 jsr wrrec
fcl3: ldy #F_LEN
 jsr fcur
 lda #0
 sta CUR
 sta CUR+1
 jsr gorg
 cmp #3
 lda #$52
 ldx #$4C
 bcc fcl4
 lda #$49
 ldx #$58
fcl4: sta HDR
 stx HDR+1
 ldy #F_RL
 lda (FP),y
 sta HDR+2
 iny
 lda (FP),y
 sta HDR+3
 ldy #F_KL
 lda (FP),y
 sta HDR+4
 ldy #F_KO
 lda (FP),y
 sta HDR+5
 iny
 lda (FP),y
 sta HDR+6
 ldy #F_NR
 lda (FP),y
 sta HDR+7
 iny
 lda (FP),y
 sta HDR+8
 ldy #F_FH
 lda (FP),y
 sta HDR+9
 iny
 lda (FP),y
 sta HDR+10
 ldy #F_NI
 lda (FP),y
 sta HDR+11
 iny
 lda (FP),y
 sta HDR+12
 lda #0
 sta HDR+13
 sta HDR+14
 sta HDR+15
 ldx #0
fcl4a: stx CAX
 lda HDR,x
 jsr wrc
 ldx CAX
 inx
 cpx #16
 bne fcl4a
fcl5: jsr flush
 ; devolve os setores que sobraram (fim da cadeia) e atualiza a entrada
 jsr usec
 bne fcl6
 lda #1
fcl6: sta KEEP
 sec
 sbc #1
 pha
 jsr ensure
 pla
 ldy #F_NS
 tax
 inx
 txa
 cmp (FP),y
 beq fcl7
 txa
 sec
 sbc #1
 jsr lsec
 lda TL0
 sta S_TNL
 lda TL1
 sta S_TNH
 jsr S_tget
 bne enio
 lda S_TVL
 sta S_SLO
 lda S_TVH
 sta S_SHI
 lda TL0
 sta S_TNL
 lda TL1
 sta S_TNH
 lda #$FF
 sta S_TVL
 lda #$0F
 sta S_TVH
 jsr S_tset
 bne enio
 lda #255
 sta S_NSEC
 jsr S_ffreec
 bne enio
 lda #$FF
 sta TRKC
fcl7: lda KEEP
 ldy #F_NS
 sta (FP),y
 jsr lcinv
 ldy #F_ENT
 jsr ldw
 sta IP
 stx IP+1
 ldy #F_SS
 lda (FP),y
 ldy #22
 sta (IP),y
 ldy #F_SS+1
 lda (FP),y
 ldy #23
 sta (IP),y
 ldy #F_NS
 lda (FP),y
 ldy #24
 sta (IP),y
 ldy #F_LEN
 lda (FP),y
 ldy #26
 sta (IP),y
 ldy #F_LEN+1
 lda (FP),y
 ldy #27
 sta (IP),y
 jsr S_flush1
 bne fcle
 lda IP+1
 jsr S_flushpg
 bne fcle
fcl8: jsr gorg
 cmp #3
 bne fcl9
 ; tira o indice do reservatorio
 jsr nibs
 ldy #F_IB
 jsr ldw
 sta IP
 stx IP+1
 jsr pdel
 ; V2.5: tira tambem os indices alternativos
 jsr hasx
 bne fcl9
 ldx #1
fcx1: stx XJ
 jsr gext
 lda sltb-1,x
 clc
 adc #5
 tay
 lda (BP),y
 sta IP
 iny
 lda (BP),y
 sta IP+1
 iny
 lda (BP),y
 sta MA
 iny
 lda (BP),y
 sta MA+1
 iny
 lda (BP),y
 sta MB
 lda #0
 sta MB+1
 jsr mul16
 lda MR
 sta CN
 lda MR+1
 sta CN+1
 jsr pdel
 ldx XJ
 inx
 cpx #3
 bne fcx1
fcl9: ldx #0
fcla: lda OPENT,x
 cmp FP
 bne fclb
 lda OPENT+1,x
 cmp FP+1
 bne fclb
 lda #0
 sta OPENT,x
 sta OPENT+1,x
fclb: inx
 inx
 cpx #16
 bne fcla
 lda #0
 ldy #F_MODE
 sta (FP),y
 rts
fcle: jmp ioerr
; fecha todos (STOP RUN)
fclall: ldx #0
ca1: stx CLX
 lda OPENT+1,x
 beq ca2
 sta FP+1
 lda OPENT,x
 sta FP
 jsr ca3
 ldx CLX
 lda #0
 sta OPENT,x
 sta OPENT+1,x
 ldy #F_MODE
 sta (FP),y
ca2: ldx CLX
 inx
 inx
 cpx #16
 bne ca1
 rts
ca3: tsx
 stx SPS
 lda #$34
 sta FULL
 jmp fclose
; ================= reservatorio de indices (RAM sob a ROM)
; abre CN bytes em IP (desloca o resto para cima) e acerta os outros indices
pins: lda PEND
 clc
 adc CN
 sta MA
 lda PEND+1
 adc CN+1
 bcs pful
 cmp PLIM
 bcs pful
 sta MA+1
 ; copia de tras para frente: [IP, PEND) -> [IP+CN, ...)
 lda PEND
 sta JP
 lda PEND+1
 sta JP+1
 lda MA
 sta BP
 lda MA+1
 sta BP+1
pi1: lda JP
 cmp IP
 bne pi2
 lda JP+1
 cmp IP+1
 beq pi3
pi2: lda JP
 bne pi2a
 dec JP+1
pi2a: dec JP
 lda BP
 bne pi2b
 dec BP+1
pi2b: dec BP
 ldy #0
 lda (JP),y
 sta (BP),y
 jmp pi1
pi3: lda MA
 sta PEND
 lda MA+1
 sta PEND+1
 lda #0
 jmp padj
pful: lda #$93
 jmp thr
; fecha CN bytes em IP (desloca o resto para baixo)
pdel: lda IP
 clc
 adc CN
 sta JP
 lda IP+1
 adc CN+1
 sta JP+1
 lda IP
 sta BP
 lda IP+1
 sta BP+1
pd1: lda JP
 cmp PEND
 bne pd2
 lda JP+1
 cmp PEND+1
 beq pd3
pd2: ldy #0
 lda (JP),y
 sta (BP),y
 inc JP
 bne pd2a
 inc JP+1
pd2a: inc BP
 bne pd1
 inc BP+1
 jmp pd1
pd3: lda BP
 sta PEND
 lda BP+1
 sta PEND+1
 lda #1
; acerta F_IB dos outros arquivos indexados abertos cujo indice fica depois do deste (A=0 soma CN, 1 subtrai)
padj: sta WB
 ldx #0
pa1: stx CAX
 lda OPENT+1,x
 beq pa9
 sta JP+1
 lda OPENT,x
 sta JP
 ldy #F_ORG
 lda (JP),y
 and #3
 cmp #3
 bne pa9
 ldy #F_MODE
 lda (JP),y
 beq pa9
 lda JP
 cmp FP
 bne pa2
 lda JP+1
 cmp FP+1
 beq pa4
pa2: ldy #F_IB
 jsr pone
 ; V2.5: indices alternativos guardados na extensao (do proprio arquivo tambem: o ativo esta no FCB)
pa4: ldy #F_ORG
 lda (JP),y
 and #$20
 beq pa9
 ldy #19
 lda (JP),y
 tax
 dey
 lda (JP),y
 sta JP
 stx JP+1
 ldy #8
 jsr pone
 ldy #18
 jsr pone
pa9: ldx CAX
 inx
 inx
 cpx #16
 bne pa1
 rts
; acerta o endereco (JP),y: soma CN (WB=0) ou subtrai (WB=1) se fica depois de IP
pone: lda (JP),y
 sta MA
 iny
 lda (JP),y
 sta MA+1
 dey
 lda MA
 cmp IP
 lda MA+1
 sbc IP+1
 bcc po9
 lda WB
 bne po3a
 lda MA
 clc
 adc CN
 sta (JP),y
 iny
 lda MA+1
 adc CN+1
 sta (JP),y
 rts
po3a: lda MA
 cmp IP
 bne po3
 lda MA+1
 cmp IP+1
 beq po9
po3: lda MA
 sec
 sbc CN
 sta (JP),y
 iny
 lda MA+1
 sbc CN+1
 sta (JP),y
po9: rts
; endereco da entrada MID do indice -> IP
eadr: lda MID
 sta MA
 lda MID+1
 sta MA+1
 ldy #F_ES
 lda (FP),y
 sta MB
 lda #0
 sta MB+1
 jsr mul16
 ldy #F_IB
 lda (FP),y
 clc
 adc MR
 sta IP
 iny
 lda (FP),y
 adc MR+1
 sta IP+1
 rts
; JP <- endereco da chave no registro
kadr: ldy #F_RA
 lda (FP),y
 ldy #F_KO
 clc
 adc (FP),y
 sta JP
 ldy #F_RA+1
 lda (FP),y
 ldy #F_KO+1
 adc (FP),y
 sta JP+1
 rts
; compara a chave do registro (JP) com a entrada IP: C=1 e Z=1 igual; C=1 Z=0 chave maior; C=0 menor
kcmp: ldy #F_KL
 lda (FP),y
 sta CNT
 ldy #0
kc1: lda (JP),y
 cmp (IP),y
 bne kc9
 iny
 cpy CNT
 bne kc1
 lda #0
 cmp #0
kc9: rts
; busca binaria: MID = primeira entrada >= chave ; C=1 se igual
bsrch: jsr kadr
 lda #0
 sta LO
 sta LO+1
 ldy #F_NI
 jsr ldw
 sta HI
 stx HI+1
bs1: lda LO
 cmp HI
 bne bs2
 lda LO+1
 cmp HI+1
 beq bs5
bs2: lda LO
 clc
 adc HI
 sta MID
 lda LO+1
 adc HI+1
 ror a
 sta MID+1
 ror MID
 jsr eadr
 jsr kcmp
 beq bs3
 bcc bs3
 ; chave maior: LO = MID + 1
 lda MID
 clc
 adc #1
 sta LO
 lda MID+1
 adc #0
 sta LO+1
 jmp bs1
bs3: lda MID
 sta HI
 lda MID+1
 sta HI+1
 jmp bs1
bs5: lda LO
 sta MID
 lda LO+1
 sta MID+1
 ; igual?
 ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs bs6
 jsr eadr
 jsr kcmp
 bne bs6
 sec
 rts
bs6: clc
 rts
; vaga da entrada IP -> SLT (base 0)
eslot: ldy #F_KL
 lda (FP),y
 tay
 lda (IP),y
 sec
 sbc #1
 sta SLT
 iny
 lda (IP),y
 sbc #0
 sta SLT+1
 rts
; ================= READ sequencial / NEXT (op 2)
fread: jsr cmrd
 jsr gorg
 beq rsq
 cmp #2
 beq rrl
 jmp rix
; ---- sequencial (linhas terminadas em $0D)
rsq: ldy #F_POS
 jsr curf
 ldy #F_LEN
 lda CUR
 cmp (FP),y
 iny
 lda CUR+1
 sbc (FP),y
 bcc rs1
 lda #$10
 rts
rs1: ldy #F_LP
 jsr fcur
 jsr mprec
 lda #0
 sta WB
rs2: ldy #F_LEN
 lda CUR
 cmp (FP),y
 iny
 lda CUR+1
 sbc (FP),y
 bcs rs6
 ldy #F_ORG
 lda (FP),y
 and #$40
 beq rs3
 ; binario: le o tamanho exato e depois o $0D
 lda CN
 ora CN+1
 beq rs2b
 jsr rdc
 ldy #0
 sta (MP),y
 jsr imp
 jmp rs2
rs2b: jsr rdc
 inc WB
 jmp rs6
rs3: jsr rdc
 and #$7F
 cmp #$0D
 bne rs3a
 inc WB
 jmp rs6
rs3a: ldx CN
 bne rs4
 ldx CN+1
 beq rs2
rs4: ldy #0
 sta (MP),y
 jsr imp
 jmp rs2
rs6: ; completa com espacos
 lda CN
 ora CN+1
 beq rs7
 lda #$20
 ldy #0
 sta (MP),y
 jsr imp
 jmp rs6
rs7: ldy #F_POS
 jsr fcur
 ldy #F_LP
 lda CUR
 sec
 sbc (FP),y
 sta MA
 iny
 lda CUR+1
 sbc (FP),y
 tax
 lda MA
 sec
 sbc WB
 bcs rs8
 dex
rs8: ldy #F_LL
 jsr stw
rok: ldy #F_FL
 lda #1
 sta (FP),y
 lda #0
 rts
; READ exige INPUT ou I-O
cmrd: ldy #F_FL
 lda #0
 sta (FP),y
 ldy #F_MODE
 lda (FP),y
 cmp #1
 beq cm9
 cmp #3
 bne cmer
cm9: rts
cmer: jmp er92
; ---- relativo: proxima vaga ocupada a partir de F_POS
rrl: ldy #F_POS
 jsr ldw
 sta SLT
 stx SLT+1
rl1: ldy #F_NR
 lda SLT
 cmp (FP),y
 iny
 lda SLT+1
 sbc (FP),y
 bcc rl2
 lda #$10
 rts
rl2: jsr soff
 jsr rdc
 cmp #1
 beq rl3
 inc SLT
 bne rl1
 inc SLT+1
 jmp rl1
; le a vaga SLT (CUR depois da marca) para o registro; RN = SLT+1, POS = SLT+1, LP = SLT
rl3: jsr mprec
 jsr rdrec
rlok: ldy #F_LP
 lda SLT
 ldx SLT+1
 jsr stw
 inc SLT
 bne rl4
 inc SLT+1
rl4: ldy #F_POS
 lda SLT
 ldx SLT+1
 jsr stw
 ldy #F_RN
 lda SLT
 jsr stw
 jmp rok
; ---- indexado: entrada F_POS do indice
rix: jsr hasx
 bne rix0
 jsr getkr
 jsr act
rix0: ldy #F_POS
 jsr ldw
 sta MID
 stx MID+1
 ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcc ri1
 lda #$10
 rts
ri1: jsr eadr
rix2: jsr eslot
 jsr soff
 jsr mprec
 jsr rdrec
 ldy #F_LP
 lda MID
 ldx MID+1
 jsr stw
 inc MID
 bne ri2
 inc MID+1
ri2: ldy #F_POS
 lda MID
 ldx MID+1
 jsr stw
 jmp rok
; ================= READ com chave (op 3)
frdk: jsr cmrd
 jsr gorg
 cmp #3
 beq rk3
 jsr rnslt
 bcs rk23
 jsr soff
 jsr rdc
 cmp #1
 bne rk23
 jmp rl3
rk3: jsr keyref
 jsr bsrch
 bcc rk23
 jmp rix2
rk23: lda #$23
 rts
; SLT <- RN - 1 ; C=1 se RN = 0 ou passa das vagas
rnslt: ldy #F_RN
 lda (FP),y
 sec
 sbc #1
 sta SLT
 iny
 lda (FP),y
 sbc #0
 sta SLT+1
 bcc rn9
 ldy #F_NR
 lda SLT
 cmp (FP),y
 iny
 lda SLT+1
 sbc (FP),y
 rts
rn9: sec
 rts
; ================= WRITE (op 4)
fwrite: ldy #F_FL
 lda #0
 sta (FP),y
 jsr gorg
 bne wr1
 ; sequencial: OUTPUT ou EXTEND
 ldy #F_MODE
 lda (FP),y
 cmp #2
 beq ws1
 cmp #4
 beq ws1
wrer: jmp er92
ws1: ldy #F_POS
 jsr curf
 jsr wlen
 jsr wrrec
 lda #$0D
 jsr wrc
 ldy #F_POS
 jsr fcur
 lda #0
 rts
; tamanho a gravar: F_WL (texto sem os espacos do fim); MP = registro
wlen: ldy #F_RA
 jsr ldw
 sta MP
 stx MP+1
 ldy #F_WL
 jsr ldw
 sta CN
 stx CN+1
 ldy #F_ORG
 lda (FP),y
 and #$40
 bne wl9
wl1: lda CN
 ora CN+1
 beq wl9
 lda MP
 clc
 adc CN
 sta BP
 lda MP+1
 adc CN+1
 sta BP+1
 lda BP
 bne wl2
 dec BP+1
wl2: dec BP
 ldy #0
 lda (BP),y
 cmp #$20
 bne wl9
 lda CN
 bne wl3
 dec CN+1
wl3: dec CN
 jmp wl1
wl9: rts
; relativo/indexado: OUTPUT ou I-O
wr1: ldy #F_MODE
 lda (FP),y
 cmp #2
 beq wr2
 cmp #3
 bne wrer
wr2: jsr gorg
 cmp #3
 beq wix
 ; relativo
 ldy #F_ACC
 lda (FP),y
 bne wr3
 ldy #F_NR
 jsr ldw
 sta SLT
 stx SLT+1
 jmp wr5
wr3: ldy #F_RN
 lda (FP),y
 sec
 sbc #1
 sta SLT
 iny
 lda (FP),y
 sbc #0
 sta SLT+1
 bcs wr4
wr24: lda #$24
 rts
wr4: ldy #F_NR
 lda SLT
 cmp (FP),y
 iny
 lda SLT+1
 sbc (FP),y
 bcs wr6
 jsr soff
 jsr rdc
 cmp #1
 bne wr5
 lda #$22
 rts
; vagas vazias entre NR e SLT
wr6: ldy #F_NR
 jsr ldw
 sta MID
 stx MID+1
wr7: lda MID
 cmp SLT
 bne wr8
 lda MID+1
 cmp SLT+1
 beq wr5
wr8: lda SLT
 pha
 lda SLT+1
 pha
 lda MID
 sta SLT
 lda MID+1
 sta SLT+1
 jsr soff
 lda #0
 jsr wrc
 pla
 sta SLT+1
 pla
 sta SLT
 inc MID
 bne wr7
 inc MID+1
 jmp wr7
wr5: jsr soff
 lda #1
 jsr wrc
 jsr mprec
 jsr wrrec
 ; NR = max(NR, SLT+1)
 ldy #F_NR
 lda SLT
 cmp (FP),y
 iny
 lda SLT+1
 sbc (FP),y
 bcc wr9
 lda SLT
 clc
 adc #1
 pha
 lda SLT+1
 adc #0
 tax
 pla
 ldy #F_NR
 jsr stw
wr9: jmp rlok2
; LP = SLT, RN = SLT+1 (sem marcar leitura)
rlok2: ldy #F_LP
 lda SLT
 ldx SLT+1
 jsr stw
 lda SLT
 clc
 adc #1
 pha
 lda SLT+1
 adc #0
 tax
 pla
 ldy #F_RN
 jsr stw
 lda #0
 rts
; ---- indexado
wix: jsr bsrch
 bcc wx1
 lda #$22
 rts
wx1: ldy #F_ACC
 lda (FP),y
 bne wx2
 ; acesso sequencial: chaves em ordem crescente
 ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs wx2
 lda #$21
 rts
wx2: ; cabe? 16 + (NR+1)*SZ + (NI+1)*ES <= NS*256
 ldy #F_NR
 jsr ldw
 sta SLT
 stx SLT+1
 inc SLT
 bne wx3
 inc SLT+1
wx3: jsr soff
 ldy #F_NI
 jsr ldw
 clc
 adc #1
 sta MA
 txa
 adc #0
 sta MA+1
 ldy #F_ES
 lda (FP),y
 sta MB
 lda #0
 sta MB+1
 jsr mul16
 bcs wxf
 lda CUR
 clc
 adc MR
 lda CUR+1
 adc MR+1
 bcs wxf
 jsr ensure
 jmp wx4
wxf: lda #$24
 rts
wx4: ; vaga: da lista de livres ou nova
 ldy #F_FH
 jsr ldw
 sta SLT
 stx SLT+1
 ora SLT+1
 beq wx5
 lda SLT
 bne wx4a
 dec SLT+1
wx4a: dec SLT
 jsr soff
 jsr rdc
 pha
 jsr rdc
 tax
 pla
 ldy #F_FH
 jsr stw
 jmp wx6
wx5: ldy #F_NR
 jsr ldw
 sta SLT
 stx SLT+1
 clc
 adc #1
 bcc wx5a
 inx
wx5a: ldy #F_NR
 jsr stw
wx6: jsr soff
 jsr mprec
 jsr wrrec
 jsr ient
wx9: ldy #F_LP
 lda MID
 ldx MID+1
 jsr stw
 jsr hasx
 bne wx9b
 lda #0
 jsr alto
wx9b: lda #0
 rts
; ================= REWRITE (op 5) e DELETE (op 6): exigem I-O
cmio: ldy #F_MODE
 lda (FP),y
 cmp #3
 beq cio1
 jmp er92
cio1: rts
; leitura anterior valida (acesso sequencial)
lastrd: ldy #F_FL
 lda (FP),y
 and #1
 bne lr1
 jmp er92
lr1: lda #0
 sta (FP),y
 rts
frewr: jsr cmio
 jsr gorg
 bne rw1
 ; sequencial: grava por cima da linha lida (mesmo tamanho)
 jsr lastrd
 jsr wlen
 ldy #F_LL
 lda (FP),y
 cmp CN
 iny
 lda (FP),y
 sbc CN+1
 bcs rw0
 lda #$44
 rts
rw0: ldy #F_LP
 jsr curf
 jsr wrrec
 ; completa com espacos ate o tamanho antigo
 ldy #F_LP
 lda (FP),y
 ldy #F_LL
 clc
 adc (FP),y
 sta MA
 ldy #F_LP+1
 lda (FP),y
 ldy #F_LL+1
 adc (FP),y
 sta MA+1
rw0a: lda CUR
 cmp MA
 bne rw0b
 lda CUR+1
 cmp MA+1
 beq rw0c
rw0b: lda #$20
 jsr wrc
 jmp rw0a
rw0c: lda #0
 rts
rw1: jsr fslot
 bcc rw2
 rts
rw2: jsr gorg
 cmp #3
 beq rw3
 inc CUR
 bne rw3
 inc CUR+1
rw3: jsr mprec
 jsr wrrec
 jsr hasx
 bne rw4
 lda #2
 jsr alto
rw4: lda #0
 rts
; acha a vaga do REWRITE/DELETE: SLT e CUR = inicio da vaga; MID = entrada (indexado). C=1 -> A = estado
fslot: ldy #F_ACC
 lda (FP),y
 bne fs3
 ; acesso sequencial: a ultima lida
 jsr lastrd
 ; V2.5: lida por chave alternativa: acha pela chave principal do registro
 jsr hasx
 bne fsq
 jsr getkr
 bne fs4
fsq: ldy #F_LP
 jsr ldw
 sta SLT
 stx SLT+1
 sta MID
 stx MID+1
 jsr gorg
 cmp #3
 bne fs5
 jsr eadr
 jsr kadr
 jsr kcmp
 beq fs2
 lda #$21
 sec
 rts
fs2: jsr eslot
 jmp fs5
fs3: jsr gorg
 cmp #3
 beq fs4
 jsr rnslt
 bcs fs23
 jsr soff
 jsr rdc
 cmp #1
 bne fs23
 jmp fs5
fs4: jsr bsrch
 bcc fs23
 jsr eslot
fs5: jsr soff
 clc
 rts
fs23: lda #$23
 sec
 rts
fdelt: jsr cmio
 jsr gorg
 bne dl1
 jmp er92
dl1: jsr fslot
 bcc dl2
 rts
dl2: jsr gorg
 cmp #3
 beq dl3
 lda #0
 jsr wrc
 lda #0
 rts
dl3: ; vaga para a lista de livres
 ldy #F_FH
 lda (FP),y
 jsr wrc
 ldy #F_FH+1
 lda (FP),y
 jsr wrc
 lda SLT
 clc
 adc #1
 pha
 lda SLT+1
 adc #0
 tax
 pla
 ldy #F_FH
 jsr stw
 jsr edel
 jsr hasx
 bne dl5
 lda #1
 jsr alto
dl5: lda #0
 rts
; ---- V2.5: tira a entrada MID do indice ativo
edel: jsr eadr
 ldy #F_ES
 lda (FP),y
 sta CN
 lda #0
 sta CN+1
 jsr pdel
 ldy #F_NI
 jsr ldw
 sec
 sbc #1
 bcs dl4
 dex
dl4: ldy #F_NI
 jsr stw
 jsr iskr
 bne dl5i
 ldy #F_POS
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs dl5i
 ldy #F_POS
 jsr ldw
 sec
 sbc #1
 bcs dl4a
 dex
dl4a: ldy #F_POS
 jsr stw
dl5i: rts

; ================= START (op 7): F_SK 0 =, 1 >, 2 >= (NOT LESS)
fstart: jsr cmrd
 jsr gorg
 bne st1
 jmp er92
st1: cmp #3
 beq st5
 ; relativo
 ldy #F_RN
 lda (FP),y
 sec
 sbc #1
 sta SLT
 iny
 lda (FP),y
 sbc #0
 sta SLT+1
 bcs st1a
 lda #0
 sta SLT
 sta SLT+1
 ldy #F_SK
 lda (FP),y
 beq st23
 jmp st2
st1a: ldy #F_SK
 lda (FP),y
 cmp #1
 bne st2
 inc SLT
 bne st2
 inc SLT+1
st2: ldy #F_NR
 lda SLT
 cmp (FP),y
 iny
 lda SLT+1
 sbc (FP),y
 bcs st23
 jsr soff
 jsr rdc
 cmp #1
 beq st4
 ldy #F_SK
 lda (FP),y
 beq st23
 inc SLT
 bne st2
 inc SLT+1
 jmp st2
st4: ldy #F_POS
 lda SLT
 ldx SLT+1
 jsr stw
 lda #0
 rts
st23: lda #$23
 rts
st5: jsr keyref
 ldy #F_SK
 lda (FP),y
 and #3
 sta (FP),y
 jsr bsrch
 bcc st6
 ldy #F_SK
 lda (FP),y
 cmp #1
 bne st7
 ; V2.5: > pula todas as iguais (chave alternativa repete)
 jsr skeq
 jmp st7
st6: ldy #F_SK
 lda (FP),y
 beq st23
st7: ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs st23
 ldy #F_POS
 lda MID
 ldx MID+1
 jsr stw
 lda #0
 rts
; ---- V2.5: entrada nova (chave do registro, vaga SLT) na posicao MID do indice ativo
ient: jsr eadr
 ldy #F_ES
 lda (FP),y
 sta CN
 lda #0
 sta CN+1
 jsr pins
 jsr kadr
 ldy #F_KL
 lda (FP),y
 sta CNT
 ldy #0
wx7: lda (JP),y
 sta (IP),y
 iny
 cpy CNT
 bne wx7
 lda SLT
 clc
 adc #1
 sta (IP),y
 iny
 lda SLT+1
 adc #0
 sta (IP),y
 ldy #F_NI
 jsr ldw
 clc
 adc #1
 bcc wx8
 inx
wx8: ldy #F_NI
 jsr stw
 ; POS anda se a entrada nova ficou antes (so no indice da chave de referencia)
 jsr iskr
 bne wx9i
 ldy #F_POS
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs wx9i
 ldy #F_POS
 jsr ldw
 clc
 adc #1
 bcc wx8a
 inx
wx8a: ldy #F_POS
 jsr stw
wx9i: rts
; ================= V2.5: chaves alternativas (ALTERNATE RECORD KEY)
; bit 5 da organizacao: o FCB+18,19 aponta a extensao (23 bytes): +0 indice ativo (0 principal, 1/2),
; +1 chave de referencia, +2 quantas, +3 e +13: tamanho, endereco no programa, desloc., inicio, entradas, tam. entrada.
; Os indices alternativos ficam so na memoria (refeitos no OPEN lendo os registros); o arquivo nao muda.
; O indice ativo fica nos campos do FCB (as rotinas do principal servem para os outros); a vaga troca com ele.
XK: .byte 0
XJ: .byte 0
XO: .byte 0
SB: .byte 0
IXI: .word 0
XT2: .word 0
sltb: .byte 3,13
soft: .byte 0,3,4,5,6,7,8,9
ftab: .byte F_KL,F_KO,F_KO+1,F_IB,F_IB+1,F_NI,F_NI+1,F_ES
; Z=1 se indexado com chave alternativa
hasx: ldy #F_ORG
 lda (FP),y
 and #$23
 cmp #$23
 rts
gext: ldy #18
 lda (FP),y
 sta BP
 iny
 lda (FP),y
 sta BP+1
 rts
getkr: jsr gext
 ldy #1
 lda (BP),y
 rts
; Z=1 se o indice ativo e o da chave de referencia (ou nao ha alternativa)
iskr: jsr hasx
 bne ik1
 jsr gext
 ldy #0
 lda (BP),y
 iny
 cmp (BP),y
 rts
ik1: lda #0
 rts
; troca os campos do FCB com a vaga X (1/2)
swp: lda sltb-1,x
 sta SB
 jsr gext
 ldx #7
sw1: lda SB
 clc
 adc soft,x
 tay
 lda (BP),y
 pha
 ldy ftab,x
 lda (FP),y
 pha
 lda SB
 clc
 adc soft,x
 tay
 pla
 sta (BP),y
 ldy ftab,x
 pla
 sta (FP),y
 dex
 bpl sw1
 rts
; ativa o indice A (0 principal)
act: sta XK
 jsr hasx
 bne ac9
 jsr gext
 ldy #0
 lda (BP),y
 cmp XK
 beq ac9
 tax
 beq ac1
 jsr swp
ac1: ldx XK
 beq ac2
 jsr swp
ac2: jsr gext
 lda XK
 ldy #0
 sta (BP),y
ac9: rts
; READ com chave / START: chave de referencia vem nos bits 4-5 do F_SK
keyref: jsr hasx
 bne kr9
 ldy #F_SK
 lda (FP),y
 lsr a
 lsr a
 lsr a
 lsr a
 pha
 jsr gext
 pla
 ldy #1
 sta (BP),y
 jsr act
kr9: rts
; MID anda enquanto a entrada for igual a chave (JP)
skeq: ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs sk9
 jsr eadr
 jsr kcmp
 bne sk9
 inc MID
 bne skeq
 inc MID+1
 jmp skeq
sk9: rts
; entrada nova no indice ativo: entre as iguais, pela ordem da vaga (= ordem em que foram gravadas,
; enquanto nao houver vaga reaproveitada depois de DELETE)
ains: jsr bsrch
ai1: ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs ai9
 jsr eadr
 jsr kcmp
 bne ai9
 ldy #F_KL
 lda (FP),y
 tay
 lda SLT
 cmp (IP),y
 iny
 lda SLT+1
 sbc (IP),y
 bcc ai9
 inc MID
 bne ai1
 inc MID+1
 jmp ai1
ai9: jmp ient
; tira do indice ativo a entrada da vaga SLT
adel: lda SLT
 clc
 adc #1
 sta XT2
 lda SLT+1
 adc #0
 sta XT2+1
 lda #0
 sta MID
 sta MID+1
ad1: ldy #F_NI
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs ad9
 jsr eadr
 ldy #F_KL
 lda (FP),y
 tay
 lda (IP),y
 cmp XT2
 bne ad2
 iny
 lda (IP),y
 cmp XT2+1
 bne ad2
 jmp edel
ad2: inc MID
 bne ad1
 inc MID+1
 jmp ad1
ad9: rts
; em cada indice alternativo: A=0 poe, 1 tira, 2 tira e poe (REWRITE)
alto: sta XO
 lda #1
ao1: sta XJ
 jsr act
 lda XO
 beq ao3
 jsr adel
 lda XO
 cmp #2
 bne ao4
ao3: jsr ains
ao4: jsr gext
 ldy #2
 lda (BP),y
 cmp XJ
 beq ao8
 inc XJ
 lda XJ
 bne ao1
ao8: lda #0
 jmp act
; OPEN: prepara as vagas e monta os indices alternativos lendo cada registro
xopen: jsr hasx
 bne xo9
 jsr gext
 ldy #0
 tya
 sta (BP),y
 iny
 sta (BP),y
 ldx #1
xo1: stx XJ
 lda sltb-1,x
 sta SB
 ldy #F_RA
 lda (FP),y
 sta MA
 iny
 lda (FP),y
 sta MA+1
 ldy SB
 iny
 lda (BP),y
 sec
 sbc MA
 pha
 iny
 lda (BP),y
 sbc MA+1
 iny
 iny
 sta (BP),y
 dey
 pla
 sta (BP),y
 iny
 iny
 lda PEND
 sta (BP),y
 iny
 lda PEND+1
 sta (BP),y
 iny
 lda #0
 sta (BP),y
 iny
 sta (BP),y
 ldy SB
 lda (BP),y
 clc
 adc #2
 pha
 lda SB
 clc
 adc #9
 tay
 pla
 sta (BP),y
 ldx XJ
 inx
 cpx #3
 bne xo1
 lda #0
 sta IXI
 sta IXI+1
xo2: ldy #F_NI
 lda IXI
 cmp (FP),y
 iny
 lda IXI+1
 sbc (FP),y
 bcs xo9
 lda IXI
 sta MID
 lda IXI+1
 sta MID+1
 jsr eadr
 jsr eslot
 jsr soff
 jsr mprec
 jsr rdrec
 lda #0
 jsr alto
 inc IXI
 bne xo2
 inc IXI+1
 jmp xo2
xo9: rts
; ================= V2.1: CALL do disco (fxcal, $C209). A/X = bloco do CALL no chamador:
; .word nome (11 bytes, $A0 no fim) / .byte n (bit 7 = tem ON EXCEPTION) / n x (.word descritor, .byte modo)
; Procura NOME.COM como o DOS procura programas, guarda no quadro (RAM sob a ROM, de cima para baixo a partir
; de PLIM) o que o chamado cobre (vagas $0800-$09FF, pagina $10, paginas do programa e dos modulos, vetores),
; copia os argumentos para o quadro, carrega o chamado, copia para os parametros dele, entra pelo XTR da
; COBRT.LIB (ROM ligada) e na volta devolve os parametros BY REFERENCE e restaura tudo.
; Saida: A = 0 ok, 1 nao achou NOME.COM, 2 memoria cheia, 3 erro de leitura, 4 COBRT.LIB de outra versao,
; 5 NOME.COM nao e subprograma
HNP = 1
HCM = 2
HSP = 3
HBP = 4
HN = 6
HK = 7
HCL = 8
HML = 40
HMD = 72
HVEC = 88
; V2.5: tipo e escala de cada argumento (para o literal ir convertido como MOVE)
HTY = 136
HSC = 152
CSP2 = $0FC7
XN: .byte 0
XI: .byte 0
XT: .byte 0
XB: .byte 0
XNS: .byte 0
XNP: .byte 0
XCM: .byte 0
XSP: .byte 0
XOL: .byte 0
XOH: .byte 0
fxcal: sta BP
 stx BP+1
 ldy #2
 lda (BP),y
 and #$7F
 sta XN
 cmp #17
 bcc xf0
 lda #2
 rts
xf0: lda #0
 sta S_PIX
xf1: jsr S_fpent
 bmi xnf
 bne xf1
 jsr xnam
 jsr S_ffind
 bcs xf1
 ldy #24
 lda (S_ENTL),y
 sta XNS
 cmp #X_LIBPG-$90
 bcc xf2
 lda #X_LIBPG-$90
xf2: sta XNP
 lda X_LMVN
 sta XCM
 lda #0
 sta CN
 sta CN+1
 sta XI
xf3: lda XI
 cmp XN
 beq xf4
 jsr xarg
 ldy #2
 lda (FP),y
 clc
 adc CN
 sta CN
 iny
 lda (FP),y
 adc CN+1
 sta CN+1
 inc XI
 bne xf3
xf4: lda CN
 cmp #1
 lda CN+1
 adc #0
 bcs xmem
 sta XSP
 clc
 adc #4
 bcs xmem
 adc XNP
 bcs xmem
 adc XCM
 bcs xmem
 sta XT
 lda PLIM
 sec
 sbc XT
 bcc xmem
 sta XB
 lda PEND+1
 cmp XB
 bcc xf5
xmem: jsr xdir
 lda #2
 rts
xnf: jsr xdir
 lda #1
 rts
 ; cabecalho do quadro
xf5: lda XB
 sta MP+1
 lda #0
 sta MP
 tay
 lda PLIM
 sta (MP),y
 iny
 lda XNP
 sta (MP),y
 iny
 lda XCM
 sta (MP),y
 iny
 lda XSP
 sta (MP),y
 iny
 lda BP
 sta (MP),y
 iny
 lda BP+1
 sta (MP),y
 iny
 lda XN
 sta (MP),y
 lda XB
 sta PLIM
 ; argumentos -> quadro (tamanho e modo de cada um no cabecalho)
 ldx XB
 inx
 stx JP+1
 lda #0
 sta JP
 sta XI
xf6: lda XI
 cmp XN
 beq xf7
 jsr xarg
 pha
 lda XI
 clc
 adc #HMD
 tay
 pla
 sta (MP),y
 ldy #4
 lda (FP),y
 pha
 iny
 lda (FP),y
 pha
 lda XI
 clc
 adc #HSC
 tay
 pla
 sta (MP),y
 tya
 sec
 sbc #16
 tay
 pla
 sta (MP),y
 lda XI
 asl a
 adc #HCL
 sta XT
 ldy #2
 lda (FP),y
 sta CN
 iny
 lda (FP),y
 sta CN+1
 ldy XT
 lda CN
 sta (MP),y
 iny
 lda CN+1
 sta (MP),y
 ldy #0
 lda (FP),y
 sta IP
 iny
 lda (FP),y
 sta IP+1
 jsr xcpy
 inc XI
 bne xf6
 ; guarda o que o chamado cobre
xf7: lda XB
 sec
 adc XSP
 sta XT
 tay
 lda #$08
 ldx #2
 jsr xpg
 ldy XT
 iny
 iny
 lda #$10
 ldx #1
 jsr xpg
 lda XT
 clc
 adc #3
 tay
 lda #$90
 ldx XNP
 jsr xpg
 lda XT
 clc
 adc #3
 adc XNP
 tay
 lda #$68
 ldx XCM
 jsr xpg
 ldx #X_NV3-1
 ldy #HVEC+X_NV3-1
xf8: lda X_LIBVEC,x
 sta (MP),y
 dey
 dex
 bpl xf8
 ; o chamado comeca com as vagas de saida dos paragrafos zeradas (como o r_init)
 lda #0
 tax
xf9: sta $0800,x
 sta $0900,x
 inx
 bne xf9
 ; carrega NOME.COM em $9000 (paginas depois da biblioteca vao direto para $6800)
 ldy #22
 lda (S_ENTL),y
 sta S_CSLO
 iny
 lda (S_ENTL),y
 sta S_CSHI
 lda XNS
 beq xler
 sta S_REML
 lda #$90
 sta S_DPG
 lda #$FF
 sta S_TRC
xl1: jsr S_tcs
 lda S_TRKW
 cmp S_TRC
 beq xl2
 jsr S_srd
 bne xler
 jsr S_tcs
xl2: lda S_DPG
 cmp #X_LIBPG
 bcc xl3
 ldx X_LMVN
 beq xler
 sec
 sbc X_LMVS
 bcc xler
 cmp #8
 bcs xler
 adc #$68
xl3: sta S_DSTH
 jsr S_decode
 bne xler
 inc S_DPG
 dec S_REML
 beq xl9
 jsr S_fnext
 beq xl1
xler: jsr xdir
 lda #3
 jmp xback
xsig: lda #4
 jmp xback
xl9: jsr xdir
 ldx #3
xs1: lda X_LSIG,x
 cmp X_LIBSIG,x
 bne xsig
 dex
 bpl xs1
 ; modulos que ficaram abaixo da biblioteca -> $6800 (como o LDR)
 lda X_LMVN
 beq xm9
 lda #X_LIBPG
 sec
 sbc X_LMVS
 bcc xm9
 beq xm9
 cmp X_LMVN
 bcc xm1
 lda X_LMVN
xm1: tax
 lda X_LMVS
 ldy #$68
 jsr xpg
xm9: ldx #X_NV3-1
xm2: lda X_PVEC,x
 sta X_LIBVEC,x
 dex
 bpl xm2
 ; confere que e subprograma: lgo -> JSR r_init / JMP r_stop / .word cabecalho (JMP corpo / np / descritores)
 jsr xhdr
 ldy #3
 lda (FP),y
 cmp #$4C
 bne xnsub
 iny
 lda (FP),y
 cmp #<X_RSTOP
 bne xnsub
 iny
 lda (FP),y
 cmp #>X_RSTOP
 bne xnsub
 ldy #0
 lda (BP),y
 cmp #$4C
 beq xc00
xnsub: lda #5
 jmp xback
 ; argumentos do quadro -> parametros do chamado (o menor tamanho)
xc00:
 ldy #3
 lda (BP),y
 cmp XN
 bcc xc0
 lda XN
xc0: ldy #HK
 sta (MP),y
 sta XT
 jsr xst0
xc1: lda XI
 cmp XT
 beq xc9
 jsr xpar
 ; V2.5: literal (modo 2): MOVE do quadro para o parametro, com tipo e tamanho do parametro
 jsr xmod
 cmp #2
 bne xc1c
 jsr xlit
 jmp xc1n
xc1c: jsr xmin
 ldy #0
 lda (FP),y
 sta JP
 iny
 lda (FP),y
 sta JP+1
 jsr xcpy
xc1n: jsr xnxt
 jmp xc1
 ; entra no chamado: o r_ret dele volta (pilha em CSP2) para dentro do XTR
xc9: lda BP
 sta X_XJV+1
 lda BP+1
 sta X_XJV+2
 lda XB
 pha
 tsx
 txa
 sec
 sbc #4
 sta CSP2
 jsr X_XTR
 pla
 sta XB
 sta MP+1
 lda #0
 sta MP
 ; parametros BY REFERENCE do chamado -> quadro
 jsr xhdr
 ldy #HK
 lda (MP),y
 sta XT
 jsr xst0
xr1: lda XI
 cmp XT
 beq xr9
 jsr xmod
 bne xr2
 jsr xpar
 lda IP
 sta JP
 lda IP+1
 sta JP+1
 ldy #0
 lda (FP),y
 sta IP
 iny
 lda (FP),y
 sta IP+1
 jsr xmin2
 jsr xcpy
xr2: jsr xnxt
 jmp xr1
xr9: lda #0
 ; restaura o chamador (A = estado)
xback: pha
 ldy #HSP
 lda (MP),y
 sec
 adc XB
 sta XT
 lda #$08
 ldx #2
 jsr xpgb
 inc XT
 inc XT
 lda #$10
 ldx #1
 jsr xpgb
 inc XT
 ldy #HNP
 lda (MP),y
 pha
 tax
 lda #$90
 jsr xpgb
 pla
 clc
 adc XT
 sta XT
 ldy #HCM
 lda (MP),y
 tax
 lda #$68
 jsr xpgb
 ldx #X_NV3-1
 ldy #HVEC+X_NV3-1
xb1: lda (MP),y
 sta X_LIBVEC,x
 dey
 dex
 bpl xb1
 lda #$FF
 sta TRKC
 pla
 pha
 bne xb9
 ; quadro -> argumentos BY REFERENCE do chamador
 ldy #HBP
 lda (MP),y
 sta BP
 iny
 lda (MP),y
 sta BP+1
 ldy #HK
 lda (MP),y
 sta XT
 jsr xst0
xb2: lda XI
 cmp XT
 beq xb9
 jsr xmod
 bne xb3
 jsr xarg
 ldy #0
 lda (FP),y
 sta JP
 iny
 lda (FP),y
 sta JP+1
 jsr xmin2
 jsr xcpy
xb3: jsr xnxt
 jmp xb2
xb9: ldy #0
 lda (MP),y
 sta PLIM
 pla
 rts
; ---- auxiliares
; xpgb: X paginas do quadro (pagina XT) para a pagina A
xpgb: tay
 lda XT
 sta IP+1
 sty JP+1
 jmp xpg1
; xpg: X paginas da pagina A para a pagina Y
xpg: sta IP+1
 sty JP+1
xpg1: lda #0
 sta IP
 sta JP
 txa
 beq xp9
 tax
xp1: ldy #0
xp2: lda (IP),y
 sta (JP),y
 iny
 bne xp2
 inc IP+1
 inc JP+1
 dex
 bne xp1
xp9: rts
; V2.5: xlit: descritor do literal no quadro (IP, tamanho do chamador, tipo e escala guardados) -> MOVE para FP
xlit: lda IP
 sta XLD
 lda IP+1
 sta XLD+1
 lda XI
 asl a
 adc #HCL
 tay
 lda (MP),y
 sta XLD+2
 iny
 lda (MP),y
 sta XLD+3
 lda XI
 clc
 adc #HTY
 tay
 lda (MP),y
 sta XLD+4
 tya
 clc
 adc #16
 tay
 lda (MP),y
 sta XLD+5
 lda #<XLD
 sta X_D1
 lda #>XLD
 sta X_D1+1
 lda FP
 sta X_D2
 lda FP+1
 sta X_D2+1
 jmp X_MVCORE
XLD: .byte 0,0,0,0,0,0,0,0
; xcpy: CN bytes de (IP) para (JP); IP e JP andam
xcpy: ldy #0
xy1: lda CN
 ora CN+1
 beq xy9
 lda (IP),y
 sta (JP),y
 inc IP
 bne xy2
 inc IP+1
xy2: inc JP
 bne xy3
 inc JP+1
xy3: lda CN
 bne xy4
 dec CN+1
xy4: dec CN
 jmp xy1
xy9: rts
; xarg: FP = descritor do argumento XI do chamador (bloco em BP); A = modo
xarg: lda XI
 asl a
 adc XI
 adc #3
 tay
 lda (BP),y
 sta FP
 iny
 lda (BP),y
 sta FP+1
 iny
 lda (BP),y
 rts
; xhdr: FP = inicio do chamado (palavra do lgo); BP = cabecalho (palavra em FP+6)
xhdr: lda X_LGOP
 sta FP
 lda X_LGOP+1
 sta FP+1
 ldy #6
 lda (FP),y
 sta BP
 iny
 lda (FP),y
 sta BP+1
 rts
; xpar: FP = descritor do parametro XI do chamado (cabecalho em BP)
xpar: lda XI
 asl a
 adc #4
 tay
 lda (BP),y
 sta FP
 iny
 lda (BP),y
 sta FP+1
 rts
; xst0: XI = 0, IP = inicio da passagem no quadro
xst0: lda #0
 sta XI
 sta IP
 sta XOL
 ldx XB
 inx
 stx IP+1
 stx XOH
 rts
; xnxt: proximo argumento: XI+1, IP = XO + tamanho do chamador
xnxt: lda XI
 asl a
 adc #HCL
 tay
 lda (MP),y
 clc
 adc XOL
 sta XOL
 sta IP
 iny
 lda (MP),y
 adc XOH
 sta XOH
 sta IP+1
 inc XI
 rts
; xmin: CN = menor tamanho (chamador, chamado) e guarda em HML; xmin2: CN = o guardado
xmin: lda XI
 asl a
 adc #HCL
 tay
 lda (MP),y
 sta CN
 iny
 lda (MP),y
 sta CN+1
 ldy #3
 lda (FP),y
 cmp CN+1
 bcc xn5
 bne xn6
 dey
 lda (FP),y
 cmp CN
 bcs xn6
xn5: ldy #2
 lda (FP),y
 sta CN
 iny
 lda (FP),y
 sta CN+1
xn6: lda XI
 asl a
 adc #HML
 tay
 lda CN
 sta (MP),y
 iny
 lda CN+1
 sta (MP),y
 rts
xmin2: lda XI
 asl a
 adc #HML
 tay
 lda (MP),y
 sta CN
 iny
 lda (MP),y
 sta CN+1
 rts
xmod: lda XI
 clc
 adc #HMD
 tay
 lda (MP),y
 rts
; xnam: S_FNAME = nome do bloco + .COM
xnam: ldy #0
 lda (BP),y
 sta IP
 iny
 lda (BP),y
 sta IP+1
 ldy #0
xa1: lda (IP),y
 cmp #$A0
 beq xa2
 sta S_FNAME,y
 iny
 cpy #11
 bne xa1
xa2: ldx #0
xa3: lda xcom,x
 sta S_FNAME,y
 iny
 inx
 cpx #4
 bne xa3
 lda #$A0
xa4: sta S_FNAME,y
 iny
 cpy #20
 bne xa4
 rts
xcom: .asc ".COM"
; xdir: volta para a pasta atual (igual ao frdir do mod_fst)
xdir: lda S_CWL
 cmp S_DESL
 bne xd4
 lda S_CWH
 cmp S_DESH
 beq xdx
xd4: lda S_DESL
 ora S_DESH
 beq xd5
 ldy #19
xd6: lda S_CWN,y
 sta S_FNAME,y
 dey
 bpl xd6
 lda #1
 jsr S_fchdir
 beq xdx
xd5: lda #0
 jsr S_fchdir
 lda #0
 sta S_DESL
 sta S_DESH
 lda #$A0
 sta S_CWN
xdx: rts
poolb:
