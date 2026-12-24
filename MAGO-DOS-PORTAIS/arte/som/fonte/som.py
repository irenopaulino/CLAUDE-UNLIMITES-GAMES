# Gera todo o som do jogo, do zero: python3 arte/som/fonte/som.py
# Precisa de numpy, scipy e ffmpeg. Saida em assets/som/. Nada baixado: tudo e conta.
# Tema: reino medieval. Pedra, ferro, madeira, corda, voz e magia; nada eletronico.
import os,sys,subprocess,wave
import numpy as np
from scipy.signal import butter,sosfilt,lfilter,fftconvolve
SR=22050; AQUI=os.path.dirname(os.path.abspath(__file__)); SAI=os.path.join(AQUI,'../../../assets/som'); os.makedirs(SAI,exist_ok=True)
R=np.random.default_rng(7)
def T(d): return np.arange(int(d*SR))/SR
def ruido(d): return R.standard_normal(int(d*SR))
def banda(x,a,b,o=2):
    if a<=20: s=butter(o,min(b,10900),'low',fs=SR,output='sos')
    elif b>=10900: s=butter(o,a,'high',fs=SR,output='sos')
    else: s=butter(o,[a,b],'band',fs=SR,output='sos')
    return sosfilt(s,x)
def cai(d,t60): return np.exp(-6.9*T(d)/t60)
def abre(x,ms=1.5):
    n=max(1,int(ms*SR/1000)); x=x.copy(); x[:n]*=np.linspace(0,1,n); return x
def fecha(x,ms=12):
    n=min(len(x),int(ms*SR/1000)); x=x.copy(); x[-n:]*=np.linspace(1,0,n); return x
def soma(*ps):
    """(som, comeco em s, ganho)"""
    n=max(int(i*SR)+len(x) for x,i,_ in ps); o=np.zeros(n)
    for x,i,v in ps: k=int(i*SR); o[k:k+len(x)]+=x*v
    return o
def modos(fs,ts,gs,d,torto=.002):
    t=T(d); return sum(g*np.sin(2*np.pi*f*(1+R.uniform(-torto,torto))*t+R.uniform(0,.6))*np.exp(-6.9*t/q) for f,q,g in zip(fs,ts,gs))
# ------------------------------------------------------------ materiais
def pedra(f=900,d=.09,peso=.5):
    """toque de pedra: estalo curto e corpo surdo"""
    e=banda(ruido(d),f*.6,f*2.6)*cai(d,.035); c=modos([f*.21,f*.34,f*.55],[.09,.06,.04],[1,.6,.35],d)
    return abre(e*.55+c*peso,.6)
def baque(f=70,d=.28,sujo=.4):
    t=T(d); g=np.sin(2*np.pi*(f*t+f*.9*.03*(1-np.exp(-t/.03))))*np.exp(-6.9*t/d); return abre(g+sujo*banda(ruido(d),60,420)*cai(d,d*.45),1.2)
def madeira(f=210,d=.22):
    return abre(modos([f,f*2.41,f*3.9,f*5.6],[.16,.09,.05,.03],[1,.55,.3,.15],d)+.35*banda(ruido(d),500,2600)*cai(d,.03),.6)
def ferro(f=420,d=.7,brilho=1.,t=.55):
    r=np.array([1,1.59,2.14,2.92,3.76,5.13,6.4]); return abre(modos(f*r,t*np.array([1,.8,.7,.5,.4,.25,.18]),brilho**np.arange(7)*np.array([.8,1,.7,.6,.4,.3,.2]),d,.004)+.2*banda(ruido(d),1800,8000)*cai(d,.02),.5)
def elo(f=1700): return ferro(f*R.uniform(.85,1.2),.12,.8,.09)
def corrente(d,n): return soma(*[(elo(),i,R.uniform(.35,.8)) for i in np.sort(R.uniform(0,d,n))])
def cristal(f,d=.9,t=.8):
    """taca de vidro esfregada: a voz da magia"""
    k=T(d); v=1+.0025*np.sin(2*np.pi*5.2*k); ph=2*np.pi*np.cumsum(f*v)/SR
    return abre((np.sin(ph)+.32*np.sin(2.76*ph)*np.exp(-k/.12)+.12*np.sin(5.4*ph)*np.exp(-k/.05))*np.exp(-6.9*k/t),4)
