# Um calabouco so. Vem por ultimo e manda nos outros: a mesma pedra na fase inteira, sem pilar nem parede
# trocando no meio da sala, e o cenario apagado. Cor viva fica para quem importa:
# dourado = da para usar, vermelho = machuca, roxo = runa que barra portal (contornos em block_render.gd).
PEDRA=dict(reb='PWZ',pedras=('WZP','WZP','ZwW'),junta='P',tijolo=('M','Z'))
for _t in TEMAS: TEMAS[_t]=PEDRA
for _t in SOMBRA: SOMBRA[_t]=(.60,.60,.80)
_parede=parede_velha
def parede_velha(x0,x1,tema,seed,y0=24,y1=152,quanto=.35): _parede(x0,x1,tema,seed,y0,186 if y1==152 else y1,.45)
def lambri(*a): pass
def viga_velha(*a): pass
def arco_velho(*a): pass
def pilar_velho(*a): pass
# menos coisa: nada de porta falsa (parece saida), pouca coisa na parede, nada solto no chao que pareca item. Fogo de lareira confunde com o que queima
ENCHE=()
for _l in GRANDES: GRANDES[_l]=tuple(dict.fromkeys([n for n in GRANDES[_l] if n not in('lareira','porta','botica')]+['banco_g','lenha_g','armas_g','ruina']))
CHAO_M=[]
for _l in LUGAR.values(): _l['g']=[]; _l['m']=[]; _l['p']=['janela','corrente','papeis','gaiola','corrente']
# recuo: a coisa de fundo guarda a forma e perde a forca. Troca cada cor pela vizinha apagada da paleta
FICA=set('PWZwXxDKuUvi'); CALMAS='PWZwMD'   # so pedra fria: vermelho e do perigo, dourado e do que se usa
def _recua(c):
    r=np.array(RGB[c],float); l=r@[.3,.55,.15]; alvo=(r*.3+l*np.array([.96,.94,1.12])*.7)*.72
    return min(CALMAS,key=lambda k:float((((np.array(RGB[k],float)-alvo)*[1,1.2,.9])**2).sum()))
RECUO={c:(c if c in FICA else _recua(c)) for c in RGB}
_fecha=fecha_kit; MACICOS=[]
def fecha_kit(buracos):
    for y in range(24,238):
        for x in range(W):
            if sala_m[y,x]: g[y][x]=RECUO.get(g[y][x],g[y][x])
    _fecha(buracos)
    for a,b in MACICOS:                                   # o macico se funde com o lado de fora: a fiada do teto geral desce pela lateral dele
        ret(a+13,0,b-13,24,'P')
        for y in range(11,24): p(a+13,y,'D'); p(b-14,y,'D')
    MACICOS.clear()
SALAS['2.6']=lambda:automatica('2.6')
# ---- composicao: a sala e dividida em modulos iguais. Tocha na divisa, um assunto no meio.
# Regras (auditoria.py confere): peca de chao so em chao inteiro; o que pende sai do teto; teia so em canto de verdade;
# janelas espalhadas pela sala; assunto nunca se repete no modulo vizinho.
ALTAS=('trapo','ruina','carroca','armas_g','escadinha','varal'); BAIXAS=('banco_g','lenha_g')
_gaiola,_teia,_veste=gaiola,teia,veste
def gaiola(x,y):                                           # sempre presa no teto
    _gaiola(x,y)
    for j in range(TETO,y): p(x,j,'N' if j%4<2 else 'D')
def teia(x,y,esp=False): _teia(x,TETO,esp)                 # sempre encostada no teto
def veste(vaos,lugar,andar,seed):
    """a mesma parede e o mesmo piso de ponta a ponta, tambem embaixo de teto baixo e de andar"""
    cima=[l[andar[0]:andar[1]] for l in g[106:129]] if andar else ()
    _veste(vaos if W<=480 else [(0,W-13)],lugar,andar,seed)
    for j,l in enumerate(cima): g[106+j][andar[0]:andar[1]]=l
    if andar: piso_velho(andar[0]-1,andar[1]+1,('ZwW','ZwW','WwP','MmP','ZxW'),seed)
    _fundo[:]=[l[:] for l in g]
