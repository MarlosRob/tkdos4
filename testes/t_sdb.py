# FORMAT B: com o SDisk II no drive A (testes/modelos/sdiskmodel.py) e, no drive B, tendo um disco formatado pelo INIT do DOS 3.3 (campos com 6 FF depois do endereco e
# G3 FF depois dos dados, cada trilha girada ao acaso). Depois: B: e DIR. Modelo do Disk II com tempo real dos
# sincronismos (DTEMPO=1). Uso (na pasta dos fontes): python3 testes/t_sdb.py DISCO_A.dsk SEMENTE [G3] [S|Y]
import sys,os,random,pickle
os.environ['DTEMPO']='1'
sys.path.insert(0,'m'); sys.path.insert(0,'.'); sys.path.insert(0,'testes/modelos')   # o modelo de testes/modelos (com DTEMPO) primeiro
import diskmodel as D, sdiskmodel as SD, test_defrag as T
assert D.TEMPO and SD.D is D
_oi=D.Dual.__init__
def _ni(self,d1,d2,cyc):
    _oi(self,d1,d2,cyc); self.d[0]=SD.SDisk(d1,cyc)   # drive A = SDisk II, drive B = drive mecanico
D.Dual.__init__=_ni
adsk=sys.argv[1]; seed=int(sys.argv[2]); g3=int(sys.argv[3]) if len(sys.argv)>3 else 22; yes=sys.argv[4] if len(sys.argv)>4 else 'S'
dsk=open('tk33.dsk','rb').read(); rnd=random.Random(seed)
def dos_track(t):
    phys={D.SKEW[L]:L for L in range(16)}; trk=[0xFF]*40
    for p in range(16):
        data=list(dsk[(t*16+phys[p])*256:(t*16+phys[p]+1)*256])
        trk+=[0xD5,0xAA,0x96]+D.odd_even(254)+D.odd_even(t)+D.odd_even(p)+D.odd_even(254^t^p)+[0xDE,0xAA,0xEB]+[0xFF]*6
        trk+=[0xD5,0xAA,0xAD]+D.enc_sector(data)+[0xDE,0xAA,0xEB]+[0xFF]*g3
    trk=trk[:D.TRACKLEN]+[0xFF]*max(0,D.TRACKLEN-len(trk)); k=rnd.randrange(D.TRACKLEN); return trk[k:]+trk[:k]
open('/tmp/_zero.dsk','wb').write(bytes(143360))
script='~~ ~~~\r~~~\r~~~~~~FORMAT B:\r~~~~~~~~'+yes+'~'*90+'\r'+'~'*12+'B:\r'+'~'*20+'DIR\r'+'~'*20
r=T.run(adsk,script,tmax=850,maxcyc=3_000_000_000,path2='/tmp/_zero.dsk',disk2_in=[dos_track(t) for t in range(35)])
print(r['text'][-700:])
print('SDisk no A: gravacoes guardadas',r['disk'].d[0].stored,'trocas de drive',r['disk'].switches)
pickle.dump([bytes(t) for t in r['tracks2']],open('sdb_trilhas.pkl','wb'))