def sopro(d,a,b,q=.35,pico=.35):
    """ar que passa: ruido com a banda andando de a ate b"""
    n=int(d*SR); x=ruido(d); o=np.zeros(n); lo=bp=0.; u=np.arange(n)/n; f=a*(b/a)**u; F=2*np.sin(np.pi*np.minimum(f,3400)/SR)
    for i in range(n): lo+=F[i]*bp; h=x[i]-lo-q*bp; bp+=F[i]*h; o[i]=bp
    env=np.where(u<pico,np.sin(u/pico*np.pi/2),np.cos((u-pico)/(1-pico)*np.pi/2))**1.4; o*=env; return o/np.abs(o).max()
VOG={'a':(730,1090,2440),'o':(500,850,2400),'e':(530,1840,2480),'u':(320,800,2240),'i':(300,2200,2900)}
def voz(f0,f1,d,v='a',aspero=.3,tam=1.,ar=.12,t60=None):
    """garganta: pulsos com formantes; aspero = rouquidao, tam = tamanho do bicho"""
    k=T(d); u=k/d; f=f0*(f1/f0)**u*(1+.03*np.sin(2*np.pi*23*k)*aspero*3); f*=1+aspero*.12*banda(ruido(d),1,60)*6
    ph=np.cumsum(np.maximum(f,20))/SR; p=((ph%1)<.32)*np.sin(np.pi*np.minimum(ph%1/.32,1))-.2; p=p*(1+aspero*np.sin(2*np.pi*31*k))+ar*ruido(d)
    o=sum(g*banda(p,max(40,F_*tam*.86),F_*tam*1.16,1) for F_,g in zip(VOG[v],(1,.7,.35))); o*=np.sin(np.pi*np.minimum(u*6,1)/2)*(1-u)**.8; return o/np.abs(o).max()
def sala(x,t=.35,mix=.16,d=.5):
    """pedra em volta: cauda curta, o ataque continua seco"""
    n=int(d*SR); i=banda(R.standard_normal(n),200,3600,1)*np.exp(-6.9*np.arange(n)/SR/t); i[:int(.012*SR)]=0; i/=np.sqrt((i**2).sum())
    w=fftconvolve(x,i); o=np.zeros(len(w)); o[:len(x)]=x; return o+w*mix
# ------------------------------------------------------------ efeitos: nome -> (som, pico)
S={}
def poe(n,x,pico): S[n]=(x,pico)
for i,f in enumerate((820,940,760)): poe(f'passo{i}',pedra(f,.08,.45)+.25*np.pad(banda(ruido(.05),1500,5000)*cai(.05,.03),(0,int(.03*SR)+1))[:int(.08*SR)],.30)
poe('jump',soma((sopro(.16,500,1500,.5,.3),0,.7),(baque(130,.09,.8),0,.5)),.42)
poe('air_jump',sala(soma((sopro(.24,600,2600,.4,.25),0,.7),(cristal(880,.35,.3),0,.35),(cristal(1318.5,.35,.3),.03,.28))),.50)
poe('land',soma((baque(95,.16,.8),0,1),(pedra(700,.09),0,.6)),.50)
azul=[587.3,880,1174.7]; lara=[293.7,440,587.3]          # azul agudo e frio; laranja uma oitava abaixo e quente
sino=lambda fs,p,d,t:soma(*[(cristal(f,d,t),i*p,.8**i) for i,f in enumerate(fs)])
def corda(f,d=.6,t=.5):
    """corda dedilhada, afinada na fracao de amostra (sem isto o agudo desafina 25 cents)"""
    P=SR/f; N=int(P-.5); a=P-.5-N; q=np.exp(-6.9/f/t); den=np.zeros(N+3); den[0]=1; den[N:N+3]=-q*np.convolve([.5,.5],[1-a,a])
    e=np.zeros(int(d*SR)); e[:N+1]=banda(R.standard_normal(N+1),20,3200,1); return abre(lfilter([1],den,e-0),1)
