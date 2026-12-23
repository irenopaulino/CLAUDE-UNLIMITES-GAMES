# Gera as imagens da tela 1 da Fase 1: python3 fonte/ilumina.py  (precisa de Pillow, numpy e scipy)
# Com 'vazia' no fim, sai sem os personagens.
import os,sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
VAZIA='vazia' in sys.argv
exec(open('fonte/base_cena.py').read())
Image.fromarray(__import__('numpy').array([[RGB[c] for c in l] for l in base],'uint8')).save('sem-luz.png')
import numpy as np
from scipy.ndimage import gaussian_filter as blur, binary_dilation as dil
L=np.array([[RGB[c] for c in l] for l in base],float)/255; ch=np.array([list(l) for l in base])
YY,XX=np.mgrid[0:H,0:W].astype(float)
chao=(YY>=FUNDO)&(YY<LAB); sala=(YY>=TETO)&(YY<LAB); cela=(XX>=18)&(XX<238)&sala; guarda=(XX>=260)&sala
obj=~np.isin(ch,list('PWZwXx'))&(cela|guarda)
# personagens entram antes da luz: recebem a mesma luz da sala
m=Image.open('fonte/mago-parado.png').convert('RGBA')
c=Image.open(A+'inimigos/caveira/caveira.png').convert('RGBA'); c=c.crop(c.getbbox()).transpose(0)
gente=np.zeros((H,W),bool); borda_d=np.zeros((H,W)); borda_e=np.zeros((H,W))
def entra(im,x,y):
    a=np.array(im); v=a[...,3]>128; hh,w=v.shape
    for j in range(hh):
        for i in range(w):
            if v[j,i]: L[y+j,x+i]=a[j,i,:3]/255; gente[y+j,x+i]=True
            
sx=np.zeros((H,W))                                       # sombra de contato no chao
for cx_,yb,r in(() if VAZIA else ((169,PE,17),(322,PE,17)))+((65,206,48),(132,200,20),(207,197,30),(301,197,38),(385,206,44),(466,198,14),(446,213,14),(277,222,10),(422,217,8)):
    sx=np.maximum(sx,np.clip(1.25-np.hypot((XX-cx_)/r,(YY-yb)/4.5),0,1)*chao)
if not VAZIA: entra(m,152,PE-48); entra(c,302,PE-49)
def suave(a,b,v): u=np.clip((v-a)/(b-a),0,1); return u*u*(3-2*u)
def sombra_de(fx,fy,alc):
    """objeto na frente da parede projeta sombra para longe da chama"""
    dx,dy=fx-XX,fy-YY; d=np.hypot(dx,dy)+1e-6; s_=np.zeros((H,W)); o=(obj|gente).astype(float)
    o[(np.hypot(XX-fx,YY-fy)<12)]=0
    for k in range(1,alc+1):
        xi=np.clip((XX+dx/d*k).round().astype(int),0,W-1); yi=np.clip((YY+dy/d*k).round().astype(int),0,H-1)
        s_=np.maximum(s_,o[yi,xi]*(1-(k-1)/alc*.6))
    return s_*(~obj)*(~gente)*(~chao)
# x, y, alcance, forca
FOGOS=[(391,96,78,1.30),(354,154,34,.75),(118,160,30,.70),(316,79,26,.65)]
fogo=np.zeros((H,W))
for fx,fy,r,f in FOGOS:
    prof=np.where(chao,(FUNDO-fy)*.55+(YY-FUNDO)*.75,(YY-fy)); d=np.hypot((XX-fx)*(np.where(chao,.8,1)),prof)
    q=f/(1+(d/(r*.52))**2)*(1-suave(r*1.5,r*2.6,d))
    q*=1-.62*sombra_de(fx,fy,7 if r>50 else 4); q*=(cela if fx<238 else guarda); fogo+=q
