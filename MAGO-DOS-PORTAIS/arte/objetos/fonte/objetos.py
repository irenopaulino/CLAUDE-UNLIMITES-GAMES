# Desenha o que se mexe na Fase 1: python3 objetos.py  -> arte/objetos/*.png (quadros lado a lado)
# Tudo funciona por mecanica (peso, corrente, alavanca) ou por magia (runa, lacre). Nada de tecnologia.
import os,math,random
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
C=dict(D='251736',K='1c1024',R='60121d',r='8b1c2d',S='bd3e3c',s='ec847c',G='214f22',g='3e723e',H='6f964d',h='a0bb53',M='2f2f52',m='4d5a86',N='8696c0',n='b9cbe0',E='f2faf8',
 B='5b4d84',b='b8aed2',C='ebdccf',c='fff8e6',O='6a2c30',o='c8701f',Y='ffcf4a',P='141830',W='262a42',Z='3e4262',w='565b7e',x='8a8fb0',t='c8cde4',e='e0502f',f='fff2c4',q='ff2a44',
 u='33246c',v='4a2c86',U='8250c6',i='c48ae4',a='1d74a4',A='56d4f0',z='b4e6f2')
C.update({'#':'3d1115','1':'472d1c','2':'714b34','3':'976f4c','4':'cfa06e','5':'502a38','6':'945634','7':'dba04e','8':'ffcf4a'})
RGB={k:tuple(int(v[j:j+2],16) for j in(0,2,4))+(255,) for k,v in C.items()}
def quadro(w,h): return [['.']*w for _ in range(h)]
def poe(q,t,x,y):
    for j,l in enumerate(t.strip('\n').split('\n')):
        for i,c in enumerate(l):
            if c!='.' and 0<=y+j<len(q) and 0<=x+i<len(q[0]): q[y+j][x+i]=c
def ret(q,x0,y0,x1,y1,c):
    for y in range(max(0,y0),min(len(q),y1)):
        for x in range(max(0,x0),min(len(q[0]),x1)): q[y][x]=c
def salva(nome,qs):
    w,h=len(qs[0][0]),len(qs[0]); im=Image.new('RGBA',(w*len(qs),h))
    for k,q in enumerate(qs):
        assert len(q)==h and all(len(l)==w for l in q),(nome,k)
        for y,l in enumerate(q):
            for x,c in enumerate(l):
                if c!='.': im.putpixel((k*w+x,y),RGB[c])
    im.save(nome+'.png'); print(nome,w,h,len(qs))
def texto(*ts):
    r=[]
    for t in ts: L=t.strip('\n').split('\n'); r.append([list(l) for l in L])
    return r
