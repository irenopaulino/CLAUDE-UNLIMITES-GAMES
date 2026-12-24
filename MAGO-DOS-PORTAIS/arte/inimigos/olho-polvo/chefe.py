# Olho-Polvo, chefe do fim da Fase 1, em pecas que se mexem: python3 chefe.py -> arte/inimigos/chefe/
# O desenho e o aprovado pelo Ireno em 24/12/2026 (traco torto, escama de dragao, acabamento da parede).
# Tela de 300x215; no jogo o canto dela fica em (330,18). Mudou aqui: rode, importe e olhe no jogo.
import math,os,random
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import binary_dilation as gorda,binary_erosion as magra,distance_transform_edt as edt
hx=lambda c:(int(c[:2],16),int(c[2:4],16),int(c[4:],16),255); SAI=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','chefe')
W,H=300,215; R=random.Random(11)
im=np.zeros((H,W,4),'uint8')
def torto(ps,amp=1.8,passo=6,fechado=True):
    """contorno de mao: cada lado vira degraus irregulares"""
    o=[]; n=len(ps)
    for i in range(n if fechado else n-1):
        (x0,y0),(x1,y1)=ps[i],ps[(i+1)%n]; L=math.hypot(x1-x0,y1-y0); k=max(1,round(L/passo)); nx,ny=(y1-y0)/max(L,1),-(x1-x0)/max(L,1)
        for j in range(k):
            t=(j+(R.uniform(-.3,.3) if j else 0))/k; d=R.uniform(-amp,amp) if j else 0; o.append((x0+(x1-x0)*t+nx*d,y0+(y1-y0)*t+ny*d))
    return o
def area(ps,**k):
    q=Image.new('1',(W,H)); ImageDraw.Draw(q).polygon([(round(x),round(y)) for x,y in torto(ps,**k)],fill=1); return np.array(q)
