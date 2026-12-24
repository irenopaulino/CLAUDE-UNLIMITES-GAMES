# Decoracao das salas 2.1 em diante. Cada lugar tem o seu acervo; as pecas so entram onde ha espaco livre.
exec(open(os.path.join(AQUI,'pecas.py')).read())
SEM_LUA=re.sub(r"poe\('''\n\.\.cccc\..*?yj\+10\)","p(cx-6,yj+12,'t'); p(cx+4,yj+27,'t'); p(cx-3,yj+30,'c')",JANELA,flags=re.S)
def espelha_livros(o): return o.translate(str.maketrans('rSsRgHhGmNn567','gHhGrSsR567mNn'))
MIUDOS=[OLHO,GAR,JAR,FRA,PILHA,POT,CRA,FRB,COG,CAIXA,ROLOS,MORT,LIVA,LIVB]
CHAO_M=[CRA,ROLOS,LIVROSCH,OSSOS,PEDRAS]   # nada que pareca item de pegar
def linha(R,n): 
    r=[]; 
    while len(r)<n:
        o=R.choice(MIUDOS)
        if not r or o is not r[-1]: r.append(o)
    return r
def cima(R,xs): 
    k=[ROLOS,CRA,PILHA,JAR,FRB,CAIXA,GAR,VELA2]; R.shuffle(k); return [(x,k[i%8]) for i,x in enumerate(xs)]
F=lambda d:FUNDO+d
def acende(x,y,r,f): LUZES.append((x,y,r,f))
def d_estante(x,R): movel(ESTANTE,x,((29,linha(R,5)),(51,linha(R,4)),(73,linha(R,5)),(94,linha(R,4))),cima(R,(6,22,40,58))); PESO.append((x+38,F(11),38))
def d_armario(x,R): movel(ARMARIO,x,((29,linha(R,4)),(50,linha(R,3))),cima(R,(4,19,33))); PESO.append((x+29,F(11),30))
def d_mesa(x,R):
    poe(MESA,x,F(-28)); y=F(-10)
    for dx,o,dy in((5,LAMP,-19),(17,PILHA,-21),(30,PAO,-15),(44,CANECA,-12),(58,CHAVES,-14),(72,MORT,-18),(79,GAR,-19)): 
        if o is LAMP: acende(x+14,y-10,34,.75)
        poe(o,x+dx,y+dy)
    PESO.append((x+45,F(20),44))
def d_cama(x,R): poe(CAMA,x,F(-10)); PESO.append((x+43,F(20),46))
def d_barril(x,R): poe(BAR,x,F(12)-33); PESO.append((x+13,F(12),15)); (poe(CANECA,x+8,F(12)-38) if R.random()<.4 else None)
def d_barris(x,R): poe(BAR,x+22,F(8)-33); poe(BAR,x,F(18)-33); PESO.append((x+24,F(16),28))
def d_barris3(x,R): poe(BAR,x,F(6)-33); poe(BAR,x+27,F(6)-33); poe(BAR,x+13,F(14)-33); PESO.append((x+27,F(12),32)); pousa(CORDA,x+4,F(6)-29)
def d_sacos(x,R): pousa(SACO,x,F(8)); pousa(SACO,x+19,F(8)); pousa(SACO2,x+8,F(16)); PESO.append((x+17,F(14),24))
def d_saco(x,R): pousa(SACO,x,F(12)); PESO.append((x+8,F(12),12))
def d_vaso(x,R): pousa(VASO if R.random()<.6 else VASO.translate(str.maketrans('sSrRoY','nNmMwx')),x,F(9)); PESO.append((x+6,F(9),9))
def d_armas(x,R): pousa(ARMAS,x,F(9)); PESO.append((x+20,F(9),22))
def d_armadura(x,R): pousa(ARMADURA if R.random()<.5 else ARMADURA.translate(str.maketrans('Ss','mN')),x,F(7)); PESO.append((x+13,F(7),16))
def d_bigorna(x,R): pousa(BIGORNA,x,F(17)); PESO.append((x+12,F(17),16))
def d_carvao(x,R): pousa(CARVAO,x,F(13)); acende(x+10,F(8),16,.5); PESO.append((x+14,F(13),17))
def d_caldeirao(x,R): pousa(CALDEIRAO,x,F(14)); acende(x+13,F(10),34,.9); PESO.append((x+13,F(14),17))
def d_boneco(x,R): pousa(BONECO,x,F(14)); PESO.append((x+11,F(14),12))
def d_forno(x,R): pousa(FORNO,x,F(8)); acende(x+26,F(-6),64,1.25); PESO.append((x+26,F(8),32))
def d_castical(x,R): pousa(CASTICAL,x,F(12)); acende(x+6,F(-20),52,1.05); PESO.append((x+6,F(12),8))
def d_criado(x,R): poe(CAIXOTE,x,F(-19)); pousa(R.choice([PILHA,CAIXA,MORT]),x+5,F(-13)); pousa(VELA2,x+23,F(-13)); acende(x+26,F(-24),28,.65); PESO.append((x+19,F(14),20))
def d_livros(x,R): pousa(LIVROSCH,x,F(10)); PESO.append((x+8,F(10),10))
def d_cela(x,R): grade_cela(x+6,FUNDO-94,66,94,R.randint(0,99),((R.randint(3,30),R.choice([OSSOS,CRA,CAIXA])),))
def d_escada(x,R):
    y=FUNDO+9
    for k in range(13): pousa(ESCADA,x,y-k*9)
    ret(x+1,y+1,x+5,y+2,'D'); ret(x+13,y+1,x+17,y+2,'D')