n1=lambda x:x/np.abs(x).max()
poe('portal',sala(soma((n1(sino(azul,.035,.5,.42)),0,.55),(n1(corda(293.7)),.09,.5),(n1(corda(440)),.12,.35),(sopro(.3,300,1900,.4),0,.4))),.48)
poe('portal_close',sala(soma((n1(sino([880,587.3,440],.04,.3,.24)),0,.45),(sopro(.26,1600,260,.4,.2),0,.5))),.36)
poe('passa_azul',sala(soma((sopro(.26,500,2900,.3,.25),0,.75),(n1(sino([880,1174.7],.03,.4,.32)),0,.6))),.60)
poe('passa_laranja',sala(banda(soma((sopro(.28,900,210,.35,.2),0,.7),(n1(corda(293.7)),0,.75),(n1(corda(440)),.03,.5),(baque(110,.2,.2),0,.4)),20,1500,1)),.60)
poe('portal_nega',soma((baque(150,.14,.5),0,.8),(madeira(180,.16),.0,.5),(madeira(150,.16),.09,.45)),.50)
poe('cast',soma((sopro(.2,900,3200,.35,.12),0,.7),(cristal(1568,.22,.18),0,.35),(banda(ruido(.1),1200,6000)*cai(.1,.07),0,.3)),.42)
poe('magia_bate',sala(soma((banda(ruido(.12),900,7000)*cai(.12,.08),0,.4),(cristal(1174.7,.3,.22),0,.45),(baque(160,.12),0,.5)),.2),.45)
poe('hit',soma((baque(125,.16,1.),0,.9),(madeira(260,.12),0,.45),(banda(ruido(.06),1500,6000)*cai(.06,.04),0,.5)),.55)
poe('escudo',sala(ferro(640,.45,.9,.34),.3),.45)
poe('hurt',soma((voz(235,150,.24,'o',.35,1.,.2),0,.8),(baque(110,.16,.8),0,.8)),.62)
poe('morte',sala(soma((voz(215,90,.55,'o',.35,1.,.25),0,.7),(baque(70,.4,.6),0,.8),(n1(corda(146.8,1.,.9)),.1,.5),(n1(corda(174.6,1.,.9)),.2,.4),(n1(corda(138.6,1.,.9)),.32,.4)),.5,.2),.62)
poe('some',sala(soma((sopro(.38,2400,350,.3,.2),0,.7),(n1(sino([1174.7,880,587.3,440],.05,.35,.28)),0,.45))),.45)
poe('volta',sala(soma((sopro(.3,350,2000,.35,.4),0,.5),(n1(sino([440,587.3,880],.05,.45,.36)),0,.5))),.45)
poe('die',sala(soma((sopro(.35,1500,250,.4,.15),0,.7),(baque(85,.25),0,.6),(cristal(440,.4,.3),.03,.25))),.42)
# bichos: dor, morte, aviso
def bicho(n,dor,morre): poe(n+'_dor',dor,.46); poe(n+'_morre',sala(morre),.55)
bicho('goblin',voz(330,230,.17,'e',.5,1.25),voz(400,140,.42,'a',.6,1.25))
osso=lambda k,d:soma(*[(madeira(R.uniform(520,1100),.09),i,R.uniform(.5,1)) for i in np.sort(R.uniform(0,d,k))])
bicho('skeleton',osso(4,.1),soma((osso(13,.4),0,1),(voz(150,75,.3,'u',.7,.9,.3),0,.35)))
bicho('bat',voz(1500,1150,.12,'i',.3,1.5,.25),soma((voz(1700,700,.3,'i',.4,1.5,.25),0,.8),(sopro(.25,900,300),.05,.4)))
bicho('spider',soma((banda(ruido(.2),2500,8000)*cai(.2,.16)*(1+.8*np.sign(np.sin(2*np.pi*38*T(.2)))),0,.8),(madeira(700,.06),0,.4)),soma((banda(ruido(.45),1800,7000)*cai(.45,.4)*(1+.8*np.sign(np.sin(2*np.pi*27*T(.45)))),0,.8),(osso(5,.2),0,.35)))
bicho('cultist',voz(170,130,.2,'o',.3,.95,.3),voz(190,70,.6,'o',.35,.9,.4))
bicho('hound',voz(300,190,.16,'a',.8,.95,.25),voz(420,130,.45,'u',.6,1.,.25))
bicho('eyelet',soma((voz(620,440,.14,'u',.3,1.4),0,1)),soma((voz(700,260,.28,'u',.3,1.4),0,.8),(banda(ruido(.12),300,1800)*cai(.12,.1),.04,.7)))
bicho('guardian',soma((ferro(230,.5,1.,.42),0,.8),(voz(95,70,.35,'o',.7,.75,.2),0,.7)),soma((voz(100,40,1.,'o',.8,.7,.25),0,.8),(ferro(170,.8,1.,.7),.1,.5),(ferro(300,.6,1.,.5),.45,.5),(baque(48,.5,.8),.7,1)))
bicho('eye',voz(120,85,.35,'u',.7,.7,.3),soma((voz(130,38,1.2,'a',.8,.65,.35),0,1),(baque(45,.6,.8),.8,.8),(banda(ruido(.6),200,1200)*cai(.6,.5),.7,.4)))
sobe=lambda d:np.linspace(0,1,int(d*SR))**1.6
poe('skeleton_mira',osso(5,.24),.34)
poe('cultist_mira',soma((banda(ruido(.36),500,3500)*sobe(.36),0,.7),(voz(130,150,.36,'u',.2,.9,.4),0,.6)),.38)
poe('guardian_mira',soma((corrente(.3,6),0,.5),(voz(80,110,.4,'o',.6,.75,.2),0,.9)),.50)
k=T(.6); poe('eye_mira',fecha(soma(((np.sin(2*np.pi*np.cumsum(180+260*(k/.6)**2)/SR)*.5+banda(ruido(.6),700,3000)*.35)*(k/.6)**1.5,0,1),(voz(100,150,.6,'u',.5,.7,.3),0,.5)),20),.50)
poe('tiro',soma((sopro(.22,1400,420,.4,.12),0,.8),(banda(ruido(.1),300,2500)*cai(.1,.08),0,.5)),.42)
poe('raio',sala(soma((sopro(.35,2800,500,.25,.08),0,.8),(voz(210,120,.3,'a',.9,.8,.5),0,.5),(baque(75,.2),0,.6))),.58)
poe('devolve',sala(soma((ferro(880,.4,.9,.3),0,.5),(sopro(.22,500,3000,.3,.2),0,.6),(n1(corda(587.3)),0,.5))),.58)
poe('dardo',soma((madeira(330,.12),0,.8),(sopro(.2,3000,900,.3,.1),.0,.6)),.38)
# mecanismos
poe('caixa',soma((madeira(120,.26),0,1),(baque(80,.2,.8),0,.8),(madeira(190,.16),.035,.35)),.58)
poe('caixa_volta',sala(soma((sopro(.25,400,1500,.4),0,.5),(madeira(150,.2),.14,.6),(cristal(587.3,.35,.28),.05,.25))),.42)
raspa=lambda d,a,b:banda(ruido(d),a,b)*(1+.7*banda(ruido(d),4,40)*5)
poe('placa_baixa',soma((n1(raspa(.18,180,1100))*np.hanning(int(.18*SR)),0,.35),(baque(85,.18,.6),.02,.9),(elo(900),.05,.4)),.50)
poe('placa_sobe',soma((n1(raspa(.16,250,1400))*np.hanning(int(.16*SR)),0,.4),(pedra(620,.09),.01,.8)),.38)
poe('grade_abre',sala(soma((corrente(.42,16),0,.6),(ferro(310,.35,.8,.2),0,.45),(ferro(240,.5,.9,.4),.38,.8),(baque(90,.2),.38,.6))),.50)
poe('grade_fecha',sala(soma((corrente(.12,6),0,.4),(ferro(205,.7,1.,.5),.015,.9),(baque(62,.3,.8),.015,1))),.62)
poe('alavanca',soma((madeira(240,.12),0,.6),(ferro(520,.25,.8,.16),.03,.5),(ferro(380,.3,.8,.2),.11,.7),(baque(120,.12),.11,.5)),.50)
poe('lacre',sala(soma(*[(pedra(R.uniform(900,2100),.09),i,R.uniform(.4,1)) for i in (0,.018,.04,.075,.12,.17)],(n1(sino([1174.7,740,554.4],.045,.4,.3)),0,.45),(baque(100,.2),0,.7))),.60)
poe('corrente',sala(soma((ferro(900,.2,.8,.12),0,.6),(corrente(.4,22),0,.7),(ferro(260,.7,1.,.5),.4,.8),(baque(58,.35,.9),.4,1))),.62)
poe('runa_liga',soma((cristal(392,.35,.28),0,.5),(cristal(588,.3,.24),.01,.3),(sopro(.2,300,900,.5),0,.35)),.26)
poe('runa_apaga',soma((cristal(294,.28,.2),0,.5),(sopro(.22,800,220,.5,.15),0,.4)),.22)
def chama(d): x=banda(ruido(d),90,1300,1)*(1+.5*n1(banda(ruido(d),3,14))); return x+n1((R.random(int(d*SR))>.9988)*banda(ruido(d),1000,6000))*.8*x.std()
poe('fogo',fecha(chama(.75)*np.minimum(T(.75)/.05,1)*np.exp(-T(.75)/.35),60),.44)
poe('lava',soma(*[(baque(R.uniform(95,170),.16,.3),i,.7) for i in (0,.09,.2)],(chama(.45)*cai(.45,.4),0,.8)),.50)
poe('gem',sala(soma((n1(sino([1174.7,1760],.06,.6,.5)),0,.8))),.40)
poe('bau',sala(soma((madeira(170,.2),0,.6),(ferro(700,.2,.8,.12),.02,.35),(n1(sino([587.3,740,880,1174.7],.075,.7,.6)),.12,.7),(n1(corda(293.7,.9,.8)),.12,.5))),.55)
poe('segredo',sala(soma((n1(sino([740,1108.7,988,1480],.11,.8,.7)),0,.7),(n1(corda(246.9,1.,.9)),0,.4)),.6,.25),.50)
acorde=lambda fs,p,d=1.,t=.9:soma(*[(n1(corda(f,d,t)),i*p,.8) for i,f in enumerate(fs)])
poe('saida',sala(soma((acorde([293.7,440,587.3,740],.05),0,.8),(n1(sino([1174.7],.1,.6,.5)),.18,.3))),.50)
poe('gate',S['saida'][0],.5)
trompa=lambda f,d:banda(sum(np.sin(2*np.pi*f*k_*T(d)*(1))/k_**1.25 for k_ in range(1,9)),120,1800,1)*np.minimum(T(d)/.03,1)*np.minimum((d-T(d))/.09,1)
poe('win',sala(soma(*[(n1(trompa(f,d)),i,.7) for f,i,d in((293.7,0,.16),(293.7,.17,.12),(440,.3,.24),(587.3,.55,.7),(440,.55,.7),(370,.55,.7))],(baque(75,.35),.55,.7)),.6,.25),.55)
poe('menu',soma((madeira(420,.08),0,.7),(n1(corda(587.3,.18,.14)),0,.3)),.32)
# ------------------------------------------------------------ musica
NOTA={c:i for i,c in enumerate(('C','C#','D','D#','E','F','F#','G','G#','A','A#','B'))}
def hz(n): return 440*2**((NOTA[n[:-1]]+12*(int(n[-1])+1)-69)/12)
class Faixa:
    """as caudas dao a volta no fim: a emenda do laco e continua"""
    def __init__(s,bpm,tempos): s.b=60/bpm; s.n=int(round(tempos*s.b*SR)); s.x=np.zeros(s.n)
    def bota(s,x,tempo,v,solta=0.):
        i=int((tempo*s.b+solta)*SR)
        ix=(i+np.arange(len(x)))%s.n; np.add.at(s.x,ix,x*v)
