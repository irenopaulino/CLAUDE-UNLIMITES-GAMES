# Castelo velho: parede, piso, arco, viga e tralha gastos, cada um de um jeito. Nada aqui e carimbo:
# toda peca recebe uma semente e sai com outra forma. Cores apagadas da paleta-mestra.
C.update({'0':'46263c','9':'93502f','!':'b06c52','@':'7a1827','#':'3d1115'}); RGB={k:h(v) for k,v in C.items()}
ESC={'c':'C','C':'4','4':'3','3':'2','2':'1','1':'k','y':'F','F':'7','d':'4','7':'L','L':'!','!':'l','6':'2','5':'0','l':'I','I':'0','J':'@','S':'r','r':'R','@':'#','j':'J','s':'J','n':'N','N':'m','m':'M','b':'B','B':'M','g':'G','G':'V','H':'g','h':'H','x':'w','w':'Z','Z':'W','W':'P','t':'x','T':'w','Y':'o','8':'7','o':'9','9':'5','z':'A','a':'A','A':'M'}
def suja(S,seed,lim=.7,bx=6,by=3,passo=1):
    """encardido em manchas de borda quebrada: a cor cai um tom"""
    n=mancha(seed,bx,by)
    for x,y in S:
        if 0<=x<W and 0<=y<H and n[y,x]>lim:
            for _ in range(passo): p(x,y,ESC.get(g[y][x],g[y][x]))
