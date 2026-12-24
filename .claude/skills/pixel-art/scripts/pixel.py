#!/usr/bin/env python3
"""Oficina de pixel art: cada sprite e um .txt, cada letra e um pixel. So precisa de Pillow.

  numera   a.txt [--linhas 20-30]          mostra o desenho com regua de linha e coluna
  troca    a.txt LINHA "ANTES" "DEPOIS"    troca um trecho; recusa se o tamanho mudar ou se nao for unico
  dobra    a.txt 10,12 -o b.txt            repete linhas (esticar: stretch)
  tira     a.txt 10,11 -o b.txt            remove linhas (achatar: squash)
  confere  a.txt [...]                     acha erro: letra errada, linha torta, pixel solto, parte que some no escuro
  ver      a.txt [...] -o saida.png        desenha grande + tamanho do jogo, no escuro e no claro
  compara  antes.txt depois.txt -o s.png   lado a lado
  gif      anim.json -o saida.gif          monta a animacao
  tira_de_quadros anim.json -o s.png       os quadros da animacao parados, para olhar
  exporta  a.txt [...] -o folha.png        folha transparente para o jogo + .json com posicao e ancora

Formato do .txt: a primeira linha pode ser "@ancora X Y" (ponto do chao entre os pes, ou o centro de um efeito).
"." e transparente. As letras vem de paleta.json (a da pasta do sprite, se existir, senao a da skill)."""
import argparse, json, os, sys
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ESCURO, CLARO = (25, 29, 48), (198, 186, 200)


def morre(m):
    sys.exit('ERRO: ' + m)


def paleta(perto=None):
    d = os.path.dirname(os.path.abspath(perto)) if perto else RAIZ
    while True:
        p = os.path.join(d, 'paleta.json')
        if os.path.exists(p):
            break
        if os.path.dirname(d) == d:
            p = os.path.join(RAIZ, 'paleta.json')
            break
        d = os.path.dirname(d)
    return {k: tuple(int(v[0][i:i + 2], 16) for i in (0, 2, 4)) for k, v in json.load(open(p, encoding='utf-8')).items()}


