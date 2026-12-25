# Luz macia: a sala sai em dois arquivos, desenho sem luz e mapa de luz (1 ponto = 4x4 pixels, valor guardado em raiz: (v/255)^2*4 = quanto multiplica a cor)
CEL=4
fundo_m=None      # onde o desenho e parede ou piso, mesmo com cor que nao e azul: nao faz sombra
PASSAGEM=[]
CLIMA_X=None      # noite por trecho: [(x,(r,g,b)),...], passa de um para o outro
BRASA=((3.0,1.85,.42),(2.1,1.0,.34))   # miolo e borda da luz do fogo
def mapa_de_luz(fogos,janelas,sombras,frias,lavas=()):
    ch=np.array([list(l) for l in g]); YY,XX=np.mgrid[0:H,0:W].astype(float); sala=sala_m
    obj=(~np.isin(ch,list('PWZwXxuUiv'))&sala); obj=(obj&~fundo_m if fundo_m is not None else obj).astype(float)
    NOITE=np.array([.50,.49,.84]); QUENTE=np.array([.52,.43,.66]); MIOLO=np.array(BRASA[0]); BORDA=np.array(BRASA[1]); LUA=np.array([.70,.88,1.22])
    frio=np.zeros((H,W))
    for x0,x1 in frias: frio=np.maximum(frio,suave(x0-14,x0+14,XX)*(1-suave(x1-14,x1+14,XX)))
    L=NOITE*frio[...,None]+QUENTE*(1-frio[...,None])
    if CLIMA_X: L=np.stack([np.interp(XX,[q[0] for q in CLIMA_X],[q[1][k] for q in CLIMA_X]) for k in range(3)],-1)
    L*=np.where(chao_m&~buraco_m,1.45,np.where(sala_m&~buraco_m,.90,1))[...,None]          # o chao e a faixa clara da tela; a parede recua
    for q in D_['buracos']:                                                       # so e claro onde da para pisar: a sobra de piso atras do vao apaga
        L[chao_m&(XX>=q[0])&(XX<q[1])]*=1/1.45 if q[2]=='lava' else .42
    v=np.clip(np.abs(YY-150)/150,0,1); L*= (1-.30*v**2)[...,None]                                  # cantos mais fundos
    for a,b,r in sombras: L*=(1-.45*np.clip(1.25-np.hypot((XX-a)/r,(YY-b)/5),0,1)*chao_m)[...,None]
    for fx,fy,r,f,(x0,y0,x1,y1) in fogos:
        d=np.hypot((XX-fx)*np.where(chao_m,.8,1),np.where(chao_m,(YY-fy)*.85,YY-fy)); q=f/(1+(d/(r*.62))**2)*(1-suave(r*1.3,r*2.5,d))
        s=np.zeros((H,W)); dx,dy=fx-XX,fy-YY; dd=np.hypot(dx,dy)+1e-6; o=obj.copy(); o[dd<14]=0
        for k in range(2,11,2): s=np.maximum(s,o[np.clip((YY+dy/dd*k).round().astype(int),0,H-1),np.clip((XX+dx/dd*k).round().astype(int),0,W-1)]*(1-k/16))
        q=q*(1-.55*s*(1-obj)); zona=suave(x0-5,x0+3,XX)*(1-suave(x1-3,x1+5,XX))
        q=np.clip(q*zona,0,1.3); cor=BORDA+(MIOLO-BORDA)*suave(.12,.85,q)[...,None]; L+=cor*q[...,None]
    for x0,x1 in lavas:
        q=suave(x0-90,x0+30,XX)*(1-suave(x1-30,x1+90,XX))*np.exp(-np.maximum(0,244-YY)/75); L+=np.array([2.3,.95,.26])*q[...,None]
    for cx,yj in janelas:
        y0=yj+34; a=cx-16+(YY-y0)*.27; b=cx+16+(YY-y0)*.46; f_=suave(a-7,a+7,XX)*(1-suave(b-8,b+8,XX))*suave(y0-6,y0+16,YY)*np.where(chao_m,.70,.62)*sala
        L+=LUA*(f_+.55*np.exp(-(np.hypot((XX-cx)/40,(YY-yj-18)/36))**2)*np.where(np.abs(XX-cx)<200,1,0))[...,None]
    poco=buraco_m.copy()                                                         # o buraco engole a luz: quanto mais fundo, mais preto
    for x0,x1 in lavas: poco[:,x0:x1]=False
    vala=np.zeros((H,W),bool)                                                    # a vala do espinho tem fundo: escurece menos
    for q in D_['buracos']:
        if q[2]=='espinho': vala[LAB+13:,int(q[0]):int(q[1])]=True
    L*=np.where(vala,.62,np.where(poco,1-.65*suave(FUNDO+28,LAB+34,YY),1))[...,None]
    esp=blur((np.isin(ch,list('EnNmMSrRes'))&buraco_m).astype(float),3)          # espinho se ve sempre: e perigo
    L=np.maximum(L,np.array([.95,.95,1.15])*np.clip(esp*2.2,0,1)[...,None])
    selo=np.isin(ch,list('Ui')).astype(float); L+=np.array([.62,.36,.95])*(blur(selo,9)*1.8)[...,None]
    fora=~sala&~buraco_m; F=np.array([.60,.62,.82])
    L=np.where(fora[...,None],F+np.maximum(0,L-NOITE-.1)*.45,L)
    L=np.stack([blur(L[...,k],2.2,mode='nearest') for k in range(3)],-1); L[selo>0]=np.maximum(L[selo>0],1.0)
    for x0,y0,x1,y1 in PASSAGEM: L[y0-4:y1,x0-2:x1+2]=1.0   # a saida tem luz propria: nem some no escuro nem estoura
    h_,w_=-(-H//CEL),-(-W//CEL); E=np.pad(L,((0,h_*CEL-H),(0,w_*CEL-W),(0,0)),'edge').reshape(h_,CEL,w_,CEL,3).mean((1,3))
    return Image.fromarray((np.sqrt(np.clip(E,0,4)/4)*255).round().astype('uint8'))
def sem_luz():
    return Image.fromarray(np.array([[RGB[c] for c in l] for l in g],'uint8'))

# ---- fogo: o desenho fica sem chama; onde ela nasce vai para fogos.gd e o jogo anima
FOGOS=[]
_poe,_tocha,_comeca=poe,tocha,comeca
ACESOS=[(VELA,6,4,'vela'),(VELA2,4,3,'vela'),(LAMP,0,7,'lampiao')]
def poe(txt,x,y,esp=False):
    for t,n,cx,tipo in ACESOS:
        if txt is t or txt.strip('\n')==t.strip('\n'):
            L=t.strip('\n').split('\n'); FOGOS.append([tipo,x+(max(map(len,L))-1-cx if esp else cx),y+(n if n else 9)]); return _poe('\n'.join(['.']*n+L[n:]),x,y,esp)
    if txt.strip('\n')==FORNO.strip('\n'): FOGOS.append(['fornalha',x+max(map(len,txt.split('\n')))//2,y+30,26])
    _poe(txt,x,y,esp)
def tocha(x,y):
    n=len(FOGOS); antes=[l[:] for l in g]; _tocha(x,y); del FOGOS[n:]
    for j in range(13): g[y+j]=antes[y+j]
    FOGOS.append(['tocha',x+7,y+13])
def comeca(cod):
    global fundo_m,CLIMA_X,BRASA
    fundo_m=CLIMA_X=None; BRASA=((3.0,1.85,.42),(2.1,1.0,.34)); FOGOS.clear(); PASSAGEM.clear(); _comeca(cod)
def grava_fogos(cod):
    import fcntl; trava=open(f'{SAI}/fonte/.trava','w'); fcntl.flock(trava,fcntl.LOCK_EX)   # varios geram ao mesmo tempo
    f=f'{SAI}/fogos.gd'; J=json.loads(open(f).read().split(':=',1)[1]) if os.path.exists(f) else {}
    J[cod]=sorted(FOGOS,key=lambda q:q[1]); open(f,'w').write('extends RefCounted\n## Onde nasce cada chama do fundo. Gerado por fonte/desenha.py.\nconst FOGOS := {\n'+',\n'.join(f'\t"{k}": {json.dumps(J[k])}' for k in J)+'\n}\n')