def alaude(f,d=1.8,t=1.5,surdo=2600):
    x=n1(corda(f,d,t)); y=n1(corda(f*1.003,d,t*.9)); x=x*.7+y*.4; return fecha(banda(x,70,surdo,1),60)
def flauta(f,d,ar=.05):
    k=T(d); vib=1+.006*np.sin(2*np.pi*4.8*k)*np.minimum(k/.35,1); ph=2*np.pi*np.cumsum(f*vib)/SR; e=np.minimum(k/.07,1)*np.minimum((d-k)/.12,1)
    return (np.sin(ph)+.16*np.sin(2*ph)+.07*np.sin(3*ph)+ar*n1(banda(ruido(d),f*.8,min(f*2.4,9000))))*e
def coro(f,d,v='u'):
    o=0
    for q in range(3):
        k=T(d); fr=f*(1+R.uniform(-.004,.004))*(1+.004*np.sin(2*np.pi*R.uniform(4,5.6)*k+q)); ph=np.cumsum(fr)/SR; p=2*(ph%1)-1
        o=o+sum(g*banda(p,F_*.85,F_*1.15,1) for F_,g in zip(VOG[v],(1,.5,.15)))
    return n1(o)*np.sin(np.pi*np.clip(np.minimum(k/(d*.3),(d-k)/(d*.3)),0,1)/2)**2
