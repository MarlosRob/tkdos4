# Confere o resultado do DEFRAG contra um oraculo independente (Python), por decodificador independente.
import sys; sys.path.insert(0,'.'); sys.path.insert(0,'m')
import test_defrag as T, diskmodel as D
def before(path):
    dsk=open(path,'rb').read()
    return [D.build_track(dsk,t) for t in range(35)]
def oracle(files):
    """compactacao esperada: ordem por inicio; trilha 17 (272..287) nao pode ser coberta"""
    cur=16; exp={}
    for name,(st,ns,ln,data) in sorted(files.items(),key=lambda kv:kv[1][0]):
        if ns==0: exp[name]=st; continue
        if cur<288 and cur+ns>272: cur=288
        exp[name]=cur; cur+=ns
    return exp
def used_bitmap(files):
    used=set(range(16))|set(range(272,288))
    for n,(st,ns,ln,d) in files.items(): used|=set(range(st,st+ns))
    return used
def check(orig_path,tracks,expect_moved=True,quiet=False):
    sec0,bad0=T.read_disk(before(orig_path)); f0,bm0=T.read_fs(sec0)
    sec1,bad1=T.read_disk(tracks); f1,bm1=T.read_fs(sec1)
    ok=True
    def say(*a):
        if not quiet: print(*a)
    say('setores ilegiveis antes/depois:',len(bad0),len(bad1))
    if bad1: ok=False
    exp=oracle(f0) if expect_moved else {n:v[0] for n,v in f0.items()}
    say('arquivos antes:',{n:(v[0],v[1]) for n,v in f0.items()})
    say('arquivos depois:',{n:(v[0],v[1]) for n,v in f1.items()})
    if set(f0)!=set(f1): print('ERRO: lista de arquivos mudou'); ok=False
    for n in f0:
        if n not in f1: continue
        if f1[n][0]!=exp[n]: print('ERRO inicio',n,'esperado',exp[n],'obtido',f1[n][0]); ok=False
        if f1[n][3]!=f0[n][3]: print('ERRO CONTEUDO',n); ok=False
        if f1[n][1:3]!=f0[n][1:3]: print('ERRO tamanho',n); ok=False
    used=used_bitmap(f1)
    bmfree={s for s in range(560) if bm1[s>>3]>>(s&7)&1}
    if bmfree!=set(range(560))-used:
        print('ERRO bitmap: diferencas',sorted(bmfree^(set(range(560))-used))[:20]); ok=False
    j=[sec1[272+10][0],sec1[272+11][0]]
    if j!=[0,0]: print('ERRO: diario ainda ativo',j); ok=False
    say('RESULTADO:','OK' if ok else 'FALHOU')
    return ok
if __name__=='__main__':
    pass
def detail(orig_path,tracks):
    """(conteudo_ok, inicios_ok, bitmap_ok, diario_limpo, ilegiveis) sem imprimir"""
    sec0,_=T.read_disk(before(orig_path)); f0,_b=T.read_fs(sec0)
    sec1,bad1=T.read_disk(tracks)
    try: f1,bm1=T.read_fs(sec1)
    except KeyError: return (False,False,False,False,bad1)
    exp=oracle(f0)
    cont=all(n in f1 and f1[n][3]==f0[n][3] and f1[n][1:3]==f0[n][1:3] for n in f0)
    ini=all(n in f1 and f1[n][0]==exp[n] for n in f0)
    used=used_bitmap(f1); bmfree={s for s in range(560) if bm1[s>>3]>>(s&7)&1}
    bmok=(bmfree==set(range(560))-used)
    jl=all(sec1.get(272+k,(None,b''))[0] in (0,) for k in (10,11)) if 282 in sec1 and 283 in sec1 else None
    return (cont,ini,bmok,jl,bad1)
