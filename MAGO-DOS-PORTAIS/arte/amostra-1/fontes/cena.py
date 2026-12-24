import sys,math,random,json,os
sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from monta import monta
from PIL import Image
A=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/'
C={'p':'191a30','a':'1f2340','b':'272d4a','c':'323a5b','d':'47537a',      # pedra fria
'e':'2f2338','f':'432e41','g':'603f48','h':'85594f',                        # pedra perto do fogo
'i':'39436a','j':'5b6991','k':'8d9cbb','l':'c3cfda',                        # chao
'n':'2a1a30','m':'5a3238','o':'94583a','O':'d39a55',                        # madeira
'q':'20203a','r':'424a6d','s':'6f7b9d','t':'aebaca',                        # ferro
'R':'8a2c3c','u':'d8552f','v':'f39a3d','w':'ffd36a','y':'fff4cf',           # fogo
'z':'35503f','x':'5d8453',                                                  # musgo
'W':'4b4068','X':'8f8bad','Y':'d8cfc6','Z':'fff4e2',                        # osso
'1':'3d1a30','2':'6d2440','3':'9c3a4a','4':'c98a3c','S':'24336a','T':'3b4f8c'} # pano, ceu
json.dump({k:[v,'cenario'] for k,v in C.items()},open(A+'cenario/paleta.json','w'),indent=1)
P={k:tuple(int(v[i:i+2],16) for i in(0,2,4)) for k,v in C.items()}
os.chdir(A+'cenario')
# pedras da parede, cada uma desenhada; "." mostra o rejunte
PEDRAS=[
"""
.bbbbbbbbbbbbbbbbbbbbbb..
bcccccccbbbbbbbbccccbbbb.
bccbbbbbbbbbbbbbbbbbbbbba
bcbbbbbbbbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbbbbbaa
bbbbbbbbbbbbbbbbbbbbbbbaa
bbbbbbbbbbbbbbbbbbbbbbaaa
babbbbbbbbbbbbbbbbbbbaaaa
.aabbbbaaaabbbbbbbaaaaaa.
..aaaaaaaaaaaaaaaaaaaaa..
""","""
..bbbbbbbbbbbbbb.
.bccccccccbbbbbbb
bccbbbbbbbbbbbbbb
bcbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbaa
bbbbbbbbbbbbbbbaa
bbbbbbbbbbbbbbaaa
bbbbbbbaabbbaaaa.
.abbaaaaaaaaaaaa.
..aaaaaaaaaaaa...
""","""
.bbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.
bbbccccccccccbbbbbbbbbbbbbbbbbbb
bbccbbbbbbbbbbbbbbbbbbbbbbbbbbba
bcbbbbbbbbbbbbbbbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbabbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbaabbbbbbbbbaa
bbbbbbbbbbbbbbbbbbbbaabbbbbbbbaa
bbbbbbbbbbbbbbbbbbbbbabbbbbbbaaa
bbbbbbbbbbbbbbbbbbbbbbbbbbbbaaaa
babbbbbbbbbbbbbbbbbbbbbbbbaaaaa.
.aaabbbbbbbaaaaabbbbbaaaaaaaaa..
...aaaaaaaaaaaaaaaaaaaaaaaaaa...
""","""
..bbbbbbbb..
.bcccccbbbb.
bccbbbbbbbbb
bcbbbbbbbbba
bbbbbbbbbbba
bbbbbbbbbbba
bbbbbbbbbbaa
bbbbbbbbbbaa
bbbbbbbbbaaa
babbbbbbaaaa
.aabbaaaaaa.
...aaaaaaa..
""","""
.bbbbbbbbbbbbbbbbbbb.
bbbbbbccccccccbbbbbbb
bbbbbbbbbbbbccbbbbbba
bbbbbbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbba
bbbbbbbbbbbbbbbbbbbaa
bbbbbbbbbbbbbbbbbbbaa
bbbbbbbbbbbbbbbbbbaaa
bbbbbbbbbbbbbbbbbbaaa
bbbabbbbbbbbbbbbaaaa.
.aaaaabbbbbbaaaaaaa..
..aaaaaaaaaaaaaaaa...
"""]
PEDRAS=[p.strip('\n').split('\n') for p in PEDRAS]
CHAO=["""
.jjjjjjjjjjjjjjjjjjjjjjjjjjjjj.
jkkkkkkkkkkkkkkjjjjkkkkkkjjjjjj
jjjjjjjjjjjjjjjjjjjjjjjjjjjjjji
iijjjjjjjjiiiiiiiijjjjjiiiiiiii
.iiiiiiiiiiiiiiiiiiiiiiiiiiiic.
.ciiiiiiiiiiiiiiiiiiiiiiiiiicc.
.ciiiiiiiiiiiiiiiiiiiiiiiiiccc.
.cciiiiiiiiiiiiiiiiiiiiiiicccc.
..ccciiiiiiiicccccciiiccccccc..
....ccccccccccccccccccccccc....
""","""
.jjjjjjjjjjjjjjjjjj.
jkkkkkkkkjjjjjjjjjjj
jjjjjjjjjjjjjjjjjjji
iiijjjjjjjiiiijjiiii
.ciiiiiiiiiiiiiiiic.
.ciiiiiiiiiiiiiiicc.
.cciiiiiiiiiiiiiicc.
.cciiiiiiiiiiiicccc.
..ccciiiicccccccccc.
....cccccccccccc....
""","""
.jjjjjjjjjjjjjjjjjjjjjjjj.
jjjkkkkkkkkkkkkkkkkkjjjjjj
jjjjjjjjjjjjjjjjjjjjjjjjji
iiiiiijjjjjjjjjiiiiiiiiiii
.iiiiiiiiiiiiiiiiiiiiiiic.
.ciiiiiiiiiiiiiciiiiiiicc.
.ciiiiiiiiiiiiiicciiiiccc.
.cciiiiiiiiiiiiiiiiiicccc.
..cccciiiiiiiiciiccccccc..
.....cccccccccccccccc.....
"""]
CHAO=[p.strip('\n').split('\n') for p in CHAO]
monta('tocha',18,42,(9,42),'''
0 9:u
1 8:uu
2 8:uvu
3 7:uvvu
4 6:uuvvu
5 6:uvvvuu
6 5:uuvvwvu
7 5:uvvwwvu
8 4:uuvwwwvu
9 4:uvvwwwwvu
10 4:uvwwwywvu
11 4:uvwwyywvu
12 4:uvwyyywvu
13 4:uvwyyyywvu
14 4:uuvwyyywvu
15 5:uvwwyywvu
16 5:uuvwwwvu
17 3:nnnnnnnnnnn
18 3:nrssssstttn
19 4:nrsssstsn
20 4:nnnnnnnnn
21 5:nmooOOn
22 5:nmooOOn
23 6:nmooOn
24 6:nmooOn
25 5:nnnnnnn
26 5:nrsssttn
27 5:nnnnnnnn
28 6:nmoOn
29 6:nmoOn
30 7:nmon
31 7:nmon
32 7:nmon
33 8:nn
''')
monta('barril',28,32,(14,31),'''
0 7:nnnnnnnnnnnnn
1 4:nnnmoooooooOOnnn
2 3:nmmooooooooooOOOOn
3 3:nnmmoooooooooOOOnn
4 2:nmnnnnnnnnnnnnnnnnOn
5 2:nmmonoooooonoooonOOn
6 1:nqqqqqqqqqqqqqqqqqqqqn
7 1:nrrrrssssssssssstttttn
8 1:nqqqqqqqqqqqqqqqqqqqqn
9 1:nmmoonooooooonoooonOOn
10 0:nmmmoonooooooonooooonOOn
11 0:nmmmoonooooooonooooonOOn
12 0:nmmmoonooooooonoOOOOnOOn
13 0:nmmmoonooooooonoOOOOnOOn
14 0:nmmmoonooomooonooOOOnOOn
15 0:nmmmoonooommoonooooonOOn
16 0:nmmmoonoooomoonooooonOOn
17 0:nmmmoonooooooonooooonOOn
18 0:nmmmoonooooooonooooonOOn
19 1:nmmoonooooooonoooonOOn
20 1:nqqqqqqqqqqqqqqqqqqqqn
21 1:nrrrrssssssssssstttttn
22 1:nqqqqqqqqqqqqqqqqqqqqn
23 2:nmmonoooooonoooonOOn
24 2:nmmmnoooooonoooonOOn
25 3:nmmmnooooonoooonOn
26 4:nnmmmmoooooooOnn
27 6:nnnnnnnnnnnnn
''')
monta('ossos',34,16,(16,15),'''
2 11:WWWWWWWWW
3 9:WWXYYYYZZZZWW
4 8:WXXYYYYYZZZZZW
5 8:WXYYYYYYZZZZZW
6 8:WXYWWWYYYWWZZW
7 8:WXYWWWWYYWWWZW
8 8:WXXYWWYWYYWYZW
9 9:WXXYYYWWYYYYW
10 10:WWXYYYYYYZWW 26:WWW
11 2:WWW 11:WXYWYWZWZW 25:WYZZW
12 1:WYYYWWWW 12:WWWWWWWW 22:WWWYZZW
13 1:WXYYYYYYWWWWWWWWWWWWWYYYYYZZW
14 2:WWWWWXXXYYYYYYYYYYYYYXXWWWWWW
15 7:WWWWWWWWWWWWWWWWWW
''')
monta('flamula',30,66,(15,0),'\n'.join(['0 0:nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn','1 0:nmoooooooooooooooooooOOOOOOOOn','2 0:nnnnnnnnnnnnnnnnnnnnnnnnnnnnnn']+
['%d 3:122222222222233333333331'%y for y in range(3,20)]+['''20 3:122222222222233333333331
21 3:122222222242233333333331
22 3:122222422242234333333331
23 3:122222442444244333333331
24 3:122222444444444333333331
25 3:122222444444444333333331
26 3:122222444444444333333331
27 3:122222222222233333333331
28 3:122222444444444333333331''']+['%d 3:1222222222222333333333%s1'%(y,'33'[:1]) for y in range(29,50)]+['''50 3:122222222222233333333331
51 3:122222222222233333333331
52 3:122222222211333333333331
53 3:12222222221,,13333333331
54 3:1222222221,,,,1333333331
55 3:122222221,,,,,,133333331
56 3:12222221,,,,,,,,13333331
57 3:1222221,,,,,,,,,,1333331
58 3:122221,,,,,,,,,,,,133331
59 3:12221,,,,,,,,,,,,,,13331
60 3:1221,,,,,,,,,,,,,,,,1331
61 3:121,,,,,,,,,,,,,,,,,,131
62 3:11,,,,,,,,,,,,,,,,,,,,11''']))
monta('mato',26,12,(13,11),'''
1 12:z
2 7:z 12:zx
3 7:zx 12:zx 18:x
4 3:z 8:zx 12:zx 17:zx
5 3:zx 8:zxx 12:zxx 16:zx 22:x
6 4:zx 9:zx 12:zxxzx 21:xx
7 4:zzx 9:zxxzxxzxx 20:zx
8 5:zzxzzxxzxxzxx 19:zx
9 6:zzzzxxzzxxzxxzx
10 5:zzzzzzzxxzzxxxzxx
11 5:zzzzzzzzzzzzzzzz
''')
def rows(f):
    L=open(f).read().split('\n'); a=tuple(map(int,L[0].split()[1:])); return [l for l in L[1:] if l],a