def d_tonel(x,R): pousa(TONEL,x,F(12)); PESO.append((x+15,F(12),18))
def d_fole(x,R): pousa(FOLE,x,F(15)); PESO.append((x+14,F(15),18))
def d_banco(x,R): pousa(BANCO,x,F(12)); PESO.append((x+20,F(12),22))
def d_ossada(x,R): pousa(OSSADA,x,F(13)); PESO.append((x+18,F(13),20))
def d_pedestal(x,R): pousa(PEDESTAL,x,F(11)); PESO.append((x+12,F(11),14))
def d_coluna(x,R): pousa(COLUNA,x,F(9)); pousa(PEDRAS,x+22,F(14)); PESO.append((x+14,F(12),20))
def d_lenha(x,R): pousa(LENHA,x,F(11)); PESO.append((x+14,F(11),18))
# na parede
def w_quadro(x,y,R): poe(QUADRO,x,y)
def w_mapa(x,y,R): poe(MAPA,x,y)
def w_alvo(x,y,R): poe(ALVO,x,y)
def w_sino(x,y,R): poe(SINO,x,y)
def w_ferramentas(x,y,R): poe(FERRAMENTAS,x,y)
def w_queijos(x,y,R): poe(QUEIJOS,x,y)
def w_janela(x,y,R):
    global LUAS
    exec(JANELA if not JAN else SEM_LUA,dict(globals(),cx=x+26,yj=y)); JAN.append((x+26,y))
def w_estandarte(x,y,R): estandarte(x+3,y,48,R.choice(['rS','rS','Mm']) if D_['place']!='Guardião' else 'rS')
def w_cartaz(x,y,R): cartaz(x,y)
def w_papeis(x,y,R): papel(x,y,17,22,R.randint(1,99)); papel(x+13,y+15,15,17,R.randint(1,99))
def w_corrente(x,y,R): corrente(x+3,60 if TETO==24 else TETO+8,R.choice((2,3)) if TETO==24 else 1)
def w_gaiola(x,y,R): gaiola(x+14,TETO+20)
def w_varal(x,y,R): varal(x,x+62,y,5)
def w_presuntos(x,y,R):
    for i in range(x,x+58): p(i,y,'7'); p(i,y+1,'6'); p(i,y+2,'D'); p(i,y-1,'D')
    for k in range(4): poe(PRESUNTO if k%2 else GARH,x+3+k*14,y+1)
GARH=PRESUNTO.translate(str.maketrans('sSrR','7665'))
def w_prateleira(x,y,R): k=linha(R,4); prateleira(x,y+13,54,[(2+i*13,o) for i,o in enumerate(o for o in k if LARG(o)<15)])
def w_escudo(x,y,R): poe(ESCUDO if R.random()<.5 else ESCUDO.translate(str.maketrans('Srs','NmM')),x,y)
def w_escudos(x,y,R): 
    for i in range(3): poe(ESCUDO if i==1 else ESCUDO.translate(str.maketrans('Sr','Nm')),x+i*20,y+(0 if i==1 else 8))
def w_dias(x,y,R): dias(x+1,y,R.choice((2,3)))
def w_corda(x,y,R):
    for k in range(2): poe('DDD\nDnD\nDDD',x+4+k*15,y); poe(CORDA,x+k*15,y+2); [p(x+k*15+2+q,y+9+j,c) for j,l in enumerate(('D34443D','D3DDD3D','D4D.D3D','D34D43D','.D333D.','..DDD..')) for q,c in enumerate(l)]
