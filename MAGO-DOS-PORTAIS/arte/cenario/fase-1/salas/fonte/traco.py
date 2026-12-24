# O traco da fase: contorno firme, cor propria chapada, poucas pinceladas quebradas, forma torta.
# A luz fica fora do desenho: <sala>-luz.png, 1 ponto para cada 4x4, 128 = cor original. Quem junta e o jogo.
C.update({'a':'1d74a4','A':'1c5a92','z':'4f86b8','J':'a84450','I':'70435c','j':'f59a80','y':'ffd29a','d':'d6e08a','l':'8c5258','L':'cc8044','F':'ffcc78'})
RGB={k:h(v) for k,v in C.items()}
def fogo(tipo,x,y,r=0,f=0,*larg): FOGOS.append([tipo,int(x),int(y),*larg]); r and LUZES.append((x,y,r,f))
# ------------------------------------------------------------ formas
def Q(x0,y0,x1,y1): return {(x,y) for x in range(x0,x1) for y in range(y0,y1)}
def E(cx,cy,rx,ry): return {(cx+i,cy+j) for i in range(-rx,rx+1) for j in range(-ry,ry+1) if (i/(rx+.4))**2+(j/(ry+.4))**2<=1}
def poli(*ps):
    S=set()
    for y in range(min(q[1] for q in ps),max(q[1] for q in ps)+1):
        c=sorted(a[0]+(y+.01-a[1])*(b[0]-a[0])/(b[1]-a[1]) for a,b in zip(ps,ps[1:]+ps[:1]) if (a[1]<=y+.01<b[1]) or (b[1]<=y+.01<a[1]))
        for a,b in zip(c[::2],c[1::2]): S|={(x,y) for x in range(round(a),round(b)+1)}
    return S
def T(x0,y0,x1,y1,e=4):
    n=max(abs(x1-x0),abs(y1-y0),1); deit=abs(x1-x0)>=abs(y1-y0)
    return {(round(x0+(x1-x0)*k/n)+(0 if deit else q),round(y0+(y1-y0)*k/n)+(q if deit else 0)) for k in range(n+1) for q in range(e)}
def linha_fora(S,c='D',grosso=0):
    for x,y in S:
        for q in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if q not in S: p(*q,c)
    for k in range(grosso):                                # peca grande: a linha engrossa embaixo e a direita
        for x,y in S:
            for q in((x+2+k,y),(x,y+2+k),(x+1,y+1+k)):
                if q not in S: p(*q,c)
def pincel(S,c,n,seed,wm=(5,17),pe=False):
    """pincelada quebrada: traco de 1 px que muda de linha no meio e falha na ponta"""
    if not S: return
    R=random.Random(seed*131+len(S)); L_=sorted(S)
    for _ in range(n):
        x,y=R.choice(L_); w=R.randint(*wm); q=R.randint(2,max(3,w-2)); d=R.choice((-1,1)); g2=R.random()<.3
        for i in range(w):
            if i==w-2 and R.random()<.5: continue
            u=(x+i,y+(d if i>=q else 0)) if not pe else (x+(d if i>=q else 0),y+i)
            if u in S: p(*u,c)
            v=(u[0],u[1]+1) if not pe else (u[0]+1,u[1])
            if g2 and 1<i<w*.5 and v in S: p(*v,c)
