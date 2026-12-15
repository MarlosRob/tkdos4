; ================= COBFIL.LIB: arquivos do COBOL-80 no TK-DOS 4 (marco 4)
; roda na RAM sob a ROM ($C200), chamada pelo modulo mod_fst com $C05B ligado.
; usa so o estagio 2 do DOS (S_...) e a RAM principal; nunca chama a ROM.
; entrada: $C200 finit, $C203 fcall (A = operacao, X = modo do OPEN, FP = FCB), $C206 fclall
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
; ---- variaveis
OPENT: .fill 16,0
PEND: .word 0
TRKC: .byte $FF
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
 rts
; ---- despacho: tabela de enderecos-1
fcall: sta OPC
 stx XR
 tsx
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
lsec: ldy #F_SS
 clc
 adc (FP),y
 sta TL0
 iny
 lda (FP),y
 adc #0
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
rdp: stx S_DSTH
 jsr lsec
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
wrp: stx S_ESH
 jsr lsec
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
 ldy #F_NS
 cmp (FP),y
 bcc wc1
 lda FULL
 jmp thr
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
; ================= mapa de livres (bit 1 = livre), 560 setores
bmc: lda SN+1
 sta TB
 lda SN
 lsr TB
 ror a
 lsr TB
 ror a
 lsr TB
 ror a
 tax
 lda SN
 and #7
 tay
 rts
isfree: jsr bmc
 lda bitm,y
 and S_BMAP,x
 rts
setusd: jsr bmc
 lda bitm,y
 eor #$FF
 and S_BMAP,x
 sta S_BMAP,x
 rts
setfre: jsr bmc
 lda bitm,y
 ora S_BMAP,x
 sta S_BMAP,x
 rts
incsn: inc SN
 bne is1
 inc SN+1
is1: rts
; SN < 560? (C=0 dentro)
snok: lda SN+1
 cmp #2
 bcc so9
 bne so8
 lda SN
 cmp #$30
 rts
so8: sec
so9: rts
; livres seguidos a partir de SN (ate 255) -> A
runat: lda SN
 sta SV
 lda SN+1
 sta SV+1
 lda #0
 sta RL
ra1: jsr snok
 bcs ra9
 jsr isfree
 beq ra9
 inc RL
 lda RL
 cmp #255
 beq ra9
 jsr incsn
 jmp ra1
ra9: lda SV
 sta SN
 lda SV+1
 sta SN+1
 lda RL
 rts
; maior trecho livre -> BS, BL
best: lda #0
 sta SN
 sta SN+1
 sta BL
bt1: jsr snok
 bcs bt9
 jsr isfree
 beq bt3
 jsr runat
 cmp BL
 bcc bt2
 beq bt2
 sta BL
 lda SN
 sta BS
 lda SN+1
 sta BS+1
bt2: lda RL
 clc
 adc SN
 sta SN
 bcc bt1
 inc SN+1
 jmp bt1
bt3: jsr incsn
 jmp bt1
bt9: rts
; SN <- F_SS + A
snss: ldy #F_SS
 clc
 adc (FP),y
 sta SN
 iny
 lda (FP),y
 adc #0
 sta SN+1
 rts
; marca (MODE 0 usado / 1 livre) A setores a partir de F_SS + X
mrun: sta CNT
 txa
 jsr snss
mr1: lda CNT
 beq mr9
 lda NEWF
 bne mr2
 jsr setusd
 jmp mr3
mr2: jsr setfre
mr3: jsr incsn
 dec CNT
 jmp mr1
mr9: rts
; ---- toma o maior espaco possivel para crescer (arquivo aberto para gravar)
claim: ldy #F_NS
 lda (FP),y
 sta ONS
 beq cl1
 pha
 lda #1
 sta NEWF
 pla
 ldx #0
 jsr mrun
 lda #0
 jsr snss
 jsr runat
 sta RL
 jmp cl2
cl1: sta RL
cl2: lda RL
 pha
 jsr best
 pla
 sta RL
 cmp BL
 bcs clh
 ; muda o arquivo para o maior trecho livre (copia os setores em uso)
 ldy #F_SS
 jsr ldw
 sta OLDS
 stx OLDS+1
 jsr usec
 ldx ONS
 bne clm0
 lda #0