CAIXA='''
DDDDDDDDDDDDDDDDDDDD
D7788777777787787775
D67766677667776667D5
DDDDDDDDDDDDDDDDDDDD
D77D666766666766D76D
D7ND5566655666655N6D
D76DD55666666655D66D
D76D6DD556666DD5D66D
DDDD666DD66DD666DDDD
D77D6666DDDD6666D76D
D66D7766DDDD6677D65D
DDDD666DD66DD666DDDD
D76D6DD776666DD6D66D
D76DD66677666676D66D
D7ND5666666666655N5D
D66D556555665555D65D
DDDDDDDDDDDDDDDDDDDD
D5666655566665556655
D55555555K555555555D
DDDDDDDDDDDDDDDDDDDD'''
BAU='''
..........................
..........................
..........................
..........................
...DDDDDDDDDDDDDDDDDDDD...
..DO56666666666666666YOD..
.DOY5677777777777777oYYOD.
.DOY5666666666666666oYYOD.
DOoY56777777777777776oYYoD
DOoY55666666DDDD66666oYYoD
DOoYDDDDDDDDYYYYDDDDDoYYoD
DDDDDOOooooDYDDYDoYYYDDDDD
DOoY5DDDDDDDoDDoDDDDDoYYoD
DOoY5566666DooooD6667oYYoD
DOoYK55566666DD666666oYYoD
DOoYKDDDDDDDDDDDDDDDDoYYoD
DOoYK55566666666666666YYoD
DOoYKK555556666666666oYYoD
DDDDDDDDDDDDDDDDDDDDDDDDDD'''
BAU2='''
...DDDDDDDDDDDDDDDDDDDD...
..DOKKKKKKKKKKKKKKKKKYOD..
.DOYK55555555555555KoYYOD.
.DOYK55555555555555KoYYOD.
.DOYK55555555555555KoYYOD.
.DOYKKKKKKKKKKKKKKKKoYYOD.
DDDDDDDDDDDDDDDDDDDDDDDDDD
DYKKKKKKKKKKKKKKKKKKKKKKYD
DYKKKoKKKKoKKKKKKoKKKKKKYD
DYKKoYYKKoYYoKKoYfYoKoKKYD
DOooYfYYoYfYYYoYYfYYoYYooD
DDDDDDDDDDDDDDDDDDDDDDDDDD
DOoY5666666DDDD666667oYYoD
DOoY5566666DYYD666667oYYoD
DOoYK55566666DD666666oYYoD
DOoYKDDDDDDDDDDDDDDDDoYYoD
DOoYK55566666666666666YYoD
DOoYKK555556666666666oYYoD
DDDDDDDDDDDDDDDDDDDDDDDDDD'''
ALAV='''
.DDD................
D8YoD...............
DYooD...............
.DDDDD..............
..D77D..............
...D77D.............
....D77D............
.....D67D...........
....DDD67DDDD.......
...DnnnD67nnmD......
..DnNNNND67NNmD.....
..DnNDDDDDDDNmD.....
..DnNDmnnNmDNmD.....
..DnNDnnNNmDNmD.....
..DnNDNNNmmDNmD.....
..DnNDmmmmmDNmD.....
..DnNNDDDDDNNmD.....
..DnNYNNNNNYNmD.....
...DmmmmmmmmmD......
....DDDDDDDDD.......'''
LACRE='''
......DDDDDDDDDD......
....DDttxxxxxxwwDD....
...DtxxDDDDDDDDxwwD...
..DtxDDSSSSSSSSDDxwD..
.DtxDSSssssSSSSrrDwwD.
.DxDSSsSSSSSSSSSrrDwD.
DtxDSsSSDDDDDDSSrrDxwD
DxDSSsSDCCCCCCDSSrrDwD
DxDSsSDCCCCCCCCDSrrDwD
DxDSsSDCDDCCDDCDSrrDwD
DxDSSSDCDqCCqDCDSrrDwD
DxDSSSDCCCDDCCCDSrRDwD
DxDSSSSDCCCCCCDSrrRDwD
DxDSSSSDCDCDCCDSrrRDwD
DxwDSSSSDDDDDDSrrRDwwD
.DxDrSSSSSSSSSSrrRDwD.
.DwxDrrSSSSSSrrrRDwwD.
..DwxDDrrrrrrrRDDwwD..
...DwwwDDDDDDDDwwZD...
....DDwwwwwwwwZZDD....
......DDDDDDDDDD......'''
LACRE2='''
......DDDDDDDDDD......
....DDttxxxxxxwwDD....
...DtxxDDDDDDDDxwwD...
..DtxDDKKKKKKKKDDxwD..
.DtxDKKKKKDKKKKKKDwwD.
.DxDrKKKKDKKKKKKKKDwD.
DtxDSrKKDKKKaaKKKKDxwD
DxDSSrKKDKKaAAaKKKKDwD
DxDSrKKKKDKaAzAaKKrDwD
DxDrKKKKKDaAzzAaKKrDwD
DxDKKKKKDKaAzzAaKrrDwD
DxDKKKKKDKKaAAaKKrRDwD
DxDKKKKKKDKKaaKKrrRDwD
DxDKKKKKKDKKKKKKrrRDwD
DxwDKKKKDKKKKKKrrRDwwD
.DxDKKKKDKKKKKrrrRDwD.
.DwxDKKKKDKKSrrrRDwwD.
..DwxDDKKDKrrrRRDwwD..
...DwwwDDDDDDDDwwZD...
....DDwwwwwwwwZZDD....
......DDDDDDDDDD......'''
GANCHO='''
......DDD......
.....DnNmD.....
.....DNDND.....
.....DNDND.....
.....DmmmD.....
...DDDDDDDDD...
..DYYYYYYoooD..
.DYYooooooooOD.
.DYoDDDDDDDoOD.
.DYoDAzzAaDoOD.
.DYoDzAAaaDoOD.
.DYoDAAaaaDoOD.
.DYoDDDDDDDoOD.
.DYoooooooooOD.
..DoOOOOOOOOD..
...DDDDDDDDD...'''
GANCHO2='''
...............
...............
...............
...............
...............
...DDDDDDDDD...
..DOOOOOOOOOD..
.DOoooooooOOOD.
.DOoDDDDDDDOOD.
.DOoDKKKKKDOOD.
.DOoDKKDKKDOOD.
.DOoDKKKKKDOOD.
.DOoDDDDDDDOOD.
.DOoooooooOOOD.
..DOOOOOOOOOD..
...DDDDDDDDD...'''
FLECHA='''
rSD.........DD..
DrSDDDDDDDDDDnD.
D677777777777nED
DrSDDDDDDDDDDmD.
rSD.........DD..'''
SETEIRA='''
DDDDDDDDDDDDDD
DtxxxxxxxxxxwD
DxDDDDDDDDDDwD
DxDnNNNNNNmDwD
DxDNDDDDDDmDwD
DxDNDKKKKDmDwD
DxDNDKKKKDmDwD
DxDNDKKKKDmDwD
DxDNDDDDDDDDDD
DxDNDKKKKKKqqD
DxDNDKKKKKKqqD
DxDNDDDDDDDDDD
DxDNDKKKKDmDwD
DxDNDKKKKDmDwD
DxDNDKKKKDmDwD
DxDNDDDDDDmDwD
DxDmmmmmmmmDwD
DxDDDDDDDDDDwD
DwwwwwwwwwwwZD
DDDDDDDDDDDDDD'''
GRELHA='''
..DDDDDDDDDDDDDDDDDDDDDDDD..
.DxxxwxxxxwwxxxxwxxxwwwwwZD.
DxwwDDDDDDDDDDDDDDDDDDDwwwZD
DwwDmKKmKKKmKKmKKKmKKmMDwwZD
DwZDNKKmKKKNKKmKKKNKKmMDwZZD
DwwDDDDDDDDDDDDDDDDDDDDDwZZD
.DZwwwZZwwwwZZZwwwwZZwwZZZD.
..DDDDDDDDDDDDDDDDDDDDDDDD..'''
TIRO1='''
...........DDDDD....
.....DDDDDDeeeeeDD..
..DDDeeeeoooooooeeD.
DDeeeooooooYYYYYooeD
.DDDeeeooYYYffffYooD
DDeeeeoooYYYffffYooD
..DDDeeeooooYYYYooeD
....DDDDeeeeoooooeD.
.......DDDDDeeeeDD..
...........DDDDD....'''
TIRO2='''
...........DDDDD....
..DDDDD.DDDeeeeeDD..
DDeeeeeDeeooooooeeD.
.DDDeeooooooYYYYooeD
...DDeeeoYYYffffYooD
.DDeeeoooYYYffffYooD
DDeeeooeeoooYYYYooeD
..DDDDeeDeeeooooooD.
......DD.DDDeeeeDD..
...........DDDDD....'''
RAIO='''
..DDDDDDDDDDDDDDDDDDDDDD....
DDrrrSSSSSSqqqqqqqqqqqqqDD..
DrSSqqqqqqssssssssssssssqqD.
SqqssssssffffffffffffffffsqD
DrSSqqqqqqssssssssssssssqqD.
DDrrrSSSSSSqqqqqqqqqqqqqDD..
..DDDDDDDDDDDDDDDDDDDDDD....'''
ELO='''
.DDD.
DNNnD
DmDND
DmDND
DmDND
DmmND
.DDD.
.DnD.
.DND.'''
def espelho(q): return [l[::-1] for l in q]
salva('caixa',texto(CAIXA)); salva('bau',texto(BAU,BAU2)); 
a=texto(ALAV)[0]; salva('alavanca',[a,[l[14::-1]+l[15:] for l in a][:] if 0 else espelho([l[:16] for l in a]) and [['.']*0+l for l in [(['.']*0+x[:17][::-1]+['.']*3) for x in a]]])
salva('lacre',texto(LACRE,LACRE2)); salva('gancho',texto(GANCHO,GANCHO2)); salva('flecha',texto(FLECHA)); salva('seteira',texto(SETEIRA)); salva('grelha',texto(GRELHA)); salva('elo',texto(ELO)); salva('elo-deitado',[[list(c) for c in zip(*texto(ELO)[0][::-1])]])
troca=lambda t:t.translate(str.maketrans('eoYf','aAzE'))
salva('tiro',texto(TIRO1,TIRO2)); salva('tiro-devolvido',texto(TIRO1.translate(str.maketrans('eoY','oYf')),TIRO2.translate(str.maketrans('eoY','oYf')))); salva('raio',texto(RAIO)); salva('raio-devolvido',texto(RAIO.translate(str.maketrans('rSqs','OoYf'))))
# desgaste a mao: tiras curtas com degrau, nunca reta perfeita (igual a madeira e a pedra da tela 1)
def risco(R,q,x0,y0,x1,y1,c,n,wm=(3,9)):
    for _ in range(n):
        w=R.randint(*wm); x=R.randint(x0,max(x0,x1-w)); y=R.randrange(y0,y1); k=R.randint(1,w-1)
        for i in range(w):
            yy=y+(1 if i>=k and y+1<y1 else 0)
            if x+i<x1 and q[yy][x+i]!='D': q[yy][x+i]=c