def fio(m,cor,falha=.0,luz=None):
    b=gorda(m)&~m
    for y,x in zip(*np.where(b)): im[y,x]=hx(cor if not(luz and (x//5*7+y//4*3)%5==0) else luz)
def pincela(m,rampa,luz,rumo,n,seed,comp=(2,7),esp=(1,2),solto=.2,estranha=()):
    """tracos curtos no sentido da forma; tom pela luz, com erro de mao; alguns passam da borda"""
    q=random.Random(seed); ys,xs=np.where(m); novo=m.copy()
    tom=lambda l:rampa[max(0,min(len(rampa)-1,int(l*len(rampa))))]
    M=np.random.default_rng(seed).uniform(-.10,.10,(H//4+2,W//5+2))
    for y,x in zip(ys,xs): im[y,x]=hx(tom(luz(x,y)+M[y//4,(x+(y//4)*3)//5%(W//5)]))
    for _ in range(int(len(xs)*n)):
        i=q.randrange(len(xs)); x,y=xs[i],ys[i]; c=tom(luz(x,y)+q.choice((-.17,-.12,.12,.15)))
        if estranha and q.random()<.02: c=q.choice(estranha)
        a=rumo(x,y)+q.uniform(-.25,.25); e=q.randint(*esp)
        for k in range(q.randint(*comp)):
            for z in range(e):
                xx,yy=int(round(x+math.cos(a)*k-math.sin(a)*z)),int(round(y+math.sin(a)*k+math.cos(a)*z))
                if 0<=xx<W and 0<=yy<H and(m[yy,xx] or (q.random()<solto and k<3)): im[yy,xx]=hx(c); novo[yy,xx]=True
    return novo
PELE=['251736','46263c','4c1a2c','6c2944','a84450']; FUNDO=['141830','141830','251736','251736']
# ---------------------------------------------------------------- vao arrombado
vao=area([(74,156),(70,120),(76,82),(88,56),(110,38),(136,30),(163,33),(190,38),(212,57),(226,84),(228,121),(222,157)],amp=3.5,passo=8)
im[vao]=hx('141830'); VAO=im.copy()
def bloco(ps,seed,claro=0):
    m=area(ps,amp=1.3,passo=6); q=random.Random(seed); x0=min(p[0] for p in ps); x1=max(p[0] for p in ps); y0=min(p[1] for p in ps); y1=max(p[1] for p in ps)
    im[m]=hx('565b7e'); d=edt(m)
    for y,x in zip(*np.where(m)):
        cima=not m[max(0,y-2),x]; baixo=not m[min(H-1,y+2),x]
        if cima and (x//4+seed)%5: im[y,x]=hx('8a8fb0')
        elif baixo or (x-x0<2): im[y,x]=hx('3e4262')
    for _ in range(4): # lascas e riscos
        a,b=q.randint(int(x0)+1,int(x1)-2),q.randint(int(y0)+2,int(y1)-1); c=q.choice(('3e4262','3e4262','262a42','8a8fb0'))
        for k in range(q.randint(2,6)):
            for z in range(q.randint(1,2)):
                if 0<=b+z<H and 0<=a+k<W and m[b+z,a+k]: im[b+z,a+k]=hx(c)
    fio(m,'251736')
# ---------------------------------------------------------------- carne: dobras montadas umas nas outras
raio=lambda x,y:math.atan2(y-94,x-150)+math.pi/2
carne=area([(80,128),(79,92),(92,64),(118,47),(150,42),(183,48),(207,66),(219,94),(215,130),(190,148),(150,153),(108,148)],amp=3,passo=9)&vao
pincela(carne,FUNDO+['4c1a2c'],lambda x,y:.95-math.hypot((x-150)/72,(y-92)/58)*.62,raio,.5,1,solto=0)
def dobra(ps,seed,base=.55,rumo=None,rampa=PELE,**k):
    m=area(ps,amp=1.9,passo=5); ys=np.where(m)[0]; a,b=ys.min(),ys.max(); xs=np.where(m)[1]; c,d=xs.min(),xs.max()
    n=pincela(m,rampa,lambda x,y:base+.38-(y-a)/max(1,b-a)*.62-(x-c)/max(1,d-c)*.12,rumo or raio,.075,seed,estranha=('5b4d84','70435c'),**k); return n
# cabeca: uma massa so, torta, mais alta de um lado; embaixo ela afunda no escuro sem linha
cab=area([(92,128),(88,110),(90,92),(94,75),(103,62),(114,55),(127,49),(143,45),(160,46),(174,51),(187,54),(198,64),(206,75),(210,91),(208,108),(204,123),(192,134),(176,140),(158,146),(139,144),(120,141),(103,136)],amp=2.4,passo=6)
def lcab(x,y): return .98-(y-46)/100*.92-abs(x-138)/72*.16-(.10 if (x//9+y//7)%4==0 else 0)
n=pincela(cab,PELE,lcab,raio,.07,3,comp=(3,8),estranha=('5b4d84','70435c')); fio(n,'1c1024',luz='3d1115')
def ponta(x,y,a,L,g,l,q):
    """uma lasca de pele, como um galho de pinheiro: larga na raiz, ponta rasgada, luz em cima e vao roxo embaixo"""
    ca=math.cos(a); curva=q.uniform(-.25,.25); C={}; j=0
    for k in range(int(L)+1):
        t=k/L; w=g*(1-t**1.6)+.4
        if k%3==0: j=q.uniform(-.9,.9)
        a_=a+curva*t; cx,cy=x+math.cos(a_)*k,y+math.sin(a_)*k; z=-w+j*.6
        while z<=w+j:
            xx,yy=round(cx-math.sin(a_)*z),round(cy+math.cos(a_)*z); o=z/max(w,.6)
            if 0<=xx<W-1 and 1<=yy<H-3: C[(xx,yy)]=(t,o)
            z+=.6
    baixo=1 if ca>=0 else -1
    for (xx,yy) in C:
        for d in(1,2):
            if (xx,yy+d) not in C and im[yy+d,xx,3]: im[yy+d,xx]=hx('251736' if d==1 or q.random()<.6 else '46263c')
    for (xx,yy),(t,o) in C.items():
        v=l-(yy-y)/max(L,1)*.10-o*baixo*.13-t*.10+(((xx//3)*5+yy//2*3)%7==0)*.12-(((xx//4)*3+yy//2*5)%6==0)*.12
        im[yy,xx]=hx(PELE[max(0,min(4,int(v*5)))])
    if l>.55:
        for xx,yy in [p for p in C if (p[0],p[1]-1) not in C]:
            if (xx//3+yy)%3: im[yy,xx]=hx('e08858' if l>.9 and (xx//2)%4==0 else 'a84450')
qp=random.Random(17)
# uma luz so: do alto, um pouco da esquerda. Tom = forma; a escama so sobe ou desce um degrau.
TOM=['251736','251736','4c1a2c','4c1a2c','6c2944','6c2944','a84450','a84450']; LX,LY,LZ=-.42,-.74,.52
def cor(v): return hx(TOM[max(0,min(7,int(v*8.6)))])
def forma(x,y): # cabeca como um ovo
    nx,ny=(x-149)/66,(y-96)/56; r=nx*nx+ny*ny
    if r>1: k=1/math.sqrt(r); nx*=k; ny*=k; r=1
    return .10+.80*max(0,nx*LX+ny*LY+math.sqrt(max(0,1-r))*LZ)
def escama(x,y,a,L,g,l,q,onde=None,raiz=True):
    """escama de dragao: base na sombra da de cima, dorso claro, bico torto e um vao escuro por baixo"""
    C={}; e0,e1=q.uniform(-.8,.8),q.uniform(-.8,.8); torce=q.uniform(-.14,.14); quebra=q.random()<.12
    for k in range(int(L)+1):
        t=k/L; w=g*(1-max(0,(t-.35)/.65)**1.9)+.3
        if quebra and t>.72: w*=.45
        a_=a+torce*t; cx,cy=x+math.cos(a_)*k,y+math.sin(a_)*k; z=-w+(e0 if k%4<2 else 0)*.5
        while z<=w+(e1 if k%5<2 else 0)*.5:
            xx,yy=round(cx-math.sin(a_)*z),round(cy+math.cos(a_)*z)
            if 1<=xx<W-2 and 1<=yy<H-3 and (onde is None or onde[yy,xx]): C[(xx,yy)]=(t,z/max(w,.5))
            z+=.55
    if not C: return
    st=q.randrange(9); vao_=hx('251736'); liso=l<.24
    for (xx,yy),(t,o) in C.items(): # vao de 1 px, falhado
        if t<.35: continue
        for dx,dy in((0,1),(1,0),(-1,0)):
            p=(xx+dx,yy+dy)
            if p not in C and im[p[1],p[0],3] and (onde is None or onde[p[1],p[0]]) and (xx//3+yy//2+st)%11: im[p[1],p[0]]=vao_ if not liso else hx('1c1024')
    for (xx,yy),(t,o) in C.items(): im[yy,xx]=cor(l-(.13 if t<.2 and raiz else 0))
    for (xx,yy),(t,o) in C.items(): # fio de luz do lado de cima, sombra chapada embaixo a direita
        ox,oy=-math.sin(a)*o,math.cos(a)*o; f=ox*LX+oy*LY
        if (xx-1,yy) not in C and f>.1 and t>.25 and (yy+st)%5 and l>.3: im[yy,xx]=cor(l+.22) if l<.72 else hx('e08858' if (yy+st)%3 else 'a84450')
        elif t>.45 and f<-.30 and (xx//4+st)%5: im[yy,xx]=cor(l-.17)
    if g>4 and q.random()<.4: # uma pincelada
        xs=sorted(C); x0,y0=q.choice(xs); w=q.randint(3,6)
        for k in range(w):
            p=(x0+k,y0+(k>w//2))
            if p in C: im[p[1],p[0]]=cor(l-.15)
def pinceladas(m,luz,n,seed):
    """as mesmas pinceladas quebradas da parede: 1 px, deitadas, mudam de linha no meio"""
    q=random.Random(seed); ys,xs=np.where(m)
    for _ in range(n):
        i=q.randrange(len(xs)); x,y=xs[i],ys[i]; w=q.randint(4,12); c=q.choice((-.14,-.14,.13)); d=q.choice((-1,1)); b=q.randint(2,w)
        for k in range(w):
            xx,yy=min(W-1,x+k),min(H-1,max(0,y+(d if k>=b else 0)))
            if m[yy,xx]: im[yy,xx]=cor(luz(x,y)+c)
from scipy.ndimage import gaussian_filter as gf
campo=gf(np.random.default_rng(31).standard_normal((H,W)),9); campo/=campo.std()
im[cab]=[cor(0)]; 
for y,x in zip(*np.where(cab)): im[y,x]=cor(forma(x,y)-.05)
pinceladas(cab,lambda x,y:forma(x,y)-.05,70,5)
def sombra(m,dx,dy,fora=95):
    """sombra que uma parte joga no que esta atras"""
    z=np.zeros_like(m); z[dy:,dx:]=m[:H-dy,:W-dx]; z&=~m
    desce={hx(b):hx(a) for a,b in(('1c1024','251736'),('251736','4c1a2c'),('4c1a2c','6c2944'),('6c2944','a84450'),('a84450','e08858'),('262a42','3e4262'),('3e4262','565b7e'),('565b7e','8a8fb0'),('5b4d84','b8aed2'),('b8aed2','ebdccf'))}
    for y,x in zip(*np.where(z)):
        c=tuple(int(v) for v in im[y,x])
        if c[3]==0: im[y,x]=(20,24,48,fora)
        elif c in desce: im[y,x]=desce[c]
# espinhos do alto
velho=im.copy()
for x,y,a,L,g in((97,84,-2.75,13,5),(101,70,-2.45,19,6),(110,60,-2.2,12,5),(119,54,-1.95,22,7),(131,50,-1.95,11,5),(142,48,-1.5,15,6),(156,49,-1.35,9,5),(166,51,-1.1,20,7),(179,55,-1.15,12,5),(190,60,-.75,17,6),(199,70,-.65,11,5),(206,82,-.3,15,5)):
    escama(x,y,a,L,g,.52-(x-150)/190,qp)
mud=(im!=velho).any(-1)&~cab
for y,x in zip(*np.where(gorda(mud)&~mud&~cab)): im[y,x]=hx('251736')
# fileiras como telhado: as de cima cobrem as de baixo; grandes na testa, miudas perto do olho
fil=[(139,.62),(131,.68),(123,.74),(115,.78),(107,.84),(99,.9),(91,1),(83,1.05),(74,1.12),(65,1.15),(56,1.1),(48,.95)]
def fileira(k):
    y0,tam=fil[k]
    meia=66*math.sqrt(max(.05,1-((y0-94)/57)**2)); n=max(3,round(meia*2/(10.5*tam)))
    for i in range(n+1):
        u=((i+(.5 if k%2 else 0))/n)*2-1
        if abs(u)>1.02: continue
        fecha=math.sqrt(max(.12,1-(u*.93)**2)); x=149+meia*math.sin(u*1.42)+qp.uniform(-1.1,1.1); y=y0+9*u*u*(1 if y0<95 else -.4)+qp.uniform(-1.3,1.3)
        if campo[min(H-1,int(y+5)),int(x)]<(-9 if y0<95 else -.2): continue
        escama(x,y,math.pi/2-u*.85+qp.uniform(-.1,.1),13*tam*qp.uniform(.88,1.15),6.4*tam*(.45+.55*fecha)*qp.uniform(.9,1.1),forma(x,y+4)-.03+qp.choice((-.10,-.04,0,.03,.07)),qp,cab,k<11)
for k in range(len(fil)): fileira(k)
from scipy.ndimage import binary_fill_holes as cheia,label
CORPO=cheia((im!=VAO).any(-1)|cab)|carne
# olho: abertura torta, canto caido, um lado mais aberto
olho=area([(102,94),(105,84),(116,80),(129,85),(141,91),(150,95),(158,91),(171,81),(184,77),(195,82),(199,92),(193,102),(181,109),(169,117),(153,121),(137,119),(123,114),(111,106)],amp=1.2,passo=6)
D=edt(olho)
for y,x in zip(*np.where(olho)):
    cima=y<84+abs(x-150)*-.05+((x//5)*3%4)+(8 if 128<x<172 else 0); sujo=((x//9*5+y//4*3)%13==0); k='5b4d84' if (D[y,x]<2 and (x//5)%3==0) or cima and D[y,x]<8 else 'b8aed2' if sujo or D[y,x]<8+((x//6+y//3)%3)*1.6 or x<118+(y//3%3)*2 else 'ebdccf'
    im[y,x]=hx(k)
# manchas sujas e veias grossas e quebradas
for x,y,l in((112,97,5),(176,104,6),(183,90,5),(121,104,4),(188,97,3)):
    for k in range(l): im[y+(k%3==1),x+k]=hx('b8aed2'); im[y+1,x+k]=hx('ec847c' if k%2 else 'b8aed2')
def veia(ps):
    for (x0,y0),(x1,y1) in zip(ps,ps[1:]):
        n=max(abs(x1-x0),abs(y1-y0),1)
        for k in range(n+1):
            x,y=round(x0+(x1-x0)*k/n),round(y0+(y1-y0)*k/n)
            if olho[y,x]: im[y,x]=hx('a84450')
for v in([(103,92),(108,93),(110,96),(115,95)],[(108,93),(111,90),(114,90)],[(108,103),(113,103),(117,106),(121,105)],[(196,86),(191,88),(188,86),(183,88),(180,87)],[(191,88),(188,92),(184,93)],[(192,101),(186,99),(182,102),(178,101)],[(186,99),(183,97)]): veia(v)
# arregalado: o branco continua por baixo da palpebra
q=Image.new('1',(W,H)); ImageDraw.Draw(q).polygon([(102,95),(104,86),(110,78),(121,72),(133,70),(143,74),(152,77),(161,74),(172,69),(184,68),(194,74),(201,84),(200,94)],fill=1); OLHAO=np.array(q)|olho
GLOBO=np.zeros_like(im); GLOBO[OLHAO]=hx('b8aed2')
for y,x in zip(*np.where(OLHAO&~olho)):
    if (x//6+y//3)%3 and x>118: GLOBO[y,x]=hx('ebdccf')
GLOBO[olho]=im[olho]; alto_=olho&(np.mgrid[0:H,0:W][0]<100)&(GLOBO[...,0]==0x5b); GLOBO[alto_]=hx('b8aed2')
# iris: mancha angulosa, raios desiguais, fenda torta
iris=area([(125,98),(127,90),(133,84),(142,82),(150,85),(156,91),(158,100),(155,109),(148,115),(139,116),(131,112),(126,106)],amp=1.1,passo=5); IRIS=np.zeros_like(im)
E1=edt(area([(125,98),(127,90),(133,84),(142,82),(150,85),(156,91),(158,100),(155,109),(148,115),(139,116),(131,112),(126,106)],amp=.6,passo=5))
q=random.Random(6); cunha=[q.choice((0,1.5,3,4.5)) for _ in range(23)]
for y,x in zip(*np.where(iris)):
    s=cunha[int((math.atan2(y-99,x-141)+math.pi)/(2*math.pi)*22.99)]; e=E1[y,x]
    IRIS[y,x]=hx('3d1115' if e<1.6 else 'e0502f' if e<3.6+s*.5 else 'c8701f' if e<6.5+s else 'ffcf4a')
for y,(a,b) in zip(range(88,112),((141,141),(140,142),(140,142),(140,143),(139,143),(139,143),(139,144),(138,144),(138,144),(139,144),(139,144),(139,143),(139,143),(140,144),(140,144),(140,144),(140,143),(141,143),(140,143),(140,143),(141,143),(141,142),(141,142),(142,142))):
    for x in range(a,b+1): 
        if iris[y,x]: IRIS[y,x]=hx('1c1024')
for x,y in((133,91),(134,91),(135,91),(133,92),(134,92),(132,93),(150,107),(151,106)): IRIS[y,x]=hx('fff8e6')
for y in(84,85,86,87): IRIS[y,141]=hx('1c1024')
m=iris&olho; im[m]=IRIS[m]
ba=gorda(olho)&~olho
for y,x in zip(*np.where(ba)):
    if y>98: im[y,x]=hx('4c1a2c' if (x//7+y//5)%3 else '6c2944')
    else: im[y,x]=hx('1c1024')
# palpebra: escamas grandes de sobrancelha, tortas, jogando sombra no globo. Quatro aberturas com as MESMAS escamas
def sobe(y0,n,L,g,camada,q):
    for i in sorted(range(n),key=lambda i:-abs(i-n/2+.7)):
        u=(i+.5)/n*2-1; x=149+u*53+q.uniform(-1.5,1.5); y=y0+(5 if camada==0 else 7)*u*u-3*(u>0)*u+q.uniform(-1.5,1.5)
        escama(x,y,math.pi/2-u*.62+q.uniform(-.12,.12),L*q.uniform(.85,1.12),g*q.uniform(.85,1.1),(.60 if camada==0 else .74)-abs(u+.25)*.26+q.uniform(-.04,.04),q)
antes=im.copy(); PALP={}; memo={}
def guarda(k):
    if k in memo: qp.setstate(memo[k])
    else: memo[k]=qp.getstate()
for D in(0,-9,15,39):
    im[:]=antes; guarda('a'); sobe(78+D,9,17,8,0,qp); guarda('b'); sobe(69+D,10,16,7.5,1,qp)
    for j,y in enumerate(range(60+D,66,-9)): sobe(y,9+j%2,16,7.8,1,random.Random(90+j))
    for k in(9,10,11): guarda(k); fileira(k) # a testa cobre a base da sobrancelha
    franja=(im!=antes).any(-1); furo=(OLHAO if D<0 else olho)&~cheia(franja); furo&=np.mgrid[0:H,0:W][0]>66; lb=label(furo)[0]; furo=lb==np.bincount(lb[lb>0]).argmax() if furo.any() else furo
    b=np.zeros_like(im); m=(CORPO|franja)&~furo; b[m]=im[m]; b[m&(b[...,3]>0),3]=255
    for d_,a in((5,70),(2,150)): # a palpebra faz sombra no globo
        z=np.zeros_like(furo)
        for t in range(1,d_+1): z[t:]|=franja[:-t]
        b[z&furo]=(0x25,0x17,0x36,a)
    PALP[D]=b
def pilha(*c):
    o=Image.new('RGBA',(W,H))
    for a in c: o.alpha_composite(Image.fromarray(a))
    return np.array(o)
im=np.zeros_like(im)
# ---------------------------------------------------------------- grade torta e enferrujada
def barra(ps):
    for (x0,y0),(x1,y1) in zip(ps,ps[1:]):
        for y in range(y0,y1):
            x=round(x0+(x1-x0)*(y-y0)/(y1-y0))
            if not vao[y,x]: continue
            c=('3e4262','565b7e','4d5a86') if (y//5+x)%4 else ('502a38','945634','502a38')
            im[y,x-1]=hx('141830'); im[y,x]=hx(c[1]); im[y,x+1]=hx(c[1] if y%11>2 else c[0]); im[y,x+2]=hx(c[0]); im[y,x+3]=hx('141830')
for p in([(88,50),(87,84),(89,112),(87,158)],[(108,34),(109,47),(104,58)],[(130,28),(131,38),(126,46),(121,49)],[(168,28),(167,37),(172,46)],[(190,34),(191,50),(197,61)],[(212,54),(214,90),(212,124),(213,158)],[(112,136),(107,144),(108,158)],[(133,141),(132,158)],[(161,147),(165,150),(164,158)],[(190,134),(193,143),(191,158)]): barra(p)
# ---------------------------------------------------------------- aro: blocos soltos, tortos, uns faltando
pts=[(64,158),(60,138),(61,118),(62,99),(66,80),(75,62),(88,47),(104,35),(122,26),(141,21),(161,22),(180,27),(198,36),(213,49),(225,64),(233,82),(237,101),(238,120),(238,140),(236,159)]
for k in range(len(pts)-1):
    if k in(6,14): continue # caiu
    (ax,ay),(bx,by)=pts[k],pts[k+1]; L=math.hypot(bx-ax,by-ay); nx,ny=(by-ay)/L,-(bx-ax)/L
    if (ax-150)*nx+(ay-94)*ny<0: nx,ny=-nx,-ny
    e=R.uniform(13,19); f=R.uniform(13,19); d=R.uniform(-3,2); g_=R.uniform(-.06,.06)
    bloco([(ax+nx*d,ay+ny*d),(bx+nx*d-(bx-ax)*.05,by+ny*d-(by-ay)*.05),(bx+nx*(e+d)-(bx-ax)*.05,by+ny*(e+d)),(ax+nx*(f+d),ay+ny*(f+d))],k)
x=46
for k,l in enumerate((25,33,21,36,28,19,34,17)):
    y=157+R.choice((0,1,2,-1)); bloco([(x,y),(x+l-2,y+R.choice((-1,0,1))),(x+l-1-R.choice((0,3)),y+15),(x+R.choice((0,2)),y+16)],50+k); x+=l
for ps,s in(([(78,168),(90,166),(93,175),(82,179)],70),([(226,170),(238,168),(243,176),(231,180)],71),([(246,180),(252,178),(254,184),(247,185)],72)): bloco(ps,s)
FRENTE=im; im=pilha(VAO,GLOBO,IRIS,PALP[0],FRENTE); TENT=[]; RAIZ=np.zeros_like(im)
# ---------------------------------------------------------------- tentaculos: grossura irregular, nos, ventosas que furam o contorno
def tent(ps,gs,lado,seed):
    q=random.Random(seed); P=[]
    for i in range(len(ps)-1):
        p0,p1,p2,p3=[np.array(ps[max(0,min(len(ps)-1,j))],float) for j in(i-1,i,i+1,i+2)]
        for t in np.linspace(0,1,16,endpoint=False): P.append(.5*(2*p1+(p2-p0)*t+(2*p0-5*p1+4*p2-p3)*t*t+(3*p1-p0-3*p2+p3)*t**3))
    K=len(P); A=[];B=[];ang=[]; ra=rb=0
    for k in range(K):
        a=P[min(K-1,k+1)]-P[max(0,k-1)]; a=a/max(1e-6,np.hypot(*a)); g=np.interp(k/(K-1)*(len(gs)-1),range(len(gs)),gs)
        if k%4==0: ra,rb=q.uniform(-1.5,1.4),q.uniform(-1.5,1.4)
        n=np.array([-a[1],a[0]]); f=1 if g>3.2 else .4; A.append(P[k]+n*(g+ra*f)); B.append(P[k]-n*(g+rb*f)); ang.append(math.atan2(a[1],a[0]))
    q1=Image.new('1',(W,H)); ImageDraw.Draw(q1).polygon([tuple(map(round,p)) for p in A+B[::-1]],fill=1); m=np.array(q1); PP=np.array(P)
    perto=lambda x,y:int(np.argmin((PP[:,0]-x)**2+(PP[:,1]-y)**2))
    def luz(x,y):
        k=perto(x,y); g=np.interp(k/(K-1)*(len(gs)-1),range(len(gs)),gs); return .50-((x-P[k][0])*.35+(y-P[k][1])*.85)/max(g,1)*.56-(.13 if (k//5)%3==0 else 0)
    n=pincela(m,PELE,luz,lambda x,y:ang[perto(x,y)]+(1.2 if q.random()<.35 else 0),.085,seed,comp=(3,7),estranha=('5b4d84','70435c'),solto=.15)
    fio(n,'251736')
    def cil(k,o):
        a=ang[k]; return .10+.80*max(0,(-math.sin(a)*o)*LX+(math.cos(a)*o)*LY+math.sqrt(max(0,1-o*o))*LZ)
    perna=np.minimum(1,np.arange(K)/14)
    for y,x in zip(*np.where(n)):
        k=perto(x,y); g=max(1,np.interp(k/(K-1)*(len(gs)-1),range(len(gs)),gs)); o=max(-1,min(1,(-(x-P[k][0])*math.sin(ang[k])+(y-P[k][1])*math.cos(ang[k]))/g)); im[y,x]=cor(cil(k,o)-.04)
    # do bico para a raiz: cada fileira cobre a seguinte; barriga lisa do lado das ventosas
    def lz(x,y):
        k=perto(x,y); g=max(1,np.interp(k/(K-1)*(len(gs)-1),range(len(gs)),gs)); o=max(-1,min(1,(-(x-P[k][0])*math.sin(ang[k])+(y-P[k][1])*math.cos(ang[k]))/g)); return cil(k,o)-.04
    pinceladas(n,lz,14,seed)
    k=K-5; fila=0; grupo=gf(np.random.default_rng(seed).standard_normal(K),4,mode='nearest'); grupo/=grupo.std()
    while k>1:
        g=np.interp(k/(K-1)*(len(gs)-1),range(len(gs)),gs); a=ang[k]; oss=((-.60,.10) if fila%2 else (-.9,-.22)) if g>4 else (-.4,)
        if g<3.6 or grupo[k]<-.9: k-=max(3,round(g*.52)); fila+=1; continue
        for o in sorted(oss,key=lambda o:-abs(o+.1)):
            o_=o*lado+q.uniform(-.05,.05); x,y=P[k][0]-math.sin(a)*o_*g,P[k][1]+math.cos(a)*o_*g
            escama(x,y,a+o_*.25+q.uniform(-.1,.1),max(5,g*q.uniform(1.25,1.5)),max(2,g*.60*(.6+.4*math.sqrt(max(0,1-o*o)))),(cil(k,o_)+q.uniform(-.03,.03))*(.62+.38*perna[k]),q,n,k>9)
        k-=max(3,round(g*.52)); fila+=1
    # raiz: escamas do corpo descem por cima do comeco do tentaculo e escondem o corte
    solto_=im.copy(); a=ang[0]; g=gs[0]; corpo_v=im[...,3]>200
    for volta,rec in((0,1),(1,-6),(2,-12)):
        for o in ((-.95,.95,-.45,.5,0) if volta%2==0 else (-.75,.75,.2,-.25)):
            x,y=P[0][0]+math.cos(a)*rec-math.sin(a)*o*g*1.15,P[0][1]+math.sin(a)*rec+math.cos(a)*o*g*1.15
            escama(x,y,a+o*.35+q.uniform(-.15,.15),g*q.uniform(1.1,1.4),g*.52,forma(x,y)*(.92 if volta else .85)+q.uniform(-.03,.03),q,corpo_v&~olho,volta<2) if q.random()<.7 else None
    m=(im!=solto_).any(-1); RAIZ[m]=im[m]; vs=[]
    k=9
    while k<K-4:
        g=np.interp(k/(K-1)*(len(gs)-1),range(len(gs)),gs); a=ang[k]; x,y=int(P[k][0]-math.sin(a)*lado*g*.8),int(P[k][1]+math.cos(a)*lado*g*.8); vs.append((x,y,g)); k+=q.choice((5,6,8))
    for x,y,g in vs:
        for a,b in((0,0),(1,0),(0,1),(1,1),(-1,0),(2,1)) if g>5 else((0,0),(1,0),(0,1)): n[y+b,x+a]=True
    fio(n,'1c1024',luz='3d1115')
    for x,y,g in vs:
        for a,b,c in(((0,0,'e08858'),(1,0,'a84450'),(0,1,'a84450'),(1,1,'4c1a2c'),(-1,0,'a84450'),(2,1,'4c1a2c')) if g>5 else((0,0,'e08858'),(1,0,'a84450'),(0,1,'4c1a2c'))): im[y+b,x+a]=hx(c)
    z=gorda(n); t=np.zeros_like(im); f=im.copy(); f[m]=solto_[m]; t[z]=f[z]; TENT.append((t,PP,np.unwrap(ang),np.interp(np.arange(K)/(K-1)*(len(gs)-1),range(len(gs)),gs)+3))
tent([(104,60),(88,46),(66,28),(43,27),(30,42),(33,60),(24,68)],(9,8,8,6,5,3,1.5),-1,21)
tent([(199,58),(216,50),(229,33),(252,29),(268,41),(262,57),(272,71),(268,78)],(8,9,7,7,5,4,2.5,1.2),1,22)
tent([(96,112),(76,103),(56,105),(43,121),(46,140),(35,150),(24,144)],(11,10,10,8,6,4,2),-1,23)
tent([(204,116),(227,110),(243,121),(249,141),(264,149),(276,141),(273,131)],(11,9,10,8,5,4,2),1,24)
tent([(126,134),(116,152),(101,163),(92,181),(74,188),(60,183)],(10,11,8,7,4,2),1,25)
tent([(172,136),(186,150),(189,168),(205,179),(223,184),(232,197)],(11,10,9,6,5,2),-1,26)
# ---------------------------------------------------------------- poses: cada ponto novo busca a mesma escama no desenho parado
def espinha(P,ang,giro):
    """gira cada pedaco e soma de novo a partir da raiz"""
    K=len(P); L=np.hypot(*np.diff(P,axis=0).T); a=np.arctan2(*np.diff(P,axis=0).T[::-1])+giro[:-1]; Q=[P[0]]
    for k in range(K-1): Q.append(Q[-1]+L[k]*np.array([math.cos(a[k]),math.sin(a[k])]))
    return np.array(Q),np.append(a,a[-1])
def pose(T,giro,s=1.0):
    t,P,ang,gs=T; K=len(P); Q,b=espinha(P,ang,giro); o=np.zeros((H+PAD*2,W+PAD*2,4),'uint8'); n=max(3,int(K*s)); Q=Q[:n]; b=b[:n]
    a0=np.append(np.arctan2(*np.diff(P,axis=0).T[::-1]),0); a0[-1]=a0[-2]
    x0,y0=np.floor(Q.min(0)-14).astype(int); x1,y1=np.ceil(Q.max(0)+14).astype(int)
    for y in range(max(-PAD,y0),min(H+PAD,y1)):
        for x in range(max(-PAD,x0),min(W+PAD,x1)):
            d=(Q[:,0]-x)**2+(Q[:,1]-y)**2; k=int(d.argmin()); kk=K-n+k # sai da toca: a ponta aparece primeiro
            if d[k]>gs[kk]**2 or (k==0 and s<1 and (x-Q[0][0])*math.cos(b[0])+(y-Q[0][1])*math.sin(b[0])<-2): continue
            u=(x-Q[k][0])*math.cos(b[k])+(y-Q[k][1])*math.sin(b[k]); v=-(x-Q[k][0])*math.sin(b[k])+(y-Q[k][1])*math.cos(b[k])
            xx=round(P[kk][0]+u*math.cos(a0[kk])-v*math.sin(a0[kk])); yy=round(P[kk][1]+u*math.sin(a0[kk])+v*math.cos(a0[kk]))
            if 0<=xx<W and 0<=yy<H and t[yy,xx,3]: o[y+PAD,x+PAD]=t[yy,xx]
    return o
PAD=30; os.makedirs(SAI,exist_ok=True); CORTE={}
def salva(nome,quadros,pad=0):
    """quadros lado a lado, cortados no mesmo retangulo; CORTE guarda onde ele fica na tela"""
    v=np.any([q[...,3]>0 for q in quadros],0); ys,xs=np.where(v); a,b,c,d=xs.min(),ys.min(),xs.max()+1,ys.max()+1
    Image.fromarray(np.concatenate([q[b:d,a:c] for q in quadros],1)).save(f'{SAI}/{nome}.png',optimize=True); CORTE[nome]=(int(a)-pad,int(b)-pad,len(quadros))
def tentaculos():
    for i,T in enumerate(TENT):
        K=len(T[1]); u=np.arange(K)/K; f=i*1.7; lado=1 if T[1][-1][0]<150 else -1; fim=T[2]
        vai=[pose(T,.24*u*np.sin(2*math.pi*t/8+f-u*3.2)) for t in range(8)]                                   # 0-7 parado: onda da raiz a ponta
        sai=[pose(T,.5*(1-s)*u*lado,s) for s in(.12,.3,.52,.76,.94)]                                          # 8-12 sai da toca
        dura=[pose(T,(.62*u+.05*np.sin(u*22+t*math.pi/2))*lado*(1 if i<4 else -.6)) for t in range(4)]           # 13-16 forca: encolhe e treme
        meio=[pose(T,.62*z*u*lado*(1 if i<4 else -.6)) for z in(.33,.68)]                                      # 17-18 a caminho da forca
        salva(f'tentaculo-{i}',vai+sai+dura+meio,PAD)
salva('vao',[VAO]); salva('globo',[GLOBO]); salva('iris',[IRIS]); salva('corpo',[PALP[d] for d in(39,15,0,-9)]); salva('frente',[FRENTE]); salva('raiz',[RAIZ]); tentaculos()
# ---------------------------------------------------------------- parede antes: a janela racha em tres tempos
def risco(o,x,y,a,n,q,larg):
    for k in range(n):
        for z in range(larg if k<n*.6 else 1):
            if 0<=int(x)+z<W and 0<=int(y)<H:
                o[int(y),int(x)+z]=hx('141830')
                if int(y)+1<H and q.random()<.45: o[int(y)+1,int(x)+z]=hx('565b7e')
        if k%4==0: a+=q.uniform(-.75,.75)
        x+=math.cos(a); y+=math.sin(a)
        if k>6 and q.random()<.035: risco(o,x,y,a+q.choice((-1,1))*q.uniform(.6,1.1),n//3,q,1)
rs=[]; o=np.zeros((H,W,4),'uint8')
for e,(quantos,n) in enumerate(((3,26),(5,44),(9,64))):
    q=random.Random(40+e)
    for k in range(quantos):
        a=(k+q.uniform(0,.8))/quantos*2*math.pi+e; risco(o,145+math.cos(a)*24,52+math.sin(a)*19,a,int(n*q.uniform(.7,1.2)),q,2+(e>1))
    rs.append(o.copy())
salva('racha',rs)
# ---------------------------------------------------------------- depois: a parede de fora caiu e sobra a noite
noite=np.zeros_like(VAO); q=random.Random(8); noite[vao]=hx('141830')
for y,x in zip(*np.where(vao)):
    if y>112+((x//7)*5%4)*2: noite[y,x]=hx('262a42')
lua=area([(166,52),(174,48),(183,50),(189,56),(191,65),(187,74),(179,79),(170,78),(163,72),(161,62)],amp=.8,passo=5); fio(lua,'251736'); im[:]=0
noite[gorda(lua,iterations=4)&vao]=hx('262a42'); noite[lua]=hx('ebdccf')
for y,x in zip(*np.where(lua)):
    if x+y>247 or (x//4*3+y//3)%7==0: noite[y,x]=hx('b8aed2')
for _ in range(13):
    x,y=q.randint(80,222),q.randint(40,104)
    if vao[y,x] and noite[y,x,0]==0x14: noite[y,x]=hx(q.choice(('b8aed2','8a8fb0','ebdccf')))
for y,x0,l in((86,96,30),(88,104,36),(90,99,20),(70,190,24),(72,182,30),(102,150,44),(104,160,38)):
    for k in range(l):
        if vao[y,x0+k] and (k//5+y)%6: noite[y+(k//9)%2,x0+k]=hx('3e4262')
torre=area([(70,160),(72,136),(86,133),(98,136),(103,128),(106,112),(105,109),(109,104),(113,99),(118,105),(121,110),(120,126),(130,133),(146,130),(158,137),(172,133),(188,124),(203,130),(230,126),(230,160)],amp=1.2,passo=6)&vao; noite[torre]=hx('251736')
for x,y in((112,115),(112,116),(113,115),(86,141),(196,137)): noite[y,x]=hx('ffcf4a')
salva('noite',[noite])
# ---------------------------------------------------------------- ele espia nas janelas da fase: so o que cabe entre as barras
esp=[]; ab=[(0,0),(3,0),(5,0),(5,-3),(5,3)]
for a,dx in ab:
    e=np.zeros((13,29,4),'uint8')
    for x in range(1,28):
        t=int(a*(1-abs((x-14.5)/14)**1.8)+.4)+(1 if a and x in(8,9,17) else 0)
        for y in range(6-t,6+max(0,t-1)+1) if t>0 else ([6+(x//6)%2] if 3<x<25 and a==0 else []):
            r_=math.hypot(x-(13+dx),(y-6)*1.1); e[y,x]=hx('4c1a2c' if a==0 else '1c1024' if abs(x-13-dx)<1 and r_<4.6 else 'ffcf4a' if r_<2.7 else 'c8701f' if r_<4 else 'e0502f' if r_<5.2 else '6c2944' if y in(6-t,) else 'b8aed2')
    esp.append(e)
Image.fromarray(np.concatenate(esp,1)).save(f'{SAI}/espia.png')
# lascas de pedra que voam quando a parede estoura
im=np.zeros((H,W,4),'uint8')
for k,ps in enumerate(([(4,4),(17,3),(19,12),(12,17),(3,14)],[(28,5),(38,4),(41,12),(33,15),(27,12)],[(52,6),(58,5),(60,11),(54,12)],[(72,7),(76,6),(78,9),(74,11)])): bloco(ps,80+k)
Image.fromarray(np.concatenate([im[0:22,k*24:k*24+24] for k in range(4)],1)).save(f'{SAI}/lasca.png')
with open(f'{SAI}/corte.gd','w') as f: f.write('extends RefCounted\n## Onde cada peca do chefe fica na tela de 300x215 e quantos quadros tem. Gerado por ../olho-polvo/chefe.py.\nconst CORTE := {\n'+''.join(f'\t"{k}": [{v[0]}, {v[1]}, {v[2]}],\n' for k,v in CORTE.items())+'}\n')
