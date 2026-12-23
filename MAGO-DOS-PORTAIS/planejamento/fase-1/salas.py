"""Fase 1 em dados: desenha os mapas e confere as medidas.
Uso: python3 planejamento/fase-1/salas.py   (precisa de Pillow)
Unidade = pixel do jogo. Chao em y=232, teto em y=24, uma tela = 480.
buracos (x0,x1,tipo) | plat (x,y,larg) | runa/apagada/pisca/parede (x,y,l,a)
quem (tipo,x,y,escudo) | par (azul x,y, laranja x,y) = solucao de exemplo
grade fechada corta portal, como runa acesa. Inimigo com escudo tranca a saida.
"""
import math, os, sys
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__))
LUGARES = {1: "Cela e sala do guarda", 2: "Corredor das celas", 3: "Depósito", 4: "Chefe do meio: o Guardião",
           5: "Posto dos guardas", 6: "Fornalha", 7: "Chefe final: o Olho-Polvo"}
S = []
def sala(lugar, cod, nome, larg, limpo, mortes, **k):
    S.append(dict(lugar=lugar, cod=cod, nome=nome, larg=larg, limpo=limpo, mortes=mortes, **k))
C = 232
sala(1,"1.1","O selo racha",480,45,0, runa=[(0,24,18,208),(238,24,22,126)], apagada=[(238,150,22,82)], quem=[("caveira",400,C,"")], par=[(200,205,300,205)])
sala(1,"1.2","Por cima da runa",960,60,0, runa=[(430,110,24,122),(700,24,24,126)], apagada=[(700,150,24,82)], par=[(400,100,500,60),(670,205,760,205)], bau=[(880,C)])
sala(1,"1.3","Largo demais",1200,75,1, buracos=[(300,390,"fosso"),(700,930,"espinho")], plat=[(480,118,70)], quem=[("caveira",590,C,""),("caveira",1080,C,"")], par=[(685,210,940,205),(420,205,500,98)], segredo=[(515,118)])
sala(2,"2.1","Curto, médio, longo",1080,45,0, buracos=[(200,290,"fosso"),(420,590,"fosso"),(700,930,"fosso")], par=[(690,208,945,208)])
sala(2,"2.2","Por baixo e por cima",1200,55,1, buracos=[(260,490,"espinho"),(720,950,"espinho")], runa=[(365,24,24,150),(825,110,24,122)], quem=[("goblin",620,C,"")], par=[(245,212,505,212),(700,110,955,60)])
sala(2,"2.3","Aranhas no fosso",1200,60,1, buracos=[(300,460,"fosso"),(640,800,"fosso")], quem=[("aranha",380,120,""),("aranha",720,110,""),("aranha",960,130,""),("goblin",560,C,"")], par=[(560,215,720,150)])
sala(2,"2.4","Ache a runa apagada",1200,60,1, runa=[(300,24,24,126),(620,110,24,122),(920,24,24,106),(920,175,24,57)], apagada=[(300,150,24,82),(620,24,24,86),(920,130,24,45)], plat=[(440,84,70)], quem=[("morcego",760,90,""),("morcego",1080,100,"")], par=[(270,205,360,205),(600,104,690,40),(880,150,985,155),(420,205,475,60)], segredo=[(475,84)])
sala(2,"2.5","Portal no ar",1440,70,2, buracos=[(240,560,"fosso"),(760,1240,"espinho")], plat=[(980,200,50)], quem=[("morcego",660,90,""),("morcego",1010,90,"")], par=[(320,110,575,90),(745,208,1000,180),(1015,180,1255,208)])
sala(2,"2.6","Prova: a ronda",1440,70,2, buracos=[(420,590,"fosso"),(1040,1270,"espinho")], pisca=[(760,24,24,208)], runa=[(1145,24,24,150)], quem=[("goblin",300,C,""),("aranha",505,110,""),("caveira",900,C,"")], par=[(730,205,830,205),(1028,212,1284,212)], bau=[(1380,C)])
sala(3,"3.1","A caixa atravessa",960,50,0, runa=[(420,130,24,102)], caixa=[(300,C)], botao=[(480,C)], grade=[700], par=[(300,215,480,60)])
sala(3,"3.2","A caixa no fosso",1200,60,1, buracos=[(380,610,"fosso"),(980,1080,"fosso")], caixa=[(365,C)], botao=[(700,C)], grade=[860], quem=[("goblin",930,C,"")], par=[(365,214,620,205)])
sala(3,"3.3","Que tombo",1200,60,1, buracos=[(560,660,"fosso")], plat=[(760,150,90),(1000,84,70)], quem=[("goblin",420,C,"queda"),("goblin",800,150,"queda")], par=[(420,215,470,50),(800,138,870,40),(980,205,1030,60)], segredo=[(1035,84)])
sala(3,"3.4","Caixa na cabeça",1200,65,1, plat=[(900,160,90)], caixa=[(520,C),(780,C)], quem=[("caveira",640,C,"queda"),("cultista",940,160,"queda")], par=[(520,215,640,50),(780,215,940,40)])
sala(3,"3.5","A caixa é escudo",1440,65,1, buracos=[(820,990,"espinho")], caixa=[(260,C),(780,C)], dardo=[(700,205,-1),(1350,205,-1)], par=[(260,215,480,205),(780,214,1010,205)])
sala(3,"3.6","Prova: dois botões",1440,80,2, buracos=[(700,930,"espinho")], runa=[(340,24,24,126)], apagada=[(340,150,24,82)], caixa=[(290,C),(685,C)], botao=[(420,C),(1000,C)], grade=[520,1240], quem=[("goblin",1120,C,"queda")], par=[(290,215,400,205),(685,214,940,205),(1120,215,1170,50)], bau=[(1380,C)])
sala(3,"3.7","Devolva o dardo",960,50,0, parede=[(700,150,24,82)], dardo=[(700,200,-1)], alavanca=[(780,200)], grade=[900], par=[(590,200,830,200)])
sala(4,"G","O Guardião",960,110,3, plat=[(170,184,92),(434,140,92),(700,184,92)], quem=[("GUARDIÃO",700,C,"tiro")], par=[(520,205,760,205)])
sala(5,"4.1","Laranja atrás dele",1200,60,1, parede=[(400,196,16,36)], plat=[(980,150,100)], quem=[("cultista",700,C,"tiro"),("cultista",1030,150,"tiro")], par=[(520,205,745,205),(880,165,1085,130)])
sala(5,"4.2","Magia pela fresta",1200,65,1, buracos=[(860,960,"espinho")], runa=[(520,90,24,142)], alavanca=[(640,60)], grade=[800], quem=[("caveira",1060,C,"")], par=[(420,110,560,50)])
sala(5,"4.3","Fogo cruzado",1200,65,2, quem=[("cultista",420,C,"tiro"),("cultista",860,C,"tiro")], par=[(620,200,480,200),(660,200,800,200)])
sala(5,"4.4","Corredor de dardos",1440,65,2, buracos=[(620,720,"espinho")], fogo=[420,760,1100], plat=[(500,182,60),(840,182,60),(1180,182,60),(560,84,60)], dardo=[(1400,205,-1)], par=[(520,162,590,60)], segredo=[(590,84)])
sala(5,"4.5","Prova: o posto",1440,85,2, buracos=[(1130,1360,"espinho")], runa=[(640,24,24,106),(640,175,24,57)], alavanca=[(760,150)], grade=[860], quem=[("caveira",460,C,"tiro"),("goblin",980,C,""),("goblin",1060,C,"")], par=[(300,205,505,205),(600,155,700,150),(1118,208,1374,208)], bau=[(1415,C)])
sala(6,"5.1","Dois pares no ar",1080,55,1, buracos=[(240,740,"fosso")], par=[(320,110,570,60),(610,140,770,100)])
sala(6,"5.2","O fogo respira",1200,55,1, buracos=[(660,870,"lava")], fogo=[300,420,540,960], par=[(648,208,890,150)])
sala(6,"5.3","Cão na lava",1200,60,1, buracos=[(520,690,"lava"),(880,1050,"lava")], plat=[(1080,84,70)], quem=[("cao",380,C,"queda"),("cao",800,C,"queda")], par=[(380,212,605,150),(800,212,965,150),(1060,205,1110,60)], segredo=[(1115,84)])
sala(6,"5.4","A lava sobe",960,60,2, sobe=True, plat=[(180,182,90),(420,130,60),(640,90,60),(860,90,100)], par=[(440,110,665,70)])
sala(6,"5.5","A caixa boia",1200,70,1, buracos=[(400,880,"lava")], runa=[(500,24,24,120)], caixa=[(360,C)], boia=[(600,214)], quem=[("aranha",740,110,"")], par=[(360,214,600,205),(680,110,900,100)])
sala(6,"5.6","Prova: a fornalha",1680,100,3, buracos=[(340,570,"lava"),(1330,1570,"lava")], runa=[(445,24,24,150),(860,90,24,142)], fogo=[260], alavanca=[(960,60)], grade=[1040], quem=[("cao",700,C,""),("cultista",1220,C,"tiro")], par=[(326,212,585,212),(770,110,900,50),(1120,205,1265,205),(1318,208,1580,208)], bau=[(1640,C)])
sala(7,"O","O Olho-Polvo",960,150,4, plat=[(150,182,92),(434,140,92),(720,182,92)], quem=[("OLHO-POLVO",700,100,"tiro"),("olhinho",600,70,""),("olhinho",790,60,""),("olhinho",620,150,"")], par=[(520,130,760,90)])

