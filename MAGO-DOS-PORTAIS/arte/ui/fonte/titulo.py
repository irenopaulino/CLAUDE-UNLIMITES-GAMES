# Letra grande dos titulos: python3 titulo.py (depois de letras.py) -> ../titulo.png, ../titulo.fnt
# Sai da letra pequena, redesenhada no dobro do tamanho com os cantos arredondados no pixel do jogo,
# contorno escuro e tres tons de vermelho de pano. A cor ja vem pintada: usar com branco.
import os,re
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
F=[tuple(map(int,q)) for q in re.findall(r'id=(\d+) x=(\d+) y=(\d+) width=(\d+) height=(\d+) xoffset=0 yoffset=(\d+) xadvance=(\d+)',open('letra.fnt').read())]
fl=Image.open('letra.png').convert('RGBA')
h=lambda c: tuple(int(c[i:i+2],16) for i in(0,2,4))+(255,)
W=512; im=Image.new('RGBA',(W,512),(0,0,0,0)); x=y=0; alto=0; L=[]
for c,a,b,w,hh,yo,ad in F:
    if not w: L.append(f'char id={c} x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=7 page=0 chnl=15'); continue
    p=lambda i,j: 0<=i<w and 0<=j<hh and fl.getpixel((a+i,b+j))[3]>0
    g=set()
    for j in range(hh):
        for i in range(w):
            e=p(i,j); A,B,C_,D_=p(i,j-1),p(i+1,j),p(i-1,j),p(i,j+1)
            for dx,dy,v in((0,0,A if C_==A and C_!=D_ and A!=B else e),(1,0,B if A==B and A!=C_ and B!=D_ else e),(0,1,C_ if D_==C_ and D_!=B and C_!=A else e),(1,1,D_ if B==D_ and B!=A and D_!=C_ else e)):
                if v: g.add((2*i+dx,2*j+dy))
    lw,lh=2*w+2,2*hh+2
    if x+lw+1>W: x=0; y+=alto+1; alto=0
    for i,j in g:
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1),(1,1)):
            q=(i+dx,j+dy)
            if q not in g and x+1+q[0]<W: im.putpixel((x+1+q[0],y+1+q[1]),h('251736'))
    for i,j in g:
        Y=2*yo+j-6   # 0 = alto da maiuscula, 15 = pe
        k='8b1c2d' if Y<11 else '60121d'
        if Y<5: k='bd3e3c'
        if (i,j-1) not in g and Y<11: k='ec847c' if Y<5 else 'bd3e3c'
        im.putpixel((x+1+i,y+1+j),h(k))
    L.append(f'char id={c} x={x} y={y} width={lw} height={lh} xoffset=-1 yoffset={2*yo-1} xadvance={2*w+2} page=0 chnl=15'); x+=lw+1; alto=max(alto,lh)
A=y+alto+1; im.crop((0,0,W,A)).save('titulo.png')
open('titulo.fnt','w').write(f'info face="MagoTitulo" size=24 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1\ncommon lineHeight=27 base=22 scaleW={W} scaleH={A} pages=1 packed=0\npage id=0 file="titulo.png"\nchars count={len(L)}\n'+'\n'.join(L)+'\n')
print(len(L),'letras grandes',A)
