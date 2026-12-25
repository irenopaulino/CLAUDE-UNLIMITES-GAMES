# Pecas da interface, na paleta-mestra: python3 pecas.py -> ../*.png
# Pedra, madeira, ferro, ouro e pergaminho. painel, tabua e placa esticam pelo meio (nove pedacos).
import os,re,math
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
C=dict(K='251736',D='251736',P='141830',W='262a42',Z='3e4262',w='565b7e',x='8a8fb0',t='c8cde4',M='2f2f52',m='4d5a86',N='8696c0',n='b9cbe0',E='f2faf8',
 O='6a2c30',o='c8701f',Y='ffcf4a',R='60121d',r='8b1c2d',S='bd3e3c',s='ec847c',B='5b4d84',b='b8aed2',C='ebdccf',c='fff8e6',a='cfa06e',h='976f4c',f='fff2c4',e='e0502f',
 u='1d74a4',i='56d4f0',l='b4e6f2',q='eaffff',V='4a2c86',U='8250c6',p='c48ae4',A='38b6ff',L='ff8a29',v='52349a')
C.update({'5':'502a38','6':'945634','7':'dba04e'})
rgb=lambda k,al=255:tuple(int(C[k][j:j+2],16) for j in(0,2,4))+(al,)
class T:
    def __init__(s,w,h): s.im=Image.new('RGBA',(w,h),(0,0,0,0)); s.w,s.h=w,h
    def p(s,x,y,k,al=255):
        if 0<=x<s.w and 0<=y<s.h: s.im.putpixel((x,y),rgb(k,al) if k!='.' else (0,0,0,0))
    def ret(s,x0,y0,x1,y1,k,al=255):
        for y in range(y0,y1):
            for x in range(x0,x1): s.p(x,y,k,al)
    def poe(s,t,x,y):
        for j,l in enumerate(t.strip('\n').split('\n')):
            for i,k in enumerate(l):
                if k!='.': s.p(x+i,y+j,k)
    def salva(s,n): s.im.save(n+'.png'); return s
def texto(t,s,x,y,k,sombra='D'):
    F={int(q[0]):tuple(map(int,q[1:])) for q in re.findall(r'id=(\d+) x=(\d+) y=(\d+) width=(\d+) height=(\d+) xoffset=0 yoffset=(\d+) xadvance=(\d+)',open('letra.fnt').read())}
    fl=Image.open('letra.png')
    for dx,dy,cor in((-1,0,sombra),(1,0,sombra),(0,-1,sombra),(0,1,sombra),(1,1,sombra),(-1,1,sombra),(0,0,k)):
        X=x
        for ch in s:
            a,b,w,h,yo,ad=F[ord(ch)]
            for j in range(h):
                for i in range(w):
                    if fl.getpixel((a+i,b+j))[3]: t.p(X+i+dx,y+yo+j-3+dy,cor)
            X+=ad
def larg(s):
    F={int(a):int(b) for a,b in re.findall(r'id=(\d+) .*?xadvance=(\d+)',open('letra.fnt').read())}
    return sum(F[ord(c)] for c in s)-1
# ---------------------------------------------- painel: pergaminho em moldura de madeira, cantos de ferro
t=T(64,64); t.ret(0,0,64,64,'D'); t.ret(1,1,63,63,'6')
for q in range(1,63):
    t.p(q,1,'7'); t.p(1,q,'7'); t.p(q,6,'5'); t.p(6,q,'5'); t.p(q,57,'7'); t.p(57,q,'7'); t.p(q,62,'5'); t.p(62,q,'5')
    if q%9<5: t.p(q,3,'5'); t.p(q+3,59,'5'); t.p(3,q,'5'); t.p(60,q+2,'5')
