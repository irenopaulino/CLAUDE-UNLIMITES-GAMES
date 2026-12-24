# Todo fogo do jogo: python3 fogo.py -> arte/objetos/fogo-*.png (quadros lado a lado, em ciclo)
# A chama e CHAPADA: um amarelo cheio, miolo claro e um toque de laranja na boca. O brilho em volta e do jogo
# (block_light.gd), nunca pintado aqui. Formas gordas que se soltam em gotas; sem listra e sem contorno.
import os,math,random
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
C=dict(o='c8701f',O='dba04e',Y='ffcf4a',f='fff2c4')
RGB={k:tuple(int(v[j:j+2],16) for j in(0,2,4))+(255,) for k,v in C.items()}
def salva(nome,qs):
    w,h=len(qs[0][0]),len(qs[0]); im=Image.new('RGBA',(w*len(qs),h))
    for k,q in enumerate(qs):
        for y,l in enumerate(q):
            for x,c in enumerate(l):
                if c!='.': im.putpixel((k*w+x,y),RGB[c])
    im.save(nome+'.png'); print(nome,w,h,len(qs))
def limpa(q):
    h,w=len(q),len(q[0]); n=[l[:] for l in q]
    for y in range(h):
        for x in range(w):
            v=[q[b][a] for a,b in((x-1,y),(x+1,y),(x,y-1),(x,y+1)) if 0<=a<w and 0<=b<h]
            if q[y][x] not in v or v.count(q[y][x])==1 and len(set(v)-{q[y][x]})==1: n[y][x]=max(set(v),key=v.count)
    return n
def gota(q,cx,cy,r,alto,c):
    """gota de fogo: redonda embaixo, ponta para cima"""
    for y in range(max(0,int(cy-r*alto)),min(len(q),int(cy+r)+1)):
        t=(cy-y)/(r*alto) if y<cy else (y-cy)/r
        m=r*max(0,1-t)**.75 if y<cy else r*math.sqrt(max(0,1-t*t))
        for x in range(max(0,math.ceil(cx-m-.5)),min(len(q[0]),math.floor(cx+m-.5)+1)): q[y][x]=c
def chama(w,h,n,larg,alt,ponta,soltas,seed):
    """corpo cheio, dedos gordos no alto que sobem e se soltam; fecha em n quadros"""
    R=random.Random(seed); G=[((k+.5*R.random())/soltas,(-1)**k*R.uniform(.25,.85),R.random()*6) for k in range(soltas)]; qs=[]
    for f in range(n):
        a=2*math.pi*f/n; q=[['.']*w for _ in range(h)]; cx=w/2; b=h-1
        def corpo(esc,alt_,c,des=0):
            for y in range(max(0,int(b-alt_)),h):
                u=(b-y)/alt_
                if u>1: continue
                m=larg*esc*max(0,1-u**ponta)**.8*(.86+.14*math.sin(u*3.1))*(1+.10*math.sin(u*alt/larg*1.5-a*1+des)) * (min(1,.78+(b-y)/(larg*1.6)*.3))
                s=math.sin(u*alt/larg*1.05-a+des)*larg*.16*min(1,u*3)
                for x in range(max(0,math.ceil(cx+s-m-.5)),min(w,math.floor(cx+s+m-.5)+1)): q[y][x]=c
        for fase,lado,s in G:                                   # dedos e gotas de fogo
            p=(fase+f/n)%1; r=larg*(.62*(1-p)**.8); y=b-alt*(.52+.50*p); 
            if r>1.1: gota(q,cx+lado*larg*(.75-.25*p)+math.sin(s+p*5)*larg*.12,y,r,2.0,'Y')
        corpo(1,alt*.80,'Y'); corpo(.46,alt*.46,'f',.5)
        d=max(2,larg*.42)                                       # a boca: meia lua laranja com dois chifres
        for y in range(int(b-d*1.7),h):
            for x in range(w):
                X=(x+.5-cx)/(larg*.80); Y_=(b-y)/d
                if q[y][x]!='.' and abs(X)<1 and Y_<.35+1.25*abs(X)**2.2+.10*math.sin(a+X*3) and Y_>-.4+.9*abs(X)**3: q[y][x]='O' if Y_>.15+.9*abs(X)**2.5 else 'o' if abs(X)>.45 else 'O'
        qs.append(limpa(limpa(q)))
    return qs