def engrenagem(cx,cy,r,dentes,fase=0.):
    for y in range(-r-3,r+4):
        for x in range(-r-3,r+4):
            d=math.hypot(x,y); a=(math.atan2(y,x)/(2*math.pi)*dentes+fase)%1
            R_=r+(2.6 if .22<a<.72 else 0)
            if d>R_+.4: continue
            c='N' if (x+y)<-r*.45 else 'm' if (x+y)<r*.7 else 'M'
            if d>R_-.9: c='D'
            elif r*.34<d<r*.70 and abs(math.sin(math.atan2(y,x)*2))>.42: c='D' if d>r*.6 or d<r*.42 else 'K'
            elif d<r*.17: c='D'
            elif d<r*.30: c='o'
            p(cx+x,cy+y,c)
def w_engrenagens(x,y,R): engrenagem(x+18,y+18,14,12); engrenagem(x+41,y+31,9,8,.4)
def w_nada(x,y,R): pass
# nome: largura, altura, funcao
CHAO={'estante':(78,102,d_estante),'armario':(58,74,d_armario),'mesa':(90,50,d_mesa),'cama':(87,34,d_cama),'barril':(27,36,d_barril),'barris':(50,38,d_barris),'barris3':(54,40,d_barris3),'sacos':(36,26,d_sacos),'saco':(17,20,d_saco),'vaso':(14,20,d_vaso),
 'armas':(40,40,d_armas),'armadura':(26,46,d_armadura),'bigorna':(26,20,d_bigorna),'carvao':(29,14,d_carvao),'caldeirao':(27,24,d_caldeirao),'boneco':(22,36,d_boneco),'forno':(53,48,d_forno),'castical':(14,40,d_castical),'criado':(39,40,d_criado),'livros':(18,14,d_livros),'cela':(80,102,d_cela),'escada':(18,124,d_escada),
 'tonel':(30,26,d_tonel),'fole':(33,16,d_fole),'banco':(40,15,d_banco),'ossada':(36,17,d_ossada),'pedestal':(25,26,d_pedestal),'coluna':(40,24,d_coluna),'lenha':(29,15,d_lenha)}
PAREDE={'janela':(52,46,(50,52),w_janela),'estandarte':(34,50,(58,68),w_estandarte),'cartaz':(28,36,(84,92),w_cartaz),'papeis':(30,34,(88,100),w_papeis),'corrente':(12,46,(56,57),w_corrente),'gaiola':(30,54,(40,41),w_gaiola),'varal':(64,26,(58,66),w_varal),
 'presuntos':(58,20,(62,72),w_presuntos),'prateleira':(54,34,(88,102),w_prateleira),'escudo':(18,20,(84,100),w_escudo),'escudos':(58,28,(78,92),w_escudos),'dias':(42,10,(96,122),w_dias),'corda':(28,18,(92,110),w_corda),'engrenagens':(56,46,(62,84),w_engrenagens),
 'quadro':(30,21,(82,92),w_quadro),'mapa':(34,21,(82,96),w_mapa),'alvo':(22,20,(84,100),w_alvo),'sino':(18,16,(72,84),w_sino),'ferramentas':(34,15,(88,102),w_ferramentas),'queijos':(42,15,(92,106),w_queijos)}
FAMILIA={'saco':'sacos','barril':'barris','barris3':'barris','escudos':'escudo','armario':'estante','papeis':'papeis','tonel':'tonel'}
# chao grande / chao medio / parede / luz de cada lugar
LUGAR={
 'Cela':dict(g=['cela','cama','criado','armario','cela','cama'],m=['barril','vaso','livros','lenha'],p=['janela','corrente','dias','papeis','cartaz','prateleira','corrente'],luz='tocha',passadeira=False,rodape='pedra',amb=(.56,.58,.76)),
 'Corredor':dict(g=['armadura','cela','criado','armadura','cela','banco'],m=['vaso','barril','coluna','banco','livros'],p=['janela','estandarte','quadro','corrente','cartaz','escudo','papeis','estandarte','gaiola','janela','corrente'],luz='tocha',passadeira=False,rodape='pedra',amb=(.58,.57,.76)),
 'Depósito':dict(g=['estante','tonel','sacos','armario','barris3','escada','lenha'],m=['sacos','barris','vaso','lenha','tonel'],p=['presuntos','prateleira','corda','varal','queijos','papeis','janela','gaiola'],luz='lampiao',passadeira=False,rodape='madeira',amb=(.62,.57,.70)),
 'Guardião':dict(g=['armadura'],m=['castical'],p=['estandarte','janela','escudos'],luz='tocha',passadeira=True,rodape='painel',amb=(.58,.58,.80)),
 'Posto':dict(g=['armas','mesa','estante','boneco','cama','armadura','banco'],m=['boneco','barril','sacos','banco','lenha'],p=['escudos','cartaz','mapa','estandarte','alvo','sino','papeis','gaiola','escudo'],luz='tocha',passadeira=False,rodape='pedra',amb=(.60,.56,.72)),
 'Fornalha':dict(g=['forno','bigorna','caldeirao','armas','fole','lenha'],m=['carvao','barril','fole','bigorna','lenha'],p=['engrenagens','ferramentas','corrente','escudo','corda','sino'],luz='tocha',passadeira=False,rodape='tijolo',amb=(.62,.50,.62)),
 'Olho-Polvo':dict(g=['castical','cela'],m=['castical','livros'],p=['corrente','gaiola','janela'],luz='vela',passadeira=False,rodape='ruina',amb=(.52,.52,.80)),
 'Desvios':dict(g=['estante','coluna','criado','pedestal','cela','tonel','ossada','cama'],m=['livros','castical','barril','coluna','vaso'],p=['janela','prateleira','corrente','quadro','mapa','dias','estandarte'],luz='tocha',passadeira=False,rodape='ruina',amb=(.52,.58,.76))}