def viela(f,d):
    k=T(d); ph=np.cumsum(f*(1+.005*np.sin(2*np.pi*5*k)))/SR; return n1(banda(2*(ph%1)-1,f*.9,1900,1))*np.minimum(k/.12,1)*np.minimum((d-k)/.15,1)
def tambor(f=78,v=1): return soma((baque(f,.42,.28),0,1),(banda(ruido(.06),300,1500)*cai(.06,.05),0,.22))
def aro(): return soma((madeira(560,.07),0,.6),(banda(ruido(.05),900,3500)*cai(.05,.04),0,.3))
def guizo(): return banda(ruido(.09),3500,9000)*cai(.09,.07)
def arpejo(F,acordes,padrao,passo,v,por,**k):
    for c,a in enumerate(acordes):
        for i,p in enumerate(padrao):
            if p is None: continue
            F.bota(alaude(hz(a[p]),**k),c*por+i*passo,v*R.uniform(.82,1.05)*(1.12 if i==0 else 1),R.uniform(0,.008))
def melodia(F,inst,notas,v):
    t=0
    for n,d in notas:
        if n!='-': F.bota(inst(hz(n),d*F.b*.96),t,v)
        t+=d
def fim(F,corta=5200,cauda=.16,t=1.1):
    n=int(t*1.2*SR); i=banda(R.standard_normal(n),180,3000,1)*np.exp(-6.9*np.arange(n)/SR/t); i/=np.sqrt((i**2).sum())
    x=F.x; w=np.real(np.fft.ifft(np.fft.fft(x)*np.fft.fft(i,len(x)))); return x+w*cauda     # eco circular: tambem da a volta