TOCHA='''
.....Y.....
.....Y.....
....YY.....
....YYY....
...YYYY..Y.
...YYYYY.Y.
..YYYfYYYY.
..YYffYYYY.
..YYfffYYY.
.YYYfffYYY.
.YYffffYYY.
.YYfffffYY.
.YYfffffYY.
..YYfffYY..
..OYYYYYO..
...OOOOO...
~
...........
......Y....
...........
.....YY....
....YYY....
.Y..YYYY...
.YYYYYYY...
.YYYYfYYY..
.YYYffYYY..
..YYfffYY..
..YYfffYYY.
.YYffffYYY.
.YYfffffYY.
..YYfffYY..
..OYYYYYO..
...OOOOO...
~
....Y......
...........
...........
....Y......
....YY...Y.
...YYYY.YY.
...YYYYYYY.
..YYYfYYYY.
..YYffYYY..
..YYfffYY..
.YYYfffYY..
.YYffffYYY.
.YYfffffYY.
..YYfffYY..
..OYYYYYO..
...OOOOO...
~
...........
.....Y.....
....YY.....
....YY.....
...YYY.....
.Y.YYYY....
.YYYYYYY...
..YYYfYYY..
..YYffYYYY.
..YYfffYYY.
.YYYfffYYY.
.YYffffYYY.
.YYfffffYY.
..YYfffYY..
..OYYYYYO..
...OOOOO...'''
t=[[['.']*14]*2+[list('..'+l+'.') for l in b.strip('\n').split('\n')] for b in TOCHA.split('~')]
salva('fogo-tocha',[t[k] for k in(0,1,2,3,2,1)])
salva('fogo-jato',chama(40,108,8,10.5,104,2.6,6,5))
salva('fogo-brasa',chama(40,16,8,6.5,10,1.8,3,3))               # aviso: vai acender
salva('fogo-lareira',chama(34,24,8,9.5,19,1.8,4,9))
VELA='''
..Y..
..Y..
.YYY.
.YfY.
.YfY.
..f..
~
.....
.Y...
.YY..
.YfY.
.YfY.
..f..
~
.....
..Y..
.YYY.
.YfY.
.YfY.
..f..
~
...Y.
...Y.
..YY.
.YfY.
.YfY.
..f..'''
q=[[list(l) for l in b.strip('\n').split('\n')] for b in VELA.split('~')]
salva('fogo-vela',[[['.']*5]*2+x for x in(q[0],q[1],q[2],q[0],q[3],q[2])])
# fogo largo da fornalha: tres linguas de altura diferente fundidas numa massa so
W_,H_=52,30; partes=[(chama(24,20,8,7.0,15,1.8,3,21),2,3),(chama(30,30,8,9.5,25,2.0,4,14),12,0),(chama(22,17,8,6.5,12,1.8,3,33),29,5)]
ordem='.YfOo'; largo=[]
for k in range(8):
    q=[['.']*W_ for _ in range(H_)]
    for qs,dx,df in partes:
        s=qs[(k+df)%8]
        for y,l in enumerate(s):
            for x,c in enumerate(l):
                Y=y+H_-len(s); X=x+dx
                if X<W_ and ordem.index(c)>ordem.index(q[Y][X]): q[Y][X]=c
    for x in range(W_):                                    # brasa continua embaixo, sem vao entre as linguas
        a=1-abs(x+.5-W_/2)/(W_/2-2); t=round(7*max(0,a)**.45+1.2*math.sin(x*.7+k*math.pi/4)*(a>.12))
        for j in range(t):
            if q[H_-1-j][x]=='.': q[H_-1-j][x]='Y'
            if j<2: q[H_-1-j][x]='o' if j==0 and abs(x-W_/2)>W_*.3 else 'O'
    largo.append(limpa(q))
salva('fogo-fornalha',largo)
