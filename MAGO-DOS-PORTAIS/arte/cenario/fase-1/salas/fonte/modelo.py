# 2.6 inteira, a sala modelo. Quatro trechos, cada um com uma peca grande e a tralha agrupada nela:
# botica (marrom) | carroca atolada (verde) | santuario do rei esquecido (roxo) | lareira da guarda (posto)
def toldo_velho():
    """lona desbotada, encardida na barra, com barriga e um remendo"""
    x0,x1,x2,x3=98,304,80,322; n=11; R=random.Random(15); b=[0]
    for _ in range(n): b.append(b[-1]+R.uniform(.7,1.35))
    b=[q/b[-1] for q in b]; cede=lambda u:round(5*math.sin(u*math.pi*1.0)+3*math.sin(u*9)); tudo=set()
    linha_fora(poli((x0,48),(x1,44),(x3,66),(x2,70)),'D',1)
    for k in range(n):
        u,v=b[k],b[k+1]; a,e=x0+(x1-x0)*u,x0+(x1-x0)*v; c,d=x2+(x3-x2)*u,x2+(x3-x2)*v; yc,yd=66+cede(u),66+cede(v); f,l,s=(('m','N','M'),('C','c','4'))[k%2]; bi=R.choice((4,6,7,9))
        S=poli((round(a),46),(round(e)-1,45),(round(d)-1,yd),(round(d)-2,yd+bi-R.choice((0,1,3))),((round(c)+round(d))//2,yd+bi+2),(round(c)+1,yc+bi-1),(round(c),yc)); tudo|=S; linha_fora(S)
        for q in S: p(*q,f)
        pincel(S,s,3,k+3,(6,17),True); pincel(S,l,2,k+9,(5,12),True)
    suja(tudo,31,.35,7,5); suja({q for q in tudo if q[1]>58},32,.1,5,4); suja({q for q in tudo if q[1]<52},33,.4,8,3)
    for x,y in tudo:
        if (x,y+1) not in tudo: p(x,y+1,'D')
    U=lasca(poli((136,50),(157,48),(159,63),(138,65)),3,4); bloco_(U,'3','4','2',3,fio=False); [p(x,y,'D') for x,y in((135,53),(135,58),(141,47),(148,47),(154,46),(160,53),(160,59),(144,66),(152,65))]
    U=lasca(poli((262,52),(280,50),(283,60),(270,66)),5,3); bloco_(U,'g','H','G',5,fio=False)
    for x,y in((225,57),(226,58),(227,60),(226,62),(228,63),(224,60),(225,61)): p(x,y,'D')   # rasgo
    viga_velha(90,314,37,3,9,8,'6','!','5')
def botica_velha():
    D0,D1=104,302; R=random.Random(12); ret(D0,58,D1,168,'D')
    for k,x in enumerate(range(D0,D1,14)): S=Q(x+1,58+(k%3),min(D1,x+13-(k%4==1)),168); [p(*q,'0' if k%3 else '1') for q in S]; pincel(S,'D',4,x,(6,24),True); pincel(S,'5',1,x+3,(5,12),True)
    # prateleiras cedidas: cada vao tem uma altura
    fileira(105,196,97,41,'gpl'); viga_velha(101,199,98,2,3,4,'2','4','1')
    fileira(206,300,94,58,'gplg'); viga_velha(203,304,95,1,4,4,'2','4','1')
    fileira(105,178,129,67,'lpgl'); viga_velha(101,199,130,1,5,4,'2','4','1')
    fileira(206,300,126,73,'pglg'); viga_velha(203,304,127,2,6,4,'2','4','1')
    fileira(108,150,159,82,'gp'); fileira(228,298,159,95,'lpg')
    caixote_(178,113,18,16,6,'2','3','1'); tabua_(199,58,201,160,5,'2','3','1',7); tabua_(94,56,91,170,9,'6','!','5',8,1); tabua_(302,56,306,170,9,'2','3','1',9,1); tabua_(97,92,112,74,4,'2','3','1',3)
    folha_velha(193,101,14,19,3); folha_velha(287,130,13,15,4)
    toldo_velho()
    for x,y,k in((114,76,2),(132,79,0),(236,77,1),(272,74,2),(290,74,0)): estufa_flores(x,y,k)
    # tampo
    top=lasca(poli((87,161),(170,159),(240,160),(318,157),(327,173),(79,176)),6,3); linha_fora(top,'D',1); [p(*q,'d') for q in top]; pincel(top,'y',12,2,(8,26)); pincel(top,'4',16,3,(5,20)); pincel(top,'3',7,8,(3,9)); suja(top,18,1.35,8,2)
    for a,b_ in((118,113),(163,160),(217,218),(262,266),(300,306)): [p(round(a+(b_-a)*k/15),160+k,'3') for k in range(15) if k%6]
    bloco_(lasca(poli((78,177),(200,176),(328,173),(328,181),(200,183),(78,184)),4,12),'6','L','5',11,(3,4),1)
    ret(86,184,322,214,'D'); x=87; k=0
    while x<320:
        w=R.randint(9,19); k+=1; S=poli((x,184+R.choice((0,1,3))),(min(320,x+w-2),184+R.choice((0,1))),(min(320,x+w-2-R.choice((0,0,1))),211-R.choice((0,0,2,5))),(x,211)); [p(*q,'M' if k%4 else '0') for q in S]; pincel(S,'P',4,k,(6,20),True); pincel(S,'m',3,k+5,(4,14),True); suja(S,60+k,.8)
        if k%2: q=lasca(E(x+w//2,194+R.randint(0,11),R.randint(3,7),R.randint(3,6)),k,6)&S; [p(*u,'2') for u in q]; pincel(q,'1',2,k,(3,7),True)
        x+=w
    for x in(80,158,240,317): tabua_(x,183,x+R.choice((-2,1,2)),212,8,'2','3','1',x,1); ret(x-1,187,x+9,192,'D'); ret(x,188,x+8,191,'m'); p(x+3,188,'N'); p(x+4,188,'N')
    tabua_(206,190,238,206,6,'2','3','1',77); viga_velha(79,328,209,1,31,5,'1','2','k')
    poe(BALANCA,96,146); poe(PILAO,146,153); poe(LIVRO_AB,170,158); caveira_(222,170,3); vela_(268,166,9,2,True,28,.5); vela_(276,168,6,5); folha_velha(203,166,16,17,6); folha_velha(118,169,13,19,8)
    garrafa_(243,168,801,('g','H','G')); poe(PLANTA,300,147); poe(COGU,130,153)
    corda_(201,72,200,81); poe(LAMPIAO_P,192,80); fogo('lampiao',200,96,80,1.0); LUZES.append((204,214,62,.40))
    # na frente, encostados no balcao
    saco_(70,222,27,25,3); saco_(90,226,22,17,8,('l','!','I')); barril_(318,219,31,33,4); caixote_(283,207,24,19,9,'2','3','1'); garrafa_(295,206,77); poe(BALDE_P,262,F(37)-16)
    for x,b,k in((95,207,1),): caveira_(x,b,k)
    PESO.extend(((200,F(26),120),(322,F(33),17),(88,F(39),20),(272,F(36),11)))
def folha_velha(x,y,w,hh,seed):
    folha_papel(x,y,w,hh,seed); suja(Q(x,y,x+w+1,y+hh+1),seed,.8,4,3)
def varal_panos():
    corda_(0,49,40,58); corda_(40,58,96,50)
    pano_(((5,53),(30,57),(32,88),(29,121),(22,114),(14,124),(3,117),(4,80)),('I','l','0'),3,(((12,60),(9,116),(16,116)),((25,64),(22,112),(28,114))))
    pano_(((35,59),(56,58),(58,84),(54,100),(47,94),(38,103),(34,82)),('3','4','2'),4,(((45,64),(42,96),(48,94)),))
    pano_(((61,57),(87,53),(90,96),(86,131),(78,120),(70,128),(63,118),(63,84)),('G','g','V'),5,(((70,62),(67,122),(74,122)),((82,60),(79,120),(86,120))))
    for x,y in((8,51),(27,54),(38,56),(53,54),(64,53),(84,50)): poe('DDD\nD4D\nD3D\nD2D\nDDD',x,y)
    barril_(12,198,25,27,14); caixote_(28,176,27,21,16,'1','2','k'); saco_(33,176,20,13,12); PESO.append((26,F(12),28))
def porta_gasta(x,y,w=56):
    """porta de carvalho que ninguem abre: pregada, a tinta quase sumiu"""
    c=x+w//2; b=F(5); V={(i,j) for i in range(x,x+w) for j in range(y,b) if j>=y+10 or math.hypot((i-c)/(w/2),(j-y-10)/11)<=1}; k=0
    for j in range(b-1,y+8,-13):
        for a,s in((x-12,1),(x+w-1,-1)): k+=1; d=(k*5)%4; pedra_solta(a+(d if s>0 else 0),j-12,13-d,12,(('ZwW','WZP','MmP')[k%3]),k+9)
    for q in range(8):
        u=-2.9+q*.375; cx,cy=c+math.cos(u)*(w/2+5),y+9+math.sin(u)*15; pedra_solta(round(cx)-7,round(cy)-5,13,11,('ZwW','WZP','ZwW','MmP')[q%4],q+40)
    linha_fora(V,'D',1); [p(*q,'2') for q in V]
    for k,(q,l) in enumerate(((x,10),(x+11,13),(x+25,9),(x+35,11),(x+47,9))):
        u={z for z in V if q<=z[0]<q+l}; [p(*z,'2' if k%2 else '1') for z in u]; pincel(u,'1' if k%2 else 'k',6,k,(8,30),True); pincel(u,'3',2,k+4,(5,14),True); pincel(u,'G',3,k+8,(6,16),True); [p(q+l,j,'D') for j in range(y,b) if (q+l,j) in V]
    for a,d in((y+24,1),(b-20,-2)): U=T(x+1,a,x+w-9,a+d,5); bloco_(U,'m','N','M',a); suja(U,a,.6)
    poe('.DDDD.\nDnNNmD\nDND.DD\nDmmmMD\n.DDDD.',x+w-13,y+50)
    tabua_(x-9,y+34,x+w+7,y+54,8,'3','4','2',2,1); tabua_(x-6,y+72,x+w+8,y+50,9,'2','3','1',3,1); tabua_(x-4,y+18,x+w-14,y+13,6,'2','3','1',9); folha_velha(x+20,y+38,17,24,5)
def carroca(x):
    """carroca atolada, sem uma roda, com a carga tombando"""
    b=F(11)
    # carga: do fundo para a frente
    caixote_(x+8,121,31,36,4,'1','2','k'); barril_(x+52,157,30,38,21); caixote_(x+70,130,28,27,8,'2','3','1'); saco_(x+34,130,24,17,25,('I','l','0')); garrafa_(x+79,128,61); garrafa_(x+90,129,64,('g','H','G'))
    gx=x+112; bloco_(poli((gx-15,130),(gx-9,120),(gx,116),(gx+9,120),(gx+15,130),(gx+15,133),(gx-15,133)),'m','N','M',4); ret(gx-14,134,gx+15,158,'D')
    for i in(-13,-7,0,6,13): bloco_(T(gx+i,133,gx+i+(1 if i>0 else 0),158,2),'m','N','M',i+20,o=None)
    caveira_(gx-9,157,1)
    # leito inclinado, duas tabuas e um vao
    S=poli((x-4,156),(x+130,163),(x+128,177),(x-3,171)); bloco_(S,'2','3','1',5,(3,5),1); [p(i,164+round((i-x)*.052),'D') for i in range(x-3,x+129) if i%23]
    for i in(x+4,x+58,x+112): tabua_(i,154+(i-x)//18,i+2,180,7,'6','!','5',i,1)
    tabua_(x+126,168,x+168,193,5,'2','3','1',41,1); tabua_(x+128,161,x+162,146,4,'2','3','1',43)
    pano_(((x-5,134),(x+3,121),(x+24,123),(x+43,118),(x+52,129),(x+57,152),(x+51,164),(x+44,153),(x+36,160),(x+26,150),(x+15,157),(x+9,176),(x+3,166),(x-6,180),(x-8,158)),('3','4','2'),6,(((x+4,124),(x-3,172),(x+4,164)),((x+24,125),(x+21,152),(x+29,150)),((x+44,121),(x+46,156),(x+53,154))),True)
    U=lasca(poli((x+29,130),(x+42,128),(x+43,141),(x+31,142)),3,3); bloco_(U,'l','!','I',3,fio=False); [p(a,b_,'D') for a,b_ in((x+28,133),(x+33,128),(x+39,127),(x+44,134),(x+36,143))]
    # roda inteira na frente, a outra encostada e quebrada
    def roda_(cx,cy,r,s,falta=(),corta=None):
        A_=E(cx,cy,r,r)-E(cx,cy,r-5,r-5)
        if corta: A_-=corta
        for k in range(8):
            if k in falta: continue
            u=k*math.pi/4+.25+s; bloco_(T(cx-1,cy-1,round(cx+math.cos(u)*(r-3)),round(cy+math.sin(u)*(r-3)),3),'2','3','1',k)
        bloco_(A_,'2','4','1',s+9,(2,4),1); suja(A_,s+3,.7); bloco_(E(cx,cy,5,5),'m','N','M',3); bloco_(E(cx,cy,1,1),'9','!','5',3)
    roda_(x+31,176,20,0); roda_(x+148,181,16,1,(1,2,6),poli((x+148,160),(x+168,160),(x+168,182),(x+156,172)))
    entulho(x+58,x+124,b+1,13,('ZwW','WZP','MmP'),7); saco_(x+88,b,25,17,31); garrafa_(x+66,b+1,71); PESO.append((x+30,b,26)); PESO.append((x+108,b,46))
def escada_velha():
    """escada de mao encostada debaixo da janela, um degrau solto"""
    urna(640,F(8),21,26,('I','l','0'),9)
    for a in(0,17): tabua_(603+a,F(9),617+a,108,3,'2','4','1',a+3,1)
    for k in range(7):
        if k!=3: x=605+k*2; tabua_(x-1,188-k*12,x+19,187-k*12+(k%2),3,'2','4','1',k+20)
    tabua_(612,154,628,161,3,'2','4','1',31); pano_(((610,136),(633,135),(635,160),(628,155),(622,166),(613,157)),('l','!','I'),41,(((618,137),(616,158),(622,162)),)); PESO.append((622,F(9),24))
def rei():
    """nicho do rei esquecido: estatua grande, sem um braco, com velas e armas deixadas aos pes"""
    c=886; V={(i,j) for i in range(c-60,c+61) for j in range(38,190) if j>=78 or math.hypot((i-c)/60.5,(j-78)/41)<=1}; k=0
    for j in range(186,80,-14):
        for a in(c-76,c+60): k+=1; pedra_solta(a+(k*3)%3,j-13,16,13,('M5P','ZwW','0I#','WZP')[k%4],k+70)
    for q in range(13):
        u=-3.05+q*.243; cx,cy=c+math.cos(u)*68,78+math.sin(u)*48
        if q!=9: pedra_solta(round(cx)-9,round(cy)-7,17,14,('ZwW','M5P','ZwW','0I#')[q%4],q+140)
    linha_fora(V,'D',1); [p(*q,'0') for q in V]; n=mancha(88,10,6); [p(*q,'D') for q in V if n[q[1],q[0]]>.5 or abs(q[0]-c)>52]
    for j in range(90,186,13): pincel(Q(c-54,j,c+54,j+2),'5',2,j,(8,20))
    # manto, corpo, espada
    M_=poli((c-32,96),(c-17,87),(c+17,87),(c+31,95),(c+36,130),(c+43,183),(c+26,180),(c-22,182),(c-44,183),(c-37,132)); bloco_(M_,'Z','w','W',50,(4,5),1,True)
    for a,b_,d in(((c-20,96),(c-34,182),(c-25,182)),((c+17,98),(c+20,181),(c+30,181)),((c-6,122),(c-13,182),(c-4,182)),((c+7,124),(c+6,182),(c+13,182))): [p(*q,'W') for q in poli(a,b_,d) if q in M_]
    [p(*q,'w') for q in poli((c+21,92),(c+30,97),(c+34,128),(c+27,124)) if q in M_]
    bloco_(lasca(poli((c-24,88),(c,101),(c+23,88),(c+27,96),(c,113),(c-28,97)),4,4),'w','x','Z',52,(3,3))    # gola de pele
    B_=poli((c-30,98),(c-20,100),(c-6,121),(c-9,130),(c-26,117)); bloco_(B_,'w','x','Z',53)
    T_=poli((c+20,97),(c+31,96),(c+30,108),(c+25,112),(c+19,107)); bloco_(T_,'w','x','Z',54); bloco_(poli((c+21,108),(c+30,106),(c+28,112),(c+23,113)),'W','Z','P',55)   # braco quebrado
    bloco_(poli((c-3,128),(c+4,128),(c+3,176),(c,183),(c-2,176)),'m','N','M',56,pe=True); bloco_(T(c-15,124,c+15,126,4),'9','!','5',57); bloco_(Q(c-2,111,c+3,124),'5','l','0',58); bloco_(E(c,109,3,3),'9','L','5',59); bloco_(E(c-4,119,6,4),'w','x','Z',60)
    H_=poli((c-14,70),(c-8,60),(c+8,59),(c+14,69),(c+13,84),(c+7,93),(c,99),(c-8,94),(c-14,84)); bloco_(H_,'w','x','Z',61,(1,2),1)
    [p(*q,'Z') for q in poli((c-14,70),(c-9,62),(c-7,92),(c-13,84))]; [p(*q,'D') for q in E(c-6,77,3,2)|E(c+6,76,3,2)|T(c-1,78,c,84,1)]; [p(*q,'W') for q in poli((c-11,84),(c-3,82),(c+3,82),(c+11,83),(c+8,95),(c,104),(c-8,96)) if (q[0]+q[1]//3)%4==0]; ret(c-5,87,c+6,88,'D')
    K_=poli((c-15,66),(c-17,51),(c-9,58),(c-3,46),(c+3,57),(c+9,50),(c+11,57),(c+14,65)); bloco_(K_,'9','L','5',62,(2,3),1); suja(K_,9,.6,3,3)
    for S,s in((M_,5),(K_,6),(B_,7)): musgo_(S,s,1.0)
    a=[(c+2,60),(c+4,66),(c+3,72),(c+7,79),(c+5,85)]; [p(*q,'D') for u,v in zip(a,a[1:]) for q in T(*u,*v,1)]
    # degraus lascados
    for x0,x1,y,s in((c-66,c+66,183,3),(c-82,c+80,191,5)):
        x=x0; R=random.Random(s)
        while x<x1: w=R.randint(17,34); pedra_solta(x,y+R.choice((0,0,1)),min(w,x1-x),8,('ZwW','M5P','ZwW')[R.randrange(3)],s*50+x); x+=w
    # oferendas
    lanca_(c-58,88,c-47,190,0); lanca_(c-50,104,c-56,190,1); lanca_(c+57,84,c+49,190,1); escudo_(c-73,158,3,('5','l','0'),2); escudo_(c+39,160,6,('M','m','P'),1)
    for x,b,hh,s,ac in((c-45,184,12,1,1),(c-39,186,7,2,0),(c-33,186,16,3,0),(c-27,187,8,4,1),(c+21,187,9,5,0),(c+27,186,17,6,1),(c+34,188,6,7,0),(c-86,196,8,8,0),(c+70,197,11,9,1),(c+77,198,5,10,0)): vela_(x,b,hh,s,ac)
    LUZES.extend(((c-34,166,48,.85),(c+27,162,46,.8),(c+70,182,26,.45))); caveira_(c+4,191,2); caveira_(c-20,191,1); urna(c+90,199,22,29,('!','L','9'),4); urna(c-92,198,18,22,('3','4','2'),5,True)
    PESO.append((c,F(13),84))
def trapo_real():
    """tapecaria que soltou de um lado; embaixo, o que escorregou dela"""
    # baixa e apagada: em cima passa o lustre, que e o que o jogador tem de ver
    v=lambda y:round(80+(y-57)*.76); t=lambda *ps:tuple((x,v(y)) for x,y in ps)
    tabua_(702,75,810,87,5,'2','3','1',4,1)
    S=pano_(t((706,57),(754,64),(803,71),(805,112),(799,150),(788,139),(774,158),(759,146),(743,161),(730,139),(716,146),(709,118),(705,90)),('5','J','#'),6,(t((720,62),(710,136),(721,138)),t((746,66),(735,150),(747,152)),t((779,70),(767,150),(781,146))),True)
    for a,b_ in(((706,66),(802,81)),((706,118),(802,128))):
        for i,j in T(a[0],v(a[1]),b_[0],v(b_[1]),2): (i,j) in S and i%9 and p(i,j,'L' if j%2 else '9')
    d=10; T1=[(735,112),(735,88),(740,88),(740,93),(745,94),(745,89),(750,90),(750,95),(755,95),(755,90),(761,91),(761,115)]; [p(*q,'3' if q[0]<748 else '4') for q in poli(*((x,y+d) for x,y in T1)) if q in S]; [p(*q,'#') for q in Q(745,113,751,124)|Q(738,109,741,113)|Q(755,110,758,114)]
    [p(*q,'L') for q in E(782,106,6,6)-E(785,104,5,5) if q in S]; suja(S,77,.7,6,5)
    corda_(801,24,804,86); corda_(772,24,771,82)
    urna(716,198,30,42,('l','!','I'),2); urna(741,199,21,27,('g','H','G'),3); caixote_(752,176,31,22,12,'1','2','k'); saco_(756,176,24,15,34); PESO.append((742,F(12),44))
def desmoronado():
    """a parede cedeu: buraco escuro, raizes e uma coluna caida por cima"""
    S=lasca(poli((1004,60),(1024,44),(1048,49),(1070,70),(1078,104),(1070,150),(1066,190),(1000,190),(1006,150),(994,118),(998,84)),8,20); linha_fora(S,'D',2); [p(*q,'D') for q in S]; n=mancha(91,9,5); [p(*q,'0' if n[q[1],q[0]]>.8 else 'D') for q in S]
    R=random.Random(4); B=sorted(q for q in S if (q[0]-1,q[1]) not in S or (q[0]+1,q[1]) not in S or (q[0],q[1]-1) not in S)
    for k,(x,y) in enumerate(B[::19]): pedra_solta(x-8+R.randint(-3,3),y-6,R.randint(12,18),R.randint(9,13),('M5P','0I#','ZwW','WZP')[k%4],k+300)
    for k,(x,l) in enumerate(((1012,62),(1024,90),(1034,48),(1046,104),(1059,70))):    # raizes
        a=x
        for j in range(l):
            a=x+round(4*math.sin(j/13+k)+j*.06*(-1 if k%2 else 1)); w=3 if j<l*.4 else 2 if j<l*.75 else 1; p(a-1,40+j,'D'); [p(a+i,40+j,'3' if i==w-1 and j%7 else '2') for i in range(w)]; p(a+w,40+j,'D')
            if j%23==20: [p(a+w+i,40+j+i//2,'2') or p(a+w+i,41+j+i//2,'D') for i in range(7)]
    entulho(990,1086,F(12),42,('ZwW','M5P','0I#','WZP'),11)
    for k in range(4): x=1000+k*19; y=172-k*13; U=poli((x,y),(x+17,y-12),(x+25,y+2),(x+8,y+14)); bloco_(U,'Z','w','W',k+70,(2,3),1); pincel(U,'W',2,k,(5,12)); k==1 and musgo_(U,5,.4)
    caveira_(1006,197,2); lanca_(1080,120,1070,196,0); PESO.append((1040,F(12),46))
def lareira():
    """lareira da guarda: tijolo torto, panela no gancho, roupa secando, lenha"""
    c=1232; F_=poli((c-34,24),(c+31,24),(c+35,70),(c+58,106),(c-60,106),(c-37,72)); linha_fora(F_,'D',1); [p(*q,'0') for q in F_]; R=random.Random(8); k=0
    def tijolos(S,ts,s):
        R=random.Random(s); ys=[q[1] for q in S]; y=min(ys); k=0
        while y<=max(ys):
            hh=R.randint(6,9); x=min(q[0] for q in S)-R.randint(0,12)
            while x<max(q[0] for q in S):
                w=R.randint(10,21); k+=1; t=R.choice(ts); d=R.choice((0,0,1))
                for i in range(x+1,x+w):
                    for j in range(y+1+d,y+hh):
                        if (i,j) in S: p(i,j,t[1] if j==y+1+d and (i+k)%7 else t[2] if j==y+hh-1 and i%5 else t[0])
                for i in range(x,x+w): (i,y+d) in S and p(i,y+d,'D')
                for j in range(y,y+hh): (x,j) in S and p(x,j,'D')
                x+=w
            y+=hh
    TJ=('5I0','2310'[:3],'!L9','0I#','l!I','215'[:3]); tijolos(F_,('5I0','215','0I#','l!I'),5)
    C_=poli((c-62,118),(c+61,118),(c+64,196),(c-66,197)); linha_fora(C_,'D',1); [p(*q,'0') for q in C_]; tijolos(C_,TJ,9)
    V={(i,j) for i in range(c-41,c+42) for j in range(130,195) if j>=150 or math.hypot((i-c)/41.5,(j-150)/20)<=1}
    for q in range(11): u=-3.0+q*.285; pedra_solta(round(c+math.cos(u)*46)-6,round(149+math.sin(u)*25)-5,12,11,('l!I','5I0','215')[q%3],q+500)
    linha_fora(V,'D',1); n=mancha(12,8,3); [p(*q,'0' if q[1]+n[q[1],q[0]]*7>160 else 'D') for q in V]; [pincel(Q(c-40,j,c+41,j+1)&V,'5',3,j,(6,12)) for j in range(160,190,8)]
    # lenha e brasa
    for a,b_,d,e in((c-27,190,c+23,184),(c-20,183,c+27,191)): tabua_(a,b_,d,e,5,'2','3','1',a,0)
    for q in range(-24,26): p(c+q,194,'9' if q%3 else 'L'); p(c+q,193,'9') if q%4<2 else None
    fogo('fornalha',c,188,78,1.0,44); LUZES.append((c,216,70,.42))
    # gancho e panela
    for j in range(131,152): p(c-1,j,'D'); p(c,j,'m' if j%4<2 else 'M'); p(c+1,j,'D')
    P_=E(c,163,17,11)-Q(c-20,150,c+20,155); bloco_(P_,'M','m','P',7,(2,2),1); bloco_(Q(c-18,153,c+19,157),'m','N','M',8); [p(c+i,152-round(6*math.sqrt(max(0,1-(i/16)**2)))+2,'m') for i in range(-15,16)]
    PESO.append((c,F(11),66))
    # viga e cima cheia
    viga_velha(c-70,c+69,107,2,14,10,'6','!','5'); x=c-66
    livro_(c-62,106,5); livro_(c-57,106,9); pote_(c-42,107,33); caveira_(c-32,108,3); vela_(c-10,108,9,31); garrafa_(c+2,108,52); pote_(c+16,108,57,('m','N','M')); poe(CANECA,c+26,99); caveira_(c+42,107,1,True)
    escudo_(c-13,56,9,('@','J','#'),3); lanca_(c-32,52,c+26,94,0); lanca_(c+31,50,c-27,94,1)
def varal_meias():
    # roupa secando
    corda_(1104,72,1140,82); corda_(1140,82,1184,74)
    pano_(((1108,76),(1130,81),(1131,122),(1124,116),(1115,125),(1107,118)),('m','N','M'),12,(((1118,82),(1115,120),(1122,118)),))
    for x,y,co in((1138,84,('4','C','3')),(1153,83,('J','l','@'))): bloco_(poli((x,y),(x+8,y),(x+8,y+17),(x+13,y+21),(x+12,y+25),(x+3,y+25),(x,y+19)),*co,x,(1,2),1)
    for x,y in((1111,73),(1126,76),(1141,79),(1156,77)): poe('DDD\nD4D\nD3D\nDDD',x,y)
def banco_guarda():
    barril_(1118,199,29,37,41); poe(CANECA,1112,154); tabua_(1132,181,1168,179,6,'2','3','1',5,1); tabua_(1137,186,1135,199,5,'2','3','1',6); tabua_(1160,186,1163,199,5,'2','3','1',7); poe(LIVRO_AB,1138,172); PESO.extend(((1118,F(13),18),(1150,F(13),20)))
def lenha_guarda():
    for k,(x,y) in enumerate(((1298,197),(1311,198),(1324,197),(1304,188),(1318,189),(1311,180))): U=E(x,y-5,7,5); bloco_(U,('3','4','3')[k%3],'4','2',k,o='D'); [p(*q,'2') for q in E(x,y-5,4,3)-E(x,y-5,3,2)]; p(x,y-5,'1')
    PESO.append((1311,F(12),20))
def armas_guarda():
    A_=poli((1332,120),(1374,117),(1376,124),(1332,127)); lanca_(1338,72,1344,197,0); lanca_(1350,84,1351,197,1); lanca_(1363,66,1358,197,0); bloco_(A_,'2','3','1',90,grosso=1); tabua_(1330,176,1376,179,6,'2','3','1',91,1); escudo_(1340,162,12,('M','m','P'),4); escudo_(1322,168,15,('2','3','1'),0); barril_(1366,201,22,25,55); folha_velha(1318,84,16,22,15); folha_velha(1306,96,13,17,18)
    PESO.append((1350,F(14),26))
def sala26():
    global LUZES,PESO,JAN,CLIMA,brasa_m,fundo_m,CLIMA_X,BRASA
    comeca('2.6'); CLIMA='chapada'; LUZES=[]; PESO=[]; JAN=[]; brasa_m=np.zeros((H,W),bool)
    vao(0,W,24,186,238,7,(),()); moldura(); piso_velho(1,W-1,('ZwW','ZwW','Ww'+'P','Mm'+'P','ZxW'),6)
    for x in range(W): p(x,LAB,'x'); p(x,LAB+1,'w'); p(x,LAB+2,'w'); p(x,LAB+3,'P')
    parede_velha(1,338,'marrom',21); lambri(1,338,'1','2','k',3)
    parede_velha(352,654,'verde',34,24,186,.1)
    parede_velha(668,1088,'roxo',45,24,186,.2)
    parede_velha(1102,W-14,'posto',57); lambri(1102,W-14,'5','I','0',9)
    gasto_(6,40); arco_velho(352,654,40,'ZwW',4); arco_velho(668,1088,52,'M5P',9,(9,)); fundo=[l[:] for l in g]
    viga_velha(0,338,25,4,2,9,'1','2','k'); tabua_(14,30,44,24,6,'1','2','k',5); viga_velha(1102,W-14,25,3,12,9,'1','2','k')
    pilar_velho(338,5,('ZwW','WZP','MmP')); pilar_velho(654,6,('ZwW','M5P','WZP')); pilar_velho(1088,8,('M5P','5I0','ZwW'))
    varal_panos(); botica_velha(); porta_gasta(362,88); exec(JANELA,dict(globals(),cx=604,yj=50)); JAN.append((604,50)); hera(550,24,(8,13,6,9,3)); carroca(434); escada_velha(); trapo_real(); desmoronado(); rei(); lareira(); varal_meias(); banco_guarda(); lenha_guarda(); armas_guarda()
    nichos,par=acha_nichos(D_['parede'])
    for i,b in enumerate(par): bloco(*b,30+i)
    for x,y in nichos: nicho_velho(x,y)
    for i,b in enumerate(D_['buracos']): buraco(*b,90+i)
    suja(Q(0,12,W,24)|Q(0,243,W,255),14,1.15,9,3); suja(Q(430,26,538,66),15,1.2,9,4)
    fundo_m=np.array([[a==b for a,b in zip(u,v)] for u,v in zip(fundo,g)])
    saida(W); z=(0,24,W-14,238); fs=[(x,y,r,f,z) for x,y,r,f in LUZES]+[(W-2,200,34,.7,(W-70,24,W-14,238))]
    CLIMA_X=[(0,(.70,.55,.60)),(300,(.66,.55,.62)),(380,(.46,.66,.66)),(600,(.46,.62,.74)),(720,(.62,.50,.78)),(1050,(.62,.48,.74)),(1140,(.72,.54,.56)),(W,(.72,.54,.54))]; BRASA=((2.35,1.85,.86),(1.55,.98,.50))
    termina('2.6',fs,JAN,PESO,[(0,W)],[])
SALAS['2.6']=sala26
