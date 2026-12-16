# disco cheio no tk4cli: so recusa quando faltam setores de verdade; um arquivo do tamanho exato do livre cabe
import sys,subprocess,shutil,random
sys.path.insert(0,'/home/user/tab'); import fsck_dsk
cli=sys.argv[1]; W='/tmp/tcli'; random.seed(3); tot=0
def run(*a):
    r=subprocess.run([cli]+list(a),capture_output=True,text=True); return r.returncode,(r.stdout+r.stderr).strip()
shutil.copy('/tmp/c19/b.dsk',W+'/D.dsk'); k=0
while True:
    liv=fsck_dsk.check(W+'/D.dsk')['livres_setores']
    n=random.randrange(10,40); open(W+'/G%03d.BIN'%k,'wb').write(bytes(n*256))
    rc,o=run(W+'/D.dsk','put',W+'/G%03d.BIN'%k)
    if rc: print('recusado: arquivo de %d setores com %d livres: %s'%(n,liv,o)); tot+=(n<=liv) or ('cheio' not in o); break
    k+=1
open(W+'/EXATO.BIN','wb').write(bytes(liv*256)); rc,o=run(W+'/D.dsk','put',W+'/EXATO.BIN')
r=fsck_dsk.check(W+'/D.dsk'); print('arquivo de exatamente %d setores: %s; livres depois %d; erros %s perdidos %s'%(liv,'gravou' if rc==0 else o,r['livres_setores'],r['erros'],r['perdidos']))
tot+=rc!=0 or r['livres_setores']!=0 or len(r['erros'])+len(r['perdidos'])
open(W+'/UM.BIN','wb').write(bytes(10)); rc,o=run(W+'/D.dsk','put',W+'/UM.BIN'); print('mais 1 setor com 0 livres:',o); tot+=rc==0
print('FALHAS',tot)
