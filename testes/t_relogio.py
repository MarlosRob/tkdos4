# Relogio do TK-DOS 4: viradas de dia/mes/ano e dia da semana contra datetime (usa d12x.dsk)
import sys,datetime,re; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T
cases=[(31,12,2026),(28,2,2027),(28,2,2028),(29,2,2028),(31,1,2026),(30,4,2026),(28,2,2099)]
scr='x\r\r\r'
for d,m,y in cases: scr+='~DATE %02d/%02d/%d\r~TIME 23:59:57\r~~~~\r~DATE\r\r~TIME\r\r'%(d,m,y)
txt=T.run(sys.argv[1] if len(sys.argv)>1 else 'd12x.dsk',scr,tmax=900)['text']
dates=re.findall(r'DATA ATUAL: (\w+) (\d\d)/(\d\d)/(\d{4})',txt)
wd=['SEGUNDA','TERCA','QUARTA','QUINTA','SEXTA','SABADO','DOMINGO']; ok=True
for d,m,y in cases:
    e=datetime.date(y,m,d)+datetime.timedelta(days=1)
    hit=[x for x in dates if (x[1],x[2],x[3])==('%02d'%e.day,'%02d'%e.month,str(e.year))]
    good=any(h[0]==wd[e.weekday()] for h in hit); ok&=good
    print((d,m,y),'->',e.strftime('%d/%m/%Y'),wd[e.weekday()],'OK' if good else 'FALHOU')
print('TODOS OK' if ok else 'HA FALHA')
