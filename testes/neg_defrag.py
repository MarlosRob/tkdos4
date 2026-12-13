import sys,copy,pickle; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T, check_defrag as C
tr=pickle.load(open('final_tracks.pkl','rb'))
print('positivo:',C.check('df_b.dsk',tr,quiet=True))
# T3.DAT esta em 116 = trilha 7 setor 4: corrompe 1 nibble do campo de dados desse setor (decodifica com checksum errado -> setor ilegivel)
n=copy.deepcopy(tr); t=n[7]
for i in range(len(t)-12):
    if t[i:i+3]==[0xD5,0xAA,0x96] and T.dec44(t[i+7],t[i+8])==4:
        j=i+14
        while t[j:j+3]!=[0xD5,0xAA,0xAD]: j+=1
        t[j+10]=0xD7 if t[j+10]!=0xD7 else 0xD9; break
print('negativo 1 (nibble corrompido em T3):'); print(C.check('df_b.dsk',n,quiet=True))
# negativo 2: bitmap com um bit errado no setor 120 (usado)
n=copy.deepcopy(tr); sec,bad=T.read_disk(n)
f,bm=T.read_fs(sec); print('bitmap original bit120 livre?',bm[120>>3]>>(120&7)&1)
