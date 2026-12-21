import sys,os,shutil,json
sys.path.insert(0,'/mnt/project-files/cobol80/trabalho/cobol_v19'); sys.path.insert(0,'/home/user/reg'); sys.path.insert(0,'/tmp/pdel')
import sim; os.chdir('/tmp/pdel'); import test_defrag as TD, groups
ins=dict(groups.ins); ins.update({'NOTAS':'30\r40\r99\r0\r','DATAS':'20261214\r20270101\r','TEXTO':'CASA AMARELA\r','MODERNO':'','NOVOS16':'','NOVOS17':'\r','CHAMADA':'12\r30\r','NOVOS18':'A\rSEGRED\r','NOVOS20':'','NOVOS23':'','NOVOS24':'','PRIN':''})
L={'01':['OLA','CALC','TABUADA','TELA'],'02':['AGENDA','ESTOQUE'],'03':['CLIENTES','RELAT'],'04':['NOTAS','DATAS','TEXTO','MODERNO'],'05':['NOVOS16','CHAMADA'],'06':['NOVOS20','NOVOS23'],'07':['NOVOS17','PRIN'],
   '08':['EX1','EX2','EX3'],'09':['EX4','EX5'],'10':['EX6','EX8'],'11':['EX7'],'13':[],'12':[],'14':[],'15':['NOVOS18','NOVOS24']}
OUTD=sys.argv[2] if len(sys.argv)>2 else '/home/user/w37/out'
d=sys.argv[1]; src=[f for f in os.listdir(''+OUTD+'') if f.startswith('COBOL80_TKDOS4_DISCO'+d)][0]
t='/tmp/d37/%s.dsk'%d; shutil.copy(''+OUTD+'/'+src,t)
s=groups.B.encode().decode('unicode_escape')
first=L[d][0]+'.CBL' if L[d] else 'AUTOEXEC.BAT'
if d!='14': s+='EDIT %s\r\x11'%first
for n in L[d]:
    if n.startswith('EX'): s+='COBOL %s\r'%n
    else: s+=('COBOL %s\r%s\r'%(n,n))+ins.get(n,'').encode().decode('unicode_escape')+'DEL %s.COM\r'%n
if d=='12': s+='CLIENTES\r'
s+='DIR\r'
snap={}
def hc(m,mem,dd):
    if mem.st.get('ram'): return
    snap['v']=bytes(mem[0x2000:0x4000])
res=TD.run(t,s,tmax=9000,hooks={0xFDED:hc})
open('/tmp/d37/%s_text.txt'%d,'w').write(res['text']); open('/tmp/d37/%s_scr.bin'%d,'wb').write(snap.get('v',b''))
print(d,'seg',round(res['secs']))