W,H=480,270
im=Image.new('RGB',(W,H),P['p']); px=im.load()
def dot(x,y,c):
    if 0<=x<W and 0<=y<H: px[x,y]=c
def cola(L,x,y,m={},pal=P):
    for j,l in enumerate(L):
        for i,c in enumerate(l):
            if c!='.': dot(x+i,y+j,pal[m.get(c,c)])
FRIO={}; MORNO={'a':'e','b':'f','c':'g'}; QUENTE={'a':'f','b':'g','c':'h'}; FUNDO={'c':'b','b':'a','a':'a'}
FOGOS=[(148,118),(332,118)]
def luz(x,y):
    d=min(math.hypot(x-a,(y-b)*1.05) for a,b in FOGOS)
    return QUENTE if d<34 else MORNO if d<74 else FRIO
rnd=random.Random(11)
y=16;k=0
while y<226:
    x=-rnd.randint(2,20); ant=-1
    while x<W:
        n=rnd.choice([i for i in range(5) if i!=ant]); ant=n; p=PEDRAS[n]; w=len(p[0])
        cx,cy=x+w/2,y+6
        m=luz(cx,cy)
        if m is FRIO and rnd.random()<.45: m=FUNDO
        if rnd.random()<.55: m={**m,'c':m.get('b','b')}
        cola(p,x,y,m); x+=w+1
    y+=13