PESO='''
...DDD...
..DYoOD..
...DDD...
..DYooD..
.DYoooOD.
.DYoooOD.
.DDDDDDD.'''
# placa de peso: laje solta, mais clara que o chao, com o peso gravado em ouro. Afunda e o sinal vira magia
def placa(w,baixa):
    R=random.Random(w); q=quadro(w,14); d=5 if baixa else 0
    ret(q,1,2+d,w-1,12,'D'); ret(q,0,3+d,w,12,'D')
    ret(q,2,2+d,w-2,4+d,'t' if not baixa else 'x'); ret(q,1,4+d,w-1,5+d,'x' if not baixa else 'w')
    if not baixa:
        ret(q,1,5,w-1,10,'w'); ret(q,1,9,w-1,10,'Z'); risco(R,q,3,5,w-3,9,'x',w//12); risco(R,q,3,6,w-3,10,'Z',w//9)
        x=R.randint(9,14)
        while x<w-9:
            if abs(x-w/2)>9: ret(q,x,2,x+1,10,'D'); q[2][x-1]='D'; q[4][x+1]='E' if x%2 else 't'
            x+=R.randint(13,21)
    risco(R,q,3,2+d,w-3,4+d,'x' if not baixa else 'w',w//10,(2,5))
    for x,y in((2,2+d),(w-3,2+d),(3,2+d)): q[y][x]='D'                 # quina lascada
    if not baixa: poe(q,PESO,w//2-4,3)
    else: ret(q,w//2-4,3+d,w//2+4,4+d,'A'); ret(q,w//2-3,4+d,w//2+3,5+d,'z')
    ret(q,0,11,w,12,'D'); ret(q,1,12,w-1,13,'P')
    return q
for w in(40,72,84,88,112): salva(f'placa-{w}',[placa(w,0),placa(w,1)])
# grade: ferro batido escuro, como a gaiola da tela 1. A runa gravada na cinta corta a linha do portal
q=quadro(16,214); R=random.Random(2)
for bx in(0,6,11):
    L=5 if bx!=6 else 4
    ret(q,bx,0,bx+L,204,'D'); ret(q,bx+1,0,bx+2,204,'N'); ret(q,bx+2,0,bx+L-1,204,'m')
    for y in range(3,204):                                              # ferro batido: brilho que falha
        if R.random()<.30: q[y][bx+1]='m'
        elif R.random()<.12: q[y][bx+1]='n'
        if R.random()<.25: q[y][bx+2]='M'
    poe(q,('DNmmD\nDNmmD\nDDNMD\n.DND.\n.DmD.\n..D..' if L==5 else 'DNmD\nDNmD\nDNMD\n.DD.\n.DD.'),bx,204)
RUNA='v.i.v\n.iUi.\nvUUUv\n..U..\n.vUv.'
for k,y in enumerate((14,60,103,147,186)):
    ret(q,0,y,16,y+9,'D'); ret(q,1,y+1,15,y+8,'m'); ret(q,1,y+1,15,y+2,'N'); ret(q,1,y+7,15,y+8,'M'); risco(R,q,1,y+2,15,y+7,'M',4,(2,5)); risco(R,q,1,y+2,15,y+7,'N',2,(2,4))
    ret(q,5,y+1,11,y+8,'D'); poe(q,RUNA,5,y+2)
    for x in(2,13): q[y+4][x]='D'; q[y+3][x]='n'
salva('grade',[q])
# lustre: prancha grossa de madeira presa por cintas de ferro, com velas derretidas. Serve de ponte quando cai
def lustre(w,aceso):
    R=random.Random(w); q=quadro(w,30); y=18
    ret(q,2,y,w-2,y+10,'D'); ret(q,0,y+1,w,y+9,'D')
    ret(q,2,y,w-2,y+2,'7'); ret(q,1,y+2,w-1,y+3,'D')                    # tampo, onde se pisa
    ret(q,1,y+3,w-1,y+8,'6'); ret(q,2,y+8,w-2,y+9,'5')
    risco(R,q,2,y,w-2,y+2,'8',w//9); risco(R,q,2,y,w-2,y+2,'6',w//11); risco(R,q,2,y+3,w-2,y+9,'5',w//5); risco(R,q,2,y+3,w-2,y+6,'7',w//9)
    for x in(4,w//2-4,w-12):
        ret(q,x,y-1,x+8,y+11,'D'); ret(q,x+1,y,x+7,y+10,'m'); ret(q,x+1,y,x+7,y+1,'n'); ret(q,x+1,y+9,x+7,y+10,'M'); ret(q,x+1,y+1,x+2,y+9,'N'); q[y+5][x+4]='D'; q[y+4][x+4]='N'
    ret(q,w//2-1,y+10,w//2+2,y+12,'D')
    t=(15,23,31,55,66) if w<120 else (16,27,38,56,w//2+10,w//2+22,w-52,w-36,w-24)
    for k,x in enumerate(t):
        a=(5,7,4,6,5,8,4,6,5)[k]
        ret(q,x-1,y-a-1,x+4,y,'D'); ret(q,x,y-a,x+3,y,'C'); ret(q,x,y-a,x+1,y,'c'); ret(q,x+2,y-a+2,x+3,y,'b'); q[y-a-1][x-1]=q[y-a-1][x+3]='.'
        poe(q,'DDDDDDD\nDNnmmMD',x-2,y-1)
        VELAS.setdefault(w,[]).append((x+1,a+1))
    return q
VELAS={}
for w in(90,160): salva(f'lustre-{w}',[lustre(w,1)])
print('velas do lustre (x, altura sobre o tampo):',{w:v for w,v in VELAS.items()})
# marca de quem abre o que: riscos na madeira, como os dias contados na parede da cela
def marca(n,acesa):
    w=n*5+7; q=quadro(w,13); R=random.Random(n)
    ret(q,1,1,w-1,12,'D'); ret(q,0,2,w,11,'D'); ret(q,2,2,w-2,11,'6'); ret(q,1,3,w-1,10,'6'); ret(q,2,2,w-2,3,'7'); ret(q,2,10,w-2,11,'5'); risco(R,q,2,4,w-2,10,'5',n+2,(2,5))
    for k in range(n):
        for j in range(6): x=4+k*5+(1 if j<2+k%2 else 0); q[3+j][x]='A' if acesa else 'C'; q[3+j][x+1]='D'
        q[3][4+k*5+1]='z' if acesa else 'c'
    return q
for n in range(1,5): salva(f'marca-{n}',[marca(n,0),marca(n,1)])
# porta da saida, trancada
q=quadro(16,90); ret(q,0,0,16,90,'D')
for y in range(1,89):
    for x in range(1,15): q[y][x]='D' if x in(5,10) else '7' if x%5==1 else '6' if (y*7+x*3)%11 else '5'
for y in(6,40,76): ret(q,0,y,16,y+7,'D'); ret(q,0,y+1,16,y+6,'N'); ret(q,0,y+1,16,y+2,'n'); ret(q,0,y+5,16,y+6,'m'); [ret(q,x,y+3,x+1,y+4,'D') for x in(3,8,13)]
poe(q,'DDDDDDDD\nDSssSSrD\nDSDDDDrD\nDSDYYDrD\nDSDYYDRD\nDSSDDrRD\nDrrDDrRD\nDDDDDDDD',4,51)
salva('porta',[q])
# lava: placas de crosta (pedra com linha escura e fio de luz, como a parede) boiando em massa quente.
# O brilho mora em cima e nas frestas; embaixo esfria. Repete de 128 em 128 (o corpo tambem de 96 em 96 na altura).
def placas(w,h,seed,py=None,passo=(26,11)):
    """para cada ponto: folga ate a fresta e a placa dona"""
    R=random.Random(seed); P=[]; nl=round(h/passo[1]); nc=round(w/passo[0])
    for j in range(nl+(0 if py else 1)):
        for i in range(nc): P.append(((i+(j%2)*.5)*w/nc+R.randint(-9,9),(j+.5)*h/nl+R.randint(-4,4),R.random()))
    def em(x,y):
        d=[]
        for k,(a,b,_) in enumerate(P):
            dx=abs(x-a)%w; dx=min(dx,w-dx); dy=abs(y-b)
            if py: dy=dy%py; dy=min(dy,py-dy)
            d.append((math.hypot(dx/2.6,dy),k))
        d.sort(); return d[1][0]-d[0][0],d[0][1],P[d[0][1]][2]
    return em
def crosta(q,w,h,em,folga,quente,topo=lambda x:0,py=None):
    """folga(x,y): largura da fresta; quente(x,y): 2 claro, 1 meio, 0 frio"""
    dono=[[None]*w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            if y<topo(x): continue
            v,k,sorte=em(x,y); fg=folga(x,y); t=quente(x,y)
            if sorte<.30 and t:                             # poca aberta: massa viva, com veio que corre deitado
                q[y][x]=('fYo' if t==2 else 'Yeo')[0 if (x//3+y*5+k)%11<4 and y%4==k%4 else 1 if v>1 else 2]; continue
            if v>fg: dono[y][x]=k; continue
            q[y][x]=(('fYo' if v<fg*.35 else 'Yoe' if v<fg*.75 else 'oer')[2-t])   # miolo quase branco, esfria para a pedra
    for y in range(h):
        for x in range(w):
            k=dono[y][x]
            if k is None: continue
            viz=lambda i,j: dono[(y+j)%h if py else min(h-1,max(0,y+j))][(x+i)%w]
            borda=any(viz(i,j)!=k for i,j in((1,0),(-1,0),(0,1),(0,-1)))
            t=quente(x,y); q[y][x]=('S' if t==2 else 'e' if t else 'r') if borda else 'r' if t and (viz(0,2)!=k or viz(0,-2)!=k) and (x*5//7+k)%6 else 'R' if t else '5'   # em brasa na beirada, sem linha escura
def lava(f,w=128,h=48):
    q=quadro(w,h); em=placas(w,h,4); b=f*math.pi/2
    topo=lambda x:2+round(1.3*math.sin(x/w*8*math.pi+b))
    crosta(q,w,h,lambda x,y:em(x,y-round(.8*math.sin(x/w*2*math.pi+b))),lambda x,y:max(1.3,3.4-y*.05)+.35*math.sin(x/w*4*math.pi-b),lambda x,y:2 if y<19 else 1 if y<36 else 0,topo)
    ret(q,0,h-2,w,h,'#')
    for x in range(w):                                      # a pele quente de cima: e aqui que mata
        t=topo(x)
        for i,c in enumerate('ffYYYo'): q[t+i][x]=c
        if (x//5+f)%4==0: q[t+6][x]='o'
    for x0,fase in((22,0),(71,2),(108,1)):                  # bolha que incha e estoura
        k=(f+fase)%4; t=topo(x0)
        if k==1: ret(q,x0-1,t-1,x0+2,t,'Y')
        if k==2: ret(q,x0-2,t-1,x0+3,t,'o'); ret(q,x0-1,t-2,x0+2,t-1,'Y'); q[t-1][x0-1]='f'
        if k==3: ret(q,x0-3,t-1,x0-2,t,'Y'); ret(q,x0+3,t-1,x0+4,t,'Y')
    return q
salva('lava',[lava(f) for f in range(4)])
_corpo=placas(128,96,9,96)
def corpo_lava(f,w=128,h=96):
    q=quadro(w,h); b=f*math.pi/2
    crosta(q,w,h,_corpo,lambda x,y:2+.5*math.sin(x/w*4*math.pi-b),lambda x,y:1,py=96); return q
def parede_lava(f,w=128,h=96):
    """a mesma crosta, que abre e esquenta perto da frente"""
    q=quadro(w,h); b=f*math.pi/2
    borda=lambda y:w-7+round(4*math.sin(y/h*4*math.pi+b)+2*math.sin(y/h*10*math.pi-b))
    crosta(q,w,h,_corpo,lambda x,y:2+.5*math.sin(x/w*4*math.pi-b)+max(0,(x-76)*.06),lambda x,y:2 if x>88 else 1,py=96)
    for y in range(h):
        for x in range(w):
            d=borda(y)-1-x
            if d<0: q[y][x]='.'
            elif d<9: q[y][x]='ffYYYYooo'[d]
    return q
salva('lava-corpo',[corpo_lava(f) for f in range(4)]); salva('lava-frente',[parede_lava(f) for f in range(4)])
# icones do que fere cada inimigo
IC=dict(queda='''
...DDDDD...
...DfYoD...
...DfYoD...
...DfYoD...
DDDDfYoDDDD
DfYYYYYooOD
.DfYYYooOD.
..DfYooOD..
...DfoOD...
....DOD....
.....D.....''',tiro='''
....DDDD...
..DDfYYoDD.
.DfYDDDYooD
.DYD...DDoD
DfYD....DoD
DYD..D..DoD
DDDDDD.DoOD
DfYYYYDooD.
.DfYoDoOD..
..DfDDDD...
...D.......''',pesado='''
DDDDDDDDDDD
DfYYYYYYYoD
DYDDDDDDDoD
DYDoDDDoDoD
DYDDoDoDDoD
DYDDDoDDDoD
DYDDoDoDDoD
DYDoDDDoDoD
DYDDDDDDDoD
DooooooooOD
DDDDDDDDDDD''',peso='''
....DDD....
...DfYoD...
...DYDoD...
...DfYoD...
..DDDDDDD..
.DfYYYYooD.
.DfYYYYooD.
DfYYYYYYooD
DfYYYYYYooD
DOOOOOOOOOD
DDDDDDDDDDD''',aviso='''
...........
...DDDDD...
...DfqqD...
...DfqqD...
...DfqqD...
...DfqqD...
...DDqDD...
...DDDDD...
...DfqqD...
...DqqqD...
...DDDDD...''')
# o que protege o inimigo e feitico: sinal roxo de runa, nao aviso de tela. O '!' continua vermelho de perigo
ROXO=str.maketrans('fYoO','ciUv')
salva('icones',texto(*[v if k=='aviso' else v.translate(ROXO) for k,v in IC.items()]))
# mao que ensina a arrastar: luva de osso, mesma do mundo
salva('mao',texto('''
...DD.......
..DcCD......
..DcCD......
..DcCD......
..DcCDDDD...
..DcCDcCDDD.
DDDcCDcCDCbD
DcDcCccCcCbD
DccccccccCbD
.DcccccccCbD
.DccccccCCbD
..DccccCCbD.
..DCCCCbbbD.
..DooooooOD.
..DYYYYYooD.
...DDDDDDD..'''))
