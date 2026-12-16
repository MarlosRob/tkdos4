# testa o tk4cli da versao o contra a leitura independente do fsck_o. Uso: t_cli.py TK4CLI
import sys,subprocess,os,shutil,random
sys.path.insert(0,'/home/user/tab'); import fsck_dsk
cli=sys.argv[1]; W='/tmp/tcli'
TXT=('CBL','COB','CPY','TXT','BAT','LST','LOG','ASM','INC','DOC','CSV','ME')
def run(*a):
    r=subprocess.run([cli]+list(a),capture_output=True,text=True); return r.returncode,(r.stdout+r.stderr).strip()
def fromtk(d):
    o=bytearray()
    for b in d:
        c=b&0x7F
        if c==13: o+=b'\r\n'
        elif c: o.append(c)
    return bytes(o)
def chk(path,tag):
    r=fsck_dsk.check(path)
    print('%s: sig %s, %s arquivos, %s livres, erros %s, perdidos %s'%(tag,r['sig'],r.get('arquivos'),r.get('livres_setores'),r.get('erros'),r.get('perdidos')))
    return r
def getall(path,r):
    bad=0
    for n,(ch,ln,d) in r['_files'].items():
        a=n.split('/'); nm=a[-1]
        args=[path,'get',nm,W+'/x.bin']+(a[:1] if len(a)>1 else [])
        if '.' not in nm and len(a)==1 and len(d)==2048: continue
        rc,o=run(*args)
        if rc:
            if 'PASTA' in o or 'Nao encontrado' in o: continue
            print('  get falhou',n,o); bad+=1; continue
        g=open(W+'/x.bin','rb').read()
        exp=fromtk(d) if (nm.rsplit('.',1)[-1] in TXT and '.' in nm and not nm.endswith('.COM')) else d
        if g!=exp: print('  diferente',n,len(g),len(exp)); bad+=1
    return bad
random.seed(7)
os.makedirs(W,exist_ok=True)
tot=0
# A) disco da versao o com COBOL.OVL em 28 pedacos: le tudo
shutil.copy('/tmp/c19/f.dsk',W+'/A.dsk'); r=chk(W+'/A.dsk','A leitura (f.dsk)'); b=getall(W+'/A.dsk',r); print('  A: arquivos lidos diferentes:',b); tot+=b
# B) disco da versao o com livres alternados: grava, le de volta, apaga, pasta
shutil.copy('/tmp/c19/b.dsk',W+'/B.dsk'); r0=chk(W+'/B.dsk','B antes')
big=bytes(random.randrange(256) for _ in range(20000)); open(W+'/BIG.BIN','wb').write(big)
txt=''.join('LINHA %03d DO TESTE DE TEXTO\r\n'%i for i in range(120)).encode(); open(W+'/T1.TXT','wb').write(txt)
print('  put BIG.BIN',run(W+'/B.dsk','put',W+'/BIG.BIN')); print('  put T1.TXT',run(W+'/B.dsk','put',W+'/T1.TXT'))
r=chk(W+'/B.dsk','B depois de gravar'); b=getall(W+'/B.dsk',r); tot+=b+len(r['erros'])+len(r['perdidos'])
ch=r['_files']['BIG.BIN'][0]; print('  BIG.BIN: %d setores em %d pedacos; livres antes %d, agora %d (gasto %d)'%(len(ch),1+sum(1 for a,c in zip(ch,ch[1:]) if c!=a+1),r0['livres_setores'],r['livres_setores'],r0['livres_setores']-r['livres_setores']))
rc,o=run(W+'/B.dsk','get','BIG.BIN',W+'/x.bin'); ok=open(W+'/x.bin','rb').read()==big; print('  BIG.BIN volta igual:',ok); tot+=not ok
print('  md PASTA',run(W+'/B.dsk','md','PASTAX')); print('  put na pasta',run(W+'/B.dsk','put',W+'/T1.TXT','PASTAX'))
r=chk(W+'/B.dsk','B com pasta'); tot+=len(r['erros'])+len(r['perdidos']); b=getall(W+'/B.dsk',r); tot+=b
print('  del BIG.BIN',run(W+'/B.dsk','del','BIG.BIN')); print('  del T1.TXT na pasta',run(W+'/B.dsk','del','T1.TXT','PASTAX')); print('  del PASTAX',run(W+'/B.dsk','del','PASTAX')); print('  del T1.TXT',run(W+'/B.dsk','del','T1.TXT'))
r=chk(W+'/B.dsk','B depois de apagar'); tot+=len(r['erros'])+len(r['perdidos']); print('  livres iguais ao inicio:',r['livres_setores']==r0['livres_setores']); tot+=r['livres_setores']!=r0['livres_setores']
# C) disco antigo ($54, versao h): primeira gravacao converte
shutil.copy('/tmp/c19/r0.dsk',W+'/C.dsk'); print('  C antes:',run(W+'/C.dsk','dir').splitlines()[-1] if False else run(W+'/C.dsk','dir')[1].splitlines()[-1])
names=[l.split()[0] for l in run(W+'/C.dsk','dir')[1].splitlines()[1:-1] if l.strip() and '<PASTA>' not in l]
antes={}
for n in names:
    rc,o=run(W+'/C.dsk','get',n,W+'/x.bin')
    if rc==0: antes[n]=open(W+'/x.bin','rb').read()
print('  C: %d arquivos lidos antes'%len(antes))
print('  put T1.TXT',run(W+'/C.dsk','put',W+'/T1.TXT'))
r=chk(W+'/C.dsk','C convertido'); tot+=len(r['erros'])+len(r['perdidos'])+(r['sig']!='D4')
dif=0
for n,d in antes.items():
    rc,o=run(W+'/C.dsk','get',n,W+'/x.bin')
    if rc or open(W+'/x.bin','rb').read()!=d: dif+=1; print('  mudou',n)
print('  C: arquivos antigos iguais depois da conversao: %d de %d'%(len(antes)-dif,len(antes))); tot+=dif
# D) disco cheio so quando cheio de verdade
shutil.copy('/tmp/c19/b.dsk',W+'/D.dsk'); k=0
while True:
    r=fsck_dsk.check(W+'/D.dsk'); liv=r['livres_setores']
    n=random.randrange(1,30); open(W+'/F%03d.BIN'%k,'wb').write(bytes(n*256))
    rc,o=run(W+'/D.dsk','put',W+'/F%03d.BIN'%k)
    if rc:
        print('  D: arquivo de %d setores recusado com %d livres: %s'%(n,liv,o)); tot+=(n<=liv) or ('cheio' not in o and 'Diretorio' not in o); break
    k+=1
r=chk(W+'/D.dsk','D cheio'); tot+=len(r['erros'])+len(r['perdidos'])
print('TOTAL DE FALHAS:',tot)