t.ret(7,7,57,57,'D'); t.ret(8,8,56,56,'C'); 
for q in range(8,56): t.p(q,8,'a'); t.p(8,q,'a'); t.p(q,55,'a'); t.p(55,q,'a'); (t.p(q,9,'a') if q%7<3 else 0); (t.p(q,54,'a') if q%5<2 else 0); (t.p(9,q,'a') if q%6<3 else 0); (t.p(54,q,'a') if q%8<3 else 0)
for X,Y in((0,0),(48,0),(0,48),(48,48)):
    t.ret(X,Y,X+16,Y+16,'.') if 0 else None
    fx=lambda q:X+(q if X==0 else 15-q); fy=lambda q:Y+(q if Y==0 else 15-q)
    for a_ in range(14):
        for b_ in range(14):
            if a_<8 or b_<8:
                if a_+b_>18: continue
                k='n' if a_==1 or b_==1 else 'm' if a_==6 or b_==6 else 'N'
                if a_ in(0,7) and (b_<8 or a_==0) or b_ in(0,7) and (a_<8 or b_==0) or a_==13 or b_==13: k='D'
                if a_==7 and b_>=7 or b_==7 and a_>=7: k='D'
                t.p(fx(a_),fy(b_),k)
    for a_,b_ in((4,4),(10,4),(4,10)): t.p(fx(a_),fy(b_),'t'); t.p(fx(a_)+1,fy(b_),'M'); t.p(fx(a_),fy(b_)+1,'M'); t.p(fx(a_)+1,fy(b_)+1,'M')
t.salva('painel')
# ---------------------------------------------- tabua: botao de menu (normal, escolhida, apertada)
def tabua(nome,claro,meio,escuro,borda):
    t=T(32,26); t.ret(1,0,31,26,'D'); t.ret(0,1,32,25,'D'); t.ret(1,1,31,24,meio)
    for x in range(1,31): t.p(x,1,claro if x%11 else meio); t.p(x,22,escuro); t.p(x,23,escuro)
    for y,x0,x1 in((7,9,17),(8,16,23),(14,8,13),(17,14,24)): 
        for x in range(x0,x1): t.p(x,y,escuro)
    for x in(4,27):
        for y in(5,18): t.p(x,y,'n'); t.p(x+1,y,'N'); t.p(x,y+1,'M'); t.p(x+1,y+1,'M')
    if borda:
        for x in range(1,31): t.p(x,1,borda); t.p(x,24,borda)
        for y in range(1,25): t.p(1,y,borda); t.p(30,y,borda)
        t.p(1,1,'f'); t.p(30,1,'f')
    t.salva(nome)
tabua('tabua','7','6','5',None); tabua('tabua-escolhida','7','6','5','Y'); tabua('tabua-apertada','6','5','K','o')
# plaquinha pequena, para as salas
def plaquinha(nome,a,b,c,borda='D'):
    t=T(20,20); t.ret(1,0,19,20,'D'); t.ret(0,1,20,19,'D'); t.ret(1,1,19,19,b)
    for x in range(1,19): t.p(x,1,a); t.p(x,18,c); t.p(x,17,c)
    for y in range(1,19): t.p(1,y,a if y<17 else c)
    if borda!='D':
        for q in range(1,19): t.p(q,1,borda); t.p(q,18,borda); t.p(1,q,borda); t.p(18,q,borda)
    t.salva(nome)
plaquinha('pedrinha','x','w','Z'); plaquinha('pedrinha-escolhida','7','6','5','Y'); plaquinha('pedrinha-apertada','w','Z','W','Y')
# ---------------------------------------------- placa do alto da tela: pedra escura, meio transparente
t=T(16,18); t.ret(1,0,15,18,'D'); t.ret(0,1,16,17,'D'); t.ret(1,1,15,17,'W')
for x in range(1,15): t.p(x,1,'w'); t.p(x,16,'P')
for y in range(2,16): t.p(1,y,'Z')
t.salva('placa')
# fita de pergaminho das mensagens: rolinhos nas pontas
t=T(40,24)
t.ret(5,2,35,22,'D'); t.ret(5,3,35,21,'C')
for x in range(5,35): t.p(x,3,'c'); t.p(x,20,'a'); (t.p(x,19,'a') if x%7<3 else 0)
for X in(0,33):
    t.ret(X+1,0,X+6,24,'D'); t.ret(X,1,X+7,23,'D'); t.ret(X+1,2,X+6,22,'C')
    for y in range(2,22): t.p(X+1,y,'c'); t.p(X+4,y,'a'); t.p(X+5,y,'h')
    t.ret(X+1,1,X+6,2,'a'); t.ret(X+2,1,X+5,2,'h'); t.ret(X+1,22,X+6,23,'h')
