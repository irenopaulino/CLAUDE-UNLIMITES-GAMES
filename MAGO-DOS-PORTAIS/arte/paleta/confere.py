# Procura cor fora da paleta-mestra nas artes e no codigo: python3 arte/paleta/confere.py
import glob,json,os,re,sys
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
P={h.lower() for h in re.findall(r'"([0-9a-fA-F]{6})"',open('arte/paleta/paleta-mestra.json').read())}
RGB=[tuple(int(h[i:i+2],16) for i in(0,2,4)) for h in P]
perto=lambda c:min(max(abs(a-b) for a,b in zip(c,p)) for p in RGB)<=3
# salas tem a luz pintada por cima; amostras e previas nao vao para o jogo; letra e branca e pintada no jogo
PULA=('/cenario/','/amostra','/fonte/','paleta.png','letra.png')
erros=0
for f in sorted(glob.glob('arte/**/*.png',recursive=True)):
    if any(p in f for p in PULA): continue
    ruins={'%02x%02x%02x'%c[:3] for n,c in Image.open(f).convert('RGBA').getcolors(1<<24) if c[3] and not perto(c[:3])}
    if ruins: erros+=1; print(f,'fora da paleta:',' '.join(sorted(ruins)[:8]))
for f in sorted(glob.glob('scripts/**/*.gd',recursive=True)):
    for n,l in enumerate(open(f),1):
        for h in re.findall(r'Color\("#([0-9a-fA-F]{6})"',l):
            if not perto(tuple(int(h[i:i+2],16) for i in(0,2,4))): erros+=1; print(f'{f}:{n} #{h}')
print('tudo na paleta' if not erros else f'{erros} fora da paleta'); sys.exit(bool(erros))
