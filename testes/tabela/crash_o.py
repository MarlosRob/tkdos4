# DEFRAG interrompido no meio (corte de energia simulado na gravacao N) e depois SCANDISK, que recupera pelo diario.
import sys,os,pickle
sys.path.insert(0,'/home/user/tab')
import simo, test_defrag as T, fsck_o
src=sys.argv[1]; pts=[int(x) for x in sys.argv[2].split(',')]
S='~'*40
ref=fsck_o.check(T.run(src,'\r',tmax=30,path2='xb.dsk')['tracks'])['_files']
for n in pts:
    r=T.run(src,'\rCD DOS\rSCANDISK\r'+S+'S',crash_wcount=n,tmax=900,maxcyc=3_000_000_000,path2='xb.dsk')
    mid=fsck_o.check(r['tracks'])
    j=T.read_disk(r['tracks'])[0][282][:14]
    r2=T.run(src,'\rCD DOS\rSCANDISK\r'+S+'N',disk_in=r['tracks'],tmax=900,maxcyc=3_000_000_000,path2='xb.dsk')
    f=fsck_o.check(r2['tracks'])
    ig=all(f['_files'].get(k,(0,0,None))[2]==v[2] for k,v in ref.items() if not k.endswith('SCANDISK.COM') and k!='DOS')
    msg=[x for x in ('INTERROMPIDO','RECUPER','DIARIO') if x in r2['text']]
    print('corte',n,'cortou',r['crashed'],'meio: erros',len(mid['erros']),'perdidos',len(mid['perdidos']),'diario',j[0]==0x4B,
          '| depois: erros',f['erros'],'perdidos',f['perdidos'],'livres',f['livres_setores'],'dados iguais',ig,'msgs',msg,flush=True)
