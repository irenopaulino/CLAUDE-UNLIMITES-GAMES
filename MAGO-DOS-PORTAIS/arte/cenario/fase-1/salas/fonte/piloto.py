# 2.6, primeira tela: a botica do castelo, montada no vao do corredor. Pecas grandes desenhadas para esta sala.
def troca(o,a,b): return o.translate(str.maketrans(a,b))
GARRAFA='''
....DDDD....
....D67D....
....DDDD....
....DGgD....
....DgHD....
....DgHD....
...DDgHDD...
..DGggHHhD..
.DGgggHHhhD.
.DGggHHHhhD.
.DDDDDDDDDD.
.DcccccccbD.
.DcJJcJcCbD.
.DccccccCbD.
.DDDDDDDDDD.
.DGgggHHHhD.
.DGGggHHHHD.
.DGGgggHHHD.
..DDDDDDDD..'''
GARRAFA2=troca(GARRAFA,'GgHhJ','OoYfD'); GARRAFA3=troca(GARRAFA,'GgHhJ','AaznD'); GARRAFA4=troca(GARRAFA,'GgHhJ','RrSsm')
POTE_P='''
...DDDDDDDDD...
..DbCcccccCbD..
.DbCcccccccCbD.
.DDCcCcccCcCDD.
...DDDDDDDDD...
...D3344443D...
..DDDDDDDDDDD..
.DOooooYYYYYoD.
DOoooooYYYYYYoD
DOooDDDDDDDYYoD
DOooDcccccDYYoD
DOooDcGcGcDYYoD
DOooDcGgGcDYYoD
DOooDccgccDYYoD
DOooDDDDDDDYYoD
DOOoooooYYYYYoD
.DOOoooooYYYoD.
..DDDDDDDDDDD..'''
POTE_A=troca(POTE_P,'OoY','Aaz'); POTE_V=troca(POTE_P,'OoYGg','RrSMm'); POTE_J=troca(POTE_P,'OoYGgCcb','GgHrS443')
FRASCAO='''
......DDDD......
......D78D......
.....DDDDDD.....
......DmnD......
......DNnD......
.....DDNnDD.....
....DmNnnnED....
...DmNNnnnnED...
..DmNNnnnnnEED..
.DDDDDDDDDDDDDD.
.DrSSSSSSSssSSD.
DRrSSSSSSssssSSD
DRrrSSSSSSssSSSD
DRrrSSSjSSSSSSSD
.DRrrSSSSSSSSSD.
.DRRrrrSSSSSSrD.
..DDRRrrrrrrDD..
....DDDDDDDD....'''
FRASCAO2=troca(FRASCAO,'RrSsj','GgHhd'); FRASCAO3=troca(FRASCAO,'RrSsj','AaznE')
LIVROS_P='''
.DDDD.......................
DrSSSDDDD........DDDDD......
DrSSSDgHHDDDDDDDDDAazD......
DrYYSDgHHD56677DDDAazDDDD...
DrSSSDcCcD56677D.DAazDJjJD..
DrSSSDcCcD5DDD7D.DYYYDJjJD..
DrSSSDgHHD56677D.DAazD.DJjJD
DrSSSDgHHD5DDD7D.DAazD.DJjJD
DrYYSDgHHD56677D.DYYYD.DYYYD
DrSSSDgYYD56677D.DAazD..DJjD
DrSSSDgHHD56677D.DAazD..DJjD
DRrrrDGggD55666DDDAAaDDDDJJD
DDDDDDDDDDDDDDDDDDDDDDDDDDDD'''
LIVROS_D='''
...DDDDDDDDDDDDDDDDD.
..DgHHHHHHHHHHHHHHHD.
..DGDCCcccccccccccDD.
..DGggggggggggggggD..
.DDDDDDDDDDDDDDDDDDD.
DrSSSSSYYSSSSSSSSSSSD
DRDccccccccccccccccD.
DRrrrrrrrrrrrrrrrrrrD
DDDDDDDDDDDDDDDDDDDDD
.DAazzzzzzzzzzYYzzD..
.DADbCccccccccccccD..
.DAAaaaaaaaaaaaaaaD..
.DDDDDDDDDDDDDDDDDD..'''
CAVEIRA_P='''
....DDDDDDDDD....
..DDbCCccccccDD..
.DbCCccccccccccD.
.DbCccccccccccCD.
DbCCcccccccccccCD
DbCCcccccccccccCD
DbCDDDDcccDDDDcCD
DbDDDDDDcDDDDDDCD
DbDDDoDDcDDoDDDCD
DBDDDDDCcCDDDDDCD
.DbDDDbCDCbDDDCD.
.DBbCCCDDDCCccCD.
..DBbCcccccccCD..
...DbDCDCDcDCD...
...DBDbDCDCDCD...
....DDDDDDDDD....'''
PLANTA='''
......DDD....DDD....
.DDD.DHhDDDDDHhHD...
DHhhDDHhD.DgHhHDDDD.
DGHhHDgHDDgHHDDHhhHD
.DDGHHDgHDgHDDHHhDD.
...DDGHDgDgHDgHHD...
DDD..DGHDDgDgHDDDDD.
DHhDDDDGHDgDgHDHhhHD
.DGHhHDDgHDgHDgHHDD.
..DDGHHHDgDgDHDDD...
....DDDDDDDDDDDD....
...DLLLLLLyyyyLLD...
...DDDDDDDDDDDDDD...
....DlLLLLLLyyLD....
....DlDLDLDLDyLD....
....DlLDLDLDLyLD....
.....DlLLLLLyLD.....
.....DllLLLLLLD.....
......DDDDDDDD......'''
CAIXA_P='''
.DDDDDDDDDDDDDDDD.
D8777777777777777D
DDDDDDDDDDDDDDDDDD
D56666666666666D7D
D566DDDDDDD6666D6D
D56DcccccccD666D6D
D56DcDDcDccD666D6D
D56DccccccCD656D6D
D566DDDDDDD6666D6D
D55566655666655D5D
DDDDDDDDDDDDDDDDDD'''
COGU='''
.....DDDDDD.......
...DDSSssSSDD.....
..DrSccSSSScSD....
.DrSSccSScSSSSD...
.DrSSSSSSccSScD...
.DDDDDDDDDDDDDD...
....DbCccD..DDDDD.
....DbCccD.DrSScSD
....DbCccDDDDDDDDD
...DDbCcccD..DCcD.
...DbbCCccD.DDCcD.
...DDDDDDDDDDDDDD.'''
BALANCA='''
................DDD................
................DYD................
...............DDYDD...............
.DDDDDDDDDDDDDDDYYYDDDDDDDDDDDDDDD.
DOooooooYYYYYYYYYfYYYYYYYoooooooooD
.DDDDDDDDDDDDDDDoYoDDDDDDDDDDDDDDD.
.D4D4D.........DDYDD.........D4D4D.
.D4.D4D.........DYD.........D4.D4D.
D4D..D4D........DYD........D4D..D4D
D4D..D4D........DYD........D4D..D4D
D4....D4D.......DYD.......D4D....4D
DDDDDDDDD.......DoD......DDDDDDDDDD
DOoYYYYoD.......DoD......DOooYYYYoD
.DOooooD........DoD.......DOooooOD.
..DDDDD........DDoDD.......DDDDDD..
..............DOooYoD..............
............DDOooooYYDD............
............DDDDDDDDDDD............'''
PILAO='''
............DDD..
...........DtTD..
..........DtTD...
.........DtTD....
.DDDDDDDDtTDDDDD.
DqTTTTTDtTDTttttD
DDDDDDDDDDDDDDDDD
.DqTTTTTTTTttttD.
.DqqTTTTTTTTttTD.
..DqqTTTTTTTTTD..
...DDqqTTTTTDD...
....DDqTTTtDD....
...DqqTTTTtttD...
...DDDDDDDDDDD...'''
LIVRO_AB='''
..DDDDDDDDDD.DDDDDDDDDD..
.DccccccccccDccccccccccD.
.DcJJJcJJJccDcGGcccJJcCD.
.DccccccccccDcGgGccccccD.
DccJJcJJJJccDccGccJJJJcCD
DcccccccccccDcccccccccccD
DcJJJJcJJcccDcJJJcJJJJcCD
DbCCCCCCCCCCDbCCCCCCCCCCD
DrRRRRRRRRRRDRRRRRRRRRRrD
DDDDDDDDDDDDDDDDDDDDDDDDD'''
SACO_AB='''
.......DSsSD....DDD........
....DDDSscSSDDDDHhHD.DDD...
...DSsSDDDDDDSsSDHHDDSsSD..
..DDDDDDCcDDSscsSDDDSscsSD.
.D3444DCcDDDDDDDDDDDDDDDDDD
D344444444DDCcD4444DCcD444D
D3333444443DDDD3444DDDD433D
.DDDDDDDDDDDDDDDDDDDDDDDDD.
..D223333333334444444443D..
.D22333333333344434444443D.
.D22333323333334434444443D.
D2232333332333333444444443D
D2233333333333334444444443D
D2223333333332333444444443D
D2222333333333333344444433D
.D22223333333333333444433D.
.DD222223333333333333333DD.
...DDDDDDDDDDDDDDDDDDDDD...'''
LAMPIAO_P='''
.......DDD.......
......DN.nD......
......DN.nD......
.......DDD.......
.....DDDDDDD.....
...DDmNNNnnnDD...
..DMmmNNNNnnnnD..
.DDDDDDDDDDDDDDD.
..DNDooooooooDnD.
..DNDoYYYYYYoDnD.
..DNDoYYYYYYoDnD.
..DNDoYYYYYYoDnD.
..DNDoYYYYYYoDnD.
..DNDoYYYYYYoDnD.
..DNDoYYYYYYoDnD.
..DNDoYYYYYYoDnD.
..DNDooYDDYooDnD.
.DDDDDDDDDDDDDDD.
.DMmmmNNNNNnnnND.
..DDDDDDDDDDDDD..'''
VELA_P='''
...DD...
.DDcDDD.
.DcccCD.
.DccCbD.
DDcccbD.
DcccCbDD
DcCccbcD
DDDccbDD
DmNNNNnD
.DDDDDD.'''
ALHO='''
....D3D....
....D4D....
..DDD3DDD..
.DbCcDbCcD.
.DBbCDBbCD.
..DDD4DDD..
.DbCcDbCcD.
DDbCCDbCCDD
DbCcDDDbCcD
DBbCD4DBbCD
.DDDD3DDDD.
..DbCcDDD..
..DBbCcD...
...DDDD....'''
BALDE_P='''
....DDDDDDDDDDDD....
...DN..........nD...
..DN............nD..
..DN............nD..
.DDDDDDDDDDDDDDDDDD.
D5KKKKKKKKKKKKKKKK7D
.DDDDDDDDDDDDDDDDDD.
.D55D666D666D667D7D.
.D55D666D666D667D7D.
.DMmmmmNNNNNNNNnnnD.
.DDDDDDDDDDDDDDDDDD.
..D55D66D666D67D7D..
..D55D66D666D67D7D..
..DMmmmNNNNNNnnnnD..
..DDDDDDDDDDDDDDDD..
...D55D66D66D67D7D..
...DDDDDDDDDDDDDD...'''
BARRIL_G='''
........DDDDDDDDDDDDDD........
.....DDD66667777777777DDD.....
...DD566D66667D77777D7777DD...
..D55666D66667D77777D777777D..
..DDD566D66666D66777D7777DDD..
..D55DDDDDDDDDDDDDDDDDDDD77D..
.DMmmmmNNNNNNNNNNNNNNNnnnnnnD.
.DMMmmmmmNNNNNNNNNNNNNNNnnnND.
.DDDDDDDDDDDDDDDDDDDDDDDDDDDD.
.D55D5666D6666666D66667D6777D.
D555D5666D6666666D66667D67777D
D555D5666D6666666D66667D67777D
D555D5666D66DD666D66667D67777D
D555D5566D6D55D66D66667D66777D
D555D5666D66DD666D66677D66777D
D555D5666D6666666D66667D66777D
D555D5666D6666666D66667D67777D
D555D5566D6666666D66667D67777D
.D55D5666D6666666D66667D6777D.
.DDDDDDDDDDDDDDDDDDDDDDDDDDDD.
.DMmmmmNNNNNNNNNNNNNNNnnnnnnD.
.DMMmmmmmNNNNNNNNNNNNNNNnnnND.
.DDDDDDDDDDDDDDDDDDDDDDDDDDDD.
..D55D566D666666D66666D6677D..
..D55D556D666666D66666D6677D..
..DD5D556D566666D56666D666DD..
...DDDDDDDDDDDDDDDDDDDDDDDD...'''
def ramo(x,y,cs,seed,n=17):
    """maco de erva pendurado de cabeca para baixo"""
    R=random.Random(seed); a,b,c=cs; S=set()
    for j in range(n): l=1+round(5*math.sin(min(1,(j+1)/n*1.15)*math.pi*.86)**.7); S|={(x+i+(j//5)%2,y+5+j) for i in range(-l,l)}
    for j in range(6): p(x-1,y+j,'D'); p(x,y+j,'4'); p(x+1,y+j,'D')
    linha_fora(S)
    for q in S: p(*q,b)
    pincel(S,a,6,seed,(4,9),True); pincel(S,c,3,seed+1,(3,6),True); pincel(S,'D',1,seed+4,(3,5),True); S=lasca(S,seed,1)
    ret(x-3,y+6,x+3,y+8,'S')
def folha_papel(x,y,w,hh,seed,vira=1):
    """papel com a ponta virada e linhas tortas"""
    S=poli((x,y+1),(x+w,y),(x+w-1,y+hh-5*vira),(x+w-6*vira,y+hh),(x+1,y+hh-1)); linha_fora(S); R=random.Random(seed)
    for q in S: p(*q,'c')
    for j in range(4,hh-4,3):
        for i in range(R.randint(2,4),w-R.randint(3,7)):
            if (i*3+j)%7: p(x+i,y+j,'I')
    if vira:
        for k in range(5):
            for i in range(5-k): p(x+w-6+i,y+hh-5+k,'b')
    p(x+w//2,y+1,'S'); p(x+w//2,y+2,'r')
def pedras_(lista):
    """pedra a mostra em blocos, no traco da tela 1"""
    for x,y,w,hh,claro in lista: seixo(random.Random(x*7+y),x,y,w,hh,claro)
def nicho_velho(x,y):
    """vao cavado na parede: verga de madeira velha, soleira e quinas de pedra lascada"""
    sala_m[y:y+42,x:x+108]=False
    ret(x,y,x+108,y+42,'D'); ret(x+10,y+10,x+98,y+32,'P')
    for k,b in enumerate(range(y+14,y+32,7)):              # fundo do vao, tijolo no escuro
        for q in range(x+10-(k%2)*8,x+98,17):
            for i in range(max(x+11,q+1),min(x+97,q+13)):
                if (i*5+k)%7: p(i,b,'W')
    ret(x+10,y+10,x+98,y+13,'D')
    def pedra_(x0,y0,x1,y1,s):
        S=lasca(Q(x0,y0,x1,y1),s,2)|Q(x0+2,y0+1,x1-2,y1-1); bloco_(S,'Z','x','W',s,(1,2),o=None); p(x1-2,y0+1,'x'); p(x1-2,y0+2,'w')
    a=x+1
    for k,w in enumerate((24,31,20,30)): b=min(x+107,a+w); pedra_(a,y+33+(k==1),b,y+41,k+x); a=b+1
    for q in(x+1,x+99):
        for k,(a,b) in enumerate(((10,17),(18,24),(25,32))): pedra_(q,y+a,q+8,y+b,q+k)
    tabua_(x-3,y+1,x+110,y+2,7,'6','7','5',x); ret(x-3,y+9,x+111,y+10,'D')
    for q in(x+3,x+99): ret(q,y+1,q+4,y+9,'D'); ret(q+1,y+2,q+3,y+8,'m'); p(q+1,y+2,'N')
def toldo(x0,x1,y0,x2,x3,y1):
    """toldo de lona listrada: panos caidos, remendo e barra em bicos tortos"""
    n=13; R=random.Random(5); linha_fora(poli((x0,y0),(x1,y0-2),(x3,y1),(x2,y1+2)),'D',1)
    for k in range(n):
        a,b=x0+(x1-x0)*k/n,x0+(x1-x0)*(k+1)/n; c,d=x2+(x3-x2)*k/n,x2+(x3-x2)*(k+1)/n; cor,cl,es=(('a','z','A'),('C','c','b'))[k%2]; bico=R.choice((8,9,11,7))
        S=poli((round(a),y0-1),(round(b)-1,y0-1),(round(d)-1,y1+2),(round(c),y1+2))|poli((round(c),y1+2),(round(d)-1,y1+2),(round(d)-3,y1+bico),((round(c)+round(d))//2,y1+bico+3),(round(c)+2,y1+bico))
        for q in S: p(*q,cor)
        pincel(S,es,2,k+3,(6,15),True); pincel(S,cl,1,k+9,(5,10),True)
        for x,y in sorted(S):
            if (x,y+1) not in S: p(x,y+1,'D'); p(x,y,es)
            if y>y1+2 and (x+1,y) not in S: p(x+1,y,'D')
        for j in range(y0,y1+3):
            if j%9: p(round(d+(b-d)*(y1+2-j)/(y1+3-y0)),j,'D')
    for x in range(x2,x3+1):
        if x%7: p(x,y1+1,'D')
    S=poli((x2+52,y1-14),(x2+70,y1-16),(x2+72,y1-4),(x2+54,y1-2)); bloco_(S,'I','l','5',3,fio=False)
    for x,y in((x2+50,y1-12),(x2+56,y1-17),(x2+64,y1-18),(x2+73,y1-13),(x2+74,y1-7),(x2+60,y1),(x2+67,y1-1)): p(x,y,'c'); p(x+1,y,'c')
    tabua_(x0-6,y0-6,x1+7,y0-9,6,'6','7','5',9,1)
def corda_(x0,y0,x1,y1):
    n=max(abs(x1-x0),abs(y1-y0),1)
    for k in range(n+1): x=round(x0+(x1-x0)*k/n); y=round(y0+(y1-y0)*k/n); p(x-1,y,'D'); p(x,y,'4' if k%4<2 else '3'); p(x+1,y,'D')
def botica():
    """balcao cheio: prateleiras ao fundo, tampo claro no meio, sacos e baldes na frente"""
    D0,D1=104,302; R=random.Random(12)
    ret(D0,60,D1,168,'D')
    for x in range(D0,D1,13): S=Q(x+1,60,min(D1,x+12),168); [p(*q,'5') for q in S]; pincel(S,'D',4,x,(6,22),True)
    for y,xs in((95,((109,14),(127,8),(150,18),(174,9),(190,12),(214,10),(232,16),(252,8),(268,20),(289,9))),(126,((108,10),(131,16),(156,9),(178,14),(208,16),(238,9),(256,14),(284,14)))):
        for x,w in xs: hh=R.randint(17,25); ret(x,y-hh,x+w,y,'D'); ret(x+1,y-hh+4,x+w-1,y,R.choice('MIRB')); ret(x+w//2-2,y-hh-3,x+w//2+2,y-hh+4,'D')
    def fila_(b,itens):
        for x,o in itens: poe(o,x,b-ALT(o)+1)
    fila_(94,((108,POTE_A),(122,GARRAFA2),(133,GARRAFA),(145,LIVROS_P),(172,CAVEIRA_P),(208,FRASCAO),(224,GARRAFA3),(236,POTE_P),(252,LIVROS_D),(275,FRASCAO2),(288,GARRAFA4)))
    tabua_(D0-2,95,200,96,4,'6','7','5',3); tabua_(203,97,D1+2,95,4,'6','7','5',4)
    fila_(125,((107,LIVROS_P),(136,FRASCAO3),(153,POTE_V),(170,GARRAFA),(182,CAIXA_P),(208,GARRAFA4),(220,GARRAFA2),(233,CAVEIRA_P),(251,POTE_J),(267,LIVROS_P)))
    poe(COGU,183,103); tabua_(D0-2,127,200,125,4,'6','7','5',5); tabua_(203,126,D1+2,127,4,'6','7','5',6)
    fila_(158,((108,FRASCAO2),(125,POTE_P),(141,GARRAFA3),(208,POTE_A),(224,LIVROS_D),(247,GARRAFA2),(262,FRASCAO),(279,POTE_V)))
    tabua_(199,60,200,160,5,'6','7','5',7); folha_papel(192,99,14,17,3); folha_papel(286,128,12,14,4)
    tabua_(94,58,92,168,9,'6','7','5',8,1); tabua_(301,57,304,168,9,'6','7','5',9,1)
    toldo(98,306,46,82,322,66)
    for x,cs,n in((112,'GgH',18),(126,'248',14),(270,'GHh',16),(286,'RJj',14)): ramo(x,74,cs,x,n)
    poe(ALHO,243,75)
    top=poli((88,160),(318,158),(326,173),(80,175)); linha_fora(top,'D',1); [p(*q,'F') for q in top]
    pincel(top,'y',10,2,(7,24)); pincel(top,'7',16,3,(5,20)); pincel(top,'L',7,8,(3,9))
    for x in(119,166,214,263,301):
        for j in range(159,175):
            if j%5: p(x+(j-160)//7*(1 if x>200 else -1),j,'L')
    bloco_(lasca(poli((79,176),(327,174),(327,181),(79,183)),4,9),'6','7','5',11,(3,4),1)
    ret(86,184,322,213,'D')
    for k,x in enumerate(range(87,320,15)):
        S=Q(x,184+(k%3==1),min(321,x+14),211-(k%4==2)*2); [p(*q,'g') for q in S]; pincel(S,'G',4,k,(6,20),True); pincel(S,'D',1,k+5,(4,12),True); pincel(S,'H',1,k+8,(3,8),True)
        if k in(2,3,7,11,12):                              # tinta descascada
            q=lasca(E(x+7,197+(k%2)*6,4,5),k,4)&S; [p(*u,'6') for u in q]; pincel(q,'5',2,k,(3,6),True)
    for x in(80,162,243,318): tabua_(x,183,x+(1 if x<200 else -1),212,8,'6','7','5',x,1); ret(x-1,186,x+9,191,'D'); ret(x,187,x+8,190,'m'); ret(x,187,x+8,188,'N')
    tabua_(80,209,326,210,5,'5','6','D',31,1)
    poe(BALANCA,92,146); poe(LIVRO_AB,182,157); poe(PILAO,160,152); poe(PLANTA,296,147); poe(CAVEIRA_P,239,154); poe(VELA_P,274,150); fogo('vela',277,150,26,.6); folha_papel(222,165,15,16,6); folha_papel(140,168,12,18,8)
    poe(COGU,128,152)
    corda_(200,72,200,81); poe(LAMPIAO_P,192,80); fogo('lampiao',200,96,82,1.12); LUZES.append((204,216,62,.42))
    poe(BARRIL_G,308,F(30)-26); poe(CANECA,317,F(4)-10)
    poe(SACO_AB,76,F(35)-17); poe(BALDE_P,284,F(38)-16); PESO.append((200,F(25),118)); PESO.append((322,F(29),16)); PESO.append((90,F(34),15)); PESO.append((294,F(37),11))
def porta_velha(x,y,w=66):
    """porta larga pregada com tabuas: ninguem passa ali ha anos"""
    c=x+w//2; S={(i,j) for i in range(x-9,x+w+9) for j in range(y-10,F(3)) if j>=y+6 or math.hypot((i-c)/(w/2+9),(j-y-6)/16)<=1}; V={(i,j) for i in range(x,x+w) for j in range(y,F(3)) if j>=y+8 or math.hypot((i-c)/(w/2),(j-y-8)/9)<=1}
    linha_fora(S,'D',1); [p(*q,'Z') for q in S]
    for b in range(y+4,F(3),13):
        for i,j in S:
            if (i,j) in V: continue
            if j==b: p(i,j,'D')
            elif j==b+1 and i%7: p(i,j,'x')
            elif j==b-1: p(i,j,'W')
    for k in range(7):
        u=-2.7+k*.38
        for r in range(1,10): p(round(c+math.cos(u)*(w/2+r)),round(y+8+math.sin(u)*(9+r)),'D')
    linha_fora(V); [p(*q,'A') for q in V]
    for k,q in enumerate(range(x,x+w,11)):
        u={z for z in V if q<=z[0]<q+10}; pincel(u,'M',5,k,(8,26),True); pincel(u,'a',2,k+4,(5,14),True)
        for j in range(y,F(3)):
            if (q+10,j) in V: p(q+10,j,'D')
    for b in(y+22,F(-18)): bloco_(Q(x+1,b,x+w-6,b+5),'m','N','M',b)
    poe('.DDDD.\nDnNNmD\nDND.DD\nDmmmMD\n.DDDD.',x+w-14,y+46)
    tabua_(x-10,y+30,x+w+8,y+52,9,'6','7','5',2,1); tabua_(x-7,y+66,x+w+9,y+48,9,'l','L','5',3,1); folha_papel(x+22,y+34,19,24,5)
FOLHA=('.DD.DD.\nDHhDHhD\nDgHHHgD\n.DgHgD.\n..DGD..\n...D...','.DDDD.\nDhHHgD\nDHggGD\n.DgGD.\n..DD..')
FOLHA+=('.DD.\nDHgD\nDgGD\n.DD.','..DD.\n.DhHD\nDHggD\nDgGD.\n.DD..','.DDD..\nDGgHD.\n.DGggD\n..DDD.')
def hera(x,y,ns):
    """hera que entrou pela rachadura: ramos finos, folha por folha"""
    for k,n in enumerate(ns):
        a=x+k*8; R=random.Random(k+x)
        for j in range(n*6): p(a+round(2*math.sin(j/7+k)),y+j,'G'); p(a+1+round(2*math.sin(j/7+k)),y+j,'D')
        for j in range(n): poe(FOLHA[R.randrange(5)],a-3+R.randint(-4,3),y+j*6+R.randint(-2,1),R.random()<.5)
def pano(x,y,w,hh,cor,claro,escuro,seed):
    """pano grande no varal, dobrado e puido"""
    R=random.Random(seed); S=set()
    for i in range(w):
        t=y+round(2*math.sin(i/w*math.pi)); b=y+hh+round(3*math.sin(i/5+seed))-(R.randint(1,3) if R.random()<.15 else 0); S|={(x+i+round((j-t)*(.05 if seed%2 else -.05)),j) for j in range(t,b)}
    S=lasca(S,seed,4); linha_fora(S,'D',1); [p(*q,cor) for q in S]
    for i,c,n in((w*.24,escuro,3),(w*.55,claro,2),(w*.74,escuro,4)):
        for j in range(4,hh-4+n):
            for k in range(n+(j>hh*.5)):
                q=(x+round(i+math.sin(j/11+seed)*1.5)+k,y+j)
                if q in S and (j+k*3)%23: p(*q,c)
    for i in range(x-1,x+w+1):
        if (i,y+hh-9) in S and i%6: p(i,y+hh-9,claro)
    for q in(x+3,x+w-5): poe('DDD\nD7D\nD7D\nD6D\nDDD',q,y-2)
def caixote_(x,y,w,hh,seed,cor='6',cl='7',es='5'):
    """caixote de tabua, torto, com travessa"""
    S=lasca(poli((x,y+1),(x+w,y),(x+w-1,y+hh),(x+1,y+hh)),seed,2); bloco_(S,cor,cl,es,seed,grosso=1)
    for b in range(y+7,y+hh-3,7):
        for i in range(x+1,x+w):
            if i%11: p(i,b,'D')
            if (i+b)%7<4 and i<x+w-3: p(i,b+1,cl)
    for q in(x+1,x+w-6): bloco_(Q(q,y+1,q+5,y+hh),cor,cl,es,seed+q,pe=True)
    tabua_(x+6,y+hh-6,x+w-7,y+3,4,cor,cl,es,seed+3)
def anfora(x,b,cor='g',cl='H',es='G',c2='4'):
    """vaso grande, gargalo lascado"""
    S=lasca(E(x,b-15,12,12)|Q(x-6,b-4,x+7,b+1)|Q(x-5,b-36,x+6,b-24)|Q(x-8,b-38,x+9,b-35),x,2); linha_fora(S,'D',1); [p(*q,cor) for q in S]
    for q in S:
        if q[0]<x-5 and q[1]>b-27 or q[1]>b-6: p(*q,es)
        if x+4<q[0]<x+8 and b-23<q[1]<b-13: p(*q,cl)
        if b-19<=q[1]<=b-14: p(*q,'D' if q[1] in(b-19,b-14) else c2 if q[0]>x-6 else '3')
    for k in range(9): u=round(3*math.sin(k/8*math.pi)); p(x-9-u,b-33+k,'D'); p(x+10+u,b-33+k,'D'); p(x-8-u,b-33+k,cor); p(x+9+u,b-33+k,cl)
def tralha(x):
    """carga esquecida debaixo do nicho: caixotes, bau, rolo de pano, garrafas"""
    b=F(9); caixote_(x,b-33,38,33,2); caixote_(x+42,b-27,33,27,3,'2','3','1'); pousa(BAU,x+76,b); caixote_(x+7,b-60,29,25,5,'2','3','1')
    S=poli((x+36,b-40),(x+72,b-43),(x+75,b-30),(x+69,b-13),(x+63,b-29),(x+52,b-31),(x+47,b-18),(x+39,b-29)); bloco_(S,'J','s','r',4,(2,4),1,True)
    poe(FRASCAO2,x+44,b-58); poe(POTE_P,x+60,b-59); poe(LIVROS_D,x+78,b-26); poe(CAVEIRA_P,x+13,b-76); PESO.append((x+50,b,48))
def roda_quebrada(cx,cy,r):
    A_=E(cx,cy,r,r)-E(cx,cy,r-4,r-4)-poli((cx+4,cy-r-2),(cx+r+2,cy-r),(cx+r,cy-6),(cx+6,cy-r+5))
    for k in(0,1,2,3,5): u=k*math.pi/3+.3; bloco_(T(cx,cy,round(cx+math.cos(u)*(r-3)),round(cy+math.sin(u)*(r-3)),3),'6','7','5',k)
    bloco_(A_,'6','7','5',9,grosso=1); bloco_(E(cx,cy,4,4),'m','N','M',3)
def piloto26():
    global LUZES,PESO,JAN,CLIMA,brasa_m
    comeca('2.6'); CLIMA='chapada'; LUZES=[]; PESO=[]; JAN=[]; FOGOS.clear(); brasa_m=np.zeros((H,W),bool); R=random.Random(26)
    vao(0,W,24,186,238,7,((0,338),(352,654),(668,1088),(1102,1386)),()); moldura()
    pedras_(((-6,96,24,15,0),(14,92,27,14,1),(2,108,30,15,1),(30,106,22,14,0),(-8,121,28,14,0),(18,121,32,15,1),(50,118,20,13,0),(8,135,26,13,0),(330,88,20,14,1),(62,58,22,13,0),(44,62,20,14,0)))
    pedras_(((432,122,26,13,0),(545,60,30,14,0),(560,73,26,13,1),(540,128,28,14,0),(566,130,30,15,1),(552,142,26,12,0),(620,106,24,14,0),(604,118,30,15,1),(632,119,26,14,0),(372,60,28,14,0),(398,58,24,13,0),(386,72,30,13,1)))
    pedras_(((700,90,28,14,0),(726,88,30,15,1),(712,103,32,14,1),(742,102,24,13,0),(1000,70,26,14,0),(1022,72,30,15,0),(1010,86,28,14,1),(1330,80,28,14,1),(1350,94,30,15,0),(1120,120,26,14,0)))
    matiz(8); pilar(338,24,186,5); pilar(654,24,186,6); pilar(1088,24,186,8)
    corda_(0,54,98,60); pano(3,56,25,62,'J','s','r',3); pano(31,58,21,46,'c','c','b',4); pano(55,59,26,70,'m','N','M',5); botica(); porta_velha(362,92,56); tralha(434); exec(JANELA,dict(globals(),cx=604,yj=52)); JAN.append((604,52)); hera(552,24,(9,12,7,10,5,3)); roda_quebrada(572,176,17); anfora(634,F(8)); poe(POTE_A,596,F(9)-17); PESO.append((580,F(9),24)); PESO.append((634,F(8),13))
    # segunda metade da sala: ainda com as pecas antigas
    tapecaria(842,58,104,86,5); estandarte(1176,60,48,'RR'); d_barris3(1212,R); d_armadura(1184,R); d_banco(1262,R)
    fogareu(1236,82,62,1.0)
    gasto_(6); nichos,par=acha_nichos(D_['parede'])
    for i,b in enumerate(par): bloco(*b,30+i)
    for x,y in nichos: nicho_velho(x,y)
    for i,b in enumerate(D_['buracos']): buraco(*b,90+i)
    saida(W); z=(0,24,W-14,238); fs=[(x,y,r,f,z) for x,y,r,f in LUZES]+[(W-2,200,34,.7,(W-70,24,W-14,238))]
    termina('2.6',fs,JAN,PESO,[(0,W)],[])
SALAS['2.6']=piloto26
