# Desenha o fundo das salas da Fase 1 com as pecas aprovadas da tela 1.
# python3 desenha.py [salas]   -> ../<sala>.png. Com PREVIA=pasta, salva tambem com mago e inimigos.
# Cela: salas.py (montada a mao). As outras: lugares.py (acervo de cada lugar).
# As medidas das salas vem de scripts/blocks/block_data.gd: a arte segue a colisao.
import os,sys,re,json,ast,random,math
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as blur
AQUI=os.path.dirname(os.path.abspath(__file__)); T1=os.path.join(AQUI,'../../tela-1'); os.chdir(T1)
RAIZ=os.path.join(AQUI,'../../../../..'); SAI=os.path.join(AQUI,'..')
fonte=open('fonte/base_cena.py').read()
# da tela 1 aproveita so funcoes, textos e cores; a montagem dela nao roda
TETO,FUNDO,LAB,H,W=24,186,238,290,480; g=[]; RODAPE='pedra'; AMBIENTE=(.56,.58,.76)
for no in ast.parse(fonte).body:
    ok=isinstance(no,ast.FunctionDef)
    if isinstance(no,ast.Assign):
        nome=getattr(no.targets[0],'id','')
        ok=nome in('A','C','h','man') or (nome.isupper() and nome not in('W','H','TETO','FUNDO','LAB','PE','R','RD','YS','EX','EY','AX','AY','OBJ','MOV','PES','L','BAR')) or isinstance(no.targets[0],ast.Tuple) and isinstance(no.value,ast.Tuple) and no.targets[0].elts[0].id in('TOPO','MAD','h')
    if ok: exec(compile(ast.Module([no],[]),'base','exec'))
