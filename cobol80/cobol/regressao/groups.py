C='/mnt/project-files/cobol80/trabalho/cobol/'
B='x\\r\\r\\r'
def run1(n,inp='',dele=True): return 'COBOL %s\\r%s\\r%s'%(n,n,inp)+('DEL %s.COM\\r'%n if dele else '')
G={}
e=C+'exemplos/'
G['g1']=(','.join(e+n+'.CBL' for n in ['HELLO','TESTE1','TESTE2','TESTE3','TESTE4','TESTE5','TESTE6','TESTE7','TESTE8','ERRO1','ERRO2']),
 B+run1('HELLO','MARLOS\\r55\\r')+''.join(run1(n) for n in ['TESTE1','TESTE2','TESTE3','TESTE4','TESTE5','TESTE6'])+run1('TESTE7','\\r\\r\\r\\r\\r')+run1('TESTE8','\\r12\\r34\\r')+'COBOL ERRO1\\rCOBOL ERRO2\\rDIR\\r',4000)
a=C+'exemplos_m4/'
G['g2']=(','.join(a+'ARQ%d.CBL'%i for i in range(1,6)),B+''.join(run1('ARQ%d'%i) for i in range(1,6))+'DIR\\r',4000)
t=C+'testes_m5/'
G['g3']=(','.join(t+n+'.CBL' for n in ['EF1','EF2','EF3','EF4','TESTE9','CANTO','CANTO2']),B+''.join(run1(n) for n in ['EF1','EF2','EF3','EF4','TESTE9','CANTO'])+run1('CANTO2','X\\r')+'DIR\\r',4000)
m=C+'exemplos_m5/'
ins={'OLA':'MARLOS\\r55\\r','CALC':'12\\r+\\r30\\rN\\r','TABUADA':'7\\r','TELA':'MARLOS\\rCURITIBA\\r55\\rS\\r','AGENDA':'1\\rANA\\r3333\\r1\\rBETO\\r4444\\r2\\r3\\r','ESTOQUE':'1\\r7\\rPARAFUSO\\r3\\r7\\r20\\r5\\r6\\r','CLIENTES':'1\\r10\\rJOAO\\r3\\r10\\r50\\r5\\r6\\r','RELAT':''}
G['g4']=(','.join(m+n+'.CBL' for n in ins),B+''.join(run1(n,ins[n]) for n in ins)+'DIR\\r',5000)