clm0: sta CNT
 lda #0
 sta SLT
clm: lda SLT
 cmp CNT
 beq clm9
 ldy #F_SS
 lda OLDS
 ldx OLDS+1
 jsr stw
 ldy #F_BUF
 lda (FP),y
 tax
 lda SLT
 jsr rdp
 ldy #F_SS
 lda BS
 ldx BS+1
 jsr stw
 ldy #F_BUF
 lda (FP),y
 tax
 lda SLT
 jsr wrp
 inc SLT
 jmp clm
clm9: ldy #F_CS
 lda #$FF
 sta (FP),y
 ldy #F_SS
 lda BS
 ldx BS+1
 jsr stw
 lda BL
 sta RL
clh: lda RL
 bne clh1
 lda FULL
 jmp thr
clh1: ldy #F_NS
 sta (FP),y
 lda #0
 sta NEWF
 lda RL
 ldx #0
 jmp mrun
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
fowr: lda XR
 cmp #3
 bcc fodn
 jsr claim
 jmp fodn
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
fon3: jsr claim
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
 cmp #POOLMX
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
 ; devolve os setores que sobraram e atualiza a entrada
 jsr usec
 bne fcl6
 lda #1
fcl6: sta CNT
 pha
 ldy #F_NS
 lda (FP),y
 sec
 sbc CNT
 beq fcl7
 tax
 lda #1
 sta NEWF
 txa
 ldx CNT
 jsr mrun
fcl7: pla
 ldy #F_NS
 sta (FP),y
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
 cmp #POOLMX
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
 cmp FP
 bne pa2
 lda JP+1
 cmp FP+1
 beq pa9
pa2: ldy #F_ORG
 lda (JP),y
 and #3
 cmp #3
 bne pa9
 ldy #F_MODE
 lda (JP),y
 beq pa9
 ldy #F_IB
 lda (JP),y
 sta MA
 iny
 lda (JP),y
 sta MA+1
 lda MA
 cmp IP
 lda MA+1
 sbc IP+1
 bcc pa9
 ldy #F_IB
 lda WB
 bne pa3a
 lda MA
 clc
 adc CN
 sta (JP),y
 iny
 lda MA+1
 adc CN+1
 sta (JP),y
 jmp pa9
pa3a: lda MA
 cmp IP
 bne pa3
 lda MA+1
 cmp IP+1
 beq pa9
pa3: lda MA
 sec
 sbc CN
 sta (JP),y
 iny
 lda MA+1
 sbc CN+1
 sta (JP),y
pa9: ldx CAX
 inx
 inx
 cpx #16
 bne pa1
 rts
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
rix: ldy #F_POS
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
rk3: jsr bsrch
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
 ldy #F_NS
 cmp (FP),y
 bcc wx4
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
 ; entrada nova na posicao MID
 jsr eadr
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
 ; POS anda se a entrada nova ficou antes
 ldy #F_POS
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs wx9
 ldy #F_POS
 jsr ldw
 clc
 adc #1
 bcc wx8a
 inx
wx8a: ldy #F_POS
 jsr stw
wx9: ldy #F_LP
 lda MID
 ldx MID+1
 jsr stw
 lda #0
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
 lda #0
 rts
; acha a vaga do REWRITE/DELETE: SLT e CUR = inicio da vaga; MID = entrada (indexado). C=1 -> A = estado
fslot: ldy #F_ACC
 lda (FP),y
 bne fs3
 ; acesso sequencial: a ultima lida
 jsr lastrd
 ldy #F_LP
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
 jsr eadr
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
 ldy #F_POS
 lda MID
 cmp (FP),y
 iny
 lda MID+1
 sbc (FP),y
 bcs dl5
 ldy #F_POS
 jsr ldw
 sec
 sbc #1
 bcs dl4a
 dex
dl4a: ldy #F_POS
 jsr stw
dl5: lda #0
 rts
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
st5: jsr bsrch
 bcc st6
 ldy #F_SK
 lda (FP),y
 cmp #1
 bne st7
 inc MID
 bne st7
 inc MID+1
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
poolb:
