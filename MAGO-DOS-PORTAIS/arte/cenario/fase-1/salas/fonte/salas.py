# O que vai em cada sala. Lido por desenha.py.
def tapa_runas():
    for i,r in enumerate(D_['runa']): runa(*r,True,50+i,LAB if r[1]+r[3]==232 else None); sala_m[r[1]:LAB if r[1]+r[3]==232 else r[1]+r[3],r[0]:r[0]+r[2]]=False
    for i,r in enumerate(D_['apagada']): runa(*r,False,70+i,LAB if r[1]+r[3]==232 else None); sala_m[r[1]:LAB if r[1]+r[3]==232 else r[1]+r[3],r[0]:r[0]+r[2]]=False
def s11():
    """a tela aprovada, com o selo nas paredes e a passagem na direita"""
    global W
    comeca('1.1'); vao(18,238,24,186,238,9,((18,238),),((40,70,40),(212,84,34),(150,120,18),(60,150,26))); vao(260,480,24,186,238,9,((260,482),),((286,66,44),(392,120,52),(470,150,40)))
    moldura(); veste([(18,238),(260,466)],'Cela',None,3); tapa_runas()
    movel(ARMARIO,178,((29,(GAR,PILHA,OLHO,GAR)),(50,(LIVB,JAR))),((4,ROLOS),(18,JAR),(31,FRB),(42,CRA)))
    prateleira(37,110,54,((-1,CRA),(12,PILHA),(26,OLHO),(36,GAR),(43,COG))); janela(138,50); dias(97,104,2)
    corrente(100,60,3); corrente(54,60,2); poe(CAMA,21,FUNDO-10); poe(CAIXOTE,112,FUNDO-19)
    for x,y,o in((116,173,VELA2),(124,176,PILHA),(138,174,MORT)): poe(o,x,y-ALT(o))
    tapete(130,222,74); poe(CAIXA,60,217); poe(PILHA,58,210); papel(96,219,14,8,2,False); papel(86,225,14,8,6,False); poe(CRA,24,206); poe(ROLOS,106,207); poe(FRB,218,206); poe(OSSOS,28,FUNDO+36)
    movel(ESTANTE,262,((29,(OLHO,GAR,JAR,FRA,PILHA)),(51,(LIVA,LIVB,POT)),(73,(CRA,FRB,COG,GAR,OLHO)),(94,(CAIXA,ROLOS,LIVB,MORT))),((6,CRA),(20,ROLOS),(36,PILHA),(52,VELA2),(61,CRA)))
    poe(MESA,340,FUNDO-28); ym=176
    poe(PILHA,357,ym-21); poe(PAO,370,ym-15); poe(CANECA,384,ym-12); poe(CHAVES,398,ym-14); poe(MORT,411,ym-18); poe(GAR,419,ym-19); poe(LAMP,346,ym-19); papel(370,ym-7,13,6,5,False)
    poe(BAR,434,FUNDO-10); poe(CANECA,443,FUNDO-15); balde(277,FUNDO+36)
    gaiola(306,44); cartaz(347,88); poe('DDDD\nDnND\nDNmD\nDDDD',389,112); varal(336,403,57,5); tocha(384,86); papel(404,96,17,22,7); papel(411,112,15,17,9); papel(424,96,13,15,4); estandarte(436,60)
    musgo(20,FUNDO-1); musgo(263,FUNDO-1); fecha_kit(()); saida(480)
    poe(CAMA.translate(str.maketrans({'R':'M','r':'m','S':'N','s':'n','e':'N','Y':'2','8':'3','7':'3','o':'2'})),21,FUNDO-10)   # a cama do mago guarda a cor: coberta azul gasta, madeira sem brilho (vermelho machuca, dourado se usa)
    Z1,Z2=(18,24,238,238),(260,24,466,238)
    termina('1.1',[(391,96,78,1.30,Z2),(354,154,34,.75,Z2),(118,160,30,.70,Z1),(316,79,26,.65,Z2),LUZ_SAIDA()],[(138,50)],((65,206,48),(132,200,20),(207,197,30),(301,197,38),(385,206,44),(446,205,16),(277,222,10)),((18,238),(260,480)))