def compoe(seg,oc,R,lugar,ac):
    livre=lambda r:not any(sobrepoe(r,o) for o in oc)
    def acha(w,y0,y1,meio,folga,lo,hi,passo=3):
        for dx in sorted(range(-folga,folga+1,passo),key=abs):
            q=round(meio-w/2+dx)
            if q>=lo and q+w<=hi and livre((q-5,y0,q+w+5,y1)): return q
    lista=[n for n in GRANDES[lugar] if n in ALTAS]; vez=R.randrange(len(lista)); baixa=R.randrange(2); ultimas=[]; mod=[]
    for a,b in seg:
        lo,hi=(66 if a==0 else a+4),(b-58 if b>=W-14 else b-4)   # diante das passagens fica limpo
        if hi-lo<50: continue
        n=max(1,round((hi-lo)/190)); u=(hi-lo)/n
        for k in range(n): mod.append([lo+u*k,lo+u*(k+1),lo,hi,k,n])
    # janelas: uma a cada ~3 modulos, no meio de cada grupo
    larg=[i for i,m in enumerate(mod) if m[1]-m[0]>=110]; nj=max(1,round(len(larg)/3)) if larg else 0; jan=set()
    for k in range(nj):
        for i in sorted(larg,key=lambda i:abs(i-(len(mod)*(k+.5)/nj-.5))):
            m=mod[i]
            if i in jan or i-1 in jan or i+1 in jan: continue
            q=acha(52,46,100,(m[0]+m[1])/2,30,m[2],m[3])
            if q is not None: w_janela(q,50,R); oc.append((q-6,44,q+58,104)); jan.add(i); break
    for i,(a,b,lo,hi,k,n) in enumerate(mod):              # luz na divisa; modulo sozinho leva a luz num lado
        for x in ([a] if k else [])+([a+(b-a)*.16] if n==1 else []):
            if ac['luz']=='lampiao':
                q=acha(13,24,82,x,34,lo,hi)
                if q is None: continue
                for j in range(TETO,62): p(q+6,j,'N' if j%4<2 else 'D')
                poe(LAMP,q,62); acende(q+6,70,66,.8); oc.append((q-8,24,q+21,82))
            else:
                q=acha(14,84,118,x,34,lo,hi)
                if q is None: continue
                tocha(q,86); acende(q+7,96,70,.85); oc.append((q-10,80,q+24,118))
    pende=0
    for i,(a,b,lo,hi,k,_n) in enumerate(mod):
        meio=(a+b)/2; pos=False
        if i not in jan and b-a>=90:                      # um assunto alto, se o chao for inteiro
            for n in [lista[(vez+j)%len(lista)] for j in range(len(lista))]:
                if n in ultimas[-2:]: continue
                kk=KIT[n]; q=acha(kk['w'],kk['y0'],kk['y1'],meio,40,lo,hi)
                if q is None: continue
                carimba(n,q,R.random()<.5 and n!='escadinha'); oc.append((q-4,kk['y0'],q+kk['w']+4,kk['y1'])); ultimas.append(n); vez+=1; pos=True; break
        if not pos:
            if i not in jan and pende%3==0 and (q:=acha(30,24,96,meio,40,lo,hi)) is not None: gaiola(q+14,TETO+20); oc.append((q-4,24,q+34,96)); pende+=1
            elif i not in jan:                            # duas argolas na mesma altura: prisao
                pende+=1; q=acha(58,56,104,meio,40,lo,hi)
                if q is not None:
                    for x in(q+3,q+45): corrente(x+3,60,2)
                    oc.append((q-4,56,q+62,104))
            n=BAIXAS[baixa%2]; kk=KIT[n]; q=acha(kk['w'],kk['y0'],kk['y1'],meio-(34 if i in jan else 0),36,lo,hi)   # embaixo, peca baixa fora do raio da lua
            if q is not None and (not ultimas or ultimas[-1]!=n): carimba(n,q); oc.append((q-4,kk['y0'],q+kk['w']+4,kk['y1'])); ultimas.append(n); baixa+=1
    deit=[q for q in D_['runa']+D_['apagada'] if q[2]>q[3]*2]; quina={v for q in D_['runa']+D_['apagada']+D_['pisca'] if q[2]<=q[3]*2 and not any(d[0]<=q[0]<d[0]+d[2] for d in deit) for v in(q[0],q[0]+q[2])}|{v for q in D_['parede'] if q[1]<=24 for v in(q[0],q[0]+q[2])}
    for a,b in seg:                                       # teia so onde teto e parede se encontram
        if b-a<60: continue
        if (a==0 or a in quina) and livre((a,24,a+22,46)) and R.random()<.6: teia(a+1,TETO)
        elif b in quina and livre((b-22,24,b,46)): teia(b-19,TETO,True)