def bloco_(S,cor,claro=None,escuro=None,seed=1,n=(2,3),grosso=0,pe=False,o='D',fio=True):
    """uma forma chapada: linha em volta, fio de luz em cima (falhado), sombra embaixo e poucas pinceladas"""
    if o: linha_fora(S,o,grosso)
    for q in S: p(*q,cor)
    area=len(S)
    if escuro: pincel(S,escuro,max(1,area*n[1]//260),seed,pe=pe)
    if claro: pincel(S,claro,max(1,area*n[0]//260),seed+7,(4,12),pe=pe)
    if fio:
        for x,y in S:
            if claro and (x,y-1) not in S and (x*7//11+x//5+seed)%8: p(x,y,claro)
            if escuro and (x,y+1) not in S and (x//4+seed)%6: p(x,y,escuro)
def lasca(S,seed,n=3):
    """tira nacos da borda, para nenhum lado ficar de regua"""
    R=random.Random(seed); B=sorted(q for q in S if any((q[0]+a,q[1]+b) not in S for a,b in((1,0),(-1,0),(0,1),(0,-1))))
    S=set(S)
    for _ in range(n):
        x,y=R.choice(B); S-=E(x,y,R.randint(1,3),R.randint(0,1))
    return S
def tabua_(x0,y0,x1,y1,esp,cor='6',claro='7',escuro='5',seed=1,grosso=0):
    """tabua torta de ponta a ponta, com ponta lascada, no e prego"""
    R=random.Random(seed*31+x0); S=lasca(T(x0,y0,x1,y1,esp),seed,max(1,abs(x1-x0)//50)); deit=abs(x1-x0)>abs(y1-y0); bloco_(S,cor,claro,escuro,seed,grosso=grosso,pe=not deit)
    for f_ in(.04,.94):
        a,b=round(x0+(x1-x0)*f_),round(y0+(y1-y0)*f_)
        if esp>3: a+=0 if deit else esp//2; b+=esp//2 if deit else 0; p(a,b,'D'); p(a+1,b,claro)
    if esp>5 and len(S)>150:
        a,b=sorted(S)[R.randint(len(S)//4,len(S)*3//4)]
        for (i,j),c in {(0,0):'D',(1,0):'D',(-1,0):escuro,(2,0):escuro,(0,-1):escuro,(1,1):escuro}.items():
            if (a+i,b+j) in S: p(a+i,b+j,c)
def junta(im,luz):
    """como o jogo junta desenho e luz: so para a previa"""
    a_,l_=luz.size[1],luz.size[0]; u=np.array(luz.resize((l_*4,a_*4),Image.BICUBIC).crop((0,0,W,H)),float)/255
    out=np.array(im.convert('RGB'),float)/255*u*u*4; out=np.where(out>.8,.8+.2*(1-np.exp(-(out-.8)/.2)),out); v=Image.fromarray((np.clip(out,0,1)*255).astype('uint8'))
    for t,x,y,*_ in FOGOS:
        for j,l in enumerate(CHAMA.strip('\n').split('\n')):
            for i,c in enumerate(l):
                if c!='.' and 0<=x-4+i<W: v.putpixel((x-4+i,y-10+j),RGB[c])
    return v
CHAMA='''
...o....
...oo...
..oYo...
..oYYo..
.oYYYYo.
.oYYYYo.
oYYffYYo
oYfffYYo
oYYffYYo
.oYYYYo.'''
from scipy.ndimage import label
def matiz(seed,frac=.16):
    """pedra de outra cor aqui e ali (vinho e aco), para a parede nao ser um azul so"""
    ch=np.array(g); lb,n=label(np.isin(ch,list('ZwWx'))&(np.mgrid[0:H,0:W][0]<LAB+17)); R=random.Random(seed); tam=np.bincount(lb.ravel())
    for k in range(1,n+1):
        if not 70<tam[k]<560 or R.random()>frac: continue
        t={'Z':'M','w':'m','W':'P','x':'N'}; ys,xs=np.where(lb==k)
        if ys[0]<FUNDO and R.random()<.4 and xs[0]>330: t={'Z':'5','w':'I','W':'5','x':'l'}
        for y,x in zip(ys,xs): p(x,y,t[g[y][x]])
def gasto_(seed,n=26):
    """pancada e trinca curta na pedra da borda: nada de faixa lisa"""
    R=random.Random(seed)
    for _ in range(n):
        a=R.randint(4,W-20); b=R.choice((R.randint(12,22),R.randint(243,253)))
        for k in range(R.randint(4,10)): p(a,b,'P'); p(a+1,b,'w' if k%3==0 else 'W'); a+=R.choice((0,1,1)); b=min(max(b+R.choice((-1,0,1)),12),254)
