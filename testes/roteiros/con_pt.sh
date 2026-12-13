# $1 disco, $2 saida, $3 tecla do sim (S ou Y)
cd /tmp/w1/tkdos4
Y=${3:-S}
TL=${TL:-3000} SDISK=1 SDSTALL=${SDSTALL:-500000} timeout 1500 python3 testes/t_1d.py $1 "~~ ~~~\r~~~\r~~~~~~COPY CON NOTA.TXT\r~~OLA TK2000\rLINHA 2X\x08\r\x1a~~~~~~~~~~TYPE NOTA.TXT\r~~~~~~COPY CON NOTA.TXT\r~~~~$Y~~NOVO TEXTO\r\x1a~~~~~~~~~~TYPE NOTA.TXT\r~~~~~~COPY CON B.TXT\r~~ABC^~~~~~~COPY CON\r~~~~~~COPY CON A:/DOS/C.TXT\r~~DENTRO\r\x1a~~~~~~~~~~TYPE /DOS/C.TXT\r~~~~~~COPY CON V.TXT\r~~\x1a~~~~~~DIR\r~~~~~~~~~~CHKDSK\r~~~~~~~~~~~~~~~~~~~~~~~~" 900 $2
