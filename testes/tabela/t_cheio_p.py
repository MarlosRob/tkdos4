# TK-DOS 4 versao p: disco quase cheio (simulador). Uso: TKDOS=<pasta do DOS> COBDIR=<cobol_v19> DSK=<disco1 COBOL> python3 t_cheio_p.py
# Enche o disco com COPY, apaga DADOS.BIN (buraco no comeco), compila TELA/CALC/TABUADA (usam o fim e depois o buraco),
# forca DISCO CHEIO (so sem espaco), confere CHKDSK e roda o programa gravado. Le a cadeia de cada arquivo pela tabela.
import sys,os,shutil
T=os.environ['TKDOS']; sys.path.insert(0,os.environ['COBDIR']); sys.path.insert(0,T)
import sim; os.chdir(T); import test_defrag as TD
shutil.copy(os.environ['DSK'],'/tmp/cheio_t.dsk')
s='x\r\r\r'+''.join('COPY COBRT.LIB X%d\r'%i for i in range(1,5))+'DEL DADOS.BIN\rFREE\rCOBOL TELA\rFREE\rCOBOL CALC\rFREE\rCOBOL TABUADA\rFREE\rCHKDSK\rTELA\rMARLOS\rCURITIBA\r55\rS\rDEL TELA.COM\rCOPY CALC.COM C2\rCOPY TABUADA.COM T2\rFREE\rCOBOL TELA\rFREE\rCHKDSK\rDEL C2\rFREE\rCOBOL TELA\rFREE\rCHKDSK\rDEL T2\rCOBOL TELA\rFREE\rCHKDSK\rTELA\rANA\rRIO\r30\rS\r'
res=TD.run('/tmp/cheio_t.dsk',s,tmax=3000)
t=res['text'].replace('_\x08 \x08','').replace('_','')
open('/tmp/cheio_text.txt','w').write(t)
sec,bad=TD.read_disk(res['tracks']); print('bad',bad)
def ent(k):
    b=sec[272+12+k//170]; j=k%170; o=j+j//2
    return (b[o]|(b[o+1]&15)<<8) if j%2==0 else (b[o]>>4|b[o+1]<<4)
d=b''.join(sec[272+i] for i in range(2,10))
files={}
for k in range(64):
    e=d[32*k:32*k+32]
    if e[0]==0: continue
    n=bytes(b&0x7F for b in e[:20]).decode().strip(); st=e[22]|e[23]<<8; ln=e[26]|e[27]<<8|e[25]<<16
    ch=[st]
    while True:
        v=ent(ch[-1])
        if v==0xFFF: break
        ch.append(v)
    files[n]=(ch,b''.join(sec[c] for c in ch))
for n in ['TELA.COM','CALC.COM','TABUADA.COM']:
    if n in files: ch=files[n][0]; print(n,len(ch),ch[0],ch[-1],'pedacos',1+sum(1 for a,b in zip(ch,ch[1:]) if b!=a+1))
print('X1..X4 = COBRT', all(files.get('X%d'%i,([],b''))[1]==files['COBRT.LIB'][1] for i in range(1,5)))
print('livres', sum(1 for k in range(560) if ent(k)==0))
print('DISCO CHEIO', t.count('DISCO CHEIO'), 'NENHUM ERRO', t.count('NENHUM ERRO'))
