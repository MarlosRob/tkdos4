# fsck_o sobre um .dsk (ordem DOS 3.3). Uso: fsck_dsk.py DISCO.dsk
import sys
sys.path.insert(0,'/home/user/tab'); import fsck_o
P=[0,7,14,6,13,5,12,4,11,3,10,2,9,1,8,15]
def secs(path):
    d=open(path,'rb').read()
    return {n:d[(n//16)*4096+P[n%16]*256:][:256] for n in range(560)}
def check(path):
    S=secs(path); fsck_o.T.read_disk=lambda t:(S,[])
    return fsck_o.check(None)
if __name__=='__main__':
    r=check(sys.argv[1])
    for k,v in r.items():
        if not k.startswith('_'): print(k,v)
