# Salas compostas a mao em conjuntos: um foco de luz por trecho, o resto cai na cor de noite do lugar.
# Lido por desenha.py depois de lugares.py; as salas daqui valem no lugar das automaticas.
# O clima de cada lugar vem so da luz (arte/ESTETICA-MESTRA.md): pedra, movel e traco sao os mesmos na fase toda.
from scipy.ndimage import distance_transform_edt
CLIMAS={  # noite: cor da sombra; peso: quanto a sombra troca a cor das coisas; fogo e coisa: luz da chama na pedra e no resto
 'Corredor':dict(noite=(.60,.50,1.06),peso=.62,amb=.88,fogo=(2.35,1.28,.40),coisa=(1.85,1.12,.46)),
 'Posto':dict(noite=(.80,.45,.74),peso=.60,amb=.88,fogo=(2.40,1.16,.40),coisa=(1.85,1.06,.46)),
 'Fornalha':dict(noite=(.68,.37,.80),peso=.60,amb=.88,fogo=(2.65,1.12,.28),coisa=(1.95,1.02,.34))}
BAYER=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
def pontilha(v,n):
    """degrau com pontilhado na passagem: sem anel em volta da chama"""
    b=np.tile(BAYER,(H//4+1,W//4+1))[:H,:W]; return np.floor(v*n+b)/n
def ruido(seed,s):
    a=blur(np.random.default_rng(seed).standard_normal((H,W)),s); return a/a.std()
def ilumina_noite(fogos,janelas,sombras,frias,lavas=()):
    global MAPA_LUZ
    ch=np.array([list(l) for l in g]); L=np.array([[RGB[c] for c in l] for l in g],float)/255
    YY,XX=np.mgrid[0:H,0:W].astype(float); sala=sala_m; K=CLIMA
    L=np.clip(L*np.where(sala&np.isin(ch,list('PWZwXx')),tex_m,1)[...,None],0,1)
    coisa=~np.isin(ch,list('PWZwXxuUiv')); chama=np.isin(ch,list('eoYf')); obj=coisa&sala; o=obj.astype(float); ond=ruido(5,9)*.05+ruido(6,3)*.02
    pega=lambda a,dx,dy:a[np.clip((YY+dy).round().astype(int),0,H-1),np.clip((XX+dx).round().astype(int),0,W-1)]
    fogo=np.zeros((H,W)); fio=np.zeros((H,W)); verso=np.zeros((H,W)); chao_s=np.zeros((H,W))
    for fx,fy,r,f,(x0,y0,x1,y1) in fogos:
        zona=np.zeros((H,W),bool); zona[y0:y1,max(x0,0,int(fx-r*3)):min(x1,W,int(fx+r*3))]=True; zona&=sala
        ini=np.where(chao_m[:,min(W-1,max(0,fx))])[0]; ini=ini[ini>fy]; fu=ini[0] if len(ini) else FUNDO
        prof=np.where(chao_m,(fu-fy)*.55+(YY-fu)*.8,YY-fy); d=np.hypot((XX-fx)*np.where(chao_m,.8,1),prof)*(1+ond)
        q=f/(1+(d/(r*.62))**2)*(1-suave(r*1.2,r*2.5,d))*zona
        dx,dy=fx-XX,fy-YY; dd=np.hypot(dx,dy)+1e-6; ux,uy=dx/dd,dy/dd; s_=np.zeros((H,W)); oo=o.copy(); oo[dd<15]=0; alc=12 if r>50 else 5
        for k in range(1,alc+1): s_=np.maximum(s_,pega(oo,ux*k,uy*k)*(1-(k-1)/alc*.55))
        fogo+=q*(1-.74*s_*~obj*~chao_m)
        fio+=q*obj*(1-pega(o,ux*2,uy*2))*(dd>15); verso+=obj*(1-pega(o,-ux*2,-uy*2))*(q>.03)
        for a,b,w in sombras:                              # a sombra cai no piso para longe do fogo
            if abs(a-fx)<r*2.2:
                s=np.sign(a-fx)*min(1,abs(a-fx)/40); c=a+s*w*.75
                chao_s=np.maximum(chao_s,np.clip(1.2-np.hypot((XX-c-(YY-b)*s*1.6)/(w*1.25),(YY-b-3)/6.5),0,1)*.75*chao_m)
    for a,b,w in sombras: chao_s=np.maximum(chao_s,np.clip(1.25-np.hypot((XX-a)/w,(YY-b)/4.5),0,1)*chao_m)
    fogo*=1-.6*chao_s
    for x0,x1 in lavas:                                    # a lava acende por baixo e morre antes do meio da parede
        q=suave(x0-60,x0+30,XX)*(1-suave(x1-30,x1+60,XX)); poco=(YY>FUNDO+14)&(XX>=x0)&(XX<x1)
        alt=np.maximum(0,FUNDO+16-YY)*(1+ond*2); fogo+=np.where(poco,1.45*np.exp(-np.maximum(0,248-YY)/11),np.where(chao_m,.42,.62*np.exp(-alt/46)))*q*(sala|poco)*(1-.35*o)
        fio+=obj*(1-pega(o,0,2))*q*.6*np.exp(-alt/60)
    lua=np.zeros((H,W)); jan=np.zeros((H,W))
    for cx,yj in janelas:
        y0=yj+38; a=cx-16+(YY-y0)*.27; b=cx+16+(YY-y0)*.46
        l=suave(a-4,a+4,XX+ond*30)*(1-suave(b-5,b+5,XX+ond*30))*suave(y0-4,y0+8,YY)*sala; u=(XX-a)/np.maximum(b-a,1)
        gr=1-.6*sum(np.exp(-((u-v)/.022)**2) for v in(.27,.53,.79))*suave(FUNDO-30,FUNDO+8,YY)-.45*np.exp(-((YY-212)/1.1)**2)
        l=l*np.clip(gr,0,1)*np.where(chao_m,.80,.36); lua+=np.where(obj&~chao_m,l*1.5,l); jan+=np.exp(-(np.hypot((XX-cx)/34,(YY-yj-18)/30))**2)*sala*.40
        lua+=obj*(1-pega(o,-1,-2))*np.exp(-(np.hypot((XX-cx-30)/70,(YY-150)/90))**2)*.35
    lua=np.minimum(lua,.74); selo=np.isin(ch,list('Ui')); roxo=(blur(selo.astype(float),7)*2.2+blur(selo.astype(float),2)*.5)*sala
    amb=K['amb']*(.70+.30*np.clip((YY-TETO)/70,0,1))*(1+.10*ruido(8,26))*np.where(chao_m,1.12,1)*(1-.45*chao_s)
    lm=(L*[.3,.55,.15]).sum(-1,keepdims=True); noite=np.array(K['noite']); clara=lua+jan+blur(lua,14)*.6
    m=(K['peso']*(1-.85*np.clip(fogo*2.4+clara,0,1)*obj))[...,None]        # perto da luz a coisa volta a ter a sua cor
    # mapa de luz para o jogo tingir quem anda na sala: 1 pixel para cada 8x8, branco = cor original
    T=noite/noite.max()*.30+.42+fogo[...,None]*np.array([.75,.48,.12])+clara[...,None]*np.array([.30,.40,.52]); T[~sala]=0
    perto=distance_transform_edt(~sala,return_distances=False,return_indices=True); T=np.clip(blur(T[perto[0],perto[1]],(6,6,0)),0,1); a_,l_=H//8+1,W//8
    T=np.pad(T,((0,a_*8-H),(0,0),(0,0)),'edge')[:,:l_*8].reshape(a_,8,l_,8,3).mean((1,3)); MAPA_LUZ=Image.fromarray((T*255).round().astype('uint8'))
    fogo=np.clip(pontilha(fogo,12),0,None); luz=pontilha(np.clip(clara,0,1.2),10); amb=pontilha(amb,16); roxo=pontilha(np.clip(roxo,0,1),10)
    frio=(L*np.array([.50,.47,.68])*(1-m)+lm*noite*m*1.55)*(amb[...,None]*(1-np.clip(fogo,0,1)[...,None]*np.array([.25,.45,.75])))+L*luz[...,None]*np.array([.86,.96,1.16])+L*roxo[...,None]*np.array([.77,.54,.89])*1.1
    out=frio+fogo[...,None]*np.where((~obj)[...,None],lm*np.array(K['fogo']),L*np.array(K['coisa']))
    out+=fogo[...,None]*np.array([.06,.022,.004])+luz[...,None]*np.array([.010,.016,.032])+roxo[...,None]*np.array([.05,.02,.08])
    # contorno: toma a cor de quem ele cerca e falha de vez em quando, como traco gasto
    D=(ch=='D')&sala; nd=(~D).astype(float); viz=np.zeros_like(out); n_=np.zeros((H,W))
    for ax,ay in((1,0),(-1,0),(0,1),(0,-1)): viz+=np.roll(out*nd[...,None],(ay,ax),(0,1)); n_+=np.roll(nd,(ay,ax),(0,1))
    viz/=np.maximum(n_,1)[...,None]; falha=np.where(ruido(11,1.6)>1.15,.72,.26)[...,None]
    out=np.where((D&(n_>0))[...,None],out*(1-falha)+viz*falha,out)
    out+=np.clip(fio*(ch!='D')+fio*.35*(ch=='D'),0,1)[...,None]*np.array([.42,.24,.08])*.9       # fio de luz virado para o fogo
    out+=(np.clip(verso,0,1)*(ch!='D')*(fogo<.55))[...,None]*noite*.075                          # e fio frio nas costas
    ex=~sala
    for x0,x1 in lavas: ex&=~((XX>=x0)&(XX<x1)&(YY>FUNDO+14))
    out[ex]=(L*np.array([.74,.76,.90]))[ex]
    esp=np.isin(ch,list('EnNmMSrR'))&buraco_m; out[esp]=L[esp]*.98
    porta=(XX>=W-13)&(YY>151)&(YY<LAB); out[porta]=L[porta]*.95   # a saida brilha igual em toda sala
    out[selo]=L[selo]; u_=ch=='u'; out[u_]=L[u_]*1.1
    out[brasa_m&chama]=L[brasa_m&chama]
    for fx,fy,r,f,_ in fogos:
        k=chama&(np.abs(XX-fx)<=8)&(np.abs(YY-fy)<=16); out[k]=L[k]
    for cx,yj in janelas:
        k=(np.abs(XX-cx)<14)&(YY>yj+4)&(YY<yj+36)&np.isin(ch,list('MmtcN')); out[k]=L[k]*np.array([1.0,1.05,1.15])
    bri=np.zeros((H,W))
    for fx,fy,r,f,_ in fogos: bri+=np.exp(-(np.hypot(XX-fx,YY-fy)*(1+ond)/(r*.20))**2)*f*.34*sala
    out+=pontilha(bri,14)[...,None]*np.array([1,.58,.20])*.55; R=random.Random(9)
    for fx,fy,r,f,_ in fogos:                              # fagulhas soltas em volta da chama
        for _ in range(int(r//9)):
            x,y=int(fx+R.gauss(0,r*.45)),int(fy-R.random()*r*.6)
            if 0<=x<W and sala[y,x] and not obj[y,x]: out[y,x]+=np.array([.45,.25,.06])
    for cx,yj in janelas:
        for _ in range(16):
            y=R.randint(yj+48,yj+146); x=R.randint(int(cx-16+(y-yj-38)*.27)+3,int(cx+16+(y-yj-38)*.46)-3)
            if x<W and sala[y,x]: out[y,x]+=np.array([.16,.20,.28])
    out[tapete_m]=(out*.80)[tapete_m]; out[piso_m]=np.maximum(out,L*np.array([1.02,.98,.98]))[piso_m]
    out=np.where(out>.80,.80+.20*(1-np.exp(-(out-.80)/.20)),out)
    return Image.fromarray((np.clip(out,0,1)*255).astype('uint8'))
# ------------------------------------------------------------ parede gasta
def textura(seed):
    """tijolo que se adivinha por baixo do reboco: contraste baixo, falhado, na parede toda e no piso"""
    R=random.Random(seed); n=ruido(seed,13); y=TETO
    while y<LAB:
        a=R.randint(8,11); x=-R.randint(0,14)
        while x<W:
            w=R.randint(13,24); cx,cy=min(W-1,max(0,x+w//2)),min(H-1,y+a//2); v=n[cy,cx]; t=1+R.uniform(-.07,.06)
            if v>-.75 and y<FUNDO:
                tex_m[y:min(y+a,FUNDO),max(0,x):x+w]*=t
                for i in range(w):
                    if 0<=x+i<W and y+a-1<FUNDO and R.random()<.45+.25*v: tex_m[y+a-1,x+i]*=.80
                for j in range(a):
                    if 0<=x+w-1<W and y+j<FUNDO and R.random()<.45+.2*v: tex_m[y+j,x+w-1]*=.80
                if R.random()<.45:
                    for i in range(2,R.randint(4,max(5,w-4))):
                        if 0<=x+i<W and y+1<FUNDO: tex_m[y,x+i]*=1.22
            x+=w
        y+=a
    for _ in range(W*3):                                   # picado: lascas de 2 a 5 pixels
        x,y,w=R.randrange(W),R.randrange(TETO,LAB),R.randint(2,5); tex_m[y,x:x+w]*=R.choice((.84,.88,1.12,1.2))
    for _ in range(W//60):                                 # mancha de umidade que desce do teto
        cx,w,h_=R.randrange(W),R.randint(10,34),R.randint(30,120); b=[R.random()*.5+.5 for _ in range(w)]
        for i in range(w):
            for y in range(TETO,TETO+int(h_*b[i]*math.sin((i+.5)/w*math.pi))):
                if 0<=cx+i<W and y<FUNDO: tex_m[y,cx+i]*=.84
def rombo(cx,cy,rx,ry,seed):
    """reboco que caiu: borda irregular, tijolo a mostra, lasca clara embaixo"""
    R=random.Random(seed); n=ruido(seed,7); f=lambda x,y:0<=x<W and TETO<=y<FUNDO-34 and math.hypot((x-cx)/rx,(y-cy)/ry)+n[y,x]*.17<1
    M={(x,y) for y in range(max(TETO,cy-ry*2),min(FUNDO,cy+ry*2)) for x in range(max(0,cx-rx*2),min(W,cx+rx*2)) if f(x,y)}
    y=cy-ry*2-R.randint(0,5); linha_=0
    while y<cy+ry*2:
        a=R.randint(8,10); x=cx-rx*2-(linha_%2)*9; linha_+=1
        while x<cx+rx*2:
            w=R.randint(15,21); cor=R.choice(('Z','Z','W','Z','w' if R.random()<.3 else 'W')); sai=R.random()<.09
            for j in range(a):
                for i in range(w):
                    if (x+i,y+j) not in M: continue
                    c='P' if j==a-1 or i==w-1 or sai or (j in(0,a-2) and i in(0,w-2)) else 'w' if j==0 and i>w*.3 and cor!='W' else 'W' if j==a-2 and i<w*.5 else cor
                    p(x+i,y+j,c); tex_m[y+j,x+i]=1+R.uniform(-.06,.06)
            x+=w
        y+=a
    for x,y in M:                                          # espessura do reboco
        if (x,y-1) not in M: p(x,y,'P'); p(x,y+1,'P') if (x,y+1) in M else None
        if (x-1,y) not in M: p(x,y,'P')
        if (x,y+1) not in M: p(x,y+1,'w' if R.random()<.8 else 'x')
        if (x+1,y) not in M and R.random()<.7: p(x+1,y,'w')
def rachadura(x,y,n,seed,d=1):
    R=random.Random(seed)
    for k in range(n):
        p(x,y,'P'); p(x+1,y,'P' if k<n*.6 else 'W'); (p(x+2,y,'w') if R.random()<.5 else None); y+=1; x+=R.choice((-1,0,0,1,d))
        if k%13==9:
            for q in range(R.randint(4,9)): p(x-d*q,y+q//2,'P')
def pilar_gasto(x,seed):
    """pilar com lascas grandes e uma rachadura"""
    pilar(x,24,186,seed); R=random.Random(seed)
    for _ in range(3):
        y=R.choice((R.randint(84,110),R.randint(118,150),R.randint(150,170))); l=R.randint(4,8); esq=R.random()<.5
        for j in range(-l,l+1):
            q=round((l-abs(j))*.8+R.random()*1.6)
            for i in range(q): p(x+i if esq else x+13-i,y+j,'P' if i>=q-1 or j<0 else 'W')
    if R.random()<.7: rachadura(x+6,R.randint(74,90),R.randint(24,50),seed)
    pousa(PEDRAS,x+R.choice((-10,12)),FUNDO+R.randint(5,9))
def vigamento(x0,x1,seed,escoras=True):
    """vao sem arco: viga de madeira no teto e escoras nos lados"""
    R=random.Random(seed); caixa(R,x0+1,24,x1-1,37,MADS,4); ret(x0+1,37,x1-1,40,'P')
    for x in range(x0+30,x1-20,R.randint(46,60)): caixa(R,x,24,x+9,43,MADS,2); p(x+4,39,'n'); p(x+4,40,'m'); ret(x,43,x+9,45,'P')
    if escoras:
        for lado,s in((x0+1,1),(x1-10,-1)):
            caixa(R,lado,37,lado+9,FUNDO+3,MADS,3)
            for k in range(26):
                a=lado+(9 if s>0 else -1)+s*k; b=64-k
                for j in range(8): p(a,b+j,'D' if j in(0,7) else 'K' if j>4 else '5' if j>1 else '6')
def cacos(R,x0,x1,n):
    for _ in range(n):
        x,y=R.randint(x0,x1),F(R.randint(3,44))
        if chao_m[min(y,LAB-1),min(W-1,x)]: ret(x,y,x+R.randint(2,4),y+1,'x'); p(x,y+1,'P'); p(x+1,y+1,'w'); p(x+2,y+1,'P')
# ------------------------------------------------------------ pecas grandes
def espada(x,y,n):
    for j in range(n):
        if j<3: ret(x+1-j//2,y+j,x+3+j//2,y+j+1,'D'); p(x+2,y+j,'n'); continue
        for i,c in enumerate('DmNnD'): p(x+i,y+j,c)
    ret(x-3,y+n,x+8,y+n+3,'D'); ret(x-2,y+n+1,x+7,y+n+2,'Y')
    for j in range(8): p(x+1,y+n+3+j,'D'); p(x+2,y+n+3+j,'5' if j%3 else '7'); p(x+3,y+n+3+j,'D')
def haste(x,y,n,tipo):
    for j in range(n): p(x,y+j,'D'); p(x+1,y+j,'6' if j%9 else '5'); p(x+2,y+j,'5'); p(x+3,y+j,'D')
    if tipo=='lanca': poe('...D...\n..DnD..\n..DnD..\n.DNnnD.\n.DNnnD.\n.DmNnD.\n.DmNnD.\n..DND..\n.DooYD.\n..DDD..',x-2,y-8)
    else: poe('...DD.....\n..DnnDDDD.\n..DnDNnnnD\nDDDnDNNnnD\nDmDnDmNNnD\nDDDnDmNNnD\n..DnDmNNnD\n..DnDmmNND\n..DDDDDDD.',x-3,y-4)
def armeiro(x):
    """armario de armas aberto: espadas, machado e lancas, elmos em cima"""
    y=F(10)-104; R=random.Random(6); w=86
    ret(x+2,y+6,x+w-2,F(10),'D'); ret(x+6,y+10,x+w-6,F(-8),'K')
    for q in range(x+6,x+w-6,11):
        for j in range(y+12,F(-8)): p(q,j,'D' if (j*7+q)%9 else 'K')
    for lx in(x+2,x+w-9): caixa(R,lx,y+6,lx+7,F(11),MADS,3)
    caixa(R,x-2,y,x+w+2,y+9,MAD,4); ret(x-1,y+9,x+w+1,y+10,'D')
    haste(x+13,y+20,66,'lanca'); espada(x+24,y+24,40); haste(x+38,y+20,68,'machado'); espada(x+54,y+30,34); haste(x+68,y+22,64,'lanca')
    ret(x+8,y+48,x+w-9,y+53,'D'); tabua(R,x+9,y+49,x+w-10,y+52,MADS,1)
    caixa(R,x+6,F(-14),x+w-6,F(10),MADS,3); ret(x+w//2,F(-13),x+w//2+1,F(9),'D')
    for q in(x+24,x+60): ret(q,F(-4),q+7,F(-1),'D'); ret(q+1,F(-3),q+6,F(-2),'o')
    pousa(ELM,x+8,y+2); pousa(ELM.translate(str.maketrans('nN','Nm')),x+26,y+2); pousa(PILHA,x+58,y+1)
    PESO.append((x+w//2,F(11),46))
def tapecaria(x,y,w,hh,seed):
    """tapecaria velha do reino: torre, lua e serras, barra de ouro e a ponta de baixo desfiada"""
    R=random.Random(seed)
    for i in range(-6,w+6): p(x+i,y-3,'D'); p(x+i,y-2,'8' if i%9 else 'o'); p(x+i,y-1,'5'); p(x+i,y,'D')
    for q in(-8,w+5): ret(x+q,y-5,x+q+4,y+2,'D'); ret(x+q+1,y-4,x+q+3,y+1,'o')
    cx=w//2; pe_=[hh-R.choice((0,0,1,2,3,3,5)) for _ in range(w)]
    for q in range(w*2//3,w*2//3+14): pe_[q]=hh-14-abs(q-w*2//3-7)
    for i in range(w):
        for j in range(1,pe_[i]):
            c='r' if (i*3+j*5)%13 else 'R'
            if j>hh-24: c='R'
            m=hh-22-round(8*math.sin(i*.13)+5*math.sin(i*.31+1))
            if j>m: c='G' if j>m+1 else 'g'
            t=abs(i-cx)
            if t<11 and j>24 and j<hh-14: c='O' if i<cx-4 else 'o'
            if t<14 and 18<j<=25: c='D' if j in(19,25) or t==13 else 'o' if (i//4)%2 or j>21 else c
            if t<2 and 32<j<41: c='D'
            if abs(t-6)<1 and 46<j<52: c='D'
            if math.hypot(i-w*.8,j-20)<8 and math.hypot(i-w*.8-4,j-18)>7: c='Y'
            if i in(3,4,w-5,w-4) or j in(4,5): c='o' if (i+j)%7 else 'Y'
            if i in(0,w-1) or j==pe_[i]-1: c='D'
            p(x+i,y+j,c)
        if i%3==0:
            for q in range(R.randint(1,5)): p(x+i,y+pe_[i]+q,'o' if q%2 else '5')
    for k in range(6):                                     # pregas
        i=w*k//6+R.randint(3,9)
        for j in range(8,pe_[min(i,w-1)]-3):
            if g[y+j][x+i]=='r': p(x+i,y+j,'R')
            if g[y+j][x+i+3]=='r' and j%5: p(x+i+3,y+j,'S')
def forja(x):
    """forja grande: boca em arco, coifa de pedra ate o teto e fuligem"""
    R=random.Random(3); w=106; b=F(12); topo=F(-46); cx=x+w//2; meia=lambda y:round(24+30*suave(topo-52,topo,float(y)))
    for y in range(TETO,topo):                             # coifa que afina para a chamine
        l=meia(y); k=(y-TETO)//9; j=(y-TETO)%9
        for i in range(-l,l): p(cx+i,y,'P' if j==0 or (i+(k%2)*9)%18==0 else 'w' if j==1 and i>-l*.4 else 'W' if j>6 and i<0 else 'Z')
        p(cx-l,y,'D'); p(cx+l-1,y,'D'); p(cx-l+1,y,'X'); p(cx+l-2,y,'x')
    solido(x,topo+8,x+w,b,31)
    for y in range(topo+8,b): p(x,y,'D'); p(x+w-1,y,'D'); p(x+1,y,'w'); p(x+w-2,y,'x' if y%9 else 'w')
    ret(x,b-1,x+w,b,'D')
    caixa(R,x-5,topo-1,x+w+5,topo+9,MADS,4)                # beiral de carvalho
    for q in(x+2,x+w-8): poe('DDDDDD\nDmNnnD\nDmNNnD\nDDDDDD',q,topo+2)
    for y in range(topo+16,b-7):                           # boca
        l=round(33*math.sqrt(max(0,1-max(0,(topo+38-y)/22)**2)))
        for i in range(-l,l+1): p(cx+i,y,'D' if abs(i)>=l-1 or y>b-22 else 'K')
        if y<topo+38:
            for q in(1,2,3,4): p(cx-l-q,y,'x' if q<4 else 'P'); p(cx+l+q,y,'x' if q<4 else 'P')
    for i in range(-28,29):                                # fogo largo e baixo, linguas de altura diferente
        t=10+7*math.sin(i*.55)+5*math.sin(i*1.35+1)-abs(i)*.16
        for j in range(int(t)): y=b-9-j; u=j/t; p(cx+i,y,'f' if u<.22 else 'Y' if u<.5 else 'o' if u<.8 else 'e'); brasa_m[y,cx+i]=True
    for i in range(-30,31):
        for j in range(3): p(cx+i,b-8+j,'eoYDO'[(i*7+j*5)%5]); brasa_m[b-8+j,cx+i]=True
    for i in range(-27,28,9): ret(cx+i,b-13,cx+i+2,b-5,'D'); p(cx+i,b-12,'m')
    pousa(CRA,x+6,topo+2); pousa(JAR,x+18,topo+2); pousa(LIVROSCH,x+w-24,topo+1); poe(FERRAMENTAS,cx-17,topo-34); acende(cx,b-20,84,1.25); PESO.append((cx,F(13),58))
def fole_grande(x):
    """fole de couro do tamanho de um homem, bico virado para a forja da esquerda"""
    R=random.Random(4); b=F(14); m=b-24
    for lx in(x+20,x+54): caixa(R,lx,m,lx+6,b,MADS,2)
    caixa(R,x+16,b-9,x+66,b-4,MADS,2)
    for i in range(64):
        t=max(0,i-10)/54; hh=round(3+15*t**.8); q=(i//4)%2
        for j in range(-hh,hh+1):
            c='D' if abs(j)==hh else 'R' if q or j>hh*.4 else 'r'
            if i%8==0 and abs(j)<hh-1: c='D'
            if i<10: c='D' if abs(j)>=3 else 'mNn'[max(0,min(2,1-j))]
            p(x+i,m-4+j,c)
        if i>=8:
            for j,c in enumerate(('D','7','6','D')): p(x+i,m-4-hh-3+j,c); p(x+i,m-4+hh+j,('D','6','5','D')[j])
    for j in range(-22,20): p(x+63,m-4+j,'D'); p(x+64,m-4+j,'6'); p(x+65,m-4+j,'5'); p(x+66,m-4+j,'D')
    for k in range(9): p(x+66+k,m-23-k//3,'D'); p(x+66+k,m-22-k//3,'7'); p(x+66+k,m-21-k//3,'D')
    PESO.append((x+42,F(14),32))
def toneis(x):
    pousa(TONEL,x,F(9)); pousa(TONEL,x+28,F(9)); pousa(TONEL,x+14,F(9)-23); PESO.append((x+29,F(10),34))
def rodas(x,y):
    """as rodas que levantam os baldes de lava: ferro grosso em travessas de madeira"""
    R=random.Random(8); caixa(R,x-46,y+2,x+124,y+11,MADS,4); caixa(R,x+4,TETO,x+13,y+64,MADS,3); caixa(R,x+62,y-34,x+70,y+48,MADS,3)
    eixos=((x+8,y+6,36,22,0),(x+66,y+20,20,13,.3),(x+95,y-3,13,9,.6))
    for a,b,r,n,fase in eixos:
        engrenagem(a,b,r,n,fase)
        for k in range(8):
            u=k*math.pi/4; i,j=round(a+math.cos(u)*r*.82),round(b+math.sin(u)*r*.82); p(i,j,'D'); p(i+1,j,'n')
        for k in range(r*2):                               # ferrugem
            u,v=R.random()*6.28,R.uniform(.72,.98)*r; i,j=round(a+math.cos(u)*v),round(b+math.sin(u)*v)
            if g[j][i] in 'mM': p(i,j,'O'); p(i+1,j,'O' if g[j][i+1] in 'mM' else g[j][i+1])
    k=y+10
    while k<FUNDO-26: poe(ELO,x+93,k); poe(LADO,x+94,k+6); k+=9
    poe('...DDD....\n..DmNnD...\n..DDNnD...\n....DNnD..\n.D...DNnD.\nDmD..DNnD.\nDmND.DNnD.\n.DmNDNnD..\n..DmNND...\n...DDD....',x+90,k-1)
def lampiao(x,y,r=40,f=.9):
    for j in range(TETO,y): p(x+6,j,'N' if j%4<2 else 'D')
    poe(LAMP,x,y); acende(x+6,y+8,r,f)
def fogareu(x,y=86,r=66,f=1.35): tocha(x-7,y); acende(x,y+10,r,f)
def flamula(x,y): estandarte(x,y,48,'RR'); tapete_m[y+2:y+48,x:x+26]=True   # pano fundo e quieto: vermelho vivo e do perigo
def lua_(cx,yj,crescente=True): exec(JANELA if crescente else SEM_LUA,dict(globals(),cx=cx,yj=yj)); JAN.append((cx,yj))
def castelo(cod,vaos,pil,parede_,coisas):
    """estrutura da sala; parede_ desenha o gasto, coisas desenha os conjuntos, depois vem o que e do jogo"""
    global LUZES,PESO,JAN,CLIMA,tex_m,brasa_m
    comeca(cod); d=D_; CLIMA=CLIMAS[d['place']]; LUZES=[]; PESO=[]; JAN=[]; R=random.Random(sum(map(ord,cod)))
    tex_m=np.ones((H,W)); brasa_m=np.zeros((H,W),bool); textura(R.randint(1,99))
    vao(0,W,24,186,238,R.randint(1,900),[v[:2] for v in vaos if v[2]=='arco'],()); moldura(); parede_(R)
    for v in vaos:
        if v[2]=='viga': vigamento(v[0],v[1],v[0]+5)
        elif v[1]-v[0]>90: arco(v[0],v[1],44,11)           # o arco passa por cima do reboco caido
    for x in pil: pilar_gasto(x,x)
    moldura(); coisas(R); nichos,par=acha_nichos(d['parede'])
    for i,b in enumerate(par): (bloco if b[1]<=24 else murinho)(*b,30+i)
    for x,y in nichos: nicho(x,y)
    for i,b in enumerate(d['buracos']): buraco(*b,90+i)
    for q in d['plat']: plataforma(*q)
    tapa_runas(); saida(W)
    fs=[(x,y,r,f,(0,24,W-14,238)) for x,y,r,f in LUZES]+[(W-2,200,34,.9,(W-70,24,W-14,238))]
    termina(cod,fs,JAN,PESO,[(0,W)],[h_[:2] for h_ in d['buracos'] if h_[2]=='lava'])
    MAPA_LUZ.save(f'{SAI}/{cod}-luz.png',optimize=True)
def s26():
    def gasto(R):
        for q in((292,98,30,40,3),(566,120,34,24,4),(1022,92,40,34,6),(1352,72,26,30,9),(60,60,30,20,12)): rombo(*q)
        rachadura(790,40,70,2); rachadura(392,120,40,5,-1)
    def coisas(R):
        # leitura do guarda: estante, armario e mesa encostados
        movel(ESTANTE,98,((29,linha(R,5)),(51,linha(R,4)),(73,linha(R,5)),(94,linha(R,4))),cima(R,(6,22,40,58))); PESO.append((137,F(11),42))
        movel(ARMARIO,168,((29,linha(R,4)),(50,linha(R,3))),cima(R,(4,19,33))); PESO.append((200,F(11),32)); w_papeis(192,74,R); fogareu(238,84,70,1.4)
        d_barril(286,R); d_mesa(204,R); pousa(LIVROSCH,186,F(18)); pousa(ROLOS,300,F(17)); d_vaso(80,R)
        # penumbra: cela vazia, corrente e a lua
        grade_cela(350,F(-94),66,94,3,((14,OSSOS),)); d_coluna(566,R); lua_(604,52); corrente(556,60,2)
        # a tapecaria sozinha, meio apagada
        tapecaria(842,58,104,86,5); lampiao(968,66,36,.85); pousa(PEDRAS,1010,F(10))
        # posto da saida
        flamula(1176,60); d_barris3(1212,R); d_armadura(1184,R); fogareu(1236,82,62,1.25); d_banco(1262,R); pousa(PILHA,1270,F(1)); pousa(CANECA,1284,F(1)); w_escudo(1262,98,R); d_vaso(1306,R)
        musgo(330,FUNDO-1); musgo(640,FUNDO-1); musgo(1100,FUNDO-1); cacos(R,0,330,7); cacos(R,1100,W-20,7); passadeira(14,326); passadeira(1104,W-26)
    castelo('2.6',((0,320,'arco'),(334,654,'arco'),(668,816,'arco'),(830,1088,'viga'),(1102,1386,'arco')),(320,654,816,1088),gasto,coisas)
def s43b():
    def gasto(R):
        for q in((236,96,46,36,3),(612,104,58,40,8),(1006,56,24,22,5),(1196,130,34,22,6),(1384,110,24,34,7)): rombo(*q)
        rachadura(716,36,60,2); rachadura(420,100,36,5,-1)
    def coisas(R):
        lua_(96,52); corrente(168,60,2); pousa(PEDRAS,190,F(12))
        # armas encostadas debaixo do vao de pedra
        d_armadura(346,R); d_armas(368,R); d_barril(402,R); d_boneco(438,R); fogareu(474,88,62,1.3); w_escudo(446,92,R)
        # escuro: onde o cultista espera
        corrente(548,60,3); gaiola(690,44); toneis(728); d_sacos(716,R)
        # mesa do posto
        flamula(938,54); armeiro(842); w_mapa(988,92,R); d_barril(998,R); d_mesa(912,R); fogareu(978,72,72,1.4); pousa(CORDA,1000,F(17))
        # dormitorio frio
        lua_(1186,54,False); d_cama(1156,R); balde(1144,F(16)); prateleira(1196,124,44,((2,CRA),(15,CANECA),(27,ROLOS)))
        lampiao(1318,62,40,.95); d_barril(1340,R); d_sacos(1360,R); w_escudo(1346,100,R)
        teia(3,42); musgo(840,FUNDO-1); musgo(300,FUNDO-1); cacos(R,0,W-20,22)
    castelo('4.3B',((0,306,'arco'),(320,508,'viga'),(508,822,'arco'),(836,1026,'arco'),(1040,1254,'viga'),(1254,1406,'arco')),(306,822,1026),gasto,coisas)
def s52():
    def gasto(R):
        for q in((420,96,30,42,3),(604,96,54,38,4),(980,76,44,30,5),(1060,140,22,16,8),(1420,84,34,30,9),(70,64,40,26,2)): rombo(*q)
        rachadura(520,38,50,2); rachadura(900,60,60,6,-1)
    def coisas(R):
        toneis(82); d_barril(142,R); d_carvao(168,R); pousa(LENHA,122,F(17)); corrente(188,60,3)
        poe(FERRAMENTAS,250,96); w_corda(312,98,R); d_bigorna(274,R); pousa(LENHA,316,F(9)); balde(312,F(17)); fogareu(300,62,64,1.25)
        corrente(410,60,2); corrente(560,60,3); corrente(662,60,2); rodas(770,92); corrente(1010,60,3)
        forja(1112); fole_grande(1222); d_bigorna(1216,R); pousa(CARVAO,1100,F(18)); toneis(1350); w_escudo(1338,92,R); lampiao(1398,60,34,.75); d_barril(1420,R)
        teia(3,42); cacos(R,0,490,14); cacos(R,1090,W-20,12)
    castelo('5.2',((0,438,'arco'),(452,684,'viga'),(698,1084,'arco'),(1098,1466,'viga')),(438,684,1084),gasto,coisas)
SALAS['2.6']=s26; SALAS['4.3B']=s43b; SALAS['5.2']=s52