def s12():
    """corredor das celas vizinhas"""
    comeca('1.2'); vao(0,960,24,186,238,31,((0,208),(222,430),(454,700),(724,946)),((60,90,40),(190,70,30),(330,130,34),(560,80,44),(660,140,26),(800,70,36),(900,130,34)))
    moldura(); pilar(208,24,186,5)
    grade_cela(34,92,66,94,3,((12,OSSOS),)); teia(3,40); corrente(150,60,3); prateleira(126,122,48,((1,JAR),(15,PILHA),(30,CRA))); poe(BAR,176,FUNDO-20)
    tocha(258,86); papel(284,98,15,18,3); cartaz(306,84); poe(CAIXOTE,276,FUNDO-19); pousa(CAIXA,283,FUNDO-13); pousa(VELA2,300,FUNDO-13); corrente(366,60,2); estandarte(384,62); balde(350,FUNDO+18); poe(OSSOS,384,FUNDO+18)
    janela(530,50); grade_cela(596,92,66,94,8,((4,CRA),(40,CAIXA))); corrente(486,60,2); poe(CAMA,462,FUNDO-10); dias(558,112,2); poe(ROLOS,570,FUNDO+18); musgo(680,FUNDO-1)
    movel(ESTANTE,734,((29,(LIVB,OLHO,GAR,FRA)),(51,(CRA,JAR,PILHA,MORT)),(73,(LIVA,POT,COG)),(94,(ROLOS,CAIXA,LIVA))),((8,JAR),(24,PILHA),(44,CRA),(60,FRB)))
    tocha(838,86); varal(862,930,60,4); papel(870,104,15,18,6); papel(890,98,17,22,8); teia(925,40,True); poe(BAR,905,FUNDO-20)
    tapa_runas(); saida(960)
    Z1,Z2,Z3=(0,24,430,238),(454,24,700,238),(724,24,946,238)
    termina('1.2',[(265,96,78,1.30,Z1),(303,162,30,.6,Z1),(845,96,78,1.30,Z3),(958,200,30,.8,Z3)],[(530,50)],((190,200,16),(296,200,22),(505,206,48),(773,197,38),(918,200,16),(880,233,15),(350,204,11)),((0,430),(454,700),(724,946)))
def s12b():
    """dois andares: o corredor baixo e o vao por cima dele"""
    comeca('1.2B'); vao(0,584,24,106,128,41,((0,190),(204,390),(404,584)),((60,60,26),(300,70,26),(500,60,26)),14,18)
    vao(0,560,142,192,238,45,(),((80,160,24),(300,166,22),(480,160,24)),18); vao(584,1000,24,186,238,47,((584,785),(799,986)),((640,80,40),(740,140,30),(880,80,40),(960,140,30)))
    moldura(); pilar(785,24,186,5); 
    for x in(190,390): pilar_baixo(x)
    # em cima: deposito esquecido, meio no escuro
    teia(3,40); pousa(BAR,30,114); pousa(CAIXA,66,114); pousa(CRA,66,105); corrente(118,50,2); papel(150,72,15,18,3); pousa(CAIXOTE,226,116); pousa(PILHA,236,96)
    corrente(330,50,2); pousa(OSSOS,350,116); prateleira(424,72,48,((2,GAR),(12,OLHO),(24,JAR),(36,FRB))); pousa(BAR,520,114); teia(565,40,True)
    # embaixo: passagem estreita
    pousa(BAR,70,206); lanterna(150,143); pousa(OSSOS,186,210); balde(228,212); pousa(CAIXOTE,350,208); pousa(ROLOS,360,190); lanterna(430,143); pousa(BAR,500,206); pousa(CAIXA,474,208)
    # sala alta da direita
    janela(690,50); poe(CAMA,602,FUNDO-10); prateleira(724,112,48,((1,CRA),(15,COG),(28,PILHA))); dias(640,116,2)
    tocha(838,86); grade_cela(872,92,66,94,12,((8,OSSOS),)); poe(BAR,944,FUNDO-16); estandarte(806,58) if 0 else None; varal(862,944,56,5); poe(FRB,812,FUNDO+10); musgo(590,FUNDO-1)
    tapa_runas(); saida(1000)
    A1,A2,A3=(0,24,584,128),(0,142,560,238),(584,24,986,238)
    termina('1.2B',[(156,158,40,1.05,A2),(436,158,40,1.05,A2),(845,96,78,1.30,A3),(998,200,30,.8,A3)],[(690,50)],((84,206,16),(228,212,10),(370,208,20),(514,206,16),(646,206,46),(958,204,16)),((0,560),(584,986)))
