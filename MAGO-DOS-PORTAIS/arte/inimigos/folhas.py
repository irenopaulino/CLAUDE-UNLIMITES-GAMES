# Quadros de cada inimigo, cortados do desenho aprovado: python3 folhas.py -> folhas/<tipo>.png
# So os pes, as asas e as patas mudam de lugar; o resto do sprite nao e redesenhado.
import os,json,sys
from PIL import Image
os.chdir(os.path.dirname(os.path.abspath(__file__))); os.makedirs('folhas',exist_ok=True)
def le(n):
    L=open(f'{n}/{n}.txt').read().split('\n'); ax,ay=map(int,L[0].split()[1:]); P=json.load(open(f'{n}/paleta.json'))
    im=Image.new('RGBA',(max(map(len,L[1:])),len([l for l in L[1:] if l])))
    for y,l in enumerate(l for l in L[1:] if l):
        for x,c in enumerate(l):
            if c!='.': im.putpixel((x,y),tuple(int(P[c][0][k:k+2],16) for k in(0,2,4))+(255,))
    return im,ax,ay
def separa(im,masc):
    """divide em corpo e pecas; masc(x,y) da o nome da peca ou None"""
    p={}
    for y in range(im.height):
        for x in range(im.width):
            c=im.getpixel((x,y))
            if c[3]: p.setdefault(masc(x,y),Image.new('RGBA',im.size)).putpixel((x,y),c)
    return p
def salva(nome,qs,ax,ay):
    """todos os quadros no mesmo tamanho; o meio de baixo do quadro e o chao entre os pes"""
    x0=min(q.getbbox()[0] for q in qs); x1=max(q.getbbox()[2] for q in qs); y0=min(q.getbbox()[1] for q in qs); y1=max(max(q.getbbox()[3] for q in qs),ay+1)
    m=max(ax-x0,x1-ax)+1; w,h=2*m,y1-y0; f=Image.new('RGBA',(w*len(qs),h))
    for k,q in enumerate(qs): f.paste(q.crop((ax-m,y0,ax+m,y1)),(k*w,0))
    f.save(f'folhas/{nome}.png'); print(nome,w,h,len(qs),'chao',ay+1-y0)
def monta(tam,*pecas):
    q=Image.new('RGBA',tam)
    for im,dx,dy in pecas:
        t=Image.new('RGBA',tam); t.paste(im,(dx,dy)); q.alpha_composite(t)
    return q
def grande(im,m=8): q=Image.new('RGBA',(im.width+2*m,im.height+2*m)); q.paste(im,(m,m)); return q
def andar(n,nome,masc):
    im,ax,ay=le(n); im=grande(im); ax+=8; ay+=8; p=separa(im,lambda x,y:masc(x-8,y-8)); c,a,b=p[None],p['a'],p['b']; T=im.size
    # contato, passagem, contato trocado, passagem
    salva(nome,[im,monta(T,(b,-4,0),(a,3,0),(c,0,1)),monta(T,(b,-1,0),(a,1,-3),(c,0,0)),monta(T,(b,2,0),(a,-3,0),(c,0,1)),monta(T,(b,0,-3),(a,0,0),(c,0,0))],ax,ay)
andar('goblin','goblin',lambda x,y:None if y<39 or (y==39 and x<17) or (y==40 and x<14) else 'a' if x<24 else 'b')
andar('caveira','skeleton',lambda x,y:None if y<54 else 'a' if x<25 else 'b')
im,ax,ay=le('cultista'); salva('cultist',[im],ax,ay)
im,ax,ay=le('aranha'); salva('spider',[im],ax,ay)
im,ax,ay=le('olhinho'); salva('eyelet',[im],ax,ay+9)
im,ax,ay=le('olho-polvo'); salva('eye',[im],ax,41)
# morcego: a asa bate dobrando no ombro
im,ax,ay=le('morcego'); im=grande(im,14); ax+=14; ay+=14; p=separa(im,lambda x,y:'e' if x-14<18 and y-14>2 else 'd' if x-14>33 else None)
def asa(a,k,om):
    q=Image.new('RGBA',a.size); bb=a.getbbox(); topo,base=bb[1],bb[3]; h=max(1,round((base-topo)*abs(k))); t=a.crop((0,topo,a.width,base)).resize((a.width,h),0)
    if k<0: t=t.transpose(1); q.paste(t,(0,om)); 
    else: q.paste(t,(0,om-round((om-topo)*k)))
    return q
qs=[]
for k,dy in((1,0),(.75,-1),(.5,-2),(.75,-1)): qs.append(monta(im.size,(asa(p['e'],k,28),0,dy),(asa(p['d'],k,28),0,dy),(p[None],0,dy)))
salva('bat',qs,ax,ay)
for n in('cao','guardiao'):
    im,ax,ay=le(n); im=grande(im); ax+=8; ay+=8; T=im.size
    if n=='cao':
        p=separa(im,lambda x,y:None if y-8<19 else 'abcd'[0 if x-8<10 else 1 if x-8<18 else 2 if x-8<27 else 3])
        f=lambda a,b,c,d,dy:monta(T,(p['b'],*b),(p['d'],*d),(p['a'],*a),(p['c'],*c),(p[None],0,dy))
        salva('hound',[im,f((-3,0),(4,-2),(3,-2),(-3,0),0),f((0,-2),(1,0),(0,0),(0,-2),1),f((3,0),(-3,-1),(-3,0),(4,-2),0),f((0,0),(0,-2),(0,-2),(1,0),1)],ax,ay)
    else:
        p=separa(im,lambda x,y:None if y-8<48 or x-8>38 else 'a' if x-8<22 else 'b')
        salva('guardian',[im,monta(T,(p['b'],-3,0),(p['a'],3,0),(p[None],0,1)),monta(T,(p['b'],0,0),(p['a'],1,-3),(p[None],0,0)),monta(T,(p['b'],3,0),(p['a'],-3,0),(p[None],0,1)),monta(T,(p['b'],0,-3),(p['a'],0,0),(p[None],0,0))],ax,ay)
