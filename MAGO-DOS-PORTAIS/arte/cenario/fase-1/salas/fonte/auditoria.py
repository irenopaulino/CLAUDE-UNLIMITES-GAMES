# Confere onde cada peca do cenario caiu, sala por sala. Nao grava desenho nenhum.
# uso: python3 auditoria.py [salas]
import sys,os,collections
os.chdir(os.path.dirname(os.path.abspath(__file__)))
pede=sys.argv[1:]; sys.argv=['desenha.py']
fonte=open('desenha.py').read(); corte=fonte.index("pedido=sys.argv")
exec(compile(fonte[:corte],'desenha.py','exec'))
P=[]                                                       # (nome, x0, y0, x1, y1, no chao)
def ve(nome,caixa):
    velho=globals()[nome]
    def f(*a,**k): P.append(caixa(*a,**k)); return velho(*a,**k)
    globals()[nome]=f
ve('carimba',lambda n,x,v=False:(n,x,KIT[n]['y0'],x+KIT[n]['w'],KIT[n]['y1'],n!='hera'))
ve('teia',lambda x,y,v=False:('teia',x,y,x+18,y+18,False))
ve('tocha',lambda x,y:('tocha',x,y,x+14,y+30,False))
ve('papel',lambda x,y,w,hh,*a:('papel',x,y,x+w,y+hh,False))
_g=gaiola; soltas=[]
def gaiola(x,y):
    P.append(('gaiola',x-14,y,x+14,y+50,False)); _g(x,y)
    if any(g[j][x] not in 'ND' for j in range(TETO,y)): soltas.append(x)
def termina(*a,**k): pass
erros=collections.Counter(); onde=collections.defaultdict(set)
def erro(tipo,sala): erros[tipo]+=1; onde[tipo].add(sala)
for c in pede or list(SALAS):
    P.clear(); soltas.clear(); SALAS[c](); q=P[:]; d=D_
    if c in('1.1','G','O'): canto=[0,W-14]+[b for r in d['runa']+d['apagada'] for b in(r[0],r[0]+r[2])]
    else: canto=[0,W-14]+[b for r in [q for q in d['runa']+d['apagada']+d['pisca'] if q[2]<=q[3]*2]+d['parede'] for b in(r[0],r[0]+r[2])]
    for n,x0,y0,x1,y1,chao in q:
        if n=='teia' and min(min(abs(x0-k),abs(x1-k)) for k in canto)>8: erro('teia longe de canto',c)
        if chao and any(x0<h[1] and h[0]<x1 for h in d['buracos']): erro('peca em cima de buraco ou lava',c)
    for n,x0,y0,x1,y1,chao in q:
        if chao and c not in('1.1','G','O') and (x0<58 or x1>W-62): erro('peca na frente da passagem',c)
    if not PASSAGEM: erro('sala sem saida desenhada',c)
    for x in soltas: erro('gaiola sem corrente ate o teto',c)
    if not any(f[0] in('tocha','lampiao','vela') for f in FOGOS): erro('sala sem luz',c)
    g_=[r for r in q if r[5] or r[0] in('tocha','papel','gaiola')]
    for i,a in enumerate(g_):
        for b in g_[i+1:]:
            if a[0]==b[0]=='papel': continue
            if a[1]<b[3] and b[1]<a[3] and a[2]<b[4] and b[2]<a[4] and not(a[0] in KIT and b[0]=='papel' and a[0]=='armas_g'): erro('uma peca em cima da outra',c)
    j=sorted(x for x,*_ in JAN)
    if len(j)==2 and W>900 and j[1]<W*.45: erro('janelas todas do mesmo lado',c)
    t=sorted(r[1] for r in q if r[0]=='tocha')
    if any(b-a<60 for a,b in zip(t,t[1:])): erro('tochas coladas',c)
    v=sorted((r for r in q if r[5]),key=lambda r:r[1])
    if any(a[0]==b[0] for a,b in zip(v,v[1:])): erro('peca grande igual em seguida',c)
    if sum(r[0]=='gaiola' for r in q)>max(2,W//500): erro('gaiola demais',c)
for k,n in erros.most_common(): print(f'{n:4} {k} — {len(onde[k])} salas')
print('sem erro' if not erros else f'{sum(erros.values())} erros')