t.salva('fita')
# ---------------------------------------------- coracoes e icones
CORACAO='''
..DDD...DDD..
.DsssD.DSSrD.
DsccsSDSSSSrD
DscsSSSSSSSrD
DssSSSSSSSrrD
DSSSSSSSSSrrD
.DSSSSSSSrrD.
..DSSSSSrrD..
...DSSSrrD...
....DSrrD....
.....DRD.....
......D......'''
t=T(13,12); t.poe(CORACAO,0,0); t.salva('coracao')
t=T(13,12); t.poe(re.sub(r'[scSrR]',lambda m:{'s':'w','c':'w','S':'Z','r':'W','R':'W'}[m.group()],CORACAO),0,0); t.salva('coracao-vazio')
t=T(9,12); t.poe('''
DDDDDDDDD
D7777766D
.DnnnlnD.
.DnYYYnD.
..DnYnD..
...DYD...
..DnYnD..
.DnnYnnD.
.DnYYYnD.
D7777766D
DDDDDDDDD''',0,0); t.salva('ampulheta')
t=T(11,11); t.poe('''
.....D.....
....DYD....
.D..DYD..D.
.DYDYYYDYD.
..DYffYYD..
DDYfccfYYDD
..DYffYYD..
.DYDYYYDoD.
.D..DoD..D.
....DoD....
.....D.....''',0,0); t.salva('golpe')
BAU=('''
.DDDDDDDDDD.
DY76666667YD
DY76666667YD
DYYYYYYYYYYD
DDDDDDDDDDDD
DY56DYYD65YD
DY56DooD65YD
DY56666665YD
DYooooooooYD
DDDDDDDDDDDD''')
t=T(12,11); t.poe(BAU,0,0); t.salva('bau')
t=T(12,11); t.poe(re.sub('[Yo567]',lambda m:{'Y':'w','o':'Z','7':'Z','6':'W','5':'P'}[m.group()],BAU),0,0); t.salva('bau-vazio')
MINI='''
..DDD..
.DaaaD.
.DavaD.
DavvvaD
DavvvaD
DavvvaD
.DavaD.
.DaaaD.
..DDD..'''
for n,k in(('portal-azul','A'),('portal-laranja','L'),('portal-gasto','w')): t=T(7,9); t.poe(MINI.replace('a',k).replace('v','v' if k!='w' else 'W'),0,0); t.salva(n)
t=T(11,11); t.poe('''
..DDDDDDD..
.DccccccbD.
DccccccccbD
DcDDccDDcbD
DcDrDcDrDbD
DccDccDDcbD
.DcccDcccD.
..DccccbD..
..DcDcDbD..
..DDDDDDD..''',0,0); t.salva('caveirinha')
# barra de vida do chefe: moldura de ferro com pontas de ouro; o vermelho entra por dentro
t=T(24,12); t.ret(1,1,23,11,'D'); t.ret(2,2,22,10,'m'); t.ret(3,3,21,9,'D')
for x in range(2,22): t.p(x,2,'n'); t.p(x,9,'M')
for X in(0,20): t.ret(X,0,X+4,12,'D'); t.ret(X+1,1,X+3,11,'Y'); t.ret(X+2,1,X+3,11,'o'); t.p(X+1,1,'f')
t.salva('barra')
# ---------------------------------------------- controles de toque
def disco(t,cx,cy,r,face,al=255,aceso=False):
    for y in range(-r-1,r+2):
        for x in range(-r-1,r+2):
            d=math.hypot(x,y)
            if d>r+.3: continue
            k=face; luz=-(x+y*1.6)
            if d>r-.8: k='D'
            elif d>r-4: k='x' if luz>r*.9 else 'w' if luz>-r*.5 else 'Z'
            elif d>r-5: k='D'
            elif d>r-6 and luz<0 : k='Z'
            if aceso and k in 'xwZ': k={'x':'Y','w':'o','Z':'O'}[k]
            t.p(cx+x,cy+y,k,al if k==face else min(255,al+60))
