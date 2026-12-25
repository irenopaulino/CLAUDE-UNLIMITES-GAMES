# Leva letra e pecas para a pagina do celular: python3 pagina.py (depois de letras.py, titulo.py e pecas.py)
import base64,io,json,os,re
from PIL import Image
aqui=os.path.dirname(os.path.abspath(__file__)); ui=os.path.join(aqui,'..')
def uri(im): b=io.BytesIO(); im.save(b,'PNG',optimize=True); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
abre=lambda n: Image.open(os.path.join(ui,n+'.png'))
# parede de pedra do fundo, um ladrilho que se repete
h=lambda c: tuple(int(c[i:i+2],16) for i in(0,2,4))
p=Image.new('RGB',(64,64),h('141830'))
for fila in range(4):
    x=-(fila%2)*11
    for k,w in enumerate((21,26,17,21,26,17)[:4+fila%2]):
        for j in range(1,15):
            for i in range(1,w):
                if (i,j) in((1,1),(w-1,1),(1,14),(w-1,14)): continue
                cor='3e4262' if j==1 and i%9 else '1d2138' if j==14 else '262a42'
                if cor=='1d2138': cor='141830'
                p.putpixel(((x+i)%64,fila*16+j),h(cor))
        x+=w
le=lambda n: {chr(int(q[0])):[int(v) for v in q[1:]] for q in re.findall(r'id=(\d+) x=(\d+) y=(\d+) width=(\d+) height=(\d+) xoffset=-?\d+ yoffset=(-?\d+) xadvance=(\d+)',open(os.path.join(ui,n+'.fnt')).read())}
f=os.path.join(aqui,'../../../planejamento/celular/pagina.html'); s=open(f).read()
css=':root{--parede:url(%s);--painel:url(%s);--tabua:url(%s);--apertada:url(%s);--tela:url(%s);--tela-ap:url(%s);--sair:url(%s);--sair-ap:url(%s)}'%tuple(map(uri,(p,*map(abre,('painel','tabua','tabua-apertada','tela','tela-apertado','tela-sair','tela-sair-apertado')))))
s,a=re.subn(r'/\*PECAS\*/.*?/\*FIM\*/',lambda _:'/*PECAS*/'+css+'/*FIM*/',s,flags=re.S)
s,b=re.subn(r'/\*LETRA\*/.*?/\*FIM\*/',lambda _:'/*LETRA*/'+json.dumps({'i':uri(abre('letra')),'m':le('letra'),'ti':uri(abre('titulo')),'tm':le('titulo')},ensure_ascii=False,separators=(',',':')).replace('</','<\\/')+'/*FIM*/',s,flags=re.S)
assert a==b==1; open(f,'w').write(s); print(len(s),'letras na pagina')
