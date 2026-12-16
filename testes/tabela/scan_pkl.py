import sys,os,pickle
sys.path.insert(0,'/home/user/tab')
import simo, tgate as T
tA,_=pickle.load(open(sys.argv[1],'rb'))
T.WAITPATS[:]=['PRESSIONE']
r=T.runw('x1.dsk','\rCD DOS\rSCANDISK\r{~',tmax=int(os.environ.get("TM","200")),maxcyc=3_000_000_000,path2='xb.dsk',disk_in=tA,snaps={'h':'PRESSIONE'})
print(r['text'][-200:])