ALCANCE, PULO, DUPLO, ALTO = 265, 122, 212, 103
def cruza(a, b, r):
    x, y, l, h = r
    return any(x <= a[0]+(b[0]-a[0])*t/200 <= x+l and y <= a[1]+(b[1]-a[1])*t/200 <= y+h for t in range(201))
def confere():
    erros = []
    for s in S:
        for p in s.get("par", []):
            a, b = p[:2], p[2:]; d = math.dist(a, b)
            if d > ALCANCE: erros.append(f"{s['cod']}: par de {d:.0f} px passa do alcance")
            for r in s.get("runa", []) + [(gx, 24, 12, 208) for gx in s.get("grade", [])]:
                if cruza(a, b, r): erros.append(f"{s['cod']}: par {p} cruza runa acesa {r}")
            if not (24 <= a[1] <= 244 and 24 <= b[1] <= 244): erros.append(f"{s['cod']}: par fora da tela")
        apoio = [(p[0], p[0]+p[2]) for p in s.get("plat", [])] + [(c[0]-9, c[0]+9) for c in s.get("boia", [])]
        for x0, x1, tipo in s.get("buracos", []):
            pts = sorted([(x0, x0)] + [a for a in apoio if a[0] > x0 and a[1] < x1] + [(x1, x1)])
            for (_, e), (d_, _) in zip(pts, pts[1:]):
                v = d_-e
                if DUPLO < v and not any(min(p[0], p[2]) < d_ and max(p[0], p[2]) > e for p in s.get("par", [])): erros.append(f"{s['cod']}: vao de {v} sem portal")
                if PULO-15 < v < PULO+8 or DUPLO-15 < v < DUPLO+8:
                    if v not in (210,): erros.append(f"{s['cod']}: vao de {v} no limite do pulo")
        for q in s.get("quem", []):
            if q[2] == C and any(x0 < q[1] < x1 for x0, x1, _ in s.get("buracos", [])): erros.append(f"{s['cod']}: {q[0]} nasce no buraco")
        for cx, cy in s.get("caixa", []) + s.get("botao", []) + s.get("bau", []):
            if any(x0 < cx < x1 for x0, x1, _ in s.get("buracos", [])): erros.append(f"{s['cod']}: objeto no buraco")
    return erros