# viga do teto
for x in range(W):
    for y in range(16): dot(x,y,P['p'] if y in(0,15) else P['a'] if y>4 else P['b'])
for x in range(10,W,58):
    cola(['bbbbbbbbbbbbbbbb','bccccccccccbbbba','bbbbbbbbbbbbbbba','.bbbbbbbbbbbbaa.','.abbbbbbbbbbaaa.','..aaaaaaaaaaaa..'],x,12)
# rodape
x=-6;r2=random.Random(3)
while x<W:
    w=r2.randint(30,46)
    for i in range(w-1):
        for j in range(10): dot(x+i,222+j,P['b' if j==0 else 'a'])
    x+=w
# cela em arco
cx,base,ri,ro,topo=240,232,38,50,132
for y in range(topo-ro-1,base):
    for x in range(cx-ro-1,cx+ro+2):
        dx=x-cx+.5; d=math.hypot(dx,y-topo+.5) if y<topo else abs(dx)
        if d<ri:
            c='p'
            if y>base-14: c='a'
            dot(x,y,P[c])
# parede do fundo da cela + janelinha com luar
for (x,y,p) in [(206,128,0),(236,118,4),(222,150,1),(252,146,0),(208,176,4),(238,186,2),(214,204,1)]:
    for j,l in enumerate(PEDRAS[p]):
        for i,c in enumerate(l):
            X,Y=x+i,y+j; dx=X-cx+.5
            if c!='.' and (math.hypot(dx,Y-topo+.5) if Y<topo else abs(dx))<ri-1: dot(X,Y,P['a'])
