; TRAMP.ASM - trampolins em $0800 (RAM principal): o corpo do compilador roda na RAM sob a ROM
; e liga a ROM ($C05A) so durante chamadas ao monitor (tela/teclado) e ao DOS.
.org $0800
T_cout: sta $C05A
 jsr $FDED
 sta $C05B
 rts
T_key: sta $C05A
 jsr $F01B
tk1: jsr $F043
 bcc tk1
 sta $C05B
 rts
T_ffind: sta $C05A
 jsr S_ffind
 sta $C05B
 rts
T_fdel: sta $C05A
 jsr S_fdel
 sta $C05B
 rts
T_fcreate: sta $C05A
 jsr S_fcreate
 sta $C05B
 rts
T_seek: sta $C05A
 jsr S_seek
 sta $C05B
 rts
T_rdtrack: sta $C05A
 jsr S_rdtrack
 sta $C05B
 rts
T_decode: sta $C05A
 jsr S_decode
 sta $C05B
 rts
T_fpent: sta $C05A
 jsr S_fpent
 sta $C05B
 ora #0
 rts
T_fchdir: sta $C05A
 jsr S_fchdir
 sta $C05B
 ora #0
 rts
T_exit: sta $C05A
 ldx $0880
 txs
 rts
T_end:
