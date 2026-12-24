# O kit da fase: as pecas prontas da 2.6 viram carimbos e se repetem em todas as salas.
# lugares.py escolhe onde cabem; aqui ficam os carimbos, a parede gasta e a cor da sombra de cada trecho.
KIT={}; LUZES=[]; PESO=[]; JAN=[]; _fundo=None
def kit():
    """desenha cada peca uma vez numa tela vazia e guarda so o que ela pintou"""
    if KIT: return
    global LUZES,PESO,JAN,sala_m,fundo_m,CLIMA_X
    guarda={k:globals()[k] for k in('W','g','tapete_m','piso_m','sala_m','chao_m','buraco_m','D_','LUZES','PESO','JAN','RODAPE','AMBIENTE','CLIMA','fundo_m','CLIMA_X','BRASA')}; fogos=FOGOS[:]
    for nome,fn in(('botica',botica_velha),('varal',varal_panos),('porta',lambda:porta_gasta(362,88)),('carroca',lambda:carroca(434)),('escadinha',escada_velha),('trapo',trapo_real),('ruina',desmoronado),
                   ('lareira',lareira),('meias',varal_meias),('banco_g',banco_guarda),('lenha_g',lenha_guarda),('armas_g',armas_guarda),('hera',lambda:hera(550,24,(8,13,6,9,3)))):
        comeca('2.6'); LUZES=[]; PESO=[]; JAN=[]; g[:]=[['~']*W for _ in range(H)]; sala_m[24:238]=True; fn()
        px=[(x,y,g[y][x]) for y in range(H) for x in range(W) if g[y][x]!='~']; a=min(q[0] for q in px); b=max(q[0] for q in px)+1
        KIT[nome]=dict(px=[(x-a,y,c) for x,y,c in px],w=b-a,y0=min(q[1] for q in px),y1=max(q[1] for q in px)+1,luz=[(x-a,*q) for x,*q in LUZES],peso=[(x-a,*q) for x,*q in PESO],fogo=[(q[0],q[1]-a,*q[2:]) for q in FOGOS])
    globals().update(guarda); FOGOS[:]=fogos
def carimba(nome,x,vira=False):
    k=KIT[nome]; f=(lambda i:k['w']-1-i) if vira else (lambda i:i)
    for i,y,c in k['px']: p(x+f(i),y,c)
    LUZES.extend((x+f(i),*q) for i,*q in k['luz']); PESO.extend((x+f(i),*q) for i,*q in k['peso']); FOGOS.extend([q[0],x+f(q[1]),*q[2:]] for q in k['fogo'])
PILARES=(('ZwW','WZP','MmP'),('ZwW','M5P','WZP'),('M5P','5I0','ZwW'))
# parede e sombra de cada lugar, revezando de vao em vao; e as pecas grandes que combinam
SOMBRA={'marrom':(.70,.56,.60),'verde':(.48,.64,.66),'roxo':(.62,.50,.78),'posto':(.72,.54,.56)}
VESTE={'Cela':('verde','marrom'),'Corredor':('roxo','verde','marrom'),'Depósito':('marrom','verde','posto'),'Posto':('posto','roxo','marrom'),'Fornalha':('posto','marrom','roxo'),'Desvios':('verde','roxo','marrom'),'Guardião':('roxo','posto','roxo'),'Olho-Polvo':('verde','roxo','verde')}
GRANDES={'Cela':('porta','ruina','escadinha'),'Corredor':('trapo','botica','lareira','ruina','porta','armas_g'),'Depósito':('carroca','botica','porta','escadinha','varal','lareira'),'Posto':('lareira','armas_g','trapo','banco_g','botica','porta'),
         'Fornalha':('lareira','armas_g','carroca','ruina','lenha_g','porta'),'Desvios':('ruina','carroca','trapo','porta','botica','escadinha')}