jan=["....SSSSSS....","..SSSSSSSSSS..",".SSSSSSSSSSSS.",".SSSSSSyySSSS.","SSSSSSyySSSSSS","SSTSSSyySSSSSS","SSSSSSyyySSSTS","SSSSSSSyyySSSS","SSSSSSSSSSSSSS","SSSTSSSSSSSSSS","TSSSSSSSSSTSSS","TTSSSSTTSSTTSS","TTTSSTTTTTTTTT","TTTTTTTTTTTTTT"]
cola(['....bbbbbbbbbb....','..bbbccccccccbbb..','.bbccaaaaaaaaccbb.']+['bbca............cb'.replace('.','p')+'b']*13+['.bbbbbbbbbbbbbbbb.','..aaaaaaaaaaaaaa..'],231,105); cola(jan,233,107)
# pedras do arco: aduelas tortas
import itertools
n=11; borda=[math.pi*i/n+ (0.05 if i%2 else -.04) for i in range(n+1)]; borda[0]=0; borda[-1]=math.pi
for y in range(topo-ro-2,topo):
    for x in range(cx-ro-2,cx+ro+3):
        dx,dy=x-cx+.5,topo-y-.5; d=math.hypot(dx,dy); a=math.atan2(dy,dx)
        i=max(k for k in range(n) if a>=borda[k]) if a>0 else 0
        r=ro-(1 if i%3==1 else 0)+(1 if i==5 else 0)
        if ri<=d<r:
            g=min((a-borda[i])*d,(borda[i+1]-a)*d)
            if g<.7: c='p'
            elif d>r-1.3: c='d' if dy>12 else 'c'
            elif d<ri+1.2: c='p'
            elif d<ri+3: c='a'
            else: c='c' if d>ri+5 else 'b'
            m=luz(x if abs(dx)>20 else cx,y); lado=FRIO if abs(dx)<9 else {'a':'e','b':'f','c':'g','d':'h'}
            dot(x,y,P[{**lado,'p':'p'}.get(c,c)])
def bloco(x,y,w,h,esq):
    fora=esq<0
    for j in range(h-1):
        for i in range(w):
            if i in(0,w-1) and j in(0,h-2): continue
            k='c'
            if j==0 and 1<i<w-3: k='d'
            elif i<2 and j>1: k='d' if (not fora and j<h-6) else 'b'
            elif j>=h-3 or i>=w-2: k='b'
            if j==h-2 or (i==w-1 and j>2): k='a'
            if y<188: k={'d':'h','c':'g','b':'f','a':'e'}[k]
            dot(x+i,y+j,P[k])
        dot(x+(w if fora else -1),y+j,P['p'])