C.update({'1':'472d1c','2':'714b34','3':'976f4c','4':'cfa06e','5':'502a38','6':'945634','7':'dba04e','8':'ffcf4a','u':'33246c','v':'4a2c86','U':'8250c6','i':'c48ae4','E':'f2faf8'})
RGB={k:h(v) for k,v in C.items()}
BAR=peca_txt('barril'); ESTANTE=peca_txt('estante'); ARMARIO=peca_txt('armario'); CAMA=peca_txt('cama'); CAIXOTE=peca_txt('caixote'); MESA=peca_txt('mesa')
def trecho(a,b): return fonte.split(a)[1].split(b)[0]
JANELA=trecho('# janela da cela','# riscos de contar').split('\n',1)[1].replace('cx,yj=138,50','')
OSSOS=re.search(r"# lenha e ossos no chao\npoe\('''(.*?)'''",fonte,re.S).group(1)
ALT=lambda o:len(o.strip('\n').split('\n'))
LARG=lambda o:max(map(len,o.strip('\n').split('\n')))
solido_m=None
def pousa(o,x,base): poe(o,x,base-ALT(o)+1)
# ------------------------------------------------------------ pecas novas, desenhadas a mao
BAU='''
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
ESPINHO='''
.....D.....
....DED....
....DnD....
...DNnED...
...DmNnD...
...DmNnD...
..DmNNnnD..
..DmmNNnD..
..DMmNNnD..
.DMmmNNNnD.
.DMmmmNNnD.
DMMmmmNNNnD'''
TEIA='''
xxxxxxxxxxxxxxxxxx
xx....x.....x...x.
x.x...x....x..xx..
x..x..xx..x.xx....
x...xx..xxxx......
x...xx...xx.......
xx.x..x.xx........
x.xx...xx.........
x...x.xx..........
x...xxx...........
xxxx.x............
x..xx.............
x.xx..............
x.x...............
xxx...............
xx................
x.................
x.................'''
GLIFOS=['''
iii.i
i...i
i.iii
i.i..
iii.i
..i.i
iii.i''','''
..i..
.iii.
i.i.i
..i..
.i.i.
i...i
.iii.''','''
i.iii
i...i
iii.i
..i.i
i.iii
i....
iiiii''','''
iiiii
..i..
i.i.i
iii.i
..i.i
..i..
.iii.''']
def runa(x,y,w,hh,acesa,seed,base=None,rachada=True):
    """parede de pedra com selo gravado; acesa brilha roxo, apagada esta fria e rachada"""
    fim=base or y+hh
    solido(x,y,x+w,fim,seed); R=random.Random(seed); deitada=w>hh*2
    if deitada: X0,Y0,X1,Y1=x+2,y+2,x+w-2,y+hh-2
    else: X0,Y0,X1,Y1=x+4,y+4,x+w-4,y+hh-4
    ret(X0,Y0,X1,Y1,'D'); ret(X0+1,Y0+1,X1-1,Y1-1,'u' if acesa else 'W')
    b,c2='U' if acesa else 'w','i' if acesa else 'x'
    for i in range(X0+1,X1-1):
        for q in(Y0+1,Y1-2):
            if acesa or R.random()<.7: p(i,q,b)
    for j in range(Y0+1,Y1-1):
        for q in(X0+1,X1-2):
            if acesa or R.random()<.7: p(q,j,b)
    k=0
    if deitada:
        for gx in range(X0+7,X1-9,14):
            for j,l in enumerate(GLIFOS[k%4].strip('\n').split('\n')):
                for i,ch in enumerate(l):
                    if ch=='i' and (acesa or R.random()<.75): p(gx+i,(Y0+Y1)//2-3+j,c2)
            k+=1
    else:
        for gy in range(Y0+5,Y1-9,13):
            for j,l in enumerate(GLIFOS[k%4].strip('\n').split('\n')):
                for i,ch in enumerate(l):
                    if ch=='i' and (acesa or R.random()<.75): p((X0+X1)//2-2+i-(X1-X0)%2*0,gy+j,c2)
            k+=1
    if not acesa and rachada:                            # rachadura larga, de ponta a ponta
        a,b_=(x+3,y+hh//2) if deitada else (x+w//2,y+2)
        n=w-6 if deitada else hh-4
        for t in range(n):
            if deitada: a+=1; b_=min(max(b_+R.choice((-1,0,0,1)),y+2),y+hh-4); p(a,b_,'D'); p(a,b_+1,'P')
            else: b_+=1; a=min(max(a+R.choice((-1,0,0,1)),x+4),x+w-6); p(a,b_,'D'); p(a+1,b_,'P')
            if t%11==5:
                s=R.choice((-1,1))
                for q in range(R.randint(3,6)): p(a+(q//2 if deitada else s*q),b_+(s*q if deitada else q//2),'D')
    borda(x,y,x+w,fim)
def borda(x0,y0,x1,y1,topo=True):
    """quina iluminada da pedra macica, como na tela 1"""
    for x in range(x0,x1):
        if topo: p(x,y0,'x'); p(x,y0+1,'w')
        p(x,y1-1,'D')
    for y in range(y0+1,y1-1): p(x0,y,'X' if (y//9)%4 else 'x'); p(x1-1,y,'D')
def rodape(x0,x1,alt,seed):
    R=random.Random(seed); y0=FUNDO-alt; t=RODAPE; ret(x0,y0,x1,FUNDO,'P'); ret(x0,y0+1,x1,y0+3,'Z'); x=x0
    if t=='madeira':                                      # tabuas de pe, escuras
        ret(x0,y0,x1,FUNDO,'D'); ret(x0,y0+1,x1,y0+3,'2')
        while x<x1:
            n=R.randint(8,12); e=min(x+n-1,x1); ret(x,y0+4,e,FUNDO-1,'1')
            for y in range(y0+4,FUNDO-1):
                if R.random()<.8: p(e-1,y,'k')
            risco(R,x,y0+6,e,FUNDO-2,'k',2,(2,4)); p(x+2,y0+6,'k'); p(x+2,FUNDO-5,'k'); x+=n
        return
    if t=='tijolo':                                       # tijolo miudo de forno
        for k,y in enumerate(range(y0+4,FUNDO-1,6)):
            for q in range(x0-(k%2)*7,x1,14):
                for i in range(q,q+13):
                    for j in range(y,min(y+5,FUNDO-1)):
                        if x0<=i<x1: p(i,j,'W' if (j==y and i>q+2) or R.random()<.04 else 'P')
                if R.random()<.12:
                    for i in range(max(x0,q+1),min(x1,q+12)): 
                        for j in range(y+1,min(y+4,FUNDO-1)): p(i,j,'W')
        ret(x0,FUNDO-1,x1,FUNDO,'D'); return
    if t=='painel':                                       # arquinhos entalhados
        n=max(1,(x1-x0)//22)
        for k in range(n):
            a,b=x0+(x1-x0)*k//n+3,x0+(x1-x0)*(k+1)//n-3; c=(a+b)/2
            for i in range(a,b):
                h_=round(6*(1-math.sqrt(max(0,1-((i+.5-c)/((b-a)/2))**2))))
                for j in range(y0+6+h_,FUNDO-4): p(i,j,'W' if j<y0+8+h_ or i==b-1 else 'P' if i>a+1 else 'D')
            p(int(c),y0+13,'Z'); p(int(c),y0+14,'Z'); p(int(c)-1,y0+14,'Z'); p(int(c)+1,y0+14,'Z'); p(int(c),y0+15,'Z')
        ret(x0,FUNDO-1,x1,FUNDO,'D'); return
    if t=='ruina':                                        # pedra solta, com falhas
        for q in range(x0+4,x1-14,R.randint(20,28)):
            if R.random()<.6: seixo(R,q,FUNDO-R.randint(12,alt-4),R.randint(15,22),R.randint(9,12),R.random()<.25)
        ret(x0,FUNDO-1,x1,FUNDO,'D'); return
    while x<x1:                                           # placas de pedra em pe: cor clara o bastante para ler no escuro
        n=R.randint(15,21); e=min(x+n,x1); alto=y0+4+R.choice((0,0,0,1,2)); ret(x+1,alto,e,FUNDO-1,'W'); ret(x+2,alto,e-1,alto+1,'Z')
        for y in range(alto+1,alto+R.randint(5,max(6,alt-10))): p(x+1,y,'Z')
        risco(R,x+2,alto+3,max(x+3,e-2),FUNDO-3,'P',1,(3,9)); risco(R,x+2,alto+3,max(x+3,e-2),FUNDO-3,'Z',1,(2,6)); x+=n
    ret(x0,FUNDO-1,x1,FUNDO,'D')
def vao(x0,x1,teto,fundo,lab,seed,arcos=(),pedras=(),pe=34,fl=44):
    """um ambiente: parede do fundo, rodape, piso em perspectiva e abobadas"""
    global TETO,FUNDO,LAB
    ant=TETO,FUNDO,LAB; TETO,FUNDO,LAB=teto,fundo,lab
    reboco(x0,x1,seed,pedras)
    if pe: rodape(x0,x1,pe,seed)
    n=4 if lab-fundo>40 else 2; ys=[fundo+round((lab+1-fundo)*k/n) for k in range(n+1)]
    piso(x0,x1,('W','Z','w','W'),seed+3,ys); chao_m[fundo:lab,x0:x1]=True; sala_m[teto:lab,x0:x1]=True
    for a,b in arcos: arco(a,b,fl,11 if fl>30 else 8)
    for y in range(teto,lab): p(x0,y,'D'); p(x1-1,y,'D')
    TETO,FUNDO,LAB=ant
def pilar(x,teto,fundo,seed):
    """pilar encostado na parede do fundo, entre duas abobadas"""
    solido(x,teto,x+14,fundo+4,seed)
    for y in range(teto,fundo+4): p(x,y,'D'); p(x+13,y,'D'); p(x+1,y,'w' if (y//7)%3 else 'Z')
    for a,b in((teto+44,5),(fundo-5,9)):
        ret(x-3,a,x+17,a+b,'D'); ret(x-2,a+1,x+16,a+b-1,'Z'); ret(x-2,a+1,x+16,a+2,'x')
def grade_cela(x,y,w,hh,seed,dentro=()):
    """boca de outra cela: escuro la dentro e barras de ferro na frente"""
    R=random.Random(seed)
    for j in range(-7,hh):
        l=w//2+6 if j>=8 else round((w//2+6)*math.sqrt(max(0,1-((8-j)/15.5)**2)))
        for i in range(-l,l): p(x+w//2+i,y+j,'D' if i in(-l,l-1) or j==-7 else 'x' if j<8 and i>0 and (i+j)%9>1 else 'D' if (j%13==0 if j>=8 else (i*2+j)%17==0) else 'Z' if i<0 else 'X')
    for j in range(hh):
        l=w//2 if j>=14 else round(w//2*math.sqrt(max(0,1-((14-j)/14.5)**2)))
        for i in range(-l,l): p(x+w//2+i,y+j,'D' if i in(-l,l-1) else 'K' if j<hh-9 else 'P')
    for dx,o in dentro: pousa(o,x+dx,y+hh-3)
    for bx in range(x+5,x+w-3,9):
        l=abs(bx-x-w/2)/(w/2); t=round(14-14*math.sqrt(max(0,1-l*l)))+1
        for j in range(t,hh): p(bx-1,y+j,'D'); p(bx,y+j,'N' if j%23 else 'm'); p(bx+1,y+j,'m'); p(bx+2,y+j,'D')
    for q in(22,hh-14):
        ret(x+1,y+q,x+w-1,y+q+4,'D'); ret(x+1,y+q+1,x+w-1,y+q+2,'n'); ret(x+1,y+q+2,x+w-1,y+q+3,'m')
        for bx in range(x+5,x+w-3,9): p(bx,y+q+1,'E'); p(bx+1,y+q+2,'M')
def saida(w,y0=150):
    """passagem aberta na parede da direita: verga de pedra e luz do outro lado"""
    solido(w-14,TETO,w,y0,77)
    for y in range(TETO,y0): p(w-14,y,'x' if (y//9)%4 else 'X'); p(w-15,y,'D')
    ret(w-19,y0-9,w,y0+1,'D'); ret(w-18,y0-8,w,y0,'Z'); ret(w-18,y0-8,w,y0-7,'x'); ret(w-18,y0-7,w,y0-6,'w')
    for x in(w-11,): ret(x,y0-8,x+1,y0,'P')
    ret(w-14,y0+1,w,LAB,'D')
    for i in range(12):                                   # quanto mais fundo, mais claro
        ret(w-12+i,y0+3+max(0,5-i),w-11+i,LAB,'5' if i<3 else '6' if i<7 else '7' if i<10 else '8')
    for y in range(y0+1,LAB): p(w-14,y,'x' if (y//9)%4 else 'X'); p(w-13,y,'D')
def buraco(x0,x1,tipo,seed):
    """o piso acaba em quina de pedra quebrada e desce no escuro"""
    R=random.Random(seed); topo=FUNDO+15
    sala_m[topo:H,x0:x1]=False; buraco_m[topo:H,x0:x1]=True; chao_m[topo:H,x0:x1]=False
    solido(x0,topo,x1,topo+26 if tipo!='lava' else H,seed); [p(x,y,{'Z':'W','w':'Z','W':'P'}.get(g[y][x],g[y][x])) for y in range(topo,H) for x in range(x0,x1)]                       # parede do fundo do buraco
    ret(x0,topo,x1,topo+1,'x'); ret(x0,topo+1,x1,topo+2,'w')
    for y in range(topo+10,H if tipo!='lava' else 0):
        d=(y-topo-10)/16
        for x in range(x0,x1):
            if d>.45+.16*math.sin(x/9)+.1*math.sin(x/4): p(x,y,'D' if tipo=='fosso' or y<topo+30 else 'K')
    for x,s in((x0,1),(x1,-1)):                           # laterais da quina, com lascas
        for y in range(topo,H):
            n=2+R.choice((0,0,1,2)) if y<LAB+17 else 2
            for k in range(n): p(x+s*k if s>0 else x-1-k,y,'x' if k==0 and y<LAB+15 else 'Z' if k<n-1 else 'D')
    if tipo=='espinho':
        R=random.Random(seed+1); fileiras=((LAB+1,'P'),(LAB+12,None))
        for yb,esc in fileiras:
            x=x0+4+(5 if esc else 0)
            while x+11<x1-3:
                o=ESPINHO if not esc else ESPINHO.translate(str.maketrans('EnNmM','NmmMP'))
                pousa(o,x,yb+R.choice((0,0,1))); 
                if not esc:                               # ponta vermelha: machuca
                    for j in range(yb-ALT(o)-1,yb-ALT(o)+9):
                        for i in range(x,x+11):
                            if 0<=j<H and g[j][i] in 'EnNm': g[j][i]={'E':'s','n':'e','N':'e','m':'r'}[g[j][i]]
                if not esc and R.random()<.22: q=yb-10; p(x+5,q,'S'); p(x+5,q+1,'r'); p(x+6,q+2,'r'); p(x+5,q+3,'R')
                x+=11
            if not esc: ret(x0+3,yb+1,x1-3,H,'D')
def bloco(x,y,w,hh,seed):
    solido(x,y,x+w,y+hh,seed); sala_m[y:y+hh,x:x+w]=False
    if w>140 and hh>90:                                   # contrafortes: panos de pedra recuados, um tom abaixo
        n=max(1,round(w/112)); u=w/n
        for k in range(n):
            a,b=round(x+u*k)+(16 if k==0 else 9),round(x+u*(k+1))-(16 if k==n-1 else 9); c=(a+b)/2
            for i in range(a,b):
                q=y+20+round(16*(1-math.sqrt(max(0,1-((i+.5-c)/((b-a)/2))**2))))
                for j in range(q,y+hh-16):
                    o=g[j][i]; p(i,j,{'Z':'W','w':'Z','W':'P'}.get(o,o))
                p(i,q-1,'x' if i>c else 'w'); p(i,q,'D'); p(i,q+1,'P'); p(i,q+2,'P'); p(i,y+hh-16,'x'); p(i,y+hh-15,'w')
            for j in range(y+34,y+hh-16): p(a,j,'D'); p(a+1,j,'P'); p(b-1,j,'w'); p(b,j,'P')
    for j in range(y,y+hh): p(x,j,'x' if (j//9)%4 else 'X'); p(x+1,j,'X'); p(x+w-1,j,'x' if (j//9)%4 else 'X'); p(x+w-2,j,'X'); p(x-1,j,'D'); p(x+w,j,'D')
    ret(x,y+hh-5,x+w,y+hh,'D'); ret(x+1,y+hh-4,x+w-1,y+hh-1,'w'); ret(x+1,y+hh-4,x+w-1,y+hh-3,'x')
    for i in range(x+9,x+w-6,31): p(i,y+hh-3,'P'); p(i,y+hh-2,'P')
def plataforma(x,y,w):
    """tabuas grossas presas em duas maos-francesas de ferro"""
    R=random.Random(x); piso_m[y:y+10,x:x+w]=True
    ret(x,y,x+w,y+10,'D'); tabua(R,x+1,y+1,x+w-1,y+4,('6','7','8'),1); ret(x+1,y+1,x+w-1,y+2,'8'); tabua(R,x+1,y+5,x+w-1,y+9,('K','5','6'),2)
    for q in(x+w//3,x+2*w//3): ret(q,y+1,q+1,y+4,'D')
    for q in(x+3,x+w-10):
        ret(q,y+4,q+7,y+9,'D'); ret(q+1,y+5,q+6,y+8,'m'); ret(q+1,y+5,q+6,y+6,'n'); p(q+3,y+7,'P')
        ret(q+2,y+10,q+5,y+22,'D'); ret(q+3,y+10,q+4,y+21,'N')
def estandarte(x,y,n=48,cor='rS'):
    for j in range(n):
        if j<2:
            for i in range(-3,29): p(x+i,y+j,'8' if j==0 else 'D')
            continue
        for i in range(26):
            q=(j-(n-9))*1.35
            if j>n-9 and abs(i-12.5)<q: continue
            c=cor[0] if i<9 else cor[1]
            if i in(0,25) or (j>n-10 and abs(i-12.5)<q+1.4): c='D'
            elif i in(2,23): c='o' if i<13 else 'Y'
            p(x+i,y+j,c)
    poe('''