ENCHE=('banco_g','lenha_g','armas_g','escadinha','varal','meias','porta')
def veste(vaos,lugar,andar,seed):
    """parede, rodape, piso e arcos gastos da 2.6 por cima da estrutura lisa"""
    global CLIMA_X,BRASA,fundo_m,_fundo
    kit(); tema=VESTE[lugar]; CLIMA_X=[]
    if not andar: piso_velho(1,W-1,('ZwW','ZwW','WwP','MmP','ZxW'),seed)
    else:
        for a,b in((1,andar[0]),(andar[1],W-1)):
            if b-a>20: piso_velho(a,b,('ZwW','ZwW','WwP','MmP','ZxW'),seed)
    for k,(a,b) in enumerate(vaos):
        t=tema[(k+seed)%len(tema)]; a_,b_=max(a,1),min(b,W-14)
        if t in('marrom','posto'): parede_velha(a_,b_,t,seed+k*3); lambri(a_,b_,*(('1','2','k') if t=='marrom' else ('5','I','0')),seed+k)
        else: parede_velha(a_,b_,t,seed+k*3,24,186,.12)
        if b-a>90 and t in('verde','roxo'): arco_velho(a_,b_,min(46,(b-a)//5),'ZwW' if t=='verde' else 'M5P',seed+k,(seed%9,))
        elif b-a>30: viga_velha(a_,b_,25,3,seed+k,9,'1','2','k')
        CLIMA_X+=[(a+(b-a)*.2,SOMBRA[t]),(a+(b-a)*.8,SOMBRA[t])]
    if andar:
        for k,(y0,y1) in enumerate(((24,106),(142,192))): t=tema[k%len(tema)]; parede_velha(andar[0]+1,andar[1]-1,t,seed+90+k,y0,y1,.2)
        CLIMA_X=sorted(CLIMA_X+[(andar[0]+20,SOMBRA['roxo']),(andar[1]-20,SOMBRA['roxo'])])
    CLIMA_X=CLIMA_X or [(0,SOMBRA['roxo'])]; BRASA=((2.35,1.85,.86),(1.55,.98,.50)); gasto_(seed,max(20,W//30)); _fundo=[l[:] for l in g]
def fecha_kit(buracos):
    """teto e borda gastos; e diz para a luz o que e parede"""
    global fundo_m
    suja(Q(0,12,W,24)|Q(0,243,W,255),W+14,1.15,9,3)
    fundo_m=np.array([[a==b for a,b in zip(u,v)] for u,v in zip(_fundo,g)])
def usados_k(x0,oc): return any(len(o)>4 and o[4]==x0 for o in oc)
def grandes(x0,x1,oc,R,lugar,estado):
    """uma peca grande no meio do vao e outras encostadas nela, enquanto couber"""
    livre=lambda r:r[0]>=x0+2 and r[2]<=x1-2 and not any(sobrepoe(r,o) for o in oc)
    def cabe(n,fav,alcance):
        k=KIT[n]
        for q in sorted(range(x0+2,x1-k['w']-1,3),key=lambda q:abs(q+k['w']/2-fav)):
            if abs(q+k['w']/2-fav)>alcance: return None
            if livre((q,k['y0'],q+k['w'],k['y1'])): return q
    def poe_k(n,q):
        k=KIT[n]; carimba(n,q,R.random()<.5 and n not in('hera','escadinha')); oc.append((q+2,k['y0'],q+k['w']-2,min(k['y1'],F(20)),x0)); usadas.append(n)
    usadas=[]; larg=x1-x0; ant=estado.setdefault('grande',[]); lista=[n for n in GRANDES[lugar]]; lista=lista[estado.setdefault('vez',R.randrange(9))%len(lista):]+lista[:estado['vez']%len(lista)]; estado['vez']+=1
    for n in[n for n in lista if n not in ant]+[n for n in lista if n in ant]:
        q=cabe(n,(x0+x1)/2,larg*.4)
        if q is not None: poe_k(n,q); break
    resto=[n for n in ENCHE if n not in usadas and n not in ant]; R.shuffle(resto)
    for lado in((.14,.86) if R.random()<.5 else (.86,)):
        for n in resto:
            q=cabe(n,x0+larg*lado,larg*.16)
            if q is not None: poe_k(n,q); resto.remove(n); break
    estado['grande']=usadas
    if R.random()<.4 and livre((q:=x0+14 if R.random()<.5 else x1-60,26,q+46,70)): carimba('hera',q)
for _n in('d_estante','d_armario','d_mesa','d_cama','d_barril','d_barris','d_barris3','d_sacos','d_saco','d_vaso','d_armas','d_boneco','d_cela','d_tonel','d_banco','d_criado','d_forno','d_lenha','d_armadura','d_bigorna','d_caldeirao','d_escada','w_estandarte','w_mapa','w_escudos','w_escudo','w_cartaz','w_quadro','w_prateleira'):
    # as pecas antigas entram encardidas, para conversar com as da 2.6
    def _faz(fn):
        def f(*a):
            antes=[l[:] for l in g]; fn(*a); S={(x,y) for y in range(24,238) for x in range(max(0,a[0]-30),min(W,a[0]+130)) if g[y][x]!=antes[y][x] and g[y][x] not in 'DUi'}; suja(S,a[0]+7,.75,6,3)
        return f
    globals()[_n]=_faz(globals()[_n])
for _d in(CHAO,PAREDE):
    for _k,_v in _d.items(): _d[_k]=(*_v[:-1],globals()[_v[-1].__name__])
for _c in('1.2','1.2B','1.3','4.3B','5.2'): SALAS[_c]=(lambda c:lambda:automatica(c))(_c)
