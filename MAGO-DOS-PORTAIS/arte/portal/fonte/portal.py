# Gera os portais: folhas em arte/portal/ e os quadros em texto de scripts/art/portal_art.gd
# python3 arte/portal/fonte/portal.py   (precisa de Pillow e numpy)
import numpy as np, os
from PIL import Image
W,H,CX,CY=54,76,26.5,42.
YY,XX=np.mgrid[0:H,0:W].astype(float)
A,B=12.2,27.
P=2.1            # mais que 2 = pontas redondas, sem bico
N=16; P2=2*np.pi
MIOLO=dict(K='241943',g='241943',f='33246c',h='4a2c86',v='52349a',s='c48ae4',w='eaffff')
PAL={'azul':dict(MIOLO,d='1d74a4',c='38b6ff',b='8ce6ff',a='eaffff'),'laranja':dict(MIOLO,K='4c1a2c',d='c8701f',c='ff8a29',b='ffd9a0',a='fff2c4',w='fff2c4')}
def imagem(g,n):
    im=np.zeros((H,W,4),'uint8')
    for k,v in PAL[n].items(): im[g==k]=[int(v[i:i+2],16) for i in(0,2,4)]+[255]
    return Image.fromarray(im)
# estrelas: x, y, tamanho maximo, quando brilha (0..1)
EST={'azul':[(31,29,2,.10),(21,39,1,.45),(30,50,2,.62),(24,60,1,.85),(34,40,0,.3),(26,24,0,.7),(20,48,0,.15),(27,34,0,.5),(33,57,0,.95),(24,45,0,.8),(29,20,0,.4),(36,34,0,.6),(18,33,0,.0)],
 'laranja':[(22,27,1,.30),(31,36,2,.75),(21,46,1,.05),(28,58,2,.50),(25,20,0,.1),(33,27,0,.55),(18,37,0,.9),(27,42,0,.35),(34,48,0,.2),(22,54,0,.7),(26,31,0,.0),(31,51,0,.45),(35,41,0,.8)]}
def quadro(t,n,A=A,B=B,cheio=True):
    g=np.full((H,W),'.',dtype='<U1'); sem=0 if n=='azul' else 2.1; T=P2*t/N
    X_,Y_=np.abs(XX-CX)/A,np.abs(YY-CY)/B; r=np.maximum(1e-6,(X_**P+Y_**P)**(1/P))
    gx,gy=(X_/r)**(P-1)/A,(Y_/r)**(P-1)/B; d=(r-1)/np.hypot(gx,gy)
    th=np.arctan2((YY-CY)/B,(XX-CX)/A)
    g[d<0]='g'
    # nevoa em diagonal, desliza devagar
    x,y=XX-CX,YY-CY; u=y*.55+x*.85
    nev=np.sin(u*.23+sem+.35*np.sin(T))+.55*np.sin(x*.31-y*.12+sem*3+.5*np.cos(T))+.40*np.sin(y*.37+x*.22+1+sem)
    g[(d<0)&(nev>.55)]='f'; g[(d<0)&(nev>1.28)]='h'
    g[(d<0)&(d>-3.1)&(g=='g')]='f'                                  # o fundo clareia junto do anel
    luz=-(YY-CY)/B*.8-(XX-CX)/A*.3
    anel=(d>-1.25)&(d<.75); g[(d>-2.05)&(d<=-1.25)]='v'
    g[anel]='c'; g[anel&(luz>(.12 if n=='azul' else .78))]='b'; g[anel&(luz<-.55)&(d>-.25)]='d'
    for fase,tam in((0,.62),(2.4,.34),(4.3,.45)):
        tam*=1 if n=='azul' else .62                    # brilhos correndo pelo anel
        k=(th-T-fase+np.pi)%P2-np.pi; m=anel&(np.abs(k)<tam); g[m&(g=='c')]='b'; g[anel&(np.abs(k)<tam*.55)&(luz>-.35)&(d<.35)]='a'
    # falhas pequenas: o anel nao e um cano perfeito
    for i,(a0,l) in enumerate(((.8,.07),(2.2,.05),(3.6,.08),(5.2,.06))):
        k=(th-T-a0+np.pi)%P2-np.pi; g[anel&(np.abs(k)<l)&(d>.0)]="d"
    c=g!='.'; bo=~c&(np.roll(c,1,0)|np.roll(c,-1,0)|np.roll(c,1,1)|np.roll(c,-1,1)); g[bo]='K'
    for x0,y0,tm,f0 in EST[n]:
        br=.5+.5*np.cos(T-P2*f0)
        if not cheio: continue
        x0=int(round(CX+(x0-CX)*.88))
        if d[y0,x0]>-3.2: continue
        k=int(round(tm*br)) if tm else 0
        if tm==0 and br<.18: continue
        for q in range(1,k+1):
            for yy,xx in((y0-q,x0),(y0+q,x0),(y0,x0-q),(y0,x0+q)): g[yy,xx]='s'
        g[y0,x0]='w' if (k or br>.8) else 's'
    # poucos pingos soltos em volta, que nascem no anel e somem
    for i,a in enumerate((.5,1.9,2.9,4.0,5.3)):
        q=(t/N+i*.37+sem)%1.0
        if not cheio: continue
        if q>.7: continue
        e=1.6+q*4.2; xx=int(round(CX+np.cos(a)*(A+e))); yy=int(round(CY+np.sin(a)*(B+e)-q*2))
        if 0<xx<W-1 and 0<yy<H-1 and g[yy,xx]=='.': g[yy,xx]='b' if q<.25 else 'c' if q<.5 else 'd'
    return g
