; ---- marco 3: INSPECT, STRING, UNSTRING, DISPLAY/ACCEPT com posicao, ERASE, ACCEPT FROM DATE/DAY/TIME
; tabelas e variaveis em $0E80-$0EFF (indices INDEXED BY ficam em $0E00-$0E7F)
IST = $0E80
ISA = $0EE0
ISL = $0EE2
ICB = $0EE3
ICN = $0EE5
IPOS = $0EE6
ICK = $0EE7
IMK = $0EE8
IPL = $0EE9
ICT = $0EEA
IW = $0EEC
IX1 = $0EEE
IX2 = $0EEF
IX3 = $0EF0
SPOS = $0EF1
SDA = $0EF2
SDL = $0EF4
SPD = $0EF5
SS1 = $0EF7
SS2 = $0EF9
SS3 = $0EFB
SDLM = $0EFD
BADP = $0EFF
; UNSTRING (usa a area da tabela do INSPECT)
UND = $0E80
UNR = $0E81
UDB = $0E82
UTD = $0E84
UCNT = $0E86
UDST = $0E87
UDLI = $0E89
UCNI = $0E8B
URP = $0E8D
FEND = $0E8F
UNXT = $0E90
DLA = $0E91
DLL = $0E93
UDK = $0E94
UDP = $0E95
UAL = $0E97
UFIM = $0E98
; ACCEPT com posicao
AOPT = $0EC0
AFW = $0EC1
AC0 = $0EC2
AR0 = $0EC3
AD2 = $0EC4
AFIL = $0EC6
CLKB = $8006

; ---- DISPLAY: item especial (palavra $0000 = ERASE, $0001 = posicao com 2 x 3 bytes)
dspx: lda D1+1
 beq dx1
 jmp dsp1
dx1: lsr scf
 lda D1
 cmp #4
 bcc dx2
 jmp $FF3A
dx2: cmp #1
 beq rpos
 tax
 lda $24
 pha
 lda $25
 pha
 txa
 bne dx3
 jsr $FC42
 jmp dx5
dx3: ldy $24
 cmp #3
 bne dx4
 ldy #0
dx4: jsr $FC9B
dx5: pla
 sta $25
 pla
 sta $24
 rts
rpos: lsr scf
 ldy #0
 jsr rpsv
 sta $25
 ldy #1
 jsr rpsv
 sta $24
 rts
; especificacao (tipo 0 numero, 1 LIN/COL +- n, 2 campo) -> A (0-based); Y = 0 linha, 1 coluna
rpsv: sty IX3
 jsr nxb
 sta IX1
 jsr nxw
 sta IW
 stx IW+1
 lda IX1
 beq rpa
 cmp #1
 beq rpr
 lda IW
 sta D1
 lda IW+1
 sta D1+1
 jsr valint
 lda SBV
 ldx SBV+1
 beq rpa2
 lda #255
 jmp rpcl
rpa: lda IW
rpa2: sec
 sbc #1
 bcs rpcl
 lda #0
 jmp rpcl
rpr: lda IX3
 bne rpr1
 lda $25
 jmp rpr2
rpr1: lda $24
rpr2: clc
 adc IW
 ldx IW
 bpl rpr3
 bcs rpcl
 lda #0
 jmp rpcl
rpr3: bcc rpcl
 lda #255
rpcl: ldx IX3
 cmp rpmx,x
 bcc rpc2
 lda rpmx,x
 sec
 sbc #1
rpc2: rts
rpmx: .byte 24,40

; ---- vetores dos modulos opcionais (o compilador acerta o endereco ao juntar o modulo)
v_r_insp: jmp $A000
v_r_str: jmp $A000
v_r_unst: jmp $A000
v_r_acp: jmp $A000
v_r_date: jmp $A000
v_r_fio: jmp $A000
v_r_fend: jmp $A000
v_r_fn: jmp $A000
v_r_sgnu: jmp $A000
v_r_sgnp: jmp $A000
v_r_sgnd: jmp $A000
v_r_upk: jmp $A000
v_r_ppk: jmp $A000
v_r_fuse: jmp $A000
v_r_call: jmp $A000
v_r_ret: jmp $A000
valint: jsr unpack
 jmp accint
