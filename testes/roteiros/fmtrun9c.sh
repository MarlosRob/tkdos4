# $1 = disco do sistema, $2 = saida ; SDISK/SDSTALL no ambiente. 8 trocas (contadas no disco h) antes do nome do disco.
cd /tmp/w1/tkdos4
TL=${TL:-1200} timeout 1500 python3 testes/t_1d.py $1 '~~ ~~~\r~~~\r~~~~~~FORMAT\r~~~@~~S~~~~~~~~~~~~~@~ ~~~~~~@~ ~~~~~~@~ ~~~~~~@~ ~~~~~~@~ ~~~~~~@~ ~~~~~~@~ ~~~~~~@~ ~~~~~~~~~~~~~~~~~~~~~~~~~~TESTE\r~~~~~~~~~~~~DIR\r~~~~~~~~~~~~CHKDSK\r~~~~~~~~~~~~~~~~~~~~~~~~' 900 $2 1010101010101 /tmp/w1/fa/zero.dsk