# ---- pedra macica: teto baixo, parede e degrau falam como o piso. Miolo escuro igual ao lado de fora, uma fiada
# de pedra so na borda que se toca e sombra na parede do fundo: nunca parece parede da sala.
def bloco(x,y,w,hh,seed):
    b=y+hh; sala_m[y:b,x:x+w]=False; ret(x,y,x+w,b,'P'); f=13
    if w>2*f+6:
        if y<=24: MACICOS.append((x,x+w))
        solido(x,y,x+f,b,seed); solido(x+w-f,y,x+w,b,seed+1)
        for j in range(y,b-f): p(x+f,j,'D'); p(x+w-f-1,j,'D')
    solido(x,b-f-4,x+w,b-4,seed+2)
    for i in range(x+f,x+w-f): p(i,b-f-5,'D')
    for j in range(y,b): p(x,j,'x'); p(x+1,j,'w'); p(x+w-1,j,'x'); p(x+w-2,j,'w'); p(x-1,j,'D'); p(x+w,j,'D')
    for i in range(x,x+w): p(i,b-4,'P'); p(i,b-3,'w'); p(i,b-2,'w' if i%37 else 'Z'); p(i,b-1,'x')   # a mesma quina clara do piso, virada para baixo
    for j in range(9):                                    # sombra que o macico joga na parede
        for i in range(x-1,x+w+1):
            if b+j<LAB and sala_m[b+j,min(max(i,0),W-1)] and (j<4 or (i+j)%2==0 and j<7 or (i+j*2)%4==0): p(i,b+j,'D' if j<2 else 'P')

# ---- passagens: a mesma arcada nas duas pontas. Atras, porta fechada e apagada; adiante, vao aberto, escada e luz dourada.
LUZ_SAIDA=lambda:(W-34,198,46,1.15,(W-170,24,W,238))
def vao_arco(x,k=0,sobe=0): c=x+18; return {(i,j) for i in range(x+k,x+36-k) for j in range(156+k,LAB-sobe) if j>=174 or math.hypot((i+.5-c)/(18-k),(j-174)/(18-k))<=1}
def arcada(x,t,chave):
    c=x+18
    for k,j in enumerate(range(LAB-1,176,-12)):
        for a in(x-9,x+35): pedra_solta(a,j-11,10,12,t,k*3+a)
    for q in range(9): u=-math.pi+(q+.5)*math.pi/9; pedra_solta(round(c+math.cos(u)*23)-5,round(174+math.sin(u)*23)-5,11,11,t,q+x)
    pedra_solta(c-6,144,12,14,chave,x+5)
    for a in(x-11,x+35): ret(a,LAB-6,a+12,LAB,'D'); ret(a+1,LAB-5,a+11,LAB,t[0]); ret(a+1,LAB-5,a+11,LAB-4,t[1])
def entrada():
    if any(q[0]<60 and q[1]+q[3]>150 for q in D_['runa']): return   # a cela da 1.1 nao tem porta
    x=10; V=vao_arco(x); arcada(x,('Z','w','W'),('Z','w','W')); c=x+18
    for q in V: p(*q,'W')
    for a in range(x,x+36,6):                             # tabuas
        for j in range(156,LAB):
            if (a,j) in V: p(a,j,'P')
            if (a+1,j) in V and (a*7+j)%23>3: p(a+1,j,'Z')
    for j in range(156,LAB): (c,j) in V and p(c,j,'D')
    for y in(182,218):                                    # ferragem
        for i in range(x,x+36):
            if i not in(c,): p(i,y,'w'); p(i,y+1,'Z'); p(i,y+2,'D')
            if (i-x)%8==4: p(i,y,'x')
    for a in(c-5,c+4): ret(a-1,200,a+3,206,'D'); ret(a,201,a+2,205,'w'); p(a,201,'x')
    linha_fora(V,'D',1)
    for i in range(x,x+36): p(i,LAB-1,'D')