def le(f):
    if not os.path.exists(f):
        morre(f'{f} nao existe')
    L = open(f, encoding='utf-8').read().rstrip('\n').split('\n')
    anc = None
    if L[0].startswith('@ancora'):
        anc = tuple(map(int, L[0].split()[1:3]))
        L = L[1:]
    return L, anc or (max(map(len, L)) // 2, len(L))


def grava(f, L, anc):
    open(f, 'w', encoding='utf-8').write(f'@ancora {anc[0]} {anc[1]}\n' + '\n'.join(L) + '\n')


def imagem(f):
    L, anc = le(f)
    P = paleta(f)
    im = Image.new('RGBA', (max(map(len, L)), len(L)))
    for y, l in enumerate(L):
        for x, c in enumerate(l):
            if c != '.':
                if c not in P:
                    morre(f'{f} linha {y} coluna {x}: letra "{c}" nao esta na paleta')
                im.putpixel((x, y), (*P[c], 255))
    return im, anc


def brilho(c):
    return .2126 * c[0] + .7152 * c[1] + .0722 * c[2]


def numera(a):
    L, anc = le(a.arq)
    i, j = (map(int, a.linhas.split('-')) if a.linhas else (0, len(L) - 1))
    w = max(map(len, L))
    print('     ' + ''.join(str(x // 10) for x in range(w)))
    print('     ' + ''.join(str(x % 10) for x in range(w)))
    for y in range(i, min(j, len(L) - 1) + 1):
        print(f'{y:3d}  {L[y]}')
    print('ancora', *anc)


def troca(a):
    L, anc = le(a.arq)
    if len(a.antes) != len(a.depois):
        morre(f'tamanhos diferentes: antes tem {len(a.antes)}, depois tem {len(a.depois)}. Nada mudou.')
    if not 0 <= a.linha < len(L):
        morre('essa linha nao existe')
    n = L[a.linha].count(a.antes)
    if n != 1:
        morre(f'o trecho aparece {n} vezes na linha {a.linha}: {L[a.linha]}  Use um trecho unico. Nada mudou.')
    L[a.linha] = L[a.linha].replace(a.antes, a.depois)
    grava(a.arq, L, anc)
    print(f'{a.linha:3d}  {L[a.linha]}')


def linhas(a):
    L, (ax, ay) = le(a.arq)
    q = sorted(int(x) for x in a.quais.split(','))
    if a.cmd == 'dobra':
        N = [l for y, l in enumerate(L) for l in [l] * (1 + q.count(y))]
        d = sum(1 for y in q if y < ay)
    else:
        N = [l for y, l in enumerate(L) if y not in q]
        d = -sum(1 for y in set(q) if y < ay)
    grava(a.o, N, (ax, ay + d))
    print('gravado', a.o, '- confira se o rosto nao deformou e compense na largura (esticou afina, achatou alarga)')


def confere(a):
    ruim = 0
    for f in a.arq:
        L, anc = le(f)
        P = paleta(f)
        g = {(x, y): c for y, l in enumerate(L) for x, c in enumerate(l) if c != '.'}
        print(f'== {f}: {len(g)} pixels, {len(set(g.values()))} cores, ancora {anc}')
        for (x, y), c in g.items():
            if c not in P:
                print(f'  ERRO letra "{c}" fora da paleta em linha {y} coluna {x}')
                ruim = 1
        w = {len(l) for l in L}
        if len(w) > 1:
            print(f'  ERRO linhas com larguras diferentes {sorted(w)}: provavelmente faltou ou sobrou pixel')
            ruim = 1
        if ruim or not g:
            continue
        v8 = [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1) if i or j]
        solto = [(y, x, c) for (x, y), c in g.items() if all(g.get((x + i, y + j)) != c for i, j in v8)]
        if solto:
            print(f'  {len(solto)} pixels soltos (linha, coluna, letra). Brilho e no da madeira podem ficar, o resto e sujeira:')
            print('   ', solto[:24])
        fundo = brilho(ESCURO)
        borda = [(x, y) for (x, y) in g if any((x + i, y + j) not in g for i, j in v8)]
        dentro = {}
        for p in g:
            if p not in borda:
                dentro.setdefault(g[p], 0)
                dentro[g[p]] += 1
        some = {c: n for c, n in dentro.items() if n >= 8 and abs(brilho(P[c]) - fundo) < 18}
        if some:
            print(f'  AVISO some no fundo escuro (brilho perto de {fundo:.0f}): {some}. Clareie so essas letras.')
        claros = sum(1 for p in borda if brilho(P[g[p]]) > 200)
        if claros > len(borda) * .15:
            print(f'  AVISO contorno aberto: {claros} de {len(borda)} pixels da borda sao claros')
    sys.exit(ruim)


def cola(im, fundo, k):
    c = Image.new('RGB', im.size, fundo)
    c.paste(im, (0, 0), im)
    return c.resize((im.width * k, im.height * k), 0)


def ver(a):
    ims = [imagem(f)[0] for f in a.arq]
    k = a.zoom or max(3, min(12, 1600 // sum(i.width for i in ims)))
    W, H = sum(i.width for i in ims), max(i.height for i in ims)
    o = Image.new('RGB', (W * k, H * k + H * 4 + 8), (0, 0, 0))
    x = 0
    for i in ims:
        o.paste(cola(i, ESCURO, k), (x * k, 0))
        x += i.width
    x = 0
    for fundo in (ESCURO, CLARO):
        for i in ims:
            if x + i.width * 2 <= W * k:
                o.paste(cola(i, fundo, 2), (x, H * k + 8))
            x += i.width * 2
    o.save(a.o)
    print(a.o, o.size, '- em cima ampliado, embaixo no tamanho 2x no escuro e no claro. ABRA a imagem e olhe.')


def quadros(f):
    J = json.load(open(f, encoding='utf-8'))
    base = os.path.dirname(os.path.abspath(f))
    fundo = J.get('fundo', '191d30')
    cache, out = {}, []
    for q in J['quadros']:
        c = Image.new('RGB', tuple(J['tamanho']), tuple(int(fundo[i:i + 2], 16) for i in (0, 2, 4)))
        for n, x, y in q['pecas']:
            if n not in cache:
                cache[n] = imagem(os.path.join(base, n + '.txt'))
            im, (ax, ay) = cache[n]
            c.paste(im, (x - ax, y - ay), im)
        out.append((c, q['ms']))
    return out


def gif(a):
    Q = quadros(a.arq)
    k = a.zoom or 5
    G = [c.resize((c.width * k, c.height * k), 0) for c, _ in Q]
    todas = Image.new('RGB', (Q[0][0].width, Q[0][0].height * len(Q)))
    for i, (c, _) in enumerate(Q):
        todas.paste(c, (0, i * c.height))
    p = todas.quantize(255, dither=0)
    G = [g.quantize(palette=p, dither=0) for g in G]
    G[0].save(a.o, save_all=True, append_images=G[1:], duration=[m for _, m in Q], loop=0)
    print(a.o, len(G), 'quadros')


def parada(a):
    Q = quadros(a.arq)
    k, co = a.zoom or 3, 6
    w, h = Q[0][0].width * k + 4, Q[0][0].height * k + 4
    o = Image.new('RGB', (w * min(co, len(Q)), h * ((len(Q) + co - 1) // co)))
    for i, (c, _) in enumerate(Q):
        o.paste(c.resize((w - 4, h - 4), 0), (i % co * w, i // co * h))
    o.save(a.o)
    print(a.o, o.size)


def exporta(a):
    ims = [imagem(f) for f in a.arq]
    w, h = max(i.width for i, _ in ims), max(i.height for i, _ in ims)
    co = min(8, len(ims))
    o = Image.new('RGBA', (w * co, h * ((len(ims) + co - 1) // co)))
    M = {}
    for n, (f, (i, anc)) in enumerate(zip(a.arq, ims)):
        x, y = n % co * w, n // co * h
        o.paste(i, (x, y))
        M[os.path.splitext(os.path.basename(f))[0]] = dict(x=x, y=y, w=i.width, h=i.height, ancora=anc)
    o.save(a.o)
    json.dump(M, open(os.path.splitext(a.o)[0] + '.json', 'w'), indent=1)
    print(a.o, o.size)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest='cmd', required=True)
    q = s.add_parser('numera'); q.add_argument('arq'); q.add_argument('--linhas'); q.set_defaults(f=numera)
    q = s.add_parser('troca'); q.add_argument('arq'); q.add_argument('linha', type=int); q.add_argument('antes'); q.add_argument('depois'); q.set_defaults(f=troca)
    for n in ('dobra', 'tira'):
        q = s.add_parser(n); q.add_argument('arq'); q.add_argument('quais'); q.add_argument('-o', required=True); q.set_defaults(f=linhas)
    q = s.add_parser('confere'); q.add_argument('arq', nargs='+'); q.set_defaults(f=confere)
    for n, f, m in (('ver', ver, '+'), ('compara', ver, 2), ('exporta', exporta, '+')):
        q = s.add_parser(n); q.add_argument('arq', nargs=m); q.add_argument('-o', required=True); q.add_argument('--zoom', type=int); q.set_defaults(f=f)
    for n, f in (('gif', gif), ('tira_de_quadros', parada)):
        q = s.add_parser(n); q.add_argument('arq'); q.add_argument('-o', required=True); q.add_argument('--zoom', type=int); q.set_defaults(f=f)
    a = p.parse_args()
    a.f(a)


if __name__ == '__main__':
    main()
