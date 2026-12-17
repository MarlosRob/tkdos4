import subprocess,shutil,os,sys
T='/home/user/w24/tk4cli'; O='/home/user/w26/out/'; W='/home/user/w27/out/'; F='/home/user/w27/f/'
def tk(*a):
    r=subprocess.run([T]+list(a),capture_output=True,text=True)
    if r.returncode: raise SystemExit('ERRO %s: %s%s'%(a,r.stdout,r.stderr))
    return r.stdout
D7=O+'COBOL80_TKDOS4_DISCO7_TRABALHO.dsk'
for n in ['EDIT.COM','DATE.COM','TIME.COM']: tk(D7,'get',n,F+n,'DOS')
DOSALL=['DATE.COM','TIME.COM','LABEL.COM','FREE.COM','MEM.COM','DISKCOPY.COM','CHKDSK.COM','EDIT.COM','FORMAT.COM','SCANDISK.COM']
DEMOS=['LOTE.BAT','TESTE.BAT','LEIA.TXT','DADOS.BIN','HELLO.COM','LONGO.COM']
def enxuga(d):
    for n in DOSALL: tk(d,'del',n,'DOS')
    tk(d,'del','DOS')
    for n in DEMOS: tk(d,'del',n)
    for n in ['EDIT.COM','DATE.COM','TIME.COM']:
        os.chdir(F); tk(d,'put',n)
def poe(d,src,nomes):
    os.makedirs(F+'ex',exist_ok=True)
    for n in nomes:
        tk(src,'get',n,F+'ex/'+n); os.chdir(F+'ex'); tk(d,'put',n)
P='COBOL80_TKDOS4_DISCO'
L=[('01_BASICO',O+P+'1_BASICO.dsk',['OLA.CBL','CALC.CBL','TABUADA.CBL','TELA.CBL']),
   ('02_ARQUIVOS_A',O+P+'2_ARQUIVOS.dsk',['AGENDA.CBL','ESTOQUE.CBL']),
   ('03_ARQUIVOS_B',O+P+'2_ARQUIVOS.dsk',['CLIENTES.CBL','RELAT.CBL']),
   ('04_V20_A',O+P+'3_V20.dsk',['NOTAS.CBL','DATAS.CBL','TEXTO.CBL','MODERNO.CBL']),
   ('05_V20_B',O+P+'3_V20.dsk',['NOVOS16.CBL','CHAMADA.CBL','SOMAR.CBL']),
   ('06_V20_C',O+P+'4_V20.dsk',['NOVOS18.CBL','NOVOS20.CBL']),
   ('07_V20_D',O+P+'4_V20.dsk',['NOVOS17.CBL','SUBA.CBL','SUBB.CBL','PRIN.CBL']),
   ('08_CURSO_A',O+P+'5_CURSO.dsk',['CB.BAT','LICAO1.TXT','EX1.CBL','LICAO2.TXT','EX2.CBL','LICAO3.TXT','EX3.CBL']),
   ('09_CURSO_B',O+P+'5_CURSO.dsk',['CB.BAT','LICAO4.TXT','EX4.CBL','LICAO5.TXT','EX5.CBL']),
   ('10_CURSO_C',O+P+'5_CURSO.dsk',['CB.BAT','LICAO6.TXT','EX6.CBL','LICAO8.TXT','EX8.CBL','TARIFA.CBL']),
   ('11_CURSO_D',O+P+'5_CURSO.dsk',['CB.BAT','LICAO7.TXT','EX7.CBL']),
   ('13_TRABALHO',None,[])]
for nome,src,ex in L:
    d=W+P+nome+'.dsk'; shutil.copy(D7,d); enxuga(d)
    if 'CURSO' in nome:
        os.chdir(F); tk(d,'put','CURSO.TXT')
    if ex: poe(d,src,ex)
# banco
d=W+P+'12_BANCO.dsk'; shutil.copy(O+P+'6_BANCO.dsk',d); enxuga(d)
# utilitarios
d=W+P+'14_UTILITARIOS.dsk'; shutil.copy(D7,d)
for n in ['COBOL.COM','COBOL.OVL','COBFIL.LIB','COBRT.LIB']: tk(d,'del',n)
for f in sorted(os.listdir(W)):
    out=tk(W+f,'dir'); print(f, out.strip().splitlines()[-1])