Y...Y...Y
YY.YYY.YY
YYYYYYYYY
oYYYYYYYo
.........
ooYYYYYoo''',x+9,y+16)
def janela(cx,yj): exec(JANELA,globals(),dict(cx=cx,yj=yj)) if 0 else exec(JANELA,dict(globals(),cx=cx,yj=yj))
def movel(txt,x,linhas,cima,prof=11):
    y=FUNDO+prof-ALT(txt)+1; poe(txt,x,y); w=LARG(txt)
    for b,o in linhas: fila(x+11,x+w-11,y+b,o)
    for dx,o in cima: pousa(o,x+dx,y+6)
def prateleira(x,y,w,itens):
    for q in(x+7,x+w-11): caixa(random.Random(q),q,y+10,q+4,y+18,FRENTE)
    tampo(x,y,w,7); caixa(random.Random(x+8),x,y+7,x+w,y+11,FRENTE,1)
    for dx,o in itens: pousa(o,x+dx,y+3)
def varal(x0,x1,y,n):
    for x in range(x0,x1): p(x,y+round(5*math.sin((x-x0)/(x1-x0)*math.pi)),'4' if x%5 else '3')
    cs=('GgH','rSs','GgH','36Y')
    for k in range(n):
        x=x0+6+k*(x1-x0-18)//max(1,n-1); ervas(x,y+1+round(5*math.sin((x+4-x0)/(x1-x0)*math.pi)),*cs[k%4])
def teia(x,y,esp=False):
    poe(TEIA,x,y,esp)
def dias(x,y,n):
    for k in range(n):
        for i in range(4):
            for j in range(8): p(x+k*14+i*3+(j>5),y+j+i%2,'x')
        for i in range(12): p(x+k*14-1+i,y+7-i//2,'x')
def musgo(x,y): poe('..H..g.\n.gHgHgH\ngGgHgGg',x,y-2)
# ------------------------------------------------------------ luz
def suave(a,b,v): u=np.clip((v-a)/(b-a),0,1); return u*u*(3-2*u)
quant=lambda v,n:np.round(v*n)/n
def ilumina(fogos,janelas,sombras,frias,lavas=()):
    """mesma receita da tela 1. fogos: x,y,alcance,forca,(x0,y0,x1,y1) ate onde a chama enxerga"""
    base=[l[:] for l in g]; ch=np.array([list(l) for l in base]); L=np.array([[RGB[c] for c in l] for l in base],float)/255
    YY,XX=np.mgrid[0:H,0:W].astype(float); sala=sala_m
    obj=~np.isin(ch,list('PWZwXxuUiv'))&sala
    sx=np.zeros((H,W))
    for a,b,r in sombras: sx=np.maximum(sx,np.clip(1.25-np.hypot((XX-a)/r,(YY-b)/4.5),0,1)*chao_m)
    fogo=np.zeros((H,W))
    for fx,fy,r,f,(x0,y0,x1,y1) in fogos:
        ax0,ax1=max(0,int(fx-r*2.7)),min(W,int(fx+r*2.7)); zona=np.zeros((H,W),bool); zona[y0:y1,max(x0,ax0):min(x1,ax1)]=True; zona&=sala
        ini=np.where(chao_m[:,min(W-1,max(0,fx))])[0]; ini=ini[ini>fy]; fu=ini[0] if len(ini) else FUNDO
        prof=np.where(chao_m,(fu-fy)*.55+(YY-fu)*.75,YY-fy); d=np.hypot((XX-fx)*np.where(chao_m,.8,1),prof)
        q=f/(1+(d/(r*.52))**2)*(1-suave(r*1.5,r*2.6,d))
        dx,dy=fx-XX,fy-YY; dd=np.hypot(dx,dy)+1e-6; s_=np.zeros((H,W)); o=obj.astype(float); o[dd<12]=0; alc=7 if r>50 else 4
        for k in range(1,alc+1):
            s_=np.maximum(s_,o[np.clip((YY+dy/dd*k).round().astype(int),0,H-1),np.clip((XX+dx/dd*k).round().astype(int),0,W-1)]*(1-(k-1)/alc*.6))
        fogo+=q*(1-.62*s_*~obj*~chao_m)*zona
    for x0,x1 in lavas:                                  # a lava acende a sala por baixo
        q=suave(x0-70,x0+30,XX)*(1-suave(x1-30,x1+70,XX)); poco=(YY>FUNDO+14)&(XX>=x0)&(XX<x1)
        fogo+=np.where(poco,1.5*np.exp(-np.maximum(0,248-YY)/11),np.where(chao_m,.34,.40*np.exp(-(FUNDO+16-YY)/60)))*q*(sala|poco)
    lua=np.zeros((H,W)); jan=np.zeros((H,W)); 
    for cx,yj in janelas:
        y0=yj+38; a=cx-16+(YY-y0)*.27; b=cx+16+(YY-y0)*.46
        fx_=suave(a-4,a+4,XX)*(1-suave(b-5,b+5,XX))*suave(y0-4,y0+8,YY)*sala
        u=(XX-a)/np.maximum(b-a,1); gr=1-.55*sum(np.exp(-((u-v)/.022)**2) for v in(.27,.53,.79))*suave(FUNDO-30,FUNDO+8,YY)-.45*np.exp(-((YY-212)/1.1)**2)
        l=fx_*np.clip(gr,0,1)*np.where(chao_m,.80,.40); lua+=np.where(obj&~chao_m,l*1.4,l)
        jan+=np.exp(-(np.hypot((XX-cx)/34,(YY-yj-18)/30))**2)*sala*.35
    lua=np.minimum(lua,.72); espalha=blur(lua,16)*.75
    selo=np.isin(ch,list('Ui')); roxo=(blur(selo.astype(float),7)*2.2+blur(selo.astype(float),2)*.5)*sala   # a runa acesa ilumina em volta
    amb=np.ones((H,W))
    for x0,x1 in frias:
        k=(XX>=x0)&(XX<x1)&sala; v=np.clip(np.hypot((XX-(x0+x1)/2)/max(125,(x1-x0)*.55),(YY-135)/125),0,1.3); amb=np.where(k,1-.42*v**2,amb)
    AMB=np.array(AMBIENTE); FOG=np.array([1.55,.92,.42]); LUA=np.array([.93,1.0,1.14]); ROX=np.array([.77,.54,.89])
    fogo=quant(fogo,14); lua=quant(lua,10); amb=quant(amb*(1-.55*sx),14); roxo=quant(np.clip(roxo,0,1),12)
    lm=(L*[.3,.55,.15]).sum(-1,keepdims=True)
    frio=amb[...,None]*AMB+(lua+quant(jan+espalha,12))[...,None]*LUA*.95+roxo[...,None]*ROX*1.1
    quente=fogo[...,None]*np.where((~obj)[...,None],lm*np.array([2.25,1.12,.40]),L*FOG*1.05)
    out=L*frio+quente+fogo[...,None]*np.array([.12,.050,.006])+lua[...,None]*np.array([.020,.030,.055])+roxo[...,None]*np.array([.05,.02,.08])
    ex=~sala
    for x0,x1 in lavas: ex&=~((XX>=x0)&(XX<x1)&(YY>FUNDO+14))
    out[ex]=(L*np.array([.74,.76,.90]))[ex]
    esp=np.isin(ch,list('EnNmMSrR'))&buraco_m; out[esp]=L[esp]*.95
    out[selo]=L[selo]; u_=ch=='u'; out[u_]=L[u_]*1.1
    for fx,fy,r,f,_ in fogos:
        k=np.isin(ch,list('eoYf'))&(np.abs(XX-fx)<=8)&(np.abs(YY-fy)<=16); out[k]=L[k]
    for cx,yj in janelas:
        k=(np.abs(XX-cx)<14)&(YY>yj+4)&(YY<yj+36)&np.isin(ch,list('MmtcN')); out[k]=L[k]*np.array([1.0,1.05,1.15])
    bri=np.zeros((H,W))
    for fx,fy,r,f,_ in fogos: bri+=np.exp(-(np.hypot(XX-fx,YY-fy)/(r*.17))**2)*f*.30
    out+=quant(bri,16)[...,None]*np.array([1,.55,.18])*.55
    R=random.Random(9)
    for cx,yj in janelas:
        for _ in range(14):
            y=R.randint(yj+48,yj+146); a=int(cx-16+(y-yj-38)*.27)+3; b=int(cx+16+(y-yj-38)*.46)-3; x=R.randint(a,b)
            if x<W and sala[y,x]: out[y,x]+=np.array([.16,.20,.28])
    out[tapete_m]=np.minimum(out*.72,L*.95)[tapete_m]                     # tapete quieto: vermelho forte e do perigo
    out[piso_m]=np.maximum(out,L*np.array([1.02,.98,.98]))[piso_m]       # onde se pisa fica sempre claro
    out=np.where(out>.80,.80+.20*(1-np.exp(-(out-.80)/.20)),out)
    return Image.fromarray((np.clip(out,0,1)*255).astype('uint8'))
# ------------------------------------------------------------ montagem
DADOS={}
for l in open(os.path.join(RAIZ,'scripts/blocks/block_data.gd')):
    if l.strip().startswith('{"cod":'): d=json.loads(l.strip().rstrip(',')); DADOS[d['cod']]=d
def comeca(cod):
    global W,g,tapete_m,piso_m,sala_m,chao_m,buraco_m,D_,RODAPE,AMBIENTE,CLIMA
    RODAPE='pedra'; AMBIENTE=(.56,.58,.76); CLIMA=None
    D_=DADOS[cod]; W=D_['width']; g=[['P']*W for _ in range(H)]
    tapete_m=np.zeros((H,W),bool); piso_m=np.zeros((H,W),bool); sala_m=np.zeros((H,W),bool); chao_m=np.zeros((H,W),bool); buraco_m=np.zeros((H,W),bool)
def moldura():
    ret(0,0,W,TETO,'P'); solido(0,TETO-13,W,TETO,41); solido(0,LAB+4,W,LAB+17,12); ret(0,LAB+17,W,H,'P')
    for x in range(W): p(x,LAB,'x'); p(x,LAB+1,'w' if x%37 else 'Z'); p(x,LAB+2,'w'); p(x,LAB+3,'P')
def margem():
    """parede de tijolo dos lados de fora; o jogo repete, por isso fecha de 48 em 48"""
    global W,g
    W=48; g=[['P']*W for _ in range(H)]; R=random.Random(4)
    for k,y in enumerate(range(11,255,14)):
        for q in(0,24):
            q+=(k%2)*12; esc=R.random()
            for i in range(24):
                for j in range(14):
                    if y+j>=255: continue
                    jn=j==13 or i==23 or (j in(0,12) and i in(0,22)); c='P' if jn else 'w' if j==0 and i>4 or (i==21 and j<4 and esc>.4) else 'W' if j>=11 and i<12-(14-j)*2 else 'Z'
                    p((q+i)%48,y+j,c)
    a=np.array([[RGB[c] for c in l] for l in g],float)*np.array([.74,.76,.90]); Image.fromarray(a.astype('uint8')).save(f'{SAI}/margem.png',optimize=True)
def termina(cod,fogos,janelas,sombras,frias,lavas=()):
    im=sem_luz()
    for i,q in enumerate(D_['pisca']):                    # a runa que pisca: dois recortes sem luz, como a sala
        rs=(q[0],24,q[0]+q[2],LAB); im.crop(rs).save(f'{SAI}/{cod}-pisca-{i}-apagada.png',optimize=True); guarda=[l[:] for l in g]
        runa(*q,True,150+i,LAB); sem_luz().crop(rs).save(f'{SAI}/{cod}-pisca-{i}-acesa.png',optimize=True); g[:]=guarda
    im.save(f'{SAI}/{cod}.png',optimize=True); luz=mapa_de_luz(fogos,janelas,sombras,frias,lavas); luz.save(f'{SAI}/{cod}-luz.png',optimize=True); grava_fogos(cod); print(cod,len(FOGOS),'fogos')
    if not os.environ.get('PREVIA'): print(cod,im.size); return
    v=junta(im,luz).convert('RGBA')
    def poe_im(q,x,y): v.alpha_composite(q,(round(x),round(y)))
    m=Image.open('fonte/mago-parado.png').convert('RGBA'); x,y=D_['spawn']; poe_im(m,x-18,y-48)
    for k,ex,ey,_ in D_['enemies']:
        n={'skeleton':'caveira','bat':'morcego','goblin':'goblin','cultist':'cultista','eye':'olho-polvo'}.get(k)
        if not n: continue
        q=Image.open(f'{RAIZ}/arte/inimigos/{n}/{n}.png').convert('RGBA'); q=q.crop(q.getbbox()).transpose(0); poe_im(q,ex-q.width//2,ey-q.height+(1 if k=='skeleton' else 4))
    v.convert('RGB').save(f"{os.environ['PREVIA']}/{cod}.png"); print(cod,im.size)
exec(open(os.path.join(AQUI,'luz_macia.py')).read())
exec(open(os.path.join(AQUI,'salas.py')).read())
exec(open(os.path.join(AQUI,'lugares.py')).read())
exec(open(os.path.join(AQUI,'cenas.py')).read())
exec(open(os.path.join(AQUI,'traco.py')).read())
exec(open(os.path.join(AQUI,'piloto.py')).read())
exec(open(os.path.join(AQUI,'velho.py')).read())
exec(open(os.path.join(AQUI,'modelo.py')).read())
exec(open(os.path.join(AQUI,'kit.py')).read())
exec(open(os.path.join(AQUI,'unidade.py')).read())
pedido=sys.argv[1:] or list(SALAS)
if not sys.argv[1:]: margem()
if not sys.argv[1:] or 'grade' in pedido: grade_saida(); pedido=[c for c in pedido if c!='grade']
for c in pedido: SALAS[c]()