def saida(w,y0=150):
    entrada(); solido(w-14,TETO,w,LAB,77)
    for y in range(TETO,LAB): p(w-14,y,'x' if (y//9)%4 else 'X'); p(w-15,y,'D')
    x=w-52; arcada(x,('w','x','Z'),('X','E','w')); V=vao_arco(x)
    for q in V: p(*q,'k')
    c=x+18; R=random.Random(5)                             # semente fixa: a passagem e igual em toda sala
    for i,j in vao_arco(x,2): p(i,j,'5')
    # paredes e abobada do corredor: aduelas de pedra com junta, quina acesa e lasca
    fora,dentro=vao_arco(x,3),vao_arco(x,10)
    def pedra_de(i,j):                                     # qual pedra e este ponto
        if j>=176: k=(j-176)//8; return (i<c,k,(j-176)%8==7)
        u=(math.atan2(j-176,i+.5-c)+math.pi)/math.pi*7; return ('arco',int(u),u%1<.13)
    for i,j in fora-dentro:
        lado,k,junta=pedra_de(i,j)
        if junta: p(i,j,'5'); continue
        borda=(i,j+1) in dentro or (i+1,j) in dentro or (i-1,j) in dentro
        p(i,j,'7' if borda else '6')
        if not borda and (i*7+j*13+k*5)%11==0: p(i,j,'5')
    # fundo: parede iluminada, com fiadas gastas que somem na luz
    for i,j in dentro:
        p(i,j,'8'); d=min(i-(x+10),x+25-i); fi=(j-158)//7
        if d<2 or j<171 and (i+j)%2 and d<5: p(i,j,'7')
        elif (j-158)%7==6 and (i*3+fi*5)%7<4 and d<6: p(i,j,'7')
        elif (i-x+fi*5)%11==0 and (j-158)%7 in(2,3,4,5) and d<6: p(i,j,'7')
    # escada: degraus de bloco, piso gasto em cima e espelho na sombra
    for k in range(5):
        y=LAB-7*(k+1); m=3+k; x0,x1=x+m,x+36-m
        for i in range(x0,x1):
            p(i,y,'8'); p(i,y+1,'8' if (i*5+k*3)%9 else '7'); p(i,y+2,'7')
            for j in range(3,7): p(i,y+j,'6')
            p(i,y+6,'5')
            if (i*11+k*7)%13==0: p(i,y+4,'5'); p(i+1 if i+1<x1 else i,y+4,'5')
            if (i*7+k*5)%17==0: p(i,y+3,'7')
        for q in range(x0+4+(k%2)*5,x1-2,11):              # junta entre blocos
            for j in range(2,7): p(q,y+j,'5')
            p(q+1,y+3,'7')
        q=R.randrange(x0+3,x1-6)                           # lasca na quina
        for d in range(R.choice((2,3,4))): p(q+d,y,'7'); p(q+d,y+1,'6')
    linha_fora(V,'D',1); PASSAGEM.append((x,156,x+36,LAB))
def grade_saida():
    """grade de ferro que fecha a saida enquanto houver guarda de escudo"""
    global g,W
    V=vao_arco(0); a=Image.new('RGBA',(36,LAB-156)); put=lambda i,j,c:(i,j) in V and a.putpixel((i,j-156),(*RGB[c],255))
    for j in range(156,LAB):
        for q in range(3,36,7): [put(q+d,j,c) for d,c in enumerate('DNmD')]
    for y in(170,190,210,228):
        for i in range(36): [put(i,y+d,c) for d,c in enumerate('DNmD')]
        for q in range(4,36,7): put(q,y+1,'E')
    a.save(f'{RAIZ}/arte/objetos/passagem-grade.png',optimize=True)