M={}
def cela():      # sozinho, frio: alaude esparso e uma flauta longe. re dorico
    F=Faixa(66,40); A=[['D3','A3','D4','F4'],['C3','G3','C4','E4'],['A#2','F3','A#3','D4'],['A2','E3','A3','C4'],['D3','A3','D4','F4'],['F3','C4','F4','A4'],['G2','D3','G3','A#3'],['A2','E3','A3','E4'],['D3','A3','D4','F4'],['D3','A3','D4','E4']]
    arpejo(F,A,[0,None,1,2,None,3,2,None],.5,.5,4,d=2.6,t=2.2)
    melodia(F,flauta,[('-',8),('A4',3),('G4',1),('F4',2),('E4',2),('-',4),('C5',2),('A4',2),('G4',1.5),('A4',.5),('A#4',2),('A4',4),('-',4),('D4',4)],.15); return fim(F,cauda=.3,t=1.8)
def corredor():  # passo de ronda: alaude andando e tambor de mao baixo. la eolio
    F=Faixa(92,48); A=[['A2','E3','A3','C4','E4'],['G2','D3','G3','B3','D4'],['F2','C3','F3','A3','C4'],['E2','B2','E3','G3','B3'],['A2','E3','A3','C4','E4'],['C3','G3','C4','E4','G4'],['D3','A3','D4','F4','A4'],['E2','B2','E3','G#3','B3']]*2
    arpejo(F,A[:12],[0,2,3,4,3,2,1,2],.5,.42,4,d=1.3,t=1.)
    for c in range(12): F.bota(tambor(80),c*4,.30); F.bota(tambor(95),c*4+2.5,.17); F.bota(aro(),c*4+1.5,.10); F.bota(aro(),c*4+3,.10)
    melodia(F,flauta,[('-',16),('E4',2),('A4',1),('B4',1),('C5',3),('B4',1),('A4',2),('G#4',2),('-',12),('E5',2),('D5',1),('C5',1),('B4',4)],.13); return fim(F)
def deposito():  # curioso, para pensar: pizzicato espacado em 3, clave de madeira. sol mixolidio
    F=Faixa(104,72); A=[['G2','D3','G3','B3'],['F2','C3','F3','A3'],['C3','G3','C4','E4'],['G2','D3','G3','D4'],['G2','D3','G3','B3'],['A2','E3','A3','C4'],['F2','C3','F3','C4'],['D3','A3','D4','F#4']]*3
    for c,a in enumerate(A):
        for i,p in enumerate([0,2,3] if c%2==0 else [1,3,2]): F.bota(alaude(hz(a[p]),d=.7,t=.42,surdo=3000),c*3+i,.45*R.uniform(.85,1.05))
        if c%2: F.bota(aro(),c*3+2,.12); F.bota(aro(),c*3+2.5,.07)
        if c%4==0: F.bota(tambor(88),c*3,.2)
    melodia(F,lambda f,d:alaude(f,1.,.7,3600),[('-',12),('B4',1),('D5',1),('G4',1),('A4',2),('F4',1),('E4',1),('G4',1),('C5',1),('B4',3),('-',12),('D5',1),('C5',1),('B4',1),('C5',2),('A4',1),('A4',1),('F4',1),('C5',1),('A4',3),('-',12),('G4',3),('A4',3),('F4',3),('G4',3)],.22); return fim(F,cauda=.12)