for lado in(-1,1):
    y=topo; k=0
    for h in(15,18,14,19,16,18):
        w=12+(k%2)*3; bloco(cx-ri-w if lado<0 else cx+ri,y,w,h,lado); y+=h; k+=1
# grade
for k,x in enumerate(range(cx-32,cx+33,13)):
    top=topo-int(math.sqrt(max(0,ri*ri-(x-cx+1)**2)))
    for y in range(top,base):
        for i,c in enumerate('qrsq' if abs(x-cx)<20 else 'qrOq' if y<190 else 'qrsq'): dot(x+i,y,P[c if c!='O' else 'h'])
for yy in(136,184):
    for x in range(cx-ri,cx+ri):
        for j,c in enumerate('qsrrq'): dot(x,yy+j,P[c])
    for x in range(cx-32,cx+33,13): cola(['tt','sr'],x+1,yy+1)
# porta: cadeado
cola(['..qqqq..','.qt..sq.','.qt..sq.','qqqqqqqq','qv444RRq'.replace('R','4'),'q444qq4q','q444qq4q','q4444o4q','qqqqqqqq'],cx+7,182)
# chao
def chao(x0,x1,y0):
    for x in range(x0,x1):
        for y in range(y0,H): dot(x,y,P['p'])
    r=random.Random(5); y=y0
    x=x0-r.randint(0,10); 
    while x<x1:
        p=r.choice(CHAO); cola([l[:max(0,x1-x)] for l in p],x,y); x+=len(p[0])
    y+=11; k=0
    while y<H:
        x=x0-r.randint(0,18)
        while x<x1:
            p=PEDRAS[r.randrange(5)]; m=FRIO if k==0 else FUNDO
            cola([l[:max(0,x1-x)] for l in p],x,y,m); x+=len(p[0])+1
        y+=13;k+=1
chao(0,W,232)
# plataforma
def plat(x,y,w):
    r=random.Random(x); X=x
    for a in(x+8,x+w-20): cola(['pppppppppppppp','piiiiiiiiiiccp','pcciiiiiiiiccp','.pciiiiiiiccp.','..pciiiiiccp..','...pccccccp...','....pppppp....'],a,y+10)
    for p in (CHAO[0],CHAO[2],CHAO[0]):
        cola(p,X,y); X+=len(p[0])
plat(362,166,88)
def spr(f,x,y,flip=False,pal=None):
    pal=pal or P; L,a=rows(f)
    if flip: L=[l[::-1] for l in L]; a=(len(L[0])-1-a[0],a[1])
    cola(L,x-a[0],y-a[1],{},pal)
PB={k:tuple(int(v[0][i:i+2],16) for i in(0,2,4)) for k,v in json.load(open('../paleta.json')).items()}
def sombra(x,w,y=232):
    for i in range(-w,w): dot(x+i,y+1,P['c'])
    for i in range(-w+3,w-3): dot(x+i,y+2,P['c'])
spr('flamula.txt',62,30); spr('tocha.txt',148,140); spr('tocha.txt',332,140)
# corrente
for k,y in enumerate(range(14,72,8)):
    cola(['.qqqqq.','qrsssrq','qsq.qtq','qsq.qtq','qsq.qtq','qsq.qtq','qrsstrq','.qqqqq.'] if k%2==0 else ['..qqq..','..qtq..','..qsq..','..qsq..','..qsq..','..qsq..','..qrq..','..qqq..'],418,y)
cola(['...qqqqqq...','..qrssssrq..','.qrsqqqqstq.','qrsq....qstq','qrq......qtq','qrq......qtq','qrq......qtq','qrsq....qstq','.qrsqqqqstq.','..qrrsssrq..','...qqqqqq...'],416,77)
spr('mato.txt',18,232); spr('ossos.txt',300,233); spr('barril.txt',462,233)
limpo=im.copy()
M='../../../../.claude/skills/pixel-art/exemplos/mago/parado_0.txt'
sombra(96,15);spr(M,96,232,pal=PB)
sombra(196,12);spr('../goblin.txt',196,232,True,PB)
sombra(388,15);spr('../caveira.txt',388,232,True,PB)
spr('../morcego.txt',268,72,True,PB)
spr('../aranha.txt',408,166,True,PB)
os.chdir(A)
im.save('cena-nativa.png'); im.resize((1440,810),0).save('cena.png')
