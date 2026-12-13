cd .
run(){ n=$1; shift; echo "=== $n"; python3 -I t_2d.py "$@" | tail -1 | tr '|' '\n' | tail -${TLN:-6}; cp t2d_out.pkl reg_$n.pkl; }
cp d13x.dsk r_A.dsk; cp d13x.dsk r_B.dsk
TLN=14 run R1 r_A.dsk r_B.dsk 'x\r\r\r~~MD P1\r~~COPY HELLO.COM P1/H.COM\r~~COPY GRANDE.BIN P1/G.BIN\r~~CHKDSK\r~~RD P1\r~~DEL P1/*.*\rS~~DIR P1/\r~~RD P1\r~~DIR *.\r~~CHKDSK\r' 800; python3 -I render.py r1.png
cp d13x.dsk r_A.dsk; cp d13x.dsk r_B.dsk
TLN=8 run R2 r_A.dsk r_B.dsk 'x\r\r\r~~B:\r~~DEL *.*\rS~~A:\r~~COPY *.* B:\r~~ ~~ ~~B:\r~~CHKDSK\r~~A:\r~~CHKDSK\r' 900; python3 -I cmpdisks.py | grep -c IGUAL; python3 -I cmpdisks.py | grep -v IGUAL | head
cp d13x.dsk r_A.dsk; cp d13x.dsk r_B.dsk
TLN=4 run R3 r_A.dsk r_B.dsk 'x\r\r\r~~FORMAT B:\rS~~~~~~~~~~~~~~~~~~~~~' 1500; python3 -I render.py r3.png
TLN=4 run R3b r_A.dsk r_B.dsk 'x\r\r\r~~COPY HELLO.COM B:\r~~B:\r~~CHKDSK\r~~DIR\r' 600
cp d13x.dsk r_A.dsk; cp d13x.dsk r_B.dsk
TLN=5 run R4 r_A.dsk r_B.dsk 'x\r\r\r~~DISKCOPY A: B:\rS' 1200; python3 - <<'PY'
import sys,pickle; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T
ta,tb=pickle.load(open('reg_R4.pkl','rb'))
sa,ba=T.read_disk(ta); sb,bb=T.read_disk(tb)
print('DISKCOPY: A ilegiveis',ba,'B ilegiveis',bb,'setores',len(sa),len(sb),'iguais',sa==sb)
PY
cp d13x.dsk r_A.dsk; cp d13x.dsk r_B.dsk
TLN=22 run R5 r_A.dsk r_B.dsk 'x\r\r\r~~MD P1\r~~COPY HELLO.COM P1/H.COM\r~~CD P1\r~~CHKDSK\r~~COPY H.COM B:\r~~ ~~ ~~CD ..\r~~B:\r~~MD Q\r~~A:\r~~COPY P1/H.COM B:Q/X.COM\r~~ ~~ ~~COPY *.BIN B:Q/\r~~ ~~ ~~B:\r~~DIR Q/\r~~CHKDSK\r' 900; python3 -I render.py r5.png; python3 -I cmpdisks.py | grep -v IGUAL | head -12
cp d13x.dsk r_A.dsk; cp d13x.dsk r_B.dsk
TLN=14 run R6 r_A.dsk r_B.dsk 'x\r\r\r~~COPY GRANDE.BIN B:\rCOPY ENORME.BIN B:ENO2.BIN\rCOPY NAOEXISTE B:\rB:\rCOPY GRANDE.BIN A:GR3.BIN\rCHKDSK\rA:\rCHKDSK\r' 600
echo FIM