def posto():     # guarda em alerta: tambor marcado e viela grave. re frigio
    F=Faixa(100,56); A=[['D3','A3','D4','F4'],['D#3','A#3','D#4','G4'],['D3','A3','D4','F4'],['C3','G3','C4','D#4'],['D3','A3','D4','F4'],['G2','D3','G3','A#3'],['D#3','A#3','D#4','G4']]*2
    arpejo(F,A,[0,None,2,0,3,None,2,1],.5,.38,4,d=.9,t=.6)
    for c in range(14):
        for t,v in((0,.36),(1.5,.2),(2,.28),(3.5,.17)): F.bota(tambor(70 if t in(0,2) else 92),c*4+t,v)
        F.bota(guizo(),c*4+1,.05); F.bota(guizo(),c*4+3,.05)
        F.bota(viela(hz(A[c][0]),4*F.b),c*4,.07)
    melodia(F,flauta,[('-',16),('A4',1.5),('A#4',.5),('A4',2),('G4',2),('F4',2),('D#4',3),('F4',1),('D4',4),('-',8),('D5',2),('C5',1),('A#4',1),('A4',4),('G4',2),('D#4',2)],.11); return fim(F)
def fornalha():  # calor e pressa contida: bigorna no compasso, tambor grave. mi frigio
    F=Faixa(116,64); A=[['E2','B2','E3','G3','B3'],['F2','C3','F3','A3','C4'],['E2','B2','E3','G3','B3'],['D3','A3','D4','F4','A4'],['E2','B2','E3','G3','B3'],['A2','E3','A3','C4','E4'],['F2','C3','F3','A3','C4'],['E2','B2','E3','G#3','B3']]*2
    arpejo(F,A,[0,2,0,3,0,4,0,3],.5,.34,4,d=.8,t=.5)
    for c in range(16):
        for t,v in((0,.40),(.75,.2),(1.5,.26),(2.5,.3),(3.25,.18)): F.bota(tambor(62 if t in(0,2.5) else 84),c*4+t,v)
        F.bota(ferro(620,.3,.7,.2),c*4+2,.055); 
        if c%2: F.bota(ferro(780,.25,.7,.16),c*4+3.5,.035)
        if c%4 in(0,1): F.bota(coro(hz('E3' if c%4==0 else 'F3'),4*F.b,'o'),c*4,.085)
    return fim(F,cauda=.13)
def desvios():   # segredo: cristal e alaude em suspensao. do lidio
    F=Faixa(72,42); A=[['C3','G3','D4','E4'],['D3','A3','D4','F#4'],['B2','F#3','B3','D4'],['C3','G3','C4','F#4'],['A2','E3','A3','C4'],['D3','A3','C4','F#4'],['C3','G3','C4','E4']]*2
    for c,a in enumerate(A):
        for i,p in enumerate((0,1,2,3,2,1)): F.bota(alaude(hz(a[p]),1.9,1.5),c*3+i*.5,.34*R.uniform(.85,1.05))
    for t,n in((1,'E5'),(4,'F#5'),(7.5,'D5'),(10,'B5'),(13,'A5'),(16.5,'F#5'),(19,'G5'),(23,'E5'),(26.5,'A5'),(29,'F#5'),(32,'C5'),(35,'E5'),(38,'D5')): F.bota(cristal(hz(n),1.8,1.7),t,.085)
    for c in(0,4,7,11): F.bota(coro(hz(A[c][0]),6*F.b,'u'),c*3,.06)
    return fim(F,cauda=.3,t=1.8)
