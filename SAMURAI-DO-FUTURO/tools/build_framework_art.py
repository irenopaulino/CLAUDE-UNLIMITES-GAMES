#!/usr/bin/env python3
"""Pipeline de arte do Samurai do Futuro sobre o PIXEL-ART-FRAMEWORK.

Segue docs/ART_DIRECTION.md (Blue Lake): viewport 480x270, nearest,
contorno escuro cromatico, luz topo/esquerda, sombras em clusters,
profundidade por contraste, plataforma fisica = suporte visual.

O que este script gera (assets raster em resolucao nativa):
- source_assets/ground2.png: atlas de terreno no MESMO layout do
  framework (tiles 480x440, bioma "noite"), composto a partir das
  texturas originais do ground2 do framework (solo, grama, pinheiros,
  plataformas de madeira, agua) recortadas e remontadas para casar
  exatamente com a colisao da fase (scripts/world/level_data.gd / 2).
  O README do framework avisa: atlas de chao nao e tile generico;
  mapa novo precisa de imagem nova coerente com a colisao. E isto.
- assets/characters.png + .json: atlas dos personagens. O framework
  nao tem samurai/robo/androide/mercenario; as poses aprovadas do
  prototipo (scripts/art/pixel_art.gd) sao assadas em atlas raster
  com sombreamento em clusters (luz topo/esquerda, base mais escura,
  rim cromatico) na paleta do bioma noite, para serem desenhadas
  pelo stamp() do framework/world.gd como qualquer sprite do atlas.

Uso: python3 tools/build_framework_art.py [caminho-do-framework]
Padrao do framework: ../_framework-src/PIXEL-ART-FRAMEWORK
"""
import json
import re
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
def _find_framework() -> Path:
    for cand in (ROOT.parent / "PIXEL-ART-FRAMEWORK",
                 ROOT.parent / "_framework-src" / "PIXEL-ART-FRAMEWORK"):
        if (cand / "source_assets").is_dir():
            return cand
    return ROOT.parent / "PIXEL-ART-FRAMEWORK"

FW = Path(sys.argv[1]) if len(sys.argv) > 1 else _find_framework()
SRC = FW / "source_assets"

# Solidos da fase em pixels de tela (level_data.gd / 2)
FLOORS = [(0, 235, 620), (660, 235, 530), (1230, 235, 695)]
PLATFORMS = [(200, 191, 85), (320, 149, 75), (440, 186, 80), (740, 189, 85),
             (880, 146, 80), (1010, 189, 85), (1310, 189, 85), (1460, 146, 80),
             (1590, 189, 85)]
PORTAL_X = 1830
TILE_W, TILE_H, TILES = 480, 440, 21