fogo*=1-.75*((XX>345)&(XX<424)&(YY>182)&(YY<207)&~obj)  # embaixo da mesa nao chega luz
# lua: um facho so, da janela ao chao, mole na borda
a=122+(YY-88)*.27; b=154+(YY-88)*.46
feixe=suave(a-4,a+4,XX)*(1-suave(b-5,b+5,XX))*suave(84,96,YY)*cela
u=(XX-a)/(b-a); grade=1-.55*sum(np.exp(-((u-v)/.022)**2) for v in(.27,.53,.79))*suave(FUNDO-30,FUNDO+8,YY)-.45*np.exp(-((YY-212)/1.1)**2)
lua=feixe*np.clip(grade,0,1)*np.where(chao,.80,.40)
lua=np.where(obj&~chao,lua*1.4,lua)
janela=np.exp(-(np.hypot((XX-138)/34,(YY-68)/30))**2)*cela*.35
espalha=blur(lua,16)*.75                                  # a poca de lua devolve luz para a sala
# ambiente escuro, mais fechado nos cantos
canto=np.ones((H,W)); 
for x0,x1 in((18,238),(260,480)): 
    k=(XX>=x0)&(XX<x1)&sala; v=np.clip(np.hypot((XX-(x0+x1)/2)/125,(YY-135)/125),0,1.3); canto=np.where(k,1-.42*v**2,canto)
AMB=np.array([.56,.58,.76]); FOG=np.array([1.55,.92,.42]); LUA=np.array([.93,1.0,1.14])
quant=lambda v,n:np.round(v*n)/n                          # degraus finos: pixel art, sem borrao liso
fogo=quant(fogo,14); lua=quant(lua,10); amb=quant(canto*(1-.55*sx),14)
luz=amb[...,None]*AMB+fogo[...,None]*FOG*1.15+(lua+quant(janela+espalha,12))[...,None]*LUA*.95
# filete de luz no lado virado para a fonte
mk=gente
fil_d=mk&~np.roll(mk,-1,1); fil_d|=mk&~np.roll(mk,-2,1)
lm=(L*[.3,.55,.15]).sum(-1,keepdims=True); pedra_=(~obj&~gente)[...,None]
frio=amb[...,None]*AMB+(lua+quant(janela+espalha,12))[...,None]*LUA*.95
quente=fogo[...,None]*np.where(pedra_,lm*np.array([2.25,1.12,.40]),L*FOG*1.05)   # pedra azul sob fogo vira laranja
frio=np.where(gente[...,None],np.minimum(frio,np.array([.98,1.0,1.08])),frio)
out=L*frio+quente+fogo[...,None]*np.array([.12,.050,.006])*(~gente[...,None])+lua[...,None]*np.array([.020,.030,.055])
g_=fil_d&(XX>290); out[g_]+=np.array([.34,.17,.03])*np.clip(fogo[g_],0,1)[:,None]*1.6
f_=fil_d&(XX<238); out[f_]+=np.array([.06,.09,.16])
ex=~sala|((XX<18)|((XX>=238)&(XX<260)))                    # pedra macica fica quieta
out[ex]=(L*np.array([.74,.76,.90]))[ex]
# o que brilha sozinho
for fx,fy,rx,ry in((391,97,8,16),(354,152,7,8),(118,160,4,6),(316,79,4,6)):
    k=np.isin(ch,list('eoYf'))&(np.abs(XX-fx)<=rx)&(np.abs(YY-fy)<=ry); out[k]=L[k]
k=(np.abs(XX-138)<14)&(YY>54)&(YY<86)&np.isin(ch,list('MmtcN')); out[k]=L[k]*np.array([1.0,1.05,1.15])
bri=np.zeros((H,W))                                        # halo curto da chama
for fx,fy,r,f in FOGOS: bri+=np.exp(-(np.hypot(XX-fx,YY-fy)/(r*.17))**2)*f*.30
out+=quant(bri,16)[...,None]*np.array([1,.55,.18])*.55
R=random.Random(9)                                         # poeira no facho e fagulha
for _ in range(16):
    y=R.randint(98,196); x=R.randint(int(122+(y-88)*.27)+3,int(154+(y-88)*.46)-3); out[y,x]+=np.array([.16,.20,.28])
for x,y in((386,74),(395,66),(390,58)): out[y,x]=np.array(RGB['e' if y<64 else 'o'])/255
out=np.where(out>.80,.80+.20*(1-np.exp(-(out-.80)/.20)),out)      # ombro: claro nao estoura
im=Image.fromarray((np.clip(out,0,1)*255).astype('uint8')); im.save('com-luz.png') if VAZIA else im.resize((1920,1080),0).save('previa.png')