def rebites(t,cx,cy,r,n):
    for q in range(n):
        a=math.pi/4+q*2*math.pi/n; x,y=round(cx+math.cos(a)*(r-2.2)),round(cy+math.sin(a)*(r-2.2)); t.p(x,y,'t'); t.p(x,y+1,'P')
SETA='''
......DD......
.....DYYD.....
....DYYYYD....
...DYYYYYYD...
..DYYYYYYooD..
.DYYYDYYDoooD.
DYYYDDYYDDoooD
.DDD.DYoD.DDD.
.....DYoD.....
.....DooD.....
.....DDDD.....'''
ESTRELA='''
.....DD.....
....DqqD....
....DqlD....
.DDDqqllDDD.
DqqqqqlllliD
DllllllliiiD
.DDDlliiDDD.
....DliD....
....DiiD....
.....DD.....'''
def botao(nome,w,h,r,icone,palavra,cor,aceso=False):
    t=T(w,h); cx,cy=w//2,h//2; disco(t,cx,cy,r,'Z' if aceso else 'W',235 if aceso else 165,aceso); rebites(t,cx,cy,r,4)
    iw=max(map(len,icone.strip('\n').split('\n'))); ih=len(icone.strip('\n').split('\n'))
    t.poe(icone,cx-iw//2,cy-ih+2); texto(t,palavra,cx-larg(palavra)//2,cy+4,cor); t.salva(nome)
for fim,ac in(('',False),('-apertado',True)):
  botao('pular'+fim,60,43,21,SETA,'PULAR','Y' if ac else 'c',ac); botao('magia'+fim,61,40,19,ESTRELA,'MAGIA','Y' if ac else 'c',ac)
  t=T(23,40); disco(t,11,13,11,'W',165,ac)
  for x in(7,12): t.ret(x,8,x+4,19,'D'); t.ret(x+1,9,x+3,18,'c'); t.p(x+2,17,'b'); t.p(x+2,16,'b')
  t.salva('pausa'+fim)
  # tela cheia: quatro cantos abrindo; para sair, os mesmos cantos fechando. A pagina do celular usa (pagina.py)
  for nome,sai in(('tela',False),('tela-sair',True)):
    t=T(23,27); disco(t,11,13,11,'W',165,ac)
    for sx in(-1,1):
      for sy in(-1,1):
        q=[(2,2),(3,2),(4,2),(5,2),(2,3),(2,4),(2,5)] if sai else [(5,5),(4,5),(3,5),(2,5),(5,4),(5,3),(5,2)]
        q=[(11+sx*i,13+sy*j) for i,j in q]
        for x,y in q:
          for i in(-1,0,1):
            for j in(-1,0,1): t.p(x+i,y+j,'D')
    for sx in(-1,1):
      for sy in(-1,1):
        q=[(2,2),(3,2),(4,2),(5,2),(2,3),(2,4),(2,5)] if sai else [(5,5),(4,5),(3,5),(2,5),(5,4),(5,3),(5,2)]
        for i,j in q: t.p(11+sx*i,13+sy*j,'b' if sy>0 and j==max(b for a,b in q) else 'c')
    t.salva(nome+fim)
t=T(65,65); 
for y in range(65):
    for x in range(65):
        d=math.hypot(x-32,y-32); luz=-(x-32+(y-32)*1.6)
        if d<=32: t.p(x,y,'D' if d>31 else ('x' if luz>30 else 'w' if luz>-16 else 'Z') if d>28 else 'D' if d>27 else 'W',235 if d>27 else 105)
rebites(t,32,32,32,4)
for s in(-1,1):
    for k in range(6):
        for j in range(-k,k+1): t.p(32+s*(24-k),32+j,'D' if abs(j)==k or k==5 else 'Y' if j<=0 else 'o')
t.salva('manche-base')
t=T(29,29)
for y in range(29):
    for x in range(29):
        d=math.hypot(x-14,y-14); luz=-(x-14+(y-14)*1.6)
        if d<=14: t.p(x,y,'D' if d>13 else ('Y' if luz>8 else 'o' if luz>-12 else 'O') if d>11 else 'D' if d>10 else '7' if luz>9 else '6' if luz>-9 else '5',240)
for x,y in((11,11),(12,11),(11,12)): t.p(x,y,'f',240)
t.salva('manche')