def mancha(seed,bx=7,by=3):
    """mancha de borda roida: ruido macio mais lascas de 3x1"""
    r=np.random.default_rng(seed); a=blur(r.standard_normal((H,W)),(by*.9,bx*.9)); a/=a.std(); b=np.kron(r.standard_normal((H,W//3+1)),np.ones((1,3)))[:,:W]; b=blur(b,(.6,.8)); b/=b.std(); return (a+.28*b)/1.04
def musgo_(S,seed,lim=1.0):
    """musgo que nasce na borda de cima"""
    n=mancha(seed,4,3)
    for x,y in S:
        if 0<=x<W and 0<y<H and n[y,x]>lim and any((x,y-k) not in S for k in(1,2,3)): p(x,y,'g' if (x,y-1) in S else 'H')
# tema: reboco (escuro, meio, claro), pedras (corpo, luz, sombra), junta
TEMAS={'marrom':dict(reb='01l'[:0]+'k15',pedras=('5I0','1210'[:3],'0I#'),junta='D'),
       'verde':dict(reb='PWV',pedras=('WZP','MmP','ZwW'),junta='P'),
       'roxo':dict(reb='P0M',pedras=('M5P','0I#','WZP'),junta='D'),
       'posto':dict(reb='#05',pedras=('525'[:2]+'0','120'[:2]+'k','5l0'),junta='D')}
TEMAS['marrom']['reb']='k15'; TEMAS['posto']['reb']='k01'
from scipy.ndimage import label as rotulos
for k_,v_ in {'marrom':('5','0'),'verde':('M','Z'),'roxo':('M','I'),'posto':('5','0')}.items(): TEMAS[k_]['tijolo']=v_   # atras da massa: corpo e fio de luz
def pedra_solta(x,y,w,hh,t,seed,junta='D'):
    """uma pedra: quatro cantos tortos, luz quebrada em cima, sombra embaixo"""
    R=random.Random(seed); j=lambda:R.choice((0,0,1,1,2)); S=poli((x+j(),y+j()),(x+w-j(),y+j()),(x+w-j(),y+hh//2),(x+w-1-j(),y+hh-j()),(x+j(),y+hh-j()),(x,y+hh//2)); f,l,s=t; linha_fora(S,junta)
    for q in S: p(*q,f)
    for a,b in S:
        if (a,b-1) not in S and (a*5//7+seed)%7: p(a,b,l)
        if (a,b+2) not in S and (a//3+seed)%5: p(a,b,s)
    if R.random()<.4: pincel(S,s,1,seed,(3,8))
    if R.random()<.25: pincel(S,l,1,seed+3,(3,6))
    return S
def massa_velha(x0,x1,y0,y1,a,b,t,seed):
    """massa velha: lisa, com marca de desempenadeira e trinca; onde caiu tem beirada grossa e tijolo miudo atras"""
    e,m,c=t['reb']; ti,tl=t['tijolo']; R=random.Random(seed+900)
    caiu=np.zeros((H,W),bool); caiu[y0:y1,x0:x1]=((a<-.75)|(b>1.7))[y0:y1,x0:x1]
    nomes,n=rotulos(caiu); tam=np.bincount(nomes.ravel(),minlength=n+1); caiu&=tam[nomes]>=14      # farelo solto parecia sujeira
    dentro=lambda x,y: x0<=x<x1 and y0<=y<y1 and caiu[y,x]
    for y in range(y0,y1):
        for x in range(x0,x1):
            if not caiu[y,x]: p(x,y,m); continue
            f=(y-y0)//5; i=(y-y0)%5; j=(x+(f%2)*6+f//2*3)%12                                      # fiada de tijolo, desencontrada
            p(x,y,e if i==4 or j==11 else tl if i==0 and 1<j<8 and (f*7+(x//12)*5+seed)%3 else ti)
    S={(x,y) for y in range(y0,y1) for x in range(x0,x1) if not caiu[y,x]}
    pincel(S,c,(x1-x0)*(y1-y0)//420,seed+901,(6,16))                                             # desempenadeira
    for y in range(y0,y1):
        for x in range(x0,x1):
            if caiu[y,x]:
                if not dentro(x,y-1) or not dentro(x-1,y): p(x,y,'D')                            # a beirada faz sombra no buraco
            elif dentro(x,y-1) or dentro(x-1,y): p(x,y,c)                                        # e pega luz embaixo e a direita
    for _ in range(max(1,(x1-x0)//50)):                                                          # trinca que desce torta e abre um galho
        x,y=R.randint(x0+6,max(x0+6,x1-7)),R.randint(y0+4,max(y0+4,y1-40)); d=R.choice((-1,1)); pontas=[(x,y,d,R.randint(16,34))]
        while pontas:
            x,y,d,l=pontas.pop()
            for i in range(l):
                if (x,y) in S: p(x,y,e)
                if l>14 and i==l//2: pontas.append((x,y,-d,R.randint(6,11)))
                y+=R.random()<.75; x+=d if R.random()<.5 else 0
def parede_velha(x0,x1,tema,seed,y0=24,y1=152,quanto=.35):
    """reboco manchado que caiu em pedacos; atras aparece pedra, cada uma de um tamanho"""
    t=TEMAS[tema]; e,m,c=t['reb']; a=mancha(seed,8,4); b=mancha(seed+1,5,3); n=mancha(seed+2,24,14); R=random.Random(seed)
    massa_velha(x0,x1,y0,y1,a,b,t,seed)
    y=y0+1; k=0
    while y<y1:
        hh=R.randint(9,15); x=x0-R.randint(0,14)
        while x<x1:
            w=R.randint(12,29); k+=1; cx,cy=min(W-1,max(0,x+w//2)),min(H-1,max(0,y+hh//2))
            if n[cy,cx]>quanto and x>=x0 and x+w<=x1 and y+hh<=y1: pedra_solta(x,y+R.choice((-1,0,0,1)),w-1,hh-1,R.choice(t['pedras']),seed*7+k,t['junta'])
            x+=w
        y+=hh
    for _ in range((x1-x0)//45):                           # escorrido de umidade
        x=R.randint(x0+3,x1-8); y=R.randint(y0,y0+40); l=R.randint(3,6)
        for i in range(l):
            for j in range(R.randint(14,44)): q=g[min(y1-1,y+j)][x+i]; p(x+i,min(y1-1,y+j),ESC.get(q,q) if q!=t['junta'] else q)
def lambri(x0,x1,cor,cl,es,seed,y0=150,y1=186):
    """tabuas em pe no rodape: tortas, uma falta, outra caiu"""
    R=random.Random(seed); ret(x0,y0,x1,y1,'D'); x=x0+1; k=0
    while x<x1-3:
        w=min(R.randint(8,15),x1-1-x); k+=1; u=R.random(); tl=R.choice((-1,0,0,1)); alto=y0+4+R.choice((0,0,1,2,5)); x+=1
        if u>.10:
            S=poli((x+tl,alto),(x+w-2+tl,alto+R.choice((-1,0,2))),(x+w-2,y1-2),(x,y1-2)); c,l,s=(cor,cl,es) if u<.72 else (es,cor,'D') if u<.9 else (cl,cor,es)
            for q in S: p(*q,c)
            pincel(S,s,2,seed+k,(5,18),True); pincel(S,l,1,seed+k+50,(4,10),True)
        x+=w-1
    y=y0
    while x0<x1: e=min(x1,x0+R.randint(44,90)); d=R.choice((-1,0,1)); bloco_(poli((x0,y+d),(e-1,y-d),(e-1,y-d+3),(x0,y+d+3)),cor,cl,es,seed+e); x0=e
def piso_velho(x0,x1,tons,seed):
    """lajes de tamanhos diferentes, manchadas; a da frente mais clara, que e onde se pisa"""
    R=random.Random(seed); ys=(186,197,211,225,238); a=mancha(seed,9,3); b=mancha(seed+4,14,5)
    for k,(u,v) in enumerate(zip(ys,ys[1:])):
        x=x0-R.randint(0,20)
        while x<x1:
            w=R.randint(22,62); S={q for q in Q(x+1,u+1,x+w,v) if x0<=q[0]<x1}
            for i in range(max(x0,x),min(x1,x+w)): p(i,u,'P')
            for j in range(u,v):
                if x0<=x<x1: p(x,j,'P')
            t=R.choice(tons)
            for i,j in S: p(i,j,t[0] if a[j,i]<1 else t[2])
            for i,j in S:
                if j==u+1 and (i*3//7+k)%6 and i>x+3: p(i,j,t[1])
                elif b[j,i]>1.5 and t[0]=='Z': p(i,j,'M')
            if R.random()<.35: pincel(S,t[2],1,seed+x,(5,14))
            if R.random()<.2: q=(x+R.randint(3,w-3),u+1); [p(q[0]+i,q[1]+j,'P') for i,j in((0,0),(1,0),(1,1),(2,1),(2,2),(3,3)) if x0<q[0]+i<x1]
            x+=w
def arco_velho(a,b,fl,t,seed,falta=()):
    """arco de pedra, aduela por aduela, algumas caidas"""
    R=random.Random(seed); c=(a+b)/2; hw=(b-a)/2; f=lambda x:24+fl*(1-math.sqrt(max(0,1-min(1,abs(x-c)/hw)**2.3)))
    for x in range(a,b):
        for y in range(24,min(150,int(f(x+.5)))): p(x,y,t[2] if (y-24)%17 or (x//5)%7==0 else 'P')
    x=a; k=0
    while x<b:
        w=R.randint(11,20) if abs(x-c)<hw*.75 else R.randint(6,9); e=min(b,x+w); k+=1; esp=R.randint(9,13); g_=lambda q:(round(c+(q-c)*.95),round(f(q)+esp))
        if k not in falta: S=poli((x+1,round(f(x+1))),(e-1,round(f(e-1))),g_(e-1),g_(x+1)); bloco_(S,t[0] if R.random()<.75 else t[2],t[1],t[2],seed+k,(1,2))
        x=e
def pilar_velho(x,seed,ts,extra=''):
    """pilar de blocos desencontrados"""
    R=random.Random(seed); y=24; ret(x-1,24,x+15,190,'D'); k=0
    while y<188:
        hh=R.randint(10,21); hh=min(hh,190-y); d=R.choice((-1,0,0,1)); S=pedra_solta(x+d,y,14,hh-1,R.choice(ts),seed*3+k); k+=1; y+=hh
        if R.random()<.3: musgo_(S,seed+k)
    for yy,l,hh in((60+seed%9,3,6),(181,4,9)): bloco_(lasca(Q(x-l,yy,x+14+l,yy+hh),seed,3),ts[0][0],ts[0][1],ts[0][2],seed)
    if 'corda' in extra:
        for k in range(4): corda_(x-2,104+k*3,x+16,107+k*3)
def viga_velha(x0,x1,y,barriga,seed,esp=9,cor='2',cl='3',es='1'):
    """viga que cedeu no meio"""
    n=5; pt=[(round(x0+(x1-x0)*k/n),round(y+barriga*math.sin(k/n*math.pi))) for k in range(n+1)]; S=set()
    for (a,b),(c,d) in zip(pt,pt[1:]): S|=T(a,b,c,d,esp)
    S=lasca(S,seed,6); bloco_(S,cor,cl,es,seed,(2,3),1); suja(S,seed,1.1); return S
# ------------------------------------------------------------ tralha: cada semente, uma peca
APAGADAS=(('g','H','G'),('m','N','M'),('J','l','@'),('!','L','9'),('3','4','2'),('I','l','0'),('G','g','V'),('B','b','M'),('4','C','3'))
def garrafa_(x,b,seed,cor=None):
    R=random.Random(seed); f,l,s=cor or R.choice(APAGADAS); w=R.randint(3,6); hh=R.randint(8,15); gl=R.randint(3,6); d=R.choice((-1,0,0,0,1)); f_=R.choice(('reta','bojo','cone')); S=set()
    for j in range(hh):
        u=j/(hh-1); r_={'reta':w if j>1 else w-2,'bojo':round(w*math.sin((.16+.76*u)*math.pi)**.55),'cone':round(1+w*u**.7)}[f_]; S|={(x+i,b-hh+1+j) for i in range(-r_,r_+1)}
    G_={(x+i+round(d*k/2),b-hh-k) for k in range(gl) for i in(-1,0,1)}; T_=S|G_; linha_fora(T_)
    for i,j in T_: p(i,j,s if i<x-w*.35 else f)
    for k in range(2,hh-1): p(x+max(1,w-2 if f_=='reta' else w//2),b-hh+k+1,l if k%5 else f)
    k_=x+round(d*gl/2); [p(k_+i,b-hh-gl-q,'3' if q else '2') for i in(-1,0,1) for q in(0,1)]; [p(k_+i,b-hh-gl-2,'D') for i in(-1,0,1)]; p(k_-2,b-hh-gl,'D'); p(k_+2,b-hh-gl,'D'); p(k_-2,b-hh-gl-1,'D'); p(k_+2,b-hh-gl-1,'D')
    if R.random()<.55 and hh>9:
        for i in range(-w+1,w-1+R.choice((0,1))):
            for j in range(hh//2,hh-3): (x+i,b-hh+1+j) in S and p(x+i,b-hh+1+j,'C' if j<hh-4 else '4')
        for i in range(-w+2,w-2): p(x+i,b-hh+1+hh//2+1,'I') if i%3 else None
    return w
def pote_(x,b,seed,cor=None):
    R=random.Random(seed); f,l,s=cor or R.choice(APAGADAS); w=R.randint(5,8); hh=R.randint(9,14); S={(x+i,b-hh+1+j) for j in range(hh) for i in range(-round(w*(.72+.28*math.sin((j+1)/hh*math.pi))),round(w*(.72+.28*math.sin((j+1)/hh*math.pi)))+1)}; linha_fora(S)
    for i,j in S: p(i,j,s if i<x-w*.4 or j==b else l if x+w*.35<i<x+w*.7 and j<b-hh*.45 else f)
    t=R.randrange(4); y=b-hh
    if t==0: U=poli((x-w,y),(x+w,y-1),(x+w-2,y-5),(x,y-6),(x-w+2,y-4)); bloco_(U,'C','c','4',seed)
    elif t==1: bloco_(Q(x-w+2,y-3,x+w-1,y),'2','3','1',seed)
    elif t==2: bloco_(Q(x-w+1,y-1,x+w,y+1)|Q(x-1,y-4,x+2,y-1),'m','N','M',seed)
    else: ret(x-w+2,y-1,x+w-1,y+1,'D')
    if R.random()<.5: [p(x+i,b-hh//2+j,'C' if j else '4') for i in range(-3,3) for j in range(-1,3)]; p(x-1,b-hh//2+1,'I'); p(x,b-hh//2,'I')
    return w
def livro_(x,b,seed,deitado=False):
    """devolve a largura; em pe, cada um tem altura, grossura e inclinacao"""
    R=random.Random(seed); f,l,s=R.choice(APAGADAS)
    if deitado:
        w=R.randint(13,21); hh=R.randint(3,5); S=Q(x,b-hh+1,x+w,b+1); bloco_(S,f,l,s,seed); 
        if R.random()<.6: ret(x+2,b-hh+2,x+w-1,b,'4'); ret(x+2,b-hh+2,x+w-1,b-hh+3,'C')
        return hh+1
    w=R.randint(3,6); hh=R.randint(11,18); d=R.choice((0,0,0,1,3,-2)); S=poli((x+d,b-hh),(x+d+w-1,b-hh+R.choice((0,0,1))),(x+w-1,b),(x,b)); bloco_(S,f,l,s,seed,pe=True)
    for q in(3,hh-4): [p(x+i+round(d*(1-q/hh)),b-hh+q,'7' if R.random()<.7 else f) for i in range(w)]
    return w+max(0,d)+1
CAVEIRAS=(CAVEIRA_P,'''
.....DDDDDDD....
...DDCccccCbDD..
..DCccccccccCbD.
.DCcccccccccCCbD
.DccccccccccCCbD
DCccccccccccCbbD
DccDDDcccccCCbBD
DcDDDDDccccCbbBD
DcDDDDDcccCbbBD.
.DcDDDcccDCbBD..
.DDcccccCDDDD...
.DDCccCCbD......
..DCDcDbD.......
...DDDDD........''','''
....DDDDDDD.....
..DDCCcDccCDD...
.DCCccDcccccCD..
.DCcccDDccccCbD.
DbCccccDccccCbD.
DbCccccccccccbD.
DbDDDDccDDDDCbD.
DBDDDDDcDDDDCBD.
DBDDDDDCDDDDCBD.
.DbDDDCDCDDCbD..
.DBbCCDDDCCbD...
..DDDDDDDDDD....''','''
...DDDDDDDD.....
.DDCcccccCbDD...
DCcccccccccCbD..
DccccccccccCbbD.
DcDDDccDDDcCbbD.
DcDoDccDoDcCbBD.
DCDDDccDDDCCbBD.
.DCccDDccCCbBD..
.DDcCCCCCbDDD...
.DCcDcDcDbD.....
..DDCcCcbD......
....DDDDD.......''')
def caveira_(x,b,k,esp=False): poe(CAVEIRAS[k%4],x,b-ALT(CAVEIRAS[k%4])+1,esp)
def fileira(x0,x1,b,seed,mix='glpv'):
    r2=random.Random(seed+5); x=x0+3
    while x<x1-8:                                          # a fila de tras, so vulto
        w=r2.randint(6,13); hh=r2.randint(13,22); ret(x,b-hh,x+w,b,'D'); ret(x+1,b-hh+1,x+w-1,b,r2.choice('0M1#')); ret(x+w//2-1,b-hh-4,x+w//2+2,b-hh+1,'D'); x+=w+r2.randint(0,5)
    """prateleira cheia: sorteia por peso, encosta um no outro, deixa um vao de vez em quando"""
    R=random.Random(seed); x=x0+2; k=0; ant=''
    while x<x1-12:
        k+=1; s=seed*31+k; t=R.choice([q for q in mix if q!=ant or q=='l']); ant=t
        if t=='g': w=garrafa_(x+6,b,s); x+=w*2+R.randint(0,1)+1
        elif t=='p': w=pote_(x+8,b,s); x+=w*2+R.randint(0,2)+1
        elif t=='l':
            if R.random()<.35:
                y=b
                for q in range(R.randint(2,4)): y-=livro_(x+R.randint(0,3),y,s+q*9,True)
                if R.random()<.5: garrafa_(x+10,y,s+5)
                x+=24
            else:
                for q in range(R.randint(2,5)):
                    if x<x1-6: x+=livro_(x,b,s+q*7)
                x+=1
        elif t=='v': caveira_(x,b,R.randrange(4),R.random()<.5); x+=17
def saco_(x,b,w,hh,seed,cor='342'):
    """saco cheio, caido para um lado, boca amarrada"""
    R=random.Random(seed); f,l,s=cor; d=R.choice((-3,-2,2,3)); S=poli((x+3,b),(x,b-hh//3),(x+3,b-hh*3//4),(x+w//2-3+d,b-hh),(x+w//2+4+d,b-hh),(x+w-2,b-hh*2//3),(x+w,b-hh//4),(x+w-3,b)); bloco_(S,f,l,s,seed,(2,2),1)
    c=x+w//2+d; bloco_(poli((c-5,b-hh-5),(c,b-hh-3),(c+6,b-hh-6),(c+3,b-hh),(c-3,b-hh)),f,l,s,seed+1); ret(c-3,b-hh-1,c+4,b-hh+1,'J')
    for k in(-1,1): pincel({q for q in S if abs(q[0]-(x+w/2+k*w/4))<3},s,1,seed+k,(hh//3,hh//2),True)
    suja(S,seed,.8)
def pano_(ps,cor,seed,dobras=(),franja=False):
    """pano: silhueta simples e uma cunha de sombra por dobra"""
    f,l,s=cor; S=lasca(poli(*ps),seed,3); linha_fora(S,'D',1); [p(*q,f) for q in S]
    for a,b_,c in dobras: [p(*q,s) for q in poli(a,b_,c) if q in S]
    for x,y in S:
        if (x-1,y) not in S and y%9: p(x,y,l)
        if (x,y+3) not in S and x%11: p(x,y,s)
        if (x,y-1) not in S: p(x,y,l)
    suja(S,seed+3,.9,5,4)
    if franja: [p(x,y+k,'D' if k>2 else l) for x,y in S if (x,y+1) not in S and x%3==0 for k in(1,2,3)]
    return S
ERVAS=('''
...D3D...
...D4D...
...DJD...
..DgHgD..
.DgHgHGD.
.DHgGgHD.
DGHgHGgGD
DgGHgHGgD
DgHgGgHGD
.DgHGHgD.
.DGgHgGD.
..DGHGD..
...DgD...
....D....''','''
..D4D..
..D3D..
..DDD..
.D434D.
.D343D.
D43434D
D34243D
D43432D
.D323D.
D3D2D3D
.D.D.D.''','''
.....D3D.....
.....D4D.....
...DDDSDDD...
..DHhDGDHHD..
.DHHgDgDGgHD.
.DHgDDHDDGgD.
DHgD.DHD.DgGD
DgGD.DgD.DGGD
.DD..DgD..DD.
.....DGD.....
......D......''')
def estufa_flores(x,y,k): poe(ERVAS[k%3],x-LARG(ERVAS[k%3])//2,y)
def vela_(x,b,hh,seed,acesa=False,r=0,f=0):
    """toco de vela escorrido"""
    R=random.Random(seed); w=R.choice((2,3,3)); S=Q(x-w+1,b-hh,x+w,b+1)|{(x-w,b-k) for k in range(R.randint(1,hh//2+1))}|{(x+w,b-k) for k in range(R.randint(0,hh//2+1))}; linha_fora(S)
    for i,j in S: p(i,j,'b' if i<x-w//2 else 'c' if j<b-hh+4 else 'C')
    p(x,b-hh-1,'D'); p(x,b-hh-2,'D')
    if acesa: fogo('vela',x,b-hh-1,r,f)
def barril_(x,b,w,hh,seed):
    """barril em pe, aduelas tortas, um aro frouxo"""
    R=random.Random(seed); S=set(); r_=lambda j:round(w/2*(.84+.16*math.sin((j+.5)/hh*math.pi)))
    for j in range(hh): S|={(x+i,b-hh+1+j) for i in range(-r_(j),r_(j)+1)}
    f,l,s=R.choice(('234'[:1]+'31','6!5','2 1'.replace(' ','3'))); linha_fora(S,'D',1)
    for i,j in S: p(i,j,s if i<x-w*.26 else f)
    for k in range(-w//2+5,w//2,R.randint(6,8)): [p(x+round(k*(.86+.14*math.sin(j/hh*math.pi))),b-hh+1+j,'D') for j in range(4,hh)]
    pincel({q for q in S if q[0]>x},l,4,seed,(4,12),True); suja(S,seed,.9)
    U=E(x,b-hh+2,r_(0)-1,2); linha_fora(U); [p(*q,l if q[0]>x else f) for q in U]
    for q in(6,hh-6):
        d=R.choice((-1,0,1,2)); [p(x+i,b-hh+1+q+k+round(d*i/w),'D' if k in(0,3) else ('N' if i>w*.1 else 'm') if (i+k)%13 else '9') for i in range(-r_(q),r_(q)+1) for k in range(4)]
def urna(x,b,w,hh,cor,seed,quebra=False):
    """vaso de barro com faixa pintada, gargalo lascado"""
    f,l,s=cor; S=set()
    for j in range(hh):
        u=j/hh; r_=w*(.42 if u<.16 else .30+.70*math.sin(min(1,(u-.16)/.84*1.02+.03)*math.pi*.86)**.8); r_=w*.5 if u<.06 else r_; S|={(x+i,b-hh+1+j) for i in range(-round(r_/2*1.0),round(r_/2)+1)}
    if quebra: S-=poli((x,b-hh-1),(x+w,b-hh-1),(x+w,b-hh+hh//3),(x+3,b-hh+hh//5),(x+5,b-hh+5))
    linha_fora(S,'D',1)
    for i,j in S: p(i,j,s if i<x-w*.16 or j>b-3 else l if x+w*.12<i<x+w*.24 and b-hh*.7<j<b-hh*.35 else f)
    for i,j in S:
        if j in(b-hh//2,b-hh//2+6): p(i,j,s)
        if b-hh//2<j<b-hh//2+6 and (i+j*(1 if (i//6)%2 else -1))%6<2: p(i,j,'4')
    suja(S,seed,1.1)
def escudo_(x,y,seed,cor,tipo=0):
    f,l,s=cor; S=poli((x,y+1),(x+11,y-1),(x+22,y+1),(x+21,y+15),(x+11,y+28),(x+1,y+15)); S=lasca(S,seed,2); linha_fora(S,'D',1); [p(*q,f if q[0]>x+10 else s) for q in S]
    for i,j in S:
        if any((i+a,j+b) not in S for a,b in((2,0),(-2,0),(0,2),(0,-2))): p(i,j,'m' if i<x+11 else 'N')
        elif tipo==0 and (abs(i-x-11)<2 or abs(j-y-9)<2): p(i,j,'3')
        elif tipo==1 and 0<=(j-y-6)+abs(i-x-11)*-1+4<5: p(i,j,'4')
        elif tipo==2 and (i-x)//4%2: p(i,j,s)
        elif tipo==3 and math.hypot(i-x-11,j-y-10)<5: p(i,j,'L' if i>x+10 else '9')
        elif tipo==4 and abs((i-x)-(j-y)*.7-4)<2.5: p(i,j,'3')
    pincel(S,'D',2,seed,(4,9)); suja(S,seed,1.0)
def lanca_(x0,y0,x1,y1,k=0):
    """haste torta e ferro velho"""
    n=max(abs(x1-x0),abs(y1-y0)); 
    for q in range(n+1): a=round(x0+(x1-x0)*q/n+math.sin(q/n*math.pi)*1.5); b=round(y0+(y1-y0)*q/n); p(a-1,b,'D'); p(a+2,b,'D'); p(a,b,'2'); p(a+1,b,'3' if q%17 else '1')
    poe(('...D...\n..DND..\n..DND..\n.DmNnD.\n.DmNnD.\n.DmNnD.\n..DND..\n..DDD..','..D....\n.DND.D.\n.DNDDND\n.DmNNnD\n.DDmNnD\n..DmND.\n..D9D..\n..DDD..')[k%2],x0-3,y0-7)
def entulho(x0,x1,b,alto,ts,seed):
    """monte de pedra caida"""
    R=random.Random(seed); n=(x1-x0)//8
    for fil in range(alto//7,-1,-1):
        for k in range(n):
            x=x0+k*8+R.randint(-3,3)+fil*3; lim=1-abs((x-(x0+x1)/2)/((x1-x0)/2))
            if fil*7<=alto*lim+3: pedra_solta(x,b-fil*6-R.randint(7,10),R.randint(9,18),R.randint(7,10),R.choice(ts),seed+k*13+fil)
