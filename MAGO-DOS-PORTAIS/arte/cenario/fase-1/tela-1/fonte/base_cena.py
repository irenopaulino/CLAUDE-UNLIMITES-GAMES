import random,math
from PIL import Image
A='../../../'   # pasta arte/, a partir da pasta da tela
W,H=480,270; TETO=24; FUNDO=186; PE=226; LAB=238
C=dict(K='251736',k='2e1e14',R='60121d',r='8b1c2d',S='bd3e3c',s='ec847c',G='214f22',g='3e723e',H='6f964d',h='a0bb53',M='2f2f52',m='4d5a86',N='8696c0',n='b9cbe0',
 B='5b4d84',b='b8aed2',C='ebdccf',c='fff8e6',O='6a2c30',o='c8701f',Y='ffcf4a',P='141830',p='262a42',Q='3e4262',q='565b7e',T='8a8fb0',t='c8cde4',W='262a42',w='565b7e',X='565b7e',x='8a8fb0',
 e='e0502f',f='fff2c4',D='251736',V='132813',Z='3e4262')
C.update({'1':'472d1c','2':'714b34','3':'976f4c','4':'cfa06e','5':'502a38','6':'945634','7':'dba04e','8':'ffcf4a'})
h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4)); RGB={k:h(v) for k,v in C.items()}
g=[['P']*W for _ in range(H)]
def p(x,y,c):
    if 0<=x<W and 0<=y<H and c!='.': g[y][x]=c
def ret(x0,y0,x1,y1,c):
    for y in range(y0,y1):
        for x in range(x0,x1): p(x,y,c)
def poe(txt,x,y,esp=False):
    for j,l in enumerate(txt.strip('\n').split('\n')):
        for i,c in enumerate(l[::-1] if esp else l): p(x+i,y+j,c)
def risco(R,x0,y0,x1,y1,c,n,wm=(3,12),d=.25):
    """lasca de desgaste: tira curta com degrau, nunca reta perfeita"""
    for _ in range(n):
        w=R.randint(*wm); x=R.randint(x0,max(x0,x1-w)); y=R.randrange(y0,y1); q=R.randint(1,w-1)
        for i in range(w):
            if x+i<x1: p(x+i,y+(1 if i>=q and y+1<y1 and R.random()<.9 else 0),c)