def pilar_baixo(x):
    solido(x,24,x+14,110,x)
    for y in range(24,110): p(x,y,'D'); p(x+13,y,'D'); p(x+1,y,'w' if (y//7)%3 else 'Z')
    ret(x-3,102,x+17,110,'D'); ret(x-2,103,x+16,109,'Z'); ret(x-2,103,x+16,104,'x')
def lanterna(x,y):
    """lampiao de vela pendurado por corrente curta"""
    poe(LADO,x+5,y); poe(LAMP,x,y+4)
def s13():
    """pedra baixa: a masmorra afunda"""
    comeca('1.3'); vao(0,1200,24,186,238,61,((0,260),(590,820),(1120,1186)),((60,80,40),(200,130,34),(640,130,30),(770,70,36),(1150,90,30)))
    moldura(); 
    grade_cela(40,92,66,94,3,((10,OSSOS),)); tocha(130,86); papel(156,100,15,18,3); corrente(196,60,3); movel_baixo=0
    poe(CAIXOTE,170,FUNDO-19); pousa(PILHA,178,FUNDO-13); pousa(MORT,196,FUNDO-13); teia(241,40,True); poe(BAR,216,FUNDO-8) if 0 else None; balde(232,FUNDO+16)
    janela(622,62); tocha(752,86); cartaz(778,84); poe(BAR,790,FUNDO-16); pousa(OSSOS,610,FUNDO+22); corrente(806,60,1) if 0 else None; grade_cela(664,136,60,50,8) if 0 else None; poe(CAIXOTE,690,FUNDO-19); pousa(CAIXA,700,FUNDO-13); pousa(ROLOS,714,FUNDO-13)
    tocha(1144,86); poe(BAR,1130,FUNDO-10); musgo(1160,FUNDO-1); musgo(20,FUNDO-1)
    for i,b in enumerate(D_['parede']): bloco(*b,80+i)
    for i,b in enumerate(D_['buracos']): buraco(*b,90+i)
    TUN=[]
    for x in(285,400,515,845,965,1090): p(x+6,174,'N'); p(x+6,175,'D'); poe(LAMP,x,175); TUN.append((x+6,183,44,.95,(220,174,640,238) if x<600 else (780,174,1160,238)))
    for b in D_['plat']: plataforma(*b)
    saida(1200)
    A=(0,24,260,238); B=(590,24,820,238); E_=(1120,24,1186,238); K1=(0,174,590,238); K2=(590,174,1200,238)
    termina('1.3',[(137,96,78,1.30,A),*TUN,(759,96,78,1.30,B),(1151,96,70,1.2,E_),(1198,200,30,.8,E_)],[(622,62)],((190,200,20),(232,204,10),(709,200,20),(804,204,15),(1144,206,14)),((0,260),(260,590),(590,820),(820,1120),(1120,1186)))
SALAS={'1.1':s11,'1.2':s12,'1.2B':s12b,'1.3':s13}
