# Sons do Olho-Polvo como chefe, com as mesmas pecas de som.py: python3 chefe.py (precisa de som.py ao lado) -> assets/som/
# Arquivo a parte para nao mudar o sorteio (e o som ja aprovado) dos outros.
import wave
from som import *
import som
R=som.R=np.random.default_rng(77)
C={}
k=T(1.9); sobe_=np.clip(k/.18,0,1)
C['rugido']=(sala(soma((voz(150,58,1.8,'a',.9,.55,.35)*1.,0,1),(voz(96,44,1.8,'o',.9,.5,.3),.03,.9),(banda(ruido(1.8),60,420)*cai(1.8,1.5),0,.7),(baque(44,.9),0,.9)),.5,.14,.6),.80)
# som seco, com ataque
d=1.15; k=T(d); zum=np.sign(np.sin(2*np.pi*92*k+2.2*np.sin(2*np.pi*31*k)))*.35+np.sin(2*np.pi*184*k+1.5*np.sin(2*np.pi*47*k))*.5
C['laser']=(sala(soma((banda(zum,70,3200)*cai(d,2.2),0,1),(banda(ruido(d),900,5200)*cai(d,1.6),0,.45),(baque(58,.4),0,1.1)),.3,.10),.66)
C['coracao']=(sala(soma((baque(48,.3,.15),0,1),(baque(42,.34,.12),.24,.75)),.3,.10,.4),.62)
C['porta_bate']=(sala(soma((ferro(150,1.2,.8,.8),0,.8),(baque(46,.7),0,1.2),(pedra(420,.2),.02,.7),(corrente(.35,6),0,.4)),.45,.14,.6),.74)
C['chefe_cai']=(sala(soma((voz(170,38,2.4,'a',.95,.5,.4),0,1),(baque(40,1.2),1.5,1.4),(banda(ruido(1.6),50,900)*cai(1.6,1.2),1.5,1.1),(cristal(523,1.6,1.4),1.6,.3)),.5,.14,.6),.80)
C['parede']=(sala(soma((baque(44,.8),0,1.4),(banda(ruido(1.3),60,1400)*cai(1.3,.5),0,1.),*[(pedra(R.uniform(260,700),.14),.10+i*.09+R.uniform(0,.05),.9*.86**i) for i in range(10)]),.4,.12,.5),.84)
for n,(x,p) in C.items():
    x=fecha(banda(np.asarray(x,float),35,10900,1)); x=x/np.abs(x).max()*p
    f=np.where(np.abs(x)>.0015)[0][-1]+1; x=fecha(x[:f],10)
    with wave.open(f'{SAI}/{n}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    print(n,round(len(x)/SR,2),'s')