F = lambda n, b=False: ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf" % ("-Bold" if b else ""), n)
def desenha(lug):
    salas = [s for s in S if s["lugar"] == lug]; W = 1780; ALT = 330
    im = Image.new("RGB", (W, 100+ALT*len(salas)+70), "#12142a"); d = ImageDraw.Draw(im)
    d.text((40, 28), LUGARES[lug], font=F(38, True), fill="#ffe9a8")
    for i, s in enumerate(salas):
        ox, oy = 40, 100+i*ALT; X = lambda x: ox+x; Y = lambda y: oy+36+y-14
        d.text((ox, oy-2), f"{s['cod']}  {s['nome']}", font=F(25, True), fill="white")
        L = s["larg"]; d.rectangle((X(0), Y(24), X(L), Y(270)), fill="#23264a")
        for t in range(480, L, 480): d.line((X(t), Y(24), X(t), Y(232)), fill="#32366a", width=2)
        d.rectangle((X(0), Y(16), X(L), Y(24)), fill="#7c83a8")
        x = 0
        for x0, x1, tipo in s.get("buracos", [])+[(L, L, "")]:
            d.rectangle((X(x), Y(232), X(x0), Y(270)), fill="#7c83a8"); d.line((X(x), Y(232), X(x0), Y(232)), fill="#dfe4ff", width=3); x = x1
            if tipo == "lava": d.rectangle((X(x0)+1, Y(244), X(x1)-1, Y(270)), fill="#ff5a1f")
            if tipo == "espinho":
                for e in range(x0+2, x1-10, 14): d.polygon((X(e), Y(270), X(e+6), Y(248), X(e+12), Y(270)), fill="#ff8080")
            if x1 > x0: d.text((X((x0+x1)//2), Y(262)), str(x1-x0), font=F(16, True), fill="white", anchor="mm")
        if s.get("sobe"):
            d.rectangle((X(170), Y(205), X(L), Y(270)), fill="#ff5a1f"); d.text((X(560), Y(240)), "a lava sobe devagar  ↑", font=F(18, True), fill="white", anchor="mm")
        for a in s.get("parede", []): d.rectangle((X(a[0]), Y(a[1]), X(a[0]+a[2]), Y(a[1]+a[3])), fill="#7c83a8")
        for k, cor, bor in (("runa", "#a02bd6", "#f0a0ff"), ("apagada", "#3d4066", "#8a90b8"), ("pisca", "#6a2a90", "#f0a0ff")):
            for a in s.get(k, []):
                d.rectangle((X(a[0]), Y(a[1]), X(a[0]+a[2]), Y(a[1]+a[3])), fill=cor, outline=bor, width=2)
                if k == "pisca": d.text((X(a[0]+12), Y(12)), "pisca", font=F(14), fill="#f0a0ff", anchor="mb")
        for a in s.get("plat", []): d.rectangle((X(a[0]), Y(a[1]), X(a[0]+a[2]), Y(a[1]+10)), fill="#7c83a8"); d.line((X(a[0]), Y(a[1]), X(a[0]+a[2]), Y(a[1])), fill="#dfe4ff", width=3)
        for gx in s.get("grade", []):
            d.rectangle((X(gx-4), Y(24), X(gx+16), Y(232)), fill="#5a1f7a", outline="#f0a0ff", width=2)
            for k in range(3): d.line((X(gx+k*6), Y(24), X(gx+k*6), Y(232)), fill="#ffd84a", width=2)
        for fx in s.get("fogo", []): d.polygon((X(fx-14), Y(232), X(fx), Y(168), X(fx+14), Y(232)), fill="#ff9a2e")
        for p in s.get("par", []):
            a, b = (X(p[0]), Y(p[1])), (X(p[2]), Y(p[3])); n = int(math.dist(a, b)//9)
            for q in range(0, n, 2): d.line((a[0]+(b[0]-a[0])*q/n, a[1]+(b[1]-a[1])*q/n, a[0]+(b[0]-a[0])*(q+1)/n, a[1]+(b[1]-a[1])*(q+1)/n), fill="white", width=2)
            for c, cor in ((a, "#38b6ff"), (b, "#ff8a29")): d.ellipse((c[0]-10, c[1]-22, c[0]+10, c[1]+22), fill="#1d1238", outline=cor, width=4)
        def rot(x, y, t, cor, l=11, h=24):
            d.rectangle((X(x-l), Y(y-h), X(x+l), Y(y)), fill=cor, outline="black"); d.text((X(x), Y(y-h-3)), t, font=F(15, True), fill="white", anchor="mb", stroke_width=2, stroke_fill="black")
        for a in s.get("caixa", []): rot(a[0], a[1], "caixa", "#b57a3c", 10, 20)
        for a in s.get("boia", []): rot(a[0], a[1]+14, "boia", "#b57a3c", 10, 20)
        for a in s.get("botao", []): rot(a[0], a[1], "botão", "#ffd84a", 16, 6)
        for a in s.get("alavanca", []): rot(a[0], a[1], "alavanca", "#ffd84a", 6, 18)
        for a in s.get("dardo", []): rot(a[0]+8, a[1]+8, "dardo", "#ffd973", 9, 16)
        for a in s.get("bau", []): rot(a[0], a[1], "baú", "#73ffe0", 13, 16)
        for a in s.get("segredo", []): rot(a[0], a[1], "segredo", "#73ffe0", 13, 16)
        for t, x, y, e in s.get("quem", []):
            g = t.isupper(); rot(x, y, {"cao": "cão"}.get(t, t)+(f" ({e})" if e else ""), "#e0455e", 22 if g else 9, 50 if g else 14 if t in ("morcego", "aranha", "olhinho") else 25)
        if s["cod"] != "1.1": rot(40, C, "mago", "#8d5bff", 8, 27)
        else: rot(120, C, "mago", "#8d5bff", 8, 27)
        tr = any(q[3] for q in s.get("quem", []))
        d.text((X(L)-4, Y(130)), "trancada" if tr else "saída ›", font=F(16, True), fill="#ffb0b0" if tr else "#73ffe0", anchor="rm")
    d.text((40, im.height-52), "roxo = runa acesa (corta o portal)   ·   cinza = runa apagada (passa)   ·   grade corta portal   ·   linha branca = uma solução   ·   ( ) = escudo: só cai com isso, e tranca a saída", font=F(17), fill="#c8cde4")
    im.save(f"{AQUI}/mapa-{lug}.png")
if __name__ == "__main__":
    e = confere(); print("\n".join(e) or "MEDIDAS OK")
    for l in LUGARES: desenha(l)
    tl = tm = 0
    for l, n in LUGARES.items():
        q = [s for s in S if s["lugar"] == l]; a = sum(s["limpo"] for s in q); m = sum(s["mortes"] for s in q); tl += a; tm += m
        print(f"{n}: {len(q)} salas, limpo {a/60:.1f} min, mortes {m}")
    print(f"TOTAL {len(S)} salas, limpo {tl/60:.1f} min, mortes {tm}, real {(tl+tm*20)/60:.1f} min")