def guardiao():  # duelo de ferro: tambores e trompa. re menor
    F=Faixa(126,64); A=[['D2','D3','A3','D4','F4'],['D2','D3','A3','D4','F4'],['A#2','F3','A#3','D4','F4'],['C3','G3','C4','E4','G4'],['D2','D3','A3','D4','F4'],['G2','D3','G3','A#3','D4'],['A2','E3','A3','C#4','E4'],['A2','E3','A3','C#4','E4']]*2
    arpejo(F,A,[1,3,2,3,4,3,2,3],.5,.32,4,d=.7,t=.45)
    for c in range(16):
        for t,v in((0,.44),(1,.18),(1.5,.24),(2,.36),(3,.22),(3.5,.22)): F.bota(tambor(58 if t in(0,2) else 86),c*4+t,v)
        F.bota(viela(hz(A[c][0] if A[c][0]!='D2' else 'D3')/1,4*F.b),c*4,.08); F.bota(guizo(),c*4+1,.05); F.bota(guizo(),c*4+3,.05)
    melodia(F,lambda f,d:n1(trompa(f,d)),[('-',16),('D4',1.5),('E4',.5),('F4',2),('G4',2),('F4',1),('E4',1),('E4',4),('-',4),('-',16),('A4',3),('G4',1),('F4',2),('D4',2),('E4',6),('-',2)],.13); return fim(F)
def olho():      # chefe final: coro grave, tambor que tropeca em 7. si locrio
    F=Faixa(132,84); A=[['B2','F3','B3','D4'],['C3','G3','C4','E4'],['B2','F3','B3','D4'],['A2','E3','A3','D4']]*3
    for c,a in enumerate(A):
        for i,p in enumerate((0,2,1,3,2,1,2,0,2,1,3,2,3,2)): F.bota(alaude(hz(a[p]),.6,.4),c*7+i*.5,.30*R.uniform(.85,1.05))
        for t,v in((0,.44),(1.5,.2),(2,.3),(3.5,.2),(4,.38),(5,.18),(5.5,.24),(6,.22)): F.bota(tambor(55 if t in(0,4) else 82),c*7+t,v)
        F.bota(coro(hz(a[0]),7*F.b,'o'),c*7,.13); F.bota(coro(hz(a[1]),7*F.b,'u'),c*7,.08)
    for t,n in((14,'D5'),(17.5,'C5'),(21,'B4'),(35,'F5'),(38.5,'E5'),(42,'D5'),(49,'C5'),(63,'F4'),(70,'D5')): F.bota(viela(hz(n),3.3*F.b),t,.085)
    return fim(F,cauda=.2)
def laco(x,s):
    """cruza a ponta com o comeco: ambiente sem emenda"""
    n=int(s*SR); w=np.sqrt(np.linspace(0,1,n)); y=x[:-n].copy(); y[:n]=x[:n]*w+x[-n:]*np.sqrt(1-w**2); return y
def amb_pedra():
    d=17.; v=banda(ruido(d),120,520,1)*(1+.7*n1(banda(ruido(d),.05,.3,1))); x=n1(v)*.5
    for i in(2.1,5.3,9.6,13.4): x+=soma((n1(sala(soma((n1(np.sin(2*np.pi*np.cumsum(1300+900*np.exp(-T(.09)/.02))/SR)*cai(.09,.07)),0,1)),.5,.35,.8)),i,.16),(np.zeros(len(x)),0,0))[:len(x)]
    return laco(x,1.5)
def amb_fogo():
    d=13.; return laco(n1(chama(d))*.6+n1(banda(ruido(d),40,160,1)*(1+.6*n1(banda(ruido(d),.2,1.2,1))))*.35,1.5)
if __name__=='__main__':
    for n,(x,p) in S.items():
        x=fecha(banda(np.asarray(x,float),35,10900,1)); x=x/np.abs(x).max()*p
        fim_=np.where(np.abs(x)>.0015)[0][-1]+1; x=fecha(x[:fim_],10)
        with wave.open(f'{SAI}/{n}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    for n,f,alvo in[(q.__name__,q,-20.) for q in(cela,corredor,deposito,posto,fornalha,desvios,guardiao,olho)]+[('amb_pedra',amb_pedra,-24.),('amb_fogo',amb_fogo,-24.)]:
        x=f(); x-=x.mean(); x*=10**(alvo/20)/np.sqrt((x**2).mean()); x=np.tanh(x/.8)*.8
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f64le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a','1',f'{SAI}/{n}.ogg'],input=x.astype('<f8').tobytes(),check=True)
        print(n,round(len(x)/SR,1),'s',os.path.getsize(f'{SAI}/{n}.ogg')//1024,'KB')