def pinta(g,pts):
    for x,y,c in pts:
        if 0<=x<W and 0<=y<H: g[y,x]=c
def estrela(g,k,c='b'):
    x,y=26,42
    for q in range(1,k+1): pinta(g,[(x-q,y,c),(x+q,y,c)]) if q<=k//2 or k<3 else None; pinta(g,[(x,y-q,c),(x,y+q,c)])
    pinta(g,[(x,y,'a')]); return g
def lascas(g,l,c):
    for i,a in enumerate(np.linspace(.3,6.0,9)): pinta(g,[(int(round(CX+np.cos(a)*l*(1+.25*(i%2)))),int(round(CY+np.sin(a)*l*2.0*(1-.15*(i%3)))),c)])
    return g
VAZIO=lambda: np.full((H,W),'.',dtype='<U1')
def abre(n):
    """ponto de luz, fenda, estica, passa do tamanho e assenta"""
    f=[estrela(VAZIO(),5)]
    f+=[quadro(0,n,1.9,11,False),quadro(1,n,5.0,22,False),lascas(quadro(2,n,9.6,29.6,False),17,'c'),lascas(quadro(3,n,13.6,25.4),20,'d'),quadro(4,n,11.6,27.6)]
    return f
def fecha(n):
    f=[quadro(0,n,12.9,26.2),quadro(1,n,8.0,27.8,False),quadro(2,n,4.0,24,False),quadro(3,n,1.7,13,False),estrela(VAZIO(),4),lascas(estrela(VAZIO(),1),7,'c')]
    return f
def recorta(g):
    ys,xs=np.where(g!='.'); y0,x0=ys.min(),xs.min(); return g[y0:ys.max()+1,x0:xs.max()+1],(int(x0)-27,int(y0)-42)
if __name__=='__main__':
    os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..'))
    o=['extends RefCounted','## Portais: quadros em texto, uma letra por pixel ("." e transparente).','## GERADO por arte/portal/fonte/portal.py: nao edite aqui, edite la e rode de novo.',
       '## Cada quadro: [deslocamento do canto ate o centro do portal, linhas].','','const PALETTES := {']
    nome={'azul':'blue','laranja':'orange'}
    for n in nome: o.append('\t"%s": {%s},'%(nome[n],', '.join('"%s": "%s"'%kv for kv in PAL[n].items())))
    o+=['}','','const FRAMES := {']
    for n in nome:
        fila=[('abre',abre(n)),('idle',[quadro(t,n) for t in range(N)]),('fecha',fecha(n))]
        folha=Image.new('RGBA',(W*N,H*3)); o.append('\t"%s": {'%nome[n])
        for r,(k,fs) in enumerate(fila):
            o.append('\t\t"%s": ['%k)
            for i,g in enumerate(fs):
                folha.paste(imagem(g,n),(i*W,r*H)); c,(dx,dy)=recorta(g)
                o.append('\t\t\t[Vector2(%d, %d), ['%(dx,dy)); o+=['\t\t\t\t"%s",'%''.join(l) for l in c]; o.append('\t\t\t]],')
            o.append('\t\t],')
        o.append('\t},'); folha.save('arte/portal/%s.png'%n)
    o+=['}','','static func sprites() -> Dictionary:','\tvar result := {}','\tfor who in FRAMES:','\t\tvar colors := {}','\t\tfor key in PALETTES[who]:','\t\t\tcolors[key] = Color.html(PALETTES[who][key])',
        '\t\tresult[who] = {}','\t\tfor clip in FRAMES[who]:','\t\t\tvar list := []','\t\t\tfor frame in FRAMES[who][clip]:','\t\t\t\tvar rows: Array = frame[1]',
        '\t\t\t\tvar img := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)','\t\t\t\tfor y in range(rows.size()):','\t\t\t\t\tvar row := String(rows[y])',
        '\t\t\t\t\tfor x in range(row.length()):','\t\t\t\t\t\tif row[x] != ".":','\t\t\t\t\t\t\timg.set_pixel(x, y, colors[row[x]])',
        '\t\t\t\tlist.append({"tex": ImageTexture.create_from_image(img), "offset": frame[0]})','\t\t\tresult[who][clip] = list','\treturn result','']
    open('scripts/art/portal_art.gd','w').write('\n'.join(o))