def passadeira(a,b,y=None,d=15):
    """tapete comprido, de ponta a ponta do trecho: cor funda, barra fina e franja"""
    y=y or F(27)
    for j in range(d):
        for i in range(a,b):
            k=i-a; c='r' if 3<j<d-4 and 7<k<b-a-8 else 'R'
            if j in(2,d-3) or k==5 or b-1-i==5: c='O'
            m=(k-10)%36; e=abs(m-5)+abs(j-d//2)
            if 10<=k<b-a-18 and m<11 and e in(3,): c='O'
            if j in(0,d-1) or k==0 or i==b-1: c='D'
            p(i,y+j,c); tapete_m[y+j,i]=True
        if j%2 and j<d-1:
            for k in(1,2): p(a-k,y+j,'3'); p(b-1+k,y+j,'3')
def nicho(x,y):
    """caixa de pedra oca pendurada no teto por correntes: dentro cabe magia, nao cabe o mago"""
    for cx in(() if any(b[1]<=24 and b[1]+b[3]>=y and b[0]<x+99 and b[0]+b[2]>x for b in D_['parede']) else (x+9,x+92)):
        k=max([TETO]+[b_+42 for a_,b_ in acha_nichos(D_['parede'])[0] if b_<y and a_<cx+6 and a_+108>cx])
        while k<y-2: poe(ELO,cx,k); poe(LADO,cx+1,k+6); k+=9
    for r in((x,y,108,10),(x,y+32,108,10),(x,y+10,10,22),(x+98,y+10,10,22)): solido(r[0],r[1],r[0]+r[2],r[1]+r[3],r[0]+r[1]); sala_m[r[1]:r[1]+r[3],r[0]:r[0]+r[2]]=False
    ret(x+10,y+10,x+98,y+32,'P'); sala_m[y+10:y+32,x+10:x+98]=False
    for i in range(x+10,x+98): p(i,y+10,'D'); p(i,y+11,'D'); p(i,y+31,'W')
    for i in range(x,x+108): p(i,y,'x'); p(i,y+1,'w'); p(i,y+41,'D'); p(i,y+32,'x' if x+9<i<x+98 else g[y+32][i])
    for j in range(y,y+42): p(x,j,'x' if j%9 else 'X'); p(x+107,j,'D')
    for j in range(y+10,y+32): p(x+10,j,'D'); p(x+97,j,'X'); p(x+9,j,'X')
    for a,b in((x+4,y+3),(x+88,y+3),(x+4,y+35),(x+88,y+35)):
        ret(a,b,a+16,b+5,'D'); ret(a+1,b+1,a+15,b+4,'m'); ret(a+1,b+1,a+15,b+2,'n'); p(a+3,b+2,'P'); p(a+12,b+2,'P')
def acha_nichos(par):
    """as quatro paredes de um caixote, na ordem em que salas.js escreve"""
    n,soltas,i=[],[],0
    while i<len(par):
        a=par[i]
        if i+3<len(par) and a[2:]==[108,10] and par[i+1]==[a[0],a[1]+32,108,10]: n.append((a[0],a[1])); i+=4
        else: soltas.append(a); i+=1
    return n,soltas
def murinho(x,y,w,hh,seed):
    fim=LAB if y+hh>=232 else y+hh
    solido(x,y,x+w,fim,seed); borda(x,y,x+w,fim); sala_m[y:fim,x:x+w]=False
    if y+hh>=232: ret(x-2,y,x+w+2,y+6,'D'); ret(x-1,y+1,x+w+1,y+5,'X'); ret(x-1,y+1,x+w+1,y+2,'x')
def sobrepoe(a,b): return a[0]<b[2] and b[0]<a[2] and a[1]<b[3] and b[1]<a[3]
def decora(x0,x1,teto,ocupado,R,ac,estado):
    """uma abobada: luz, movel grande, coisas na parede, miudezas no chao"""
    larg=x1-x0; baixo=FUNDO-teto<100
    livre=lambda r:all(not sobrepoe(r,o) for o in ocupado) and r[0]>=x0+3 and r[2]<=x1-3
    def tenta(w,hh,y,fav,folga=4,passo=5):
        xs=sorted(range(x0+4,max(x0+5,x1-w-3),passo),key=lambda q:abs(q+w/2-fav))
        for q in xs:
            if livre((q-folga,y,q+w+folga,y+hh)): return q
    fam=lambda n:FAMILIA.get(n,n); usados=set(); antes=estado['antes']; estado['antes']=usados
    def carta(k):                                         # nada se repete na abobada nem na vizinha
        for volta in(antes|usados,usados):
            if len(estado[k])<3: novo=ac[k][:]; R.shuffle(novo); estado[k]=novo+estado[k]
            for i in range(len(estado[k])-1,-1,-1):
                if fam(estado[k][i]) not in volta: return estado[k].pop(i)
        return None
    if larg<44: return
    meio=(x0+x1)/2
    if baixo:
        for fx in range(int(x0+50),int(x1-20),130):
            if any(o[0]<fx+13 and fx<o[2] and o[1]<teto+13 and o[3]>teto+8 for o in ocupado): continue
            p(fx+6,teto,'N'); p(fx+6,teto+1,'D'); poe(LAMP,fx,teto+1); acende(fx+6,teto+9,44,.95)
        if FUNDO-teto<30: return
        for fx in range(int(x0+30),int(x1-20),120):
            n=R.choice(['barril','saco','vaso','barril']); w,hh,fn=CHAO[n]; q=tenta(w,hh,F(12)-hh,fx,6)
            if q is not None and FUNDO-teto>hh-14: fn(q,R); ocupado.append((q,F(12)-hh,q+w,F(12)))
        return
    # luz
    def luz(fav):
        t=ac['luz']
        if t=='lampiao':
            q=tenta(13,40,60,fav)
            if q is None: return
            for j in range(teto+16,62): p(q+6,j,'N' if j%4<2 else 'D')
            poe(LAMP,q,62); acende(q+6,70,66,.8); ocupado.append((q,40,q+13,80))
        elif t=='vela':
            q=tenta(20,22,96,fav)
            if q is None: return
            caixa(random.Random(q),q,112,q+20,117,FRENTE,1); poe(VELA2,q+2,102); poe(VELA2,q+12,102); acende(q+10,100,60,1.0); ocupado.append((q,96,q+20,118))
        else:
            q=tenta(14,30,86,fav)
            if q is None: return
            tocha(q,86); acende(q+7,96,70,.85); ocupado.append((q,82,q+14,116))
    luz(meio+R.randint(-40,40)*larg/230)
    if larg>330: luz(x0+larg*.2)
    # movel grande
    for fav in() if larg<140 and usados_k(x0,ocupado) else((x0+larg*.24,x0+larg*.78) if larg>150 else (meio,)):
        for _ in range(4):
            n=carta('g')
            if n=='banco' and D_['plat']: continue
            if not n: break
            w,hh,fn=CHAO[n]; q=tenta(w,hh+(12 if hh>70 else 0),F(10)-hh-(12 if hh>70 else 0),fav,6)
            if q is not None and abs(q+w/2-fav)<larg*.32: fn(q,R); ocupado.append((q,F(12)-hh-(12 if hh>70 else 2),q+w,F(20))); usados.add(fam(n)); break
    # parede
    for fav in((x0+larg*.3,x0+larg*.72,meio) if larg>130 else (meio,)):
        for _ in range(4):
            n=carta('p')
            if not n: break
            w,hh,(ya,yb),fn=PAREDE[n]; y=R.randint(ya,yb)
            if n=='janela' and (estado['jan']>=2 or larg<120): continue
            q=tenta(w,hh,y,fav,7)
            if q is not None and abs(q+w/2-fav)<larg*.36 and min(q-x0,x1-q-w)>(10 if y<64 else 3):
                fn(q,y,R); ocupado.append((q,y,q+w,y+hh)); estado['jan']+=n=='janela'; usados.add(fam(n)); break
    # medio
    for fav in((x0+larg*.5,x0+larg*.95) if larg>150 else (x0+larg*.8,)):
        n=carta('m')
        if n=='banco' and D_['plat']: n=carta('m')        # banco perto de plataforma confunde
        if not n: break
        w,hh,fn=CHAO[n]; q=tenta(w,hh,F(12)-hh,fav,5)
        if q is not None: usados.add(fam(n)); fn(q,R); ocupado.append((q,F(12)-hh,q+w,F(20)))
    if CHAO_M and R.random()<.75:                         # uma miudeza so, encostada no fundo
        o=R.choice([m for m in CHAO_M if m is not estado.get('mi')]); estado['mi']=o; y=F(R.randint(19,24)); q=tenta(LARG(o),ALT(o),y-ALT(o),R.randint(int(x0),int(x1)),5)
        if q is not None: pousa(o,q,y); ocupado.append((q,y-ALT(o),q+LARG(o),y))
    if R.random()<.5: teia(x0+3,teto+14 if larg<200 else teto+18)
    elif R.random()<.5: teia(x1-21,teto+14 if larg<200 else teto+18,True)
    if R.random()<.6: musgo(R.choice((x0+3,x1-12)),FUNDO-1)
def pedras_de(R,x0,x1): return [(x,R.randint(66,150),R.randint(18,42)) for x in range(x0+30,x1,R.randint(80,120))]
def automatica(cod):
    global LUZES,PESO,JAN,TETO,FUNDO,LAB,RODAPE,AMBIENTE
    comeca(cod); LUZES=[]; PESO=[]; JAN=[]; R=random.Random(sum(ord(c)*(i*31+7) for i,c in enumerate(cod))); d=D_; ac=LUGAR[d['place']]; RODAPE=ac['rodape']; AMBIENTE=ac['amb']
    chao_r=[r for r in d['runa']+d['apagada'] if r[2]>r[3]*2]; em_pe=[r for r in d['runa']+d['apagada']+d['pisca'] if r[2]<=r[3]*2]
    nichos,par=acha_nichos(d['parede']); baixas=[b for b in par if b[1]<=24 and b[1]+b[3]>=140 and b[2]>60]; tampos=[b for b in par if b[1]<=24 and b not in baixas]; muros=[b for b in par if b[1]>24]
    andar=(min(r[0] for r in chao_r),max(r[0]+r[2] for r in chao_r)) if chao_r else None
    # onde a sala se divide
    cortes=[(r[0],r[0]+r[2]) for r in em_pe if r[3]>60 and not(andar and andar[0]<=r[0]<andar[1])]+[(b[0],b[0]+b[2]) for b in baixas]
    if andar: cortes.append(andar)
    cortes.sort(); seg=[]; x=0
    for a,b in cortes+[(W-14,W)]:
        if a-x>16: seg.append((x,a))
        x=max(x,b)
    vaos=[]; pil=[]; foge=[(x-10,x+118) for x,y in nichos]+[(q[0]-8,q[0]+q[2]+8) for q in d['plat']]+[(b[0]-6,b[0]+b[2]+6) for b in tampos]+[(a[0]-14,a[0]+14) for a in d['alavanca']]+[(a[3][0]-6,a[3][0]+a[3][2]+6) for a in d['alavanca'] if a[3]]+[(x-14,x+26) for x in d['grade']]+[(f_[0]-24,f_[0]+24) for f_ in d['fogo']]
    for a,b in seg:
        n=max(1,round((b-a)/290)); u=a
        for k in range(1,n):
            alvo=a+(b-a)*k//n-7
            for dx in sorted(range(-90,91,5),key=abs):
                if alvo+dx>u+110 and b-alvo-dx>120 and all(alvo+dx+17<=q[0] or alvo+dx-3>=q[1] for q in foge): pil.append(alvo+dx); vaos.append((u,alvo+dx)); u=alvo+dx+14; break
        vaos.append((u,b))
    vao(0,W,24,186,238,R.randint(1,900),[q for q in vaos if q[1]-q[0]>90],pedras_de(R,0,W))
    if andar:
        a,b=andar; m=max(1,round((b-a)/200)); av=[(a+(b-a)*k//m,a+(b-a)*(k+1)//m) for k in range(m)]
        vao(a,b,24,106,128,R.randint(1,900),av,[(x,60,24) for x in range(a+50,b,150)],14,18)
        vao(a,b,142,192,238,R.randint(1,900),(),[(x,162,22) for x in range(a+60,b,170)],18)
    pil=[]; moldura(); veste([(a if a==0 else a-1,b+1) for a,b in seg],d['place'],andar,sum(map(ord,cod)))   # a parede segue inteira; o trecho so espaca os moveis
    for i,x in enumerate(pil): pilar_velho(x,x,PILARES[i%3])
    for q in em_pe:                                       # a runa fica embutida num contraforte
        if not(andar and andar[0]<=q[0]<andar[1]): solido(q[0],24,q[0]+q[2],188,q[0]); [p(i,y,'D') for y in range(24,188) for i in(q[0],q[0]+q[2]-1)]; [p(q[0]+1,y,'w') for y in range(24,188)]
    # o que ja tem dono: solido, buraco, plataforma, peca que se mexe
    oc=[(r[0]-6,r[1],r[0]+r[2]+6,238) if r[1]+r[3]>=232 else (r[0]-6,r[1]-4,r[0]+r[2]+6,r[1]+r[3]+4) for r in em_pe+chao_r+par]
    oc+=[(x-6,24,x+122,y+46) for x,y in nichos]+[(h_[0]-8,FUNDO+15,h_[1]+8,H) for h_ in d['buracos']]
    oc+=[(q[0]-4,q[1]-22,q[0]+q[2]+4,q[1]+24) for q in d['plat']]+[(x-9,24,x+21,240) for x in d['grade']]
    oc+=[(b[0]-26,b[1]-12,b[0]+26,b[1]+8) for b in d['bau']+d['segredo']]+[(x-7,24,x+21,190) for x in pil]
    oc+=[(b[0]-(b[3] if len(b)>3 else 20)-10,b[1]-30,b[0]+(b[3] if len(b)>3 else 20)+10,b[1]+24) for b in d['botao']]
    oc+=[(a[0]-20,a[1]-22,a[0]+20,a[1]+24) for a in d['alavanca']]+[(f[0]-18,120,f[0]+18,240) for f in d['fogo']]+[(k[0]-40,k[1]-14,k[0]+40,k[1]+14) for k in d['dardo']]
    oc+=[(a[3][0]-4,24,a[3][0]+a[3][2]+4,64) for a in d['alavanca'] if a[3]]+[(c[0]-16,c[1]-24,c[0]+16,c[1]+4) for c in d['caixa']]
    sx_,sy_=d['spawn']; oc.append((sx_-34,sy_-90,sx_+34,sy_+8))   # atras do mago, no comeco, parede limpa
    estado=dict(g=[],m=[],p=[],jan=0,antes=set())
    for a,b in vaos: grandes(a,b,oc,R,d['place'],estado); decora(a,b,24,oc,R,ac,estado)
    for b in baixas: TETO=b[1]+b[3]; decora(b[0],b[0]+b[2],TETO,oc,R,ac,estado); TETO=24
    if andar:
        FUNDO,LAB=106,128
        for x in range(andar[0]+30,andar[1]-40,95):
            n=R.choice(['barril','vaso','saco','barril','livros']); w,hh,fn=CHAO[n]; q=x+R.randint(-10,20)
            if all(not sobrepoe((q-4,70,q+w+4,120),o) for o in oc): fn(q,R)
        for x in range(andar[0]+80,andar[1]-40,190): poe(LAMP,x,46); [p(x+6,j,'N' if j%4<2 else 'D') for j in range(34,47)]; acende(x+6,54,46,1.0)
        TETO,FUNDO,LAB=142,186,238; decora(andar[0],andar[1],142,oc,R,ac,estado); TETO=24
    if ac['passadeira']:                                  # so em trecho de chao inteiro
        tira=sorted([(q[0],q[0]+q[2]) for q in em_pe]+[tuple(q[:2]) for q in d['buracos']]+[(q[0]-10,q[0]+q[2]+10) for q in baixas+muros]+([andar] if andar else [])+[(W-14,W)]); x=0
        for a,b in tira:
            if a-x>110: passadeira(x+14,a-14)
            x=max(x,b)
    for i,b in enumerate(tampos): bloco(*b,30+i)
    for i,b in enumerate(baixas): bloco(*b,80+i)
    for i,b in enumerate(muros): murinho(*b,120+i)
    for x,y in nichos: nicho_velho(x,y)
    for i,b in enumerate(d['buracos']): buraco(*b,90+i)
    fecha_kit(d['buracos'])
    for q in d['plat']: plataforma(*q)
    tapa_runas(); saida(W)
    for i,q in enumerate(d['pisca']): runa(*q,False,150+i,LAB,rachada=False); sala_m[24:LAB,q[0]:q[0]+q[2]]=False
    fs=[]
    for x,y,r,f in LUZES:                                 # a chama so enxerga ate o proximo muro
        a=max([0]+[c[1] for c in cortes if c[1]<=x]); b=min([W-14]+[c[0] for c in cortes if c[0]>=x]); ya,yb=0,238
        if andar and andar[0]<=x<andar[1]: a,b=andar; ya,yb=(0,128) if y<128 else (142,238)
        else:
            for c in baixas:
                if c[0]<=x<c[0]+c[2]: a,b=c[0]-40,c[0]+c[2]+40; ya=c[1]+c[3]
        for q in em_pe:
            if q[3]<190 and not(andar and andar[0]<=q[0]<andar[1]): a=a-q[2]-260 if a==q[0]+q[2] else a; b=b+q[2]+260 if b==q[0] else b
        fs.append((x,y,r,f,(max(0,a),ya,min(W-14,b),yb)))
    fs.append((W-2,200,30,.8,(W-60,24,W-14,238)))
    lav=[h_[:2] for h_ in d['buracos'] if h_[2]=='lava']
    termina(cod,fs,JAN,PESO,[(0,W)],lav)
def salao(cod,rod,amb,montar):
    global LUZES,PESO,JAN,RODAPE,AMBIENTE
    comeca(cod); LUZES=[]; PESO=[]; JAN=[]; RODAPE=rod; AMBIENTE=amb; montar(random.Random(7)); fecha_kit(())
    for q in D_['plat']: plataforma(*q)
    saida(W); termina(cod,[(x,y,r,f,(0,0,W-14,238)) for x,y,r,f in LUZES]+[(W-2,200,30,.8,(W-60,24,W-14,238))],JAN,PESO,[(0,W)])
def guardiao(R):
    """salao de honra: tudo espelhado em volta da janela"""
    vao(0,960,24,186,238,12,((0,286),(300,646),(660,946)),((40,90,30),(240,140,26),(330,150,24),(620,150,24),(720,140,26),(910,90,30)),40)
    moldura(); veste([(0,286),(300,646),(660,946)],'Guardião',None,5); pilar_velho(286,3,PILARES[0]); pilar_velho(646,4,PILARES[1])
    for x in(428,480,532): exec(JANELA if x==480 else SEM_LUA,dict(globals(),cx=x,yj=50)); JAN.append((x,50))
    for x in(330,588): estandarte(x+2,64)
    for x in(66,194,726,854): estandarte(x,64)
    for x in(136,796): w_escudos(x,72,R)
    for x in(40,248,694,896): tocha(x-7,86); acende(x,96,74,1.0)
    for x in(384,564): tocha(x-3,86); acende(x+4,96,62,.8)
    for x in(258,318,618,676): d_armadura(x,R) if x in(318,618) else None
    for x in(84,112,836,864): d_castical(x,R) if x in(112,836) else None
    for x in(356,596): d_castical(x-3,R)
    teia(3,42); teia(925,42,True)
def polvo(R):
    """covil: cela arrombada, ossos e velas em volta do altar"""
    vao(0,960,24,186,238,77,((0,300),(314,632),(646,946)),((60,80,36),(230,120,34),(350,80,30),(600,140,34),(720,90,36),(900,130,34)),34)
    moldura(); veste([(0,300),(314,632),(646,946)],'Olho-Polvo',None,8); pilar_velho(300,8,PILARES[1]); pilar_velho(632,9,PILARES[0])
    exec(JANELA,dict(globals(),cx=474,yj=50)); JAN.append((474,50)); exec(SEM_LUA,dict(globals(),cx=120,yj=54)); JAN.append((120,54)); exec(SEM_LUA,dict(globals(),cx=842,yj=54)); JAN.append((842,54))
    corrente(52,60,3); corrente(200,60,2); corrente(370,60,3); corrente(574,60,2); corrente(700,60,2); corrente(912,60,3); gaiola(252,44); gaiola(764,44)
    d_cela(686-6,R) if 0 else None; d_coluna(66,R); d_ossada(256,R); d_pedestal(462,R); d_castical(424,R); d_castical(510,R); d_ossada(560,R); d_castical(340,R); d_castical(610,R); d_coluna(654,R); d_ossada(870,R); d_livros(536,R)
    for x in(22,176,392,540,790): 
        caixa(random.Random(x),x,112,x+20,117,FRENTE,1); poe(VELA2,x+2,102); poe(VELA2,x+12,102); acende(x+10,100,52,.85)
    for x,y in((190,210),(396,207),(716,211)): pousa(PEDRAS,x,y)
    pousa(OSSOS,596,209); teia(3,42); teia(925,42,True); teia(316,42); musgo(20,FUNDO-1); musgo(290,FUNDO-1); musgo(650,FUNDO-1); musgo(930,FUNDO-1)
SALAS['G']=lambda:salao('G','painel',(.58,.58,.80),guardiao)
SALAS['O']=lambda:salao('O','ruina',(.50,.50,.80),polvo)
for _c in DADOS:
    if _c not in SALAS: SALAS[_c]=(lambda c:lambda:automatica(c))(_c)