def ground_tile(ground: Image.Image, index: int) -> Image.Image:
    x = (index % 4) * TILE_W
    y = (index // 4) * TILE_H
    return ground.crop((x, y, x + TILE_W, y + TILE_H))


def build_ground() -> None:
    ground = Image.open(SRC / "ground2.png").convert("RGBA")
    atlas = Image.new("RGBA", (2048, 2640), (0, 0, 0, 0))
    # Texturas originais do bioma noite (tile0): solo com grama em
    # y200..270 (superficie ~210), plataforma de madeira y154..166,
    # poste de suporte x356..370, pinheiros, agua a direita.
    tile0 = ground_tile(ground, 0)
    plank = tile0.crop((160, 154, 256, 166))          # 96x12 madeira+grama
    post = tile0.crop((356, 124, 370, 210))           # suporte de madeira
    pine_a = tile0.crop((150, 108, 222, 210))         # pinheiro menor
    pine_b = tile0.crop((342, 92, 418, 210))          # pinheiro maior
    water = tile0.crop((414, 210, 480, 270))          # lago do bioma

    world = Image.new("RGBA", (TILE_W * 5, 270), (0, 0, 0, 0))

    # Pinheiros do framework atras da camada jogavel (profundidade)
    for i, px in enumerate([30, 560, 700, 1120, 1240, 1560, 1720, 1900]):
        pine = pine_b if i % 2 else pine_a
        world.alpha_composite(pine, (px, 235 - pine.height))

    # Agua nos fossos entre os chao
    for pit_x, pit_w in [(620, 40), (1190, 40)]:
        x = pit_x
        while x < pit_x + pit_w:
            w = min(water.width, pit_x + pit_w - x)
            world.alpha_composite(water.crop((0, 0, w, 35)), (x, 235))
            x += w

    # Chao: faixa de solo/grama original, variando o tile-fonte
    # Faixa de solo/grama do tile0 (superficie alinhada em y~210),
    # repetida espelhada para nao criar emenda nem misturar cenas.
    soil = tile0.crop((0, 200, 400, 270))
    soil_flip = soil.transpose(Image.FLIP_LEFT_RIGHT)
    for seg_i, (fx, fy, fw) in enumerate(FLOORS):
        x = fx
        part = seg_i
        while x < fx + fw:
            strip = soil_flip if part % 2 else soil
            w = min(strip.width, fx + fw - x)
            world.alpha_composite(strip.crop((0, 0, w, 40)), (x, fy - 5))
            x += w
            part += 1
        # runas de tecnologia embutidas na face do solo (tema futuro,
        # cor BLUE da paleta do framework, clusters de 2px)
        for rx in range(fx + 28, fx + fw - 10, 64):
            for dy in (0, 4):
                for dx in range(6):
                    if (dx + dy) % 3:
                        world.putpixel((rx + dx, fy + 16 + dy), (122, 215, 219, 160))

    # Plataformas: prancha de madeira original + poste de suporte
    for px, py, pw in PLATFORMS:
        support_h = 235 - (py + 10)
        if support_h > 8:
            # poste montado da textura de madeira da prancha (sem folhagem)
            wood_col = plank.crop((24, 4, 33, 12))
            # achata a textura por linha: poste de madeira, nao escada
            for yy2 in range(wood_col.height):
                cols = [wood_col.getpixel((xx, yy2)) for xx in range(9)]
                avg = tuple(sum(c[i] for c in cols)//9 for i in range(4))
                for xx in range(9):
                    wood_col.putpixel((xx, yy2), avg if 0 < xx < 8 else (16,19,43,255))
            yy = py + 10
            while yy < 235:
                hh = min(8, 235 - yy)
                world.alpha_composite(wood_col.crop((0, 0, 9, hh)),
                                      (px + pw // 2 - 4, yy))
                yy += hh
        world.alpha_composite(plank.crop((0, 0, pw, 12)), (px, py - 2))
        # lanterna pendurada (honey da paleta) numa ponta
        lx, ly = px + pw - 12, py + 12
        for dy in range(5):
            world.putpixel((lx + 2, ly + dy), (16, 19, 43, 255))
        for dy in range(5):
            for dx in range(5):
                c = (255, 206, 105, 255) if 0 < dx < 4 and 0 < dy < 4 else (16, 19, 43, 255)
                world.putpixel((lx + dx, ly + 5 + dy), c)

    # Torii do portal: madeira do framework recolorida para o vermelho
    # do estandarte (rose da paleta), montado no terreno.
    wood = plank.crop((0, 4, 96, 12)).convert("RGBA")
    red = Image.new("RGBA", wood.size)
    for yy in range(wood.height):
        for xx in range(wood.width):
            r, g, b, a = wood.getpixel((xx, yy))
            lum = (r + g + b) / 3
            red.putpixel((xx, yy), (int(lum * 1.5), int(lum * 0.42), int(lum * 0.45), a))
    px = PORTAL_X
    world.alpha_composite(red.crop((0, 0, 76, 8)), (px - 38, 158))   # viga superior
    world.alpha_composite(red.crop((0, 0, 60, 6)), (px - 30, 172))   # viga inferior
    for yy2 in range(red.height):
        cols = [red.getpixel((xx, yy2)) for xx in range(red.width)]
        avg = tuple(sum(c[i] for c in cols)//len(cols) for i in range(4))
        for xx in range(red.width):
            red.putpixel((xx, yy2), avg)
    for side in (-28, 19):
        yy = 164
        while yy < 235:
            hh = min(8, 235 - yy)
            world.alpha_composite(red.crop((0, 0, 9, hh)), (px + side, yy))
            yy += hh

    # Fatiar o mundo nos tiles 480x440 do layout do framework
    for i in range(5):
        tile = world.crop((i * TILE_W, 0, (i + 1) * TILE_W, 270))
        atlas.alpha_composite(tile, ((i % 4) * TILE_W, (i // 4) * TILE_H))
    out = ROOT / "source_assets" / "ground2.png"
    atlas.save(out)
    print("ground:", out, atlas.size)


def parse_poses() -> tuple[dict, dict]:
    text = (ROOT / "scripts/art/pixel_art.gd").read_text()
    pal = {}
    for name, r, g, b in re.findall(r'"(\w)": Color\(([\d.]+), ([\d.]+), ([\d.]+)\)', text):
        pal[name] = tuple(round(float(v) * 255) for v in (r, g, b))
    poses = {}
    for name, body in re.findall(r'"(\w+)": \[(.*?)\]', text, re.S):
        rows = re.findall(r'"([.A-Za-z]+)"', body)
        if rows:
            poses[name] = rows
    return pal, poses


def shade(img: Image.Image) -> Image.Image:
    """Sombreamento em clusters: luz topo/esquerda, base escura."""
    px = img.load()
    w, h = img.size
    src = img.copy().load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = src[x, y]
            if a == 0:
                continue
            top_open = y == 0 or src[x, y - 1][3] == 0
            left_open = x == 0 or src[x - 1, y][3] == 0
            f = 1.0
            if top_open:
                f *= 1.18
            if left_open:
                f *= 1.08
            f *= 1.0 - 0.22 * (y / max(1, h - 1)) ** 2
            px[x, y] = (min(255, int(r * f)), min(255, int(g * f)),
                        min(255, int(b * f)), a)
    return img


# Direcao do protagonista (referencia do Ireno + silhueta Samurai Jack):
# kimono branco/creme com sombra azulada, faixa laranja, hakama
# azul-marinho escuro, mascara, coque alto, leitura instantanea.
# Remapeia a paleta das poses do samurai; inimigos escurecem um pouco
# para o heroi se destacar (contraste da ART_DIRECTION).
PLAYER_REMAP = {
    "R": (232, 106, 42),    # faixa/cinto laranja
    "r": (179, 74, 30),
    "C": (168, 180, 212),   # lenco vira sombra azulada do kimono
    "c": (90, 108, 184),
    "W": (243, 234, 216),   # kimono creme
    "w": (168, 180, 212),   # sombra azulada
    "B": (35, 44, 82),      # hakama azul-marinho
    "b": (20, 26, 56),
    "H": (24, 28, 52),      # cabelo/coque
    "s": (35, 44, 82),      # mascara (parte baixa do rosto)
}
ENEMY_PREFIXES = ("robot_", "android_", "mercenary_")


def build_characters() -> None:
    pal, poses = parse_poses()
    names = sorted(poses)
    cell, cols = 40, 10
    rows = (len(names) + cols - 1) // cols
    atlas = Image.new("RGBA", (cols * cell, rows * cell), (0, 0, 0, 0))
    regions = {}
    for i, name in enumerate(names):
        rows_map = poses[name]
        spr = Image.new("RGBA", (38, 38), (0, 0, 0, 0))
        is_player = not name.startswith(ENEMY_PREFIXES)
        for y, row in enumerate(rows_map[:38]):
            for x, ch in enumerate(row[:38]):
                if ch != "." and ch in pal:
                    col = PLAYER_REMAP.get(ch, pal[ch]) if is_player else pal[ch]
                    if not is_player:
                        col = tuple(int(v * 0.88) for v in col)
                    spr.putpixel((x, y), col + (255,))
        if is_player:
            # coque alto (topknot) sobre o topo da cabeca, silhueta Jack
            top = [(x, y) for y in range(38) for x in range(38)
                   if spr.getpixel((x, y))[3] > 0]
            if top:
                ty = min(y for _, y in top)
                head_xs = [x for x, y in top if y <= ty + 2]
                cx = sum(head_xs) // len(head_xs)
                for dy, half in ((1, 2), (2, 3), (3, 2)):
                    for dx in range(-half, half + 1):
                        if 0 <= cx + dx < 38 and ty - dy >= 0:
                            spr.putpixel((cx + dx, ty - dy), (24, 28, 52, 255))
                if ty - 4 >= 0:
                    spr.putpixel((cx, ty - 4), (24, 28, 52, 255))
        spr = shade(spr)
        ox, oy = (i % cols) * cell + 1, (i // cols) * cell + 1
        atlas.alpha_composite(spr, (ox, oy))
        regions[name] = [ox, oy, 38, 38]
    (ROOT / "assets").mkdir(exist_ok=True)
    atlas.save(ROOT / "assets/characters.png")
    (ROOT / "assets/characters.json").write_text(json.dumps(regions))
    print("characters:", len(names), "poses", atlas.size)


def copy_framework_assets() -> None:
    """Atlas/fontes originais do framework (binarios nao vao pelo push
    de texto; este script os restaura a partir do framework)."""
    import shutil
    dest = ROOT / "source_assets"
    dest.mkdir(exist_ok=True)
    for name in ("art2.png", "gate2.png", "biomes.json", "text.ttf", "title.ttf"):
        shutil.copyfile(SRC / name, dest / name)
    print("framework assets copiados de", SRC)


# Linguagem Samurai Jack (referencia do Ireno): cor chapada em grandes
# campos, silhuetas em camadas, paleta limitada e ousada por area.
# Variantes achatadas do atlas do framework (mesmas formas/parallax):
# azul -> magenta/roxo -> vermelho/laranja ao longo da fase. O kimono
# branco do protagonista salta contra a silhueta colorida.
SECTIONS = {
    "blue":    {"sky": [(127,182,217),(159,211,232),(196,232,244)],
                "layers": [(91,132,184),(61,90,138),(38,53,94)],
                "ground": [(16,22,44),(28,39,72),(44,62,104),(127,182,217)]},
    "magenta": {"sky": [(232,62,158),(240,110,190),(250,170,220)],
                "layers": [(194,43,143),(142,42,158),(92,36,112)],
                "ground": [(34,16,52),(54,26,76),(84,38,104),(232,62,158)]},
    "red":     {"sky": [(242,118,46),(248,150,70),(252,196,120)],
                "layers": [(232,90,36),(201,58,34),(142,36,48)],
                "ground": [(52,18,28),(82,28,36),(120,44,44),(242,118,46)]},
}


def _lum(c):
    return (c[0] * 3 + c[1] * 6 + c[2]) / 10


def build_flat_variants() -> None:
    biomes = json.loads((ROOT / "source_assets/biomes.json").read_text())
    regions = biomes[2]["art"]
    art = Image.open(ROOT / "source_assets/art2.png").convert("RGBA")
    ground = Image.open(ROOT / "source_assets/ground2.png").convert("RGBA")
    for name, pal in SECTIONS.items():
        out = Image.new("RGBA", art.size, (0, 0, 0, 0))
        # ceu: 3 campos chapados por luminancia
        x, y, w, h = regions["sky"]
        sky = art.crop((x, y, x + w, y + h))
        px = sky.load()
        for yy in range(h):
            for xx in range(w):
                c = px[xx, yy]
                if c[3] == 0:
                    continue
                step = 0 if _lum(c) < 70 else (1 if _lum(c) < 150 else 2)
                px[xx, yy] = pal["sky"][step] + (255,)
        out.alpha_composite(sky, (x, y))
        # bandas de parallax: silhueta chapada, 2 tons (base mais escura)
        for i in range(3):
            x, y, w, h = regions["layer%d" % i]
            layer = art.crop((x, y, x + w, y + h))
            base = pal["layers"][i]
            dark = tuple(int(v * 0.72) for v in base)
            px = layer.load()
            for yy in range(h):
                for xx in range(w):
                    c = px[xx, yy]
                    if c[3] == 0:
                        continue
                    px[xx, yy] = (dark if _lum(c) < 55 else base) + (c[3],)
            out.alpha_composite(layer, (x, y))
        out.save(ROOT / "assets" / ("art_%s.png" % name))
        # terreno: silhueta escura legivel, borda superior clara
        gout = Image.new("RGBA", ground.size, (0, 0, 0, 0))
        px_src = ground.load()
        px = gout.load()
        ramp = pal["ground"]
        for yy in range(ground.height):
            for xx in range(ground.width):
                c = px_src[xx, yy]
                if c[3] == 0:
                    continue
                lum = _lum(c)
                step = 0 if lum < 45 else (1 if lum < 85 else (2 if lum < 140 else 3))
                px[xx, yy] = ramp[step] + (c[3],)
        gout.save(ROOT / "assets" / ("ground_%s.png" % name))
        print("flat variant:", name)


if __name__ == "__main__":
    copy_framework_assets()
    build_ground()
    build_characters()
    build_flat_variants()
