# mk24.py: 15 discos da V2.4 a partir dos 14 da V2.3 (entrega_m24): troca COBOL.COM e COBOL.OVL
# (COBRT.LIB e COBFIL.LIB sao iguais aos da V2.2/V2.3). O COBOL.OVL cresceu 16 setores: para os discos
# ficarem com 40.000 bytes livres ou mais, o NOVOS18.CBL sai do disco 06 e vai para o disco 15 novo
# (copia do disco 13 TRABALHO), que leva tambem o exemplo da V2.4 (NOVOS24.CBL e a funcao DOBRO.CBL).
import subprocess,os,sys,shutil
T='/home/user/w24/tk4cli'
W=sys.argv[1] if len(sys.argv)>1 else '/home/user/w37/out/'
B='/home/user/w37/bin'; F='/home/user/w37/f'
def tk(*a):
    r=subprocess.run([T]+list(a),capture_output=True,text=True)
    if r.returncode: raise SystemExit('ERRO %s: %s%s'%(a,r.stdout,r.stderr))
    return r.stdout
for f in sorted(os.listdir(W)):
    d=W+f
    if 'UTILITARIOS' not in f and 'BANCO' not in f:
        for n in ['COBOL.COM','COBOL.OVL']:
            tk(d,'del',n); os.chdir(B); tk(d,'put',n)
    if '06_V20_C' in f:
        tk(d,'del','NOVOS18.CBL')
d15=W+'COBOL80_TKDOS4_DISCO15_V24.dsk'
shutil.copy(W+'COBOL80_TKDOS4_DISCO13_TRABALHO.dsk',d15)
os.chdir(F)
for n in ['NOVOS18.CBL','NOVOS24.CBL','DOBRO.CBL']: tk(d15,'put',n)
for f in sorted(os.listdir(W)):
    print(f, tk(W+f,'dir').strip().splitlines()[-1])