def tabua(R,x0,y0,x1,y1,rp,n=3):
    """plano de madeira: sombra, meio, luz; fio de luz em cima e lascas"""
    s,m,l=rp; ret(x0,y0,x1,y1,m)
    for x in range(x0,x1): p(x,y0,l if (x*7//11+x//5)%9 else m)
    a=max(1,(x1-x0)*(y1-y0)//150)
    risco(R,x0,y0+1,x1,y1,s,a*n//2+1); risco(R,x0,y0+1,x1,y1,l,a*n//3+1,(2,7))
def caixa(R,x0,y0,x1,y1,rp,n=3,o='D'):
    ret(x0,y0,x1,y1,o); tabua(R,x0+1,y0+1,x1-1,y1-1,rp,n)
MAD=('5','6','7'); MADL=('6','7','8'); MADS=('K','5','6'); LA=('1','2','3'); LAL=('2','3','4')
# ---------------------------------------------------------------- parede
def parede(x0,x1,rp,seed,vivo):
    J,F,L,Z=rp; R=random.Random(seed); ret(x0,TETO,x1,FUNDO,F); y=TETO-3
    while y<FUNDO:
        a=R.randint(13,18); x=x0-R.randint(0,24)
        while x<x1:
            w=R.randint(20,38)
            if vivo(x+w/2,y+a/2,R.random()):
                cl=R.random(); b=R.randint(-1,1)
                for yy in range(a):
                    for xx in range(w):
                        X_,Y_=x+xx+(b if yy>a//2 else 0),y+yy+(1 if xx>w*.6 and cl>.6 else 0)
                        if not(x0<=X_<x1 and TETO<=Y_<FUNDO): continue
                        jn=yy==a-1 or xx==w-1 or (yy==0 and xx in(0,w-2)) or (yy==a-2 and xx in(0,w-2))
                        c=J if jn else (L if cl>.45 else F)
                        if not jn and yy==0 and xx>w*.3: c=Z
                        if not jn and yy>=a-3 and xx<w*.45-(a-yy)*2: c=J if yy==a-2 else F
                        p(X_,Y_,c)
                if cl>.45: risco(R,max(x+2,x0),max(y+3,TETO),min(x+w-3,x1),max(y+4,TETO+1,min(y+a-3,FUNDO)),F,2,(3,8))
            x+=w
        y+=a
man=lambda L:(lambda x,y,r:any(math.hypot(x-a,(y-b)*1.2)<q for a,b,q in L) or r<.10)
def seixo(R,x,y,w,hh,claro):
    f,l=('Z','w') if claro else ('W','Z')
    for yy in range(hh):
        for xx in range(w):
            u=abs((xx-(w-1)/2)/(w/2)); v=abs((yy-(hh-1)/2)/(hh/2)); d=u**3.2+v**3.2
            if d>1.02: continue
            c='P' if d>.80 or (yy>hh-3) else f
            if c!='P' and yy<=2 and xx>w*.35: c=l
            if c!='P' and yy<=4 and xx>w*.72: c=l
            if c!='P' and claro and yy>hh-6 and xx<w*.4: c='W'
            p(x+xx,y+yy,c)
def reboco(x0,x1,seed,GR):
    R=random.Random(seed); ret(x0,TETO,x1,FUNDO,'W')
    for _ in range(26):                                   # escorrido de umidade, de cima para baixo
        x=R.randint(x0,x1-4); y=R.randint(TETO,TETO+90); w=R.randint(2,4); n=R.randint(8,30)
        for k in range(w):
            for q in range(n-abs(k-1)*R.randint(2,7)): p(x+k,y+q,'P' if k else 'W')
    for cx,cy,r in GR:                                    # pedra a mostra
        y=cy-r
        while y<cy+r:
            hh=R.randint(12,16); x=cx-r-R.randint(0,12)
            while x<cx+r:
                w=R.randint(17,30)
                if math.hypot(x+w/2-cx,(y+hh/2-cy)*1.25)<r*R.uniform(.75,1.05): seixo(R,x,y+R.randint(-1,1),w,hh,R.random()<.45)
                x+=w-1
            y+=hh-2
reboco(18,W,9,((40,70,40),(212,84,34),(150,120,18),(286,66,44),(392,120,52),(470,150,40),(60,150,26)))
R=random.Random(2); RD=FUNDO-34
ret(18,RD,W,FUNDO,'P'); ret(18,RD,W,RD+1,'P'); ret(18,RD+1,W,RD+3,'Z'); ret(18,RD+3,W,RD+4,'P')
x=18
while x<W:
    w=R.randint(15,21)
    for y in range(RD+4,FUNDO): p(x+w,y,'W')
    for y in range(RD+4,RD+4+R.randint(8,24)): p(x+w+1,y,'W')
    x+=w
risco(R,18,RD+6,W,FUNDO-2,'W',40,(2,5)); ret(18,FUNDO-1,W,FUNDO,'D')
# ---------------------------------------------------------------- piso com profundidade
def piso(x0,x1,rp,seed,ys):
    R=random.Random(seed); s,m,l,j=rp
    for a,b in zip(ys,ys[1:]):
        ret(x0,a,x1,b,m); ret(x0,b-1,x1,b,j); x=x0+R.randint(8,40)
        while x<x1:
            for y in range(a,b-1): p(x,y,j)
            for i in range(2,R.randint(8,22)): p(min(x+i,x1-1),a,l)
            x+=R.randint(34,66)
        risco(R,x0,a+1,x1,b-1,s,(x1-x0)//26,(4,14)); risco(R,x0,a+1,x1,b-1,l,(x1-x0)//50,(3,8))
YS=(FUNDO,FUNDO+13,FUNDO+26,FUNDO+39,LAB+1)
piso(18,W,('W','Z','w','W'),6,YS)
# ---------------------------------------------------------------- solido
def solido(x0,y0,x1,y1,seed):
    R=random.Random(seed); y=y0
    while y<y1:
        a=R.randint(11,16); x=x0-R.randint(0,16)
        while x<x1:
            w=R.randint(18,34); esc=R.random()
            for yy in range(a):
                for xx in range(w):
                    X_,Y_=x+xx,y+yy
                    if not(x0<=X_<x1 and y0<=Y_<y1): continue
                    jn=yy==a-1 or xx==w-1 or (yy in(0,a-2) and xx in(0,w-2))
                    c='P' if jn else 'Z'
                    if not jn and yy==0 and xx>w*.2: c='w'
                    if not jn and xx==w-3 and yy in(1,2,3) and esc>.4: c='w'
                    if not jn and yy>=a-3 and xx<w*.5-(a-yy)*2: c='W'
                    p(X_,Y_,c)
            x+=w
        y+=a
ret(0,0,W,TETO,'P'); solido(0,TETO-13,W,TETO,41); solido(0,TETO,18,LAB,21); solido(238,TETO,260,LAB,34); solido(0,LAB+4,W,LAB+17,12); ret(0,LAB+17,W,H,'P')
for i in range(0,W,1):
    if (i*13//37)%7<2 : p(i,LAB+22+(i//40)%3,'W')
for x in range(W): p(x,LAB,'x'); p(x,LAB+1,'w' if x%37 else 'Z'); p(x,LAB+2,'w'); p(x,LAB+3,'P')
for y in range(TETO,LAB):
    for X_,c in((17,'x' if (y//9)%4 else 'X'),(16,'X'),(18,'D'),(259,'x' if (y//9)%4 else 'X'),(258,'X'),(260,'D'),(237,'D'),(238,'W')): p(X_,y,c)
# viga
def viga(x0,x1,y,rp): caixa(random.Random(y+x0),x0,y,x1,y+9,rp,3)
# abobada de pedra: fecha o alto da sala
def arco(a,b,fl=44,esp=11):
    c=(a+b)/2; hw=(b-a)/2; R=random.Random(a)
    f=lambda x:TETO+fl*(1-math.sqrt(max(0,1-min(1,abs(x-c)/hw)**2.2)))
    for x in range(a,b):
        e=f(x+.5)
        for y in range(TETO-1,int(e)+1): p(x,y,'Z')
    # aduelas
    n=15; 
    for x in range(a,b):
        for y in range(TETO-esp,int(f(x+.5))+esp+1):
            if y<TETO: continue
            d=y-f(x+.5)
            if 0<=d<esp:
                ang=math.atan2(y-(TETO+fl+60),x-c); k=(ang+math.pi)/math.pi*n; fr=k-int(k)
                cc='Z'
                if fr<.07 or d>=esp-1 or d<1: cc='P'
                elif d<3 and fr>.35: cc='w'
                elif fr>.86 and d<6: cc='w'
                elif d>esp-4 and fr<.5: cc='W'
                p(x,y,cc)
    for x in range(a,b):
        for q in range(5):
            y=int(f(x+.5))+esp+1+q
            if y<FUNDO and 0<=x<W and g[y][x] in 'WZw': p(x,y,'P')
arco(18,238); arco(260,W+2)
# ---------------------------------------------------------------- objetos miudos
JARRO='''
..DDDD..
.D7887D.
..DDDD..
.DrSSsD.
DrrSSSsD
DrRRSSSD
DrrSSSSD
DrrrSSSD
.DDDDDD.'''
POTE='''
.DDDDDD.
D677778D
.DDDDDD.
DgHHhhhD
DgHHHhcD
DGgHHHhD
DGgHgHHD
DGggHHHD
.DDDDDD.'''
FRASCO='''
...DD...
..D78D..
..DDDD..
...bcD..
..DbCD..
.DooYYD.
DOooYYYD
DOoooYcD
DOOoooYD
.DDDDDD.'''
FRASQ='''
..DD..
.D78D.
.DDDD.
DmNnnD
DmNNcD
DMmNnD
DMmNND
DMmmND
.DDDD.'''
CRANIO='''
..DDDDDD..
.DbCCcccD.
DbCCCCcccD
DbCCCCCccD
DbDDCCDDCD
DBDDbCDDCD
.DbCDCCcD.
..DCCCCD..
..DBDBDD..'''
LIVROS='''
DDDDDDDDDDDDDDDD
DrSDgHD67D7D4cDD
DrSDgHD67D7D4CDD
DYYDgHD88D7DOODD
DrSDcCD67D8D4CDD
DrSDgHD67D7D4CDD
DrSDgHD67D7D4CDD
DYYDgHD88D7DOODD
DrSDgHD67D7D4CDD
DRrDGgD56D6D34DD
DDDDDDDDDDDDDDDD'''
LIVROT='''
......DDDDD.....
...DDDSSSSD.....
DDDrrrrrsD......
DRrrrrDDDDDDDDD.
DDDDDDgHHHHHhhD.
.DbCCCCCCCCCCD..
.DGgggggggHHHHD.
.DDDDDDDDDDDDDD.'''
ROLO='''
.DDDDDDDD.
D4CcccCCCD
D3444CC4DD
.DDDDDDDD.'''
CORDA='''
...DDDDD...
.DD33443DD.
D3344DD443D
D34DD..DD4D
D34D....D4D
D234DDDD43D
.D2333443D.
..DDDDDDD..'''
VELA='''
...e...
..eYe..
..eYYe.
..eYfe.
..eYfe.
...oe..
...D...
..DCcD.
..DCcD.
.DbCcD.
.DbCCD.
DDbCCDD
D67778D
.DDDDD.'''
CANECA='''
DDDDDD...
DcccccDD.
D67778D7D
D56778D.D
DmNNnnD.D
D56777D7D
D56677DD.
DDDDDDD..'''
PAO='''
....DDDDDD...
..DD7788888D.
.D6778D88D88D
D667777877878D
D566677777777D
.DDDDDDDDDDDD.'''
LAMP='''
.....DDDD....
....D....D...
....DDDDDD...
...D67788D...
..DDDDDDDDD..
..DooYYYYoD..
..DoYYffYYD..
..DoYffffYD..
..DoYffffYD..
..DooYffYoD..
..DDDDDDDDD..
.D566777778D.
.DDDDDDDDDDD.'''
CHAVES='''
...DDDD...
..DN..nD..
..DN..nD..
...DNND...
..DDYDND..
..DoDnDYD.
.DoD.DnDYD
.DoDDDnDoD
.DYD.DND.D
.DooDDnnD.
.DDD..DDD.'''
def papel(x,y,w,hh,s,linhas=True):
    R=random.Random(s); ret(x,y,x+w,y+hh,'D'); ret(x+1,y+1,x+w-1,y+hh-1,'C')
    for i in range(1,w-1):
        if R.random()<.6: p(x+i,y+1,'c')
    for j in range(2,hh-2): p(x+1,y+j,'4')
    if linhas:
        for j in range(4,hh-3,3): 
            for i in range(3,w-3):
                if (i*5+j*3+s)%7: p(x+i,y+j,'B')
    p(x+w-2,y+hh-2,'D'); p(x+w-1,y+hh-1,'.')
def cartaz(x,y):                                         # procurado: o chapeu do mago
    papel(x,y,27,35,3,False)
    for i in range(5,22): p(x+i,y+4,'D' if i%4 else 'C'); p(x+i,y+5,'D' if i%4!=1 else 'C')
    poe('''
....DDDD.........
...DBBBBD........
..DDDBBBBD.......
.....DBBBBD......
....DBBBBBD......
....DooooooD.....
.DDDDDDDDDDDDDD..
DBBBBBBBBBBBBBBD.
.DDDDDDDDDDDDDD..
...D44D44D4D.....
...D444444ssD....
..DcccccccccD....
..DccccccccccD...
...DccccccccD....
....DccccccD.....
.....DDccDD......
.......DD........''',x+5,y+7)
    for i in range(6,21): p(x+i,y+25,'r'); p(x+i,y+28,'B' if i%5 else 'C'); p(x+i,y+30,'B' if i%4 else 'C')
    p(x+13,y+1,'S'); p(x+14,y+1,'s'); p(x+13,y+2,'r')
# ---------------------------------------------------------------- estante
def peca(txt): return txt
JAR='''
...DDDDDD...
..D666777D..
...DDDDDD...
..DRrrSSSD..
.DRrrrSSSSD.
DRrrrrSSSssD
DRrrrrrSSSsD
DRrrrrrSSSSD
DRRrrrrrSSSD
DRRRrrrrSSSD
.DRRRrrrrSD.
..DDDDDDDD..'''
POT=JAR.translate(str.maketrans('RrSs','VGgH'))
FRA='''
....DDD....
....D7D....
...DDDDD...
....DbD....
....DCD....
...DbCCD...
..DbbCCcD..
.DOoooYYcD.
DOOoooYYYcD
DOOooooYYYD
DOOOoooYYYD
.DOOOoooYD.
..DDDDDDD..'''
FRB=FRA.translate(str.maketrans('OoY','Mmn'))
CRA='''
...DDDDDDD...
..DbCCccccD..
.DbCCCcccccD.
DbbCCCCccccD
DbDDDCCDDDcD
DbDDDCCDDDcD
DbbDDCCDDCCD
.DbbCDDCCCD..
..DbCCCCCD...
..DbDCDCD....
...DDDDD.....'''
LIV='''
DDDDDDDDDDDDDDDDDDDD
DRrSDGgHD5667DMmND..
DRrSDGgHD5667DMmND..
DOoYDGgHD5667DMmND..
DRrSDbCcD5667DnnnD..
DRrSDbCcD5667DMmND..
DRrSDGgHDOoYYDMmND..
DRrSDGgHD5667DMmND..
DRrSDGgHD5667DMmND..
DOoYDGgHD5667DMmND..
DRRrDGGgD5566DMMmD..
DDDDDDDDDDDDDDDDDD..'''
PER='''
..DDDDDDDD..
.DbCCcccccD.
DbDDCCccccCD
DbDCDCccccCD
.DDDDDDDDDD.'''
TOPO=('5','6','7'); FRENTE=('K','5','6')
# REGRA: camera de frente e um pouco de cima. Profundidade real d aparece como d/2 no tampo.
# Movel encostado na parede: a base da frente fica em FUNDO + profundidade do tampo.
def tampo(x,y,w,d,tb=2,seed=1):
    R=random.Random(seed+x); n=max(2,round((d-1)/6)); 
    for k in range(n):
        a=y+round(k*(d-1)/n); b=y+1+round((k+1)*(d-1)/n); e,dd=R.randint(0,3),R.randint(0,3)
        ret(x-e,a,x+w+dd,b+1,'D'); tabua(R,x-e+1,a+1,x+w+dd-1,b,TOPO,3)
        for lado in(x-e,x+w+dd-1):                        # ponta lascada
            if R.random()<.6: q=R.randint(a+1,max(a+1,b-2)); p(lado,q,'.'); p(lado+(1 if lado==x-e else -1),q,'D')
        i=R.randint(x+6,x+w-9)                            # no da madeira
        if b-a>4: p(i,a+3,'D'); p(i+1,a+3,'5'); p(i+1,a+2,'5'); p(i-1,a+3,'5')
def estante(x,base,w,rows,itens,d=11,em_cima=()):
    hh=sum(rows)+3; y=base-hh; R=random.Random(x)
    ret(x,y,x+w,base,'D'); tampo(x,y-d,w,d)
    ret(x+5,y+3,x+w-5,base-2,'K')
    for lado in(x+1,x+w-5):
        tabua(R,lado,y+1,lado+4,base-1,('5','5','6'),2)
        for _ in range(5): q=R.randint(y+4,base-9); n=R.randint(2,5); [p(lado+(1 if lado>x+2 else 2),q+k,'7' if _%2 else 'K') for k in range(n)]
    tabua(R,x+1,y+1,x+w-1,y+3,('5','6','7'),1); ret(x+5,y+3,x+w-5,y+5,'D'); Y=y+3
    for r,it in zip(rows,itens):
        b=Y+r-1; ret(x+5,b-6,x+w-5,b-2,'5'); ret(x+5,b-7,x+w-5,b-6,'D')
        X_=x+5                                           # fileira de tras, na sombra
        while X_<x+w-9:
            n=R.randint(5,8); q=R.randint(7,r-6); m_=min(X_+n,x+w-5); cc=R.choice('5WMR')
            ret(X_,b-3-q,m_,b-3,'D'); ret(X_+1,b-2-q,m_-1,b-3,cc); X_+=n-1
        X_=x+5
        for o in it:                                     # fileira da frente, encostada
            n=o.strip('\n').split('\n'); w_=max(map(len,n))
            if X_+w_>x+w-4: continue
            poe(o,X_,b-2-len(n)); X_+=w_-1
        v=R.choice((0,0,1))                               # tabua empenada
        for i in range(x+5,x+w-5):
            q=b-2+(v if abs(i-x-w/2)<w*.25 else 0); p(i,q-1,'D'); p(i,q,'7' if (i*5//7)%6 else '6'); p(i,q+1,'6'); p(i,q+2,'D')
        Y+=r
    for dx,o in em_cima: poe(o,x+dx,y-d//2+1-len(o.strip('\n').split('\n')))
OLHO="""
.DDDDDDDD.
D66777777D
.DDDDDDDD.
DbbCCCCccD
DbCccccCcD
DbccYYccCD
DbcYDDYccD
DbcYDDYccD
DbccYYccCD
DbbCCCCCcD
.DDDDDDDD."""
GAR="""
..DDD..
..D7D..
..DDD..
..DHD..
..DHD..
.DgHhD.
DGgHhhD
DGgHHhD
DccccCD
DcrrcCD
DccccCD
DGgHHHD
DGGggHD
.DDDDD."""
CAIXA="""
DDDDDDDDDDDDD
D667777777776
D566666666677
DDDDDDDDDDDDD
D5cccccccc66D
D5cBBcBBBc66D
D5ccccCCCC66D
D556666666 6D
DDDDDDDDDDDDD""".replace('77776\n','7777D\n').replace('66677\n','6666D\n').replace(' ','6')
COG="""
...DDDDD...
.DDSSSSsDD.
DrSccSSSssD
DrSSSSccSsD
.DDDDDDDDD.
...DCcD....
...DCcD.DD.
..DbCcDDSsD
..DbCCDDDDD
.DDDDDDDcD."""
PILHA="""
..DDDDDDDDDD.
.DrSSSSSSSsD.
.DDDDDDDDDDD.
DDCCCCCCCCcDD
DGgHHHHHHHHhD
DDDDDDDDDDDDD
.DbCCCCCCCCD.
.DOooYYYYYYD.
.DDDDDDDDDDD."""
ROLOS="""
....DDDDDDDD.
...DCcccccD4D
...DbCCSCCD3D
.DDDDDDDDDDD.
DCcccccccD44D
DCCCSCCCCD34D
DbbbrbbbbD3D.
.DDDDDDDDDD.."""
MORT="""
.......DD..
......D7D..
.DDDDDD6DD.
DqTTTT6DtD.
DDDDDDDDDD.
DqTTTTTttD.
.DqTTTttD..
..DqTTtD...
.DqqTTttD..
.DDDDDDDD.."""
VELA2="""
..e...
.eYe..
.eYe..
..fe..
.DccD.
DDccDD
DcCccD
DCcCcD
DbCccD
DbCCcD
DDDDDD"""
ELM='''
....DDDDDD...
...DmNNnnnD..
..DmNNNNnnnD.
.DmmNNNNNnnnD
.DmmNNNNNNnnD
.DOooooYYYYYD
.DDDDDDDDDDDD
.DmmND.......
.DmmND.......
..DDD........'''
AMP='''
.DDDDDDDDD.
..D66677D..
...DDDDD...
....DtD....
...DtCCD...
..DtSSCCD..
..DSSSSCD..
...DSSSD...
....DDD....
...D677D...
..D66677D..
.DDDDDDDDD.'''
LVA='''
...DDDDDDDDDD.
..DrrSSSSSSsD.
.DrrSSYYSSSsD.
DrrrSSSSSSSD..
DDDDDDDDDDDD..
DbCCCCCCCCcD..
DDDDDDDDDDDD..'''
PRA='''
....DDDDDD....
..DDTTttttDD..
.DTTTqqqTtttD.
DTTTqTTTqTtttD
DTTTqTTTqTTttD
.DTTTqqqTTTtD.
..DDTTTTTTDD..
....DDDDDD....'''
def peca_txt(n): return '\n'.join(open('pecas/%s.txt'%n).read().split('\n')[1:]).strip('\n')
LIVA=peca_txt('livros'); LIVB=LIVA.translate(str.maketrans('rSsRgHhGmNn567','gHhGrSsR567mNn'))
def fila(x0,x1,base,itens):
    for o in itens:
        n=o.strip('\n').split('\n'); w_=max(map(len,n))
        if x0+w_>x1: break
        poe(o,x0,base-len(n)+1); x0+=w_-1
EX,EY=262,FUNDO+11-101; poe(peca_txt('estante'),EX,EY)
for b,o in((29,(OLHO,GAR,JAR,FRA,PILHA)),(51,(LIVA,LIVB,POT)),(73,(CRA,FRB,COG,GAR,OLHO)),(94,(CAIXA,ROLOS,LIVB,MORT))): fila(EX+11,EX+67,EY+b,o)
for x,o in((6,CRA),(20,ROLOS),(36,PILHA),(52,VELA2),(61,CRA)): poe(o,EX+x,EY+7-len(o.strip('\n').split('\n')))
AX,AY=178,FUNDO+11-73; poe(peca_txt('armario'),AX,AY)
for b,o in((29,(GAR,PILHA,OLHO,GAR)),(50,(LIVB,JAR))): fila(AX+11,AX+47,AY+b,o)
for x,o in((4,ROLOS),(18,JAR),(31,FRB),(42,CRA)): poe(o,AX+x,AY+7-len(o.strip('\n').split('\n')))
# prateleirinha da cela
for x in(44,80): caixa(random.Random(x),x,120,x+4,128,FRENTE)
tampo(37,110,54,7); caixa(random.Random(8),37,117,91,121,FRENTE,1)
poe(CRA,36,103); poe(PILHA,49,105); poe(OLHO,63,103); poe(GAR,73,100); poe(COG,80,104)
# janela da cela -------------------------------------------------------------
cx,yj=138,50
for i,l in enumerate([9,12,15,17,18,19,20,21]+[21]*30):
    for x in range(-l,l+1):
        c='x' if x>l-4 or (i<3 and x>-2) else 'X'
        if abs(x)==l or i==0: c='D'
        p(cx+x,yj+i,c)
for yy in(16,28): 
    for k in range(1,6): p(cx-21+k,yj+yy,'D'); p(cx+15+k,yj+yy-4,'D')
for x,y in((-9,3),(-8,4),(8,3),(7,4),(-15,9),(-14,9),(15,8),(14,8)): p(cx+x,yj+y,'D')
for i,l in enumerate([5,9,11,13,14,15,15]+[15]*25):
    for x in range(-l,l+1): p(cx+x,yj+4+i,'D' if abs(x)==l or i==0 else 'm' if i>18-(x>3)*4+(x<-8)*3 else 'M')
poe('''
..cccc.
.ccct..
ccct...
cct....
cct....
cct....
ccct...
.ccctcc
..cccc.''',cx-9,yj+10)
p(cx+7,yj+9,'t'); p(cx+5,yj+17,'t')
for bx in(-9,1,10):
    for y in range(yj+6,yj+36): p(cx+bx-1,y,'P'); p(cx+bx,y,'N'); p(cx+bx+1,y,'m')
for x in range(-14,15): p(cx+x,yj+22,'N' if x%10 else 'n'); p(cx+x,yj+23,'P')
caixa(random.Random(5),cx-25,yj+35,cx+26,yj+41,('w','x','t'),2)
# riscos de contar os dias
for bx in(180,197,180):
    pass
for k,(bx,by) in enumerate(((97,104),(111,104),(99,119))):
    for i in range(4 if k<2 else 3):
        for y in range(8): p(bx+i*3+(y>5),by+y+(i%2),'x')
    if k<2:
        for i in range(12): p(bx-1+i,by+7-i//2,'x')
# correntes
ELO='.DDD.\nDNNnD\nDmDND\nDmDND\nDmDND\nDmmND\n.DDD.'; LADO='DnD\nDND\nDND\nDmD'
def corrente(x,y,n):
    poe('DDDDDDD\nDmNNnnD\nDmmNNND\nDDDDDDD',x-1,y-4)
    for k in range(n): poe(ELO,x,y+k*9); poe(LADO,x+1,y+k*9+6)
    poe('...PPPPP...\n.PPNnnnNPP.\nPmNPPPPPNnP\nPmP.....PNP\nPmP.....PNP\nPmmP...PmNP\n.PmmP.PmNP.\n..PPP.PPP..'.replace('P','D'),x-3,y+n*9-1)
corrente(100,60,3); corrente(54,60,2)
# cama -----------------------------------------------------------------------
def cama(x,w,d=20,alt=17):
    base=FUNDO+d; y=base-alt; R=random.Random(3)          # y = quina da frente do colchao
    for lx in(x+9,x+w-15): caixa(R,lx,base-6,lx+5,base,FRENTE)
    ret(x+5,y-d,x+w-4,y+1,'D')
    for j in range(1,d):
        for i in range(6,w-5): p(x+i,y-d+j,'4' if j<d-5 or i>40 else '3')
    ret(x+5,y,x+w-4,y+5,'D'); ret(x+6,y,x+w-5,y+4,'3')
    caixa(R,x+5,y+4,x+w-4,y+12,FRENTE)
    for hx,hw,sob in((x,7,14),(x+w-6,6,4)):               # cabeceira e peseira: tampo fundo + frente
        ret(hx,y-d-sob,hx+hw,base,'D'); ret(hx+1,y-d-sob+1,hx+hw-1,y-sob,'6'); ret(hx+hw-2,y-d-sob+1,hx+hw-1,y-sob,'7')
        ret(hx+1,y-sob+1,hx+hw-1,base-1,'5'); ret(hx+hw-2,y-sob+1,hx+hw-1,base-1,'6')
    poe("""
...DDDDDDDD...
..DccccccccD..
.DCccccccccCD.
DbCcccccccccCD
DbCcccccccccCD
DbCccccccccCCD
DbCCcccccCCCCD
DbbCCCCCCCCCbD
.DbbCCCCCCbbD.
.DBbbbbbbbbBD.
..DDDDDDDDDD..""",x+9,y-d+4)
    L=w-6-32; borda=[0,0,1,1,3,3,2,2,2,4,4,5,5,3,3,3,1,1,2,2,4,4,4,5,5,5,3,3,2,2,2,3,5,5,4,4,2,2,1,1,1,3,3,4,2,1,1,2,2]
    for i in range(L):
        X_=x+30+i; b=borda[i%len(borda)]
        for j in range(-d+1,7+b):
            c='S' if j<0 else 'r'
            if i%16 in(7,8): c='o' if j<0 else 'O'
            if j==0: c='R'
            if j==-d+1 or i in(0,L-1) or j==6+b: c='D'
            elif j==-d+2: c='s'
            p(X_,y+j,c)
    risco(R,x+33,y-d+5,x+w-10,y-3,'r',7,(4,10)); risco(R,x+33,y+1,x+w-10,y+5,'R',4,(4,8))
poe('\n'.join(open('pecas/cama.txt').read().split('\n')[1:]).strip('\n'),21,FUNDO+20-30)
def caixote(x,base,w,hf,d,cima=()):
    R=random.Random(x); y=base-hf; ret(x,y,x+w,base,'D'); tampo(x,y-d,w,d)
    m=(hf-1)//2
    tabua(R,x+1,y+1,x+w-1,y+m,('K','5','6'),3); tabua(R,x+1,y+m+1,x+w-1,base-1,('K','5','6'),3)
    for lx in(x+1,x+w-5):
        tabua(R,lx,y+1,lx+4,base-1,('5','5','6'),1); p(lx+1,y+3,'n'); p(lx+1,base-4,'N')
    ret(x+5,y+1,x+6,base-1,'D'); ret(x+w-6,y+1,x+w-5,base-1,'D')
    for dx,dy,o in cima: poe(o,x+dx,y-dy-len(o.strip('\n').split('\n')))
poe(peca_txt('caixote'),112,FUNDO+14-33)
for x,y,o in((116,173,VELA2),(124,176,PILHA),(138,174,MORT)): poe(o,x,y-len(o.strip('\n').split('\n')))
def elipse(cx,cy,rx,ry,c,borda=None):
    for y in range(-ry,ry+1):
        l=round(rx*math.sqrt(max(0,1-(y/(ry+.35))**2)))
        for x in range(-l,l+1): p(cx+x,cy+y,c(x,y) if callable(c) else c)
def barril(cx,base,h_=34,rx=12,ry=5):
    """barriga curva; aros e fundo seguem a mesma elipse da boca"""
    topo=base-ry-h_
    for i in range(h_+1):
        f=i/h_; r=rx-2+round(2.6*math.sin(math.pi*f))
        for x in range(-r,r+1):
            y=topo+i+round(ry*math.sqrt(max(0,1-(x/(r+.5))**2)))
            c='K' if x<-r*.6 else '5' if x<r*.45 else '6'
            if x in(-r//2-1,0,r//2+1): c='D'
            if i in(6,7,8,h_-9,h_-8,h_-7): c='m' if x<-r*.4 else 'N' if x<r*.5 else 'n'
            if i in(5,9,h_-10,h_-6) or abs(x)==r or i==h_: c='D'
            p(cx+x,y,c)
    elipse(cx,topo,rx-1,ry,'D'); elipse(cx,topo,rx-2,ry-1,lambda x,y:'5' if x in(-4,3) else '7' if x>3 and y<2 else '6')
def balde(cx,base):
    h_=13; ry=4; topo=base-3-h_
    for i in range(h_+1):
        r=9-round(i*2.4/h_)
        for x in range(-r,r+1):
            y=topo+i+round(3.2*math.sqrt(max(0,1-(x/(r+.5))**2))); c='5' if x<-r*.3 else '6' if x<r*.6 else '7'
            if x in(-3,3): c='D'
            if i in(3,4,10): c='m' if x<-2 else 'N' if x<5 else 'n'
            if abs(x)==r or i==h_ or i in(2,5): c='D'
            p(cx+x,y,c)
    elipse(cx,topo,9,3,'D'); elipse(cx,topo,8,2,lambda x,y:'K' if y<1 else '1')
    for x in range(-9,10): 
        y=topo-round(9*math.sqrt(max(0,1-(x/9.4)**2))); p(cx+x,y,'N' if x>-3 else 'm'); p(cx+x,y-1,'D')
# tapete da cela
def tapete(x,y,w,d=13):
    for j in range(d):
        for i in range(w):
            c='r'
            if j in(2,d-3) or i in(4,w-5): c='o'
            elif 2<j<d-3 and 6<i<w-7 and (i//7)%2==0 and 4<=j<=d-5: c='R'
            if j in(0,d-1) or i in(0,w-1): c='D'
            p(x+i,y+j,c)
        if j%2 and j<d-1:
            for k in(1,2): p(x-k,y+j,'4'); p(x+w-1+k,y+j,'4')
tapete(130,218,74)
poe(CAIXA,60,217); poe(PILHA,58,210); papel(96,219,14,8,2,False); papel(86,225,14,8,6,False); poe(CRA,24,206); poe(ROLOS,106,207); poe(FRA.translate(str.maketrans('OoY','VGg')),224,206); poe(JAR,212,209)
# mesa do guarda -------------------------------------------------------------
def mesa(x,w,d=20,alt=30):
    base=FUNDO+d; y=base-alt; R=random.Random(12)
    for lx in(x+5,x+w-10): ret(lx,y,lx+5,base-d+9,'D'); ret(lx+1,y,lx+4,base-d+8,'K')      # pes de tras
    ret(x+4,base-12,x+w-4,base-8,'D'); ret(x+5,base-11,x+w-5,base-9,'5')
    for lx in(x+1,x+w-8): caixa(R,lx,y+4,lx+7,base,('K','5','6'))
    tampo(x,y-d,w,d); caixa(R,x,y,x+w,y+7,('K','5','6'))
    for i in range(30):                                  # toalha: deita no tampo e cai na frente
        q=(0,0,1,2,2,1,0,1,3,3,2,0)[i%12]
        for j in range(-d+1,12+q): p(x+26+i,y+j,'c' if j<-3 and i>8 else 'C' if j<0 else 'b')
        p(x+26+i,y,'B'); p(x+26+i,y+12+q,'D')
        if i%6<4: p(x+26+i,y+8,'S')
    for j in range(-d+1,12): p(x+25,y+j,'D'); p(x+56,y+j,'D')
    return y
ym=176; poe(peca_txt('mesa'),340,FUNDO+20-48)
poe(PILHA,357,ym-21); poe(PAO,370,ym-15); poe(CANECA,384,ym-12); poe(CHAVES,398,ym-14); poe(MORT,411,ym-18); poe(GAR,419,ym-19)
poe(LAMP,346,ym-19); papel(370,ym-7,13,6,5,False)
# banquinho, barris, caixote
BAR='\n'.join(open('pecas/barril.txt').read().split('\n')[1:]).strip('\n')
poe(BAR,452,FUNDO+12-33); poe(BAR,432,FUNDO+27-33); poe(CANECA,461,FUNDO+12-33-5)
balde(277,FUNDO+36); poe(CAIXA,416,FUNDO+31); poe(COG,419,FUNDO+22)
# lenha e ossos no chao
poe('''
..DDDDDDDD..............
.DbCCcccccD.............
DbCCCCcccccD............
DbCCCCCccccD............
DbDDDCCDDDcD............
DbDDDCCDDDCD....DD......
DBbDCDDCDCCD...DccD.....
.DDbCCCCcDDDDDDCccD.....
..DbDCDCcDcccccccDD.....
..DDDDDDDDDDDDDDcCD.....
................DD......''',28,FUNDO+36)
# parede do guarda: tocha, cartaz, estandarte, ferramentas
def tocha(x,y): poe('''
......e.......
.....ee.......
.....eoe......
....eooe......
....eoooe.e...
...eooYoeee...
...eoYYYooe...
..eooYYYYoe...
..eoYYffYooe..
..eoYfffYYoe..
..eoYffffYoe..
..eooYfffYoe..
...eoYYfYoe...
..DDDDDDDDDD..
..DmNNNnnnnD..
...DmNNnnND...
...DDDDDDDD...
....D5677D....
....D5677D....
....D5667D....
...DDDDDDDD...
...DmNNnnND...
...DDDDDDDD...
....D567D.....
....D567D.....
.....D6D......
.....DDD......''',x,y)
def gaiola(cx,y):
    for k in range(2): poe(ELO,cx-2,y+k*9-10); poe(LADO,cx-1,y+k*9-4)
    y+=8
    L=[3,6,8,10,11,12,12]+[13]*25
    for i,l in enumerate(L):
        for x in range(-l,l+1): p(cx+x,y+i,'K' if abs(x)<l else 'D')
    poe(CRA,cx-7,y+16); 
    for q,(a_,b_) in enumerate(((-5,4),(-7,6),(-4,3))):
        for x in range(a_,b_): p(cx+x,y+27+q,'C' if q%2==0 else 'D')
    for x in(-12,-7,-1,5,11):
        i0=next(i for i,l in enumerate(L) if l>abs(x))
        for i in range(i0,len(L)): p(cx+x,y+i,'N' if x>-7 else 'm'); p(cx+x+1,y+i,'D')
    for yy in(9,31):
        for x in range(-14,15): 
            q=y+yy+round(3*math.sqrt(1-(x/14.5)**2)); p(cx+x,q-1,'D'); p(cx+x,q,'n' if x>3 else 'N' if x>-7 else 'm'); p(cx+x,q+1,'N' if x>3 else 'm'); p(cx+x,q+2,'D')
gaiola(306,44)
def ervas(x,y,c1,c2,c3):
    for k in range(5): p(x+4,y+k,'4')
    for j,(a_,b_) in enumerate(((3,6),(2,7),(2,7),(1,8),(1,8),(0,9),(0,9),(0,8),(1,9),(1,8),(2,8),(3,6))):
        for i in range(a_,b_): p(x+i,y+5+j,'D' if i in(a_,b_-1) else (c1,c2,c3)[(i+j*2)%3 if i>3 else 0])
cartaz(347,88); poe('DDDD\nDnND\nDNmD\nDDDD',389,112); [p(x,57+round(5*math.sin((x-336)/66*math.pi)),'4' if x%5 else '3') for x in range(336,403)]; [ervas(x,y,*c) for x,y,c in((340,59,'GgH'),(353,61,'rSs'),(366,62,'GgH'),(379,61,'36Y'),(391,58,'GgH'))]; tocha(384,86); 
papel(404,96,17,22,7); papel(411,112,15,17,9); papel(424,96,13,15,4)
for y in range(48):                                      # estandarte
    a=440; b=466
    if y<2: 
        for x in range(a-3,b+3): p(x,60+y,'8' if y==0 else 'D')
        continue
    for x in range(a,b):
        corte=y>39 and abs(x-453+.5)<(y-39)*1.35
        if corte: continue
        c='r' if x<a+9 else 'S'
        if x in(a,b-1) or (y>38 and abs(x-453+.5)<(y-39)*1.35+1.4): c='D'
        elif x in(a+2,b-3): c='o' if x<453 else 'Y'
        p(x,60+y,c)
poe('''
Y...Y...Y
YY.YYY.YY
YYYYYYYYY
oYYYYYYYo
.........
ooYYYYYoo''',449,76)
risco(random.Random(4),444,86,463,98,'r',5,(3,7))
def facho():
    pass
# musgo e mofo
OBJ=set()
for x,y in((20,FUNDO-3),(232,FUNDO-3),(150,LAB-1),(263,FUNDO-3)):
    poe('..H..g.\n.gHgHgH\ngGgHgGg',x-1,y)
# ---------------------------------------------------------------- LUZ: troca de tom em manchas
RAMPAS=['K568'.replace('8','7')+'8','k1234','PpQqTt','KWwXx','DRrSs','VGgHh','KBbCc','PMmNn','DOoY']
BX,CI={},{}
for r in RAMPAS:
    for a,b in zip(r,r[1:]): BX.setdefault(b,a); CI.setdefault(a,b)
BX.update({'S':'r','s':'S','r':'R','H':'g','g':'G','G':'V','h':'H','Y':'o','o':'O','N':'m','n':'N','m':'M','4':'3','3':'2','6':'5','W':'P','Z':'W','w':'Z','X':'Z','x':'X','5':'K','C':'b','c':'C','7':'6'})
CI.update({'K':'K','D':'D','P':'P','k':'k','c':'c','Y':'Y','W':'Z','Z':'w','w':'x','X':'x','x':'t','5':'6','6':'7','7':'7','3':'4','4':'4'})
QUENTE={}
base=[l[:] for l in g]
MOV=[l[:] for l in g]
PES=((22,108,206),(114,148,200),(178,234,197),(264,336,197),(342,428,206),(452,478,197),(434,460,213),(411,429,227))
