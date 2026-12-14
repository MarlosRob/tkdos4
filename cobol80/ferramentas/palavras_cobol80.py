# Extrai a tabela de palavras reservadas do COBOL.COM (Microsoft COBOL-80 V3.0)
# Formato medido: [codigo][b2][nome com 2*(b2>>3) bytes, completado com espaco]; b2&7 = classe
import sys
d=open(sys.argv[1],'rb').read()
i=d.find(b'(PROCEDURE ')-1
res=[]
while True:
    c,b2=d[i],d[i+1]; n=2*(b2>>3)
    if n==0: break
    name=d[i+2:i+2+n]
    if not all(65<=x<=90 or 48<=x<=57 or x in (32,45) for x in name): break
    res.append((name.decode().rstrip(),c,b2&7)); i+=2+n
for nm,c,k in res: print('%-20s %02X %d'%(nm,c,k))
print(len(res),'palavras',file=sys.stderr)
