#!/usr/bin/env python3
"""Pipeline de producao de arte — Samurai do Futuro.

Metodo aprovado pelo Ireno: gerar imagem a partir das referencias ->
pixelizar na grade nativa -> limpar clusters. NADA de arte por equacao,
NADA de asset pronto do PIXEL-ART-FRAMEWORK.

GRADE UNICA (mesmo tamanho de pixel em tudo):
  1 pixel de arte = 1 pixel no viewport 480x270, desenhado 1:1 nearest.
  Heroi ~64px de altura, mech ~74px, celulas de atlas 112x88.
  Cada folha gerada recebe UM fator de escala (ancorado na pose em pe),
  aplicado igual a todas as poses da folha — nenhuma pose e esticada
  individualmente. Fundos sao pixelizados direto para 960x270 nativos.
  Paleta mestra unica de 128 cores, derivada das folhas aprovadas e
  aplicada a personagens, cenario, props e chao.

Fontes geradas em art_src/*.webp. Saida em assets/.
Uso: python3 tools/build_production_art.py
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art_src"
OUT = ROOT / "assets"
OUT.mkdir(exist_ok=True)

CELL_W, CELL_H = 112, 88
HERO_H, MECH_H = 64, 74


def load(name_part):
    hits = sorted(SRC.glob(f"*{name_part}*.webp"))
    assert hits, name_part
    return Image.open(hits[0]).convert("RGB")


def green_mask(arr):
    r, g, b = arr[:, :, 0].astype(int), arr[:, :, 1].astype(int), arr[:, :, 2].astype(int)
    return (g > 120) & (g > r + 45) & (g > b + 45)


# Acentos reservados das referencias/amostra (gema, tecnologia, orbe,
# neon, faixa, luzes) — entram na paleta mesmo sendo raros em area.
ACCENTS = ["#141021", "#f4ecd8", "#e8641e", "#e33f2e", "#ffd166",
           "#ff78dc", "#b45cff", "#d18cff", "#6ee7ff", "#31e6ff",
           "#59ffa0", "#8ce6ff", "#ffb347", "#ff6b6b", "#c9a7ff",
           "#e3b8ff"]


def master_palette(images, colors=128):
    """Paleta unica derivada de todas as folhas (sem o verde do chroma):
    112 cores por frequencia + 16 acentos reservados das referencias."""
    thumbs = []
    for im in images:
        t = im.resize((320, max(1, int(320 * im.height / im.width))))
        a = np.array(t)
        a[green_mask(a)] = (20, 16, 33)
        thumbs.append(Image.fromarray(a))
    w = max(t.width for t in thumbs)
    sheet = Image.new("RGB", (w, sum(t.height for t in thumbs)))
    y = 0
    for t in thumbs:
        sheet.paste(t, (0, y))
        y += t.height
    base = sheet.quantize(colors=colors - len(ACCENTS), method=Image.MEDIANCUT)
    raw = base.getpalette()[:(colors - len(ACCENTS)) * 3]
    for hexs in ACCENTS:
        raw += [int(hexs[i:i + 2], 16) for i in (1, 3, 5)]
    # padding repetindo cores da paleta (zeros virariam preto fora dela)
    base_raw = list(raw)
    while len(raw) < 768:
        raw += base_raw[:768 - len(raw)]
    pal = Image.new("P", (16, 16))
    pal.putpalette(raw)
    return pal


def apply_palette(rgba, pal):
    """Quantiza RGB na paleta mestra, preservando alfa; limpa franja verde."""
    arr = np.array(rgba)
    alpha = arr[:, :, 3]
    rgb = Image.fromarray(arr[:, :, :3]).quantize(palette=pal, dither=Image.NONE)
    out = np.dstack([np.array(rgb.convert("RGB")), alpha])
    # franja de chroma: pixel esverdeado opaco vira transparente
    fringe = green_mask(out[:, :, :3]) & (alpha > 0)
    out[fringe, 3] = 0
    # pixels isolados (sem vizinho opaco) somem — limpeza de cluster
    a = out[:, :, 3] > 0
    neigh = np.zeros_like(a)
    neigh[1:, :] |= a[:-1, :]
    neigh[:-1, :] |= a[1:, :]
    neigh[:, 1:] |= a[:, :-1]
    neigh[:, :-1] |= a[:, 1:]
    out[a & ~neigh, 3] = 0
    return Image.fromarray(out, "RGBA")


def largest_component(alpha):
    """Mantem so o maior componente opaco (remove fragmentos da pose vizinha).
    Componentes pequenos colados ao principal (faixa, faiscas) sobrevivem
    se estiverem a ate 6px dele."""
    from scipy import ndimage
    mask = alpha > 0
    lab, n = ndimage.label(mask)
    if n <= 1:
        return alpha
    sizes = ndimage.sum(mask, lab, range(1, n + 1))
    main = int(np.argmax(sizes)) + 1
    near = ndimage.binary_dilation(lab == main, iterations=6)
    keep = mask & near
    return np.where(keep, alpha, 0).astype(np.uint8)


def strip_bounds(im):
    """Detecta as linhas separadoras pretas entre as 4 faixas."""
    lum = np.array(im).astype(int).mean(axis=2)
    dark = (lum < 25).mean(axis=1)
    rows = [i for i, v in enumerate(dark) if v > 0.85]
    groups = []
    for r in rows:
        if groups and r - groups[-1][-1] <= 2:
            groups[-1].append(r)
        else:
            groups.append([r])
    seps = [(g[0], g[-1] + 1) for g in groups]
    bounds, start = [], 0
    for s0, s1 in seps:
        bounds.append((start, s0))
        start = s1
    bounds.append((start, im.height))
    assert len(bounds) == 4, bounds
    return bounds


def slice_sheet(im, cols, rows, names, target_h, ref_index, flip=False):
    """Fatia a folha; um unico fator de escala para todas as poses."""
    cw, ch = im.width // cols, im.height // rows
    cells = []
    for i in range(cols * rows):
        x, y = (i % cols) * cw, (i // cols) * ch
        cell = im.crop((x, y, x + cw, y + ch))
        arr = np.array(cell)
        alpha = np.where(green_mask(arr), 0, 255).astype(np.uint8)
        alpha = largest_component(alpha)
        rgba = Image.fromarray(np.dstack([arr, alpha]), "RGBA")
        bbox = rgba.getchannel("A").getbbox()
        cells.append((rgba, bbox))
    ref_h = cells[ref_index][1][3] - cells[ref_index][1][1]
    factor = target_h / ref_h
    poses = {}
    for name, (rgba, bbox) in zip(names, cells):
        if name is None or bbox is None:
            continue
        crop = rgba.crop(bbox)
        nw = max(1, round(crop.width * factor))
        nh = max(1, round(crop.height * factor))
        # pixelizacao na grade: area p/ reduzir, sem suavizar alem disso
        small = crop.resize((nw, nh), Image.LANCZOS)
        a = np.array(small)
        a[a[:, :, 3] < 110, 3] = 0
        a[a[:, :, 3] >= 110, 3] = 255
        sprite = Image.fromarray(a, "RGBA")
        if flip:
            sprite = sprite.transpose(Image.FLIP_LEFT_RIGHT)
        canvas = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
        canvas.alpha_composite(sprite, ((CELL_W - nw) // 2, CELL_H - 2 - nh))
        poses[name] = canvas
    return poses


HERO_MOVE = [
    "idle0", "idle1", "run0", "run1", "run2", "run3", "run4",
    "run5", "run6", "run7", "turn", "crouch", "land", "jump",
    "apex", "fall", "flip", "dash", "hurt", "throwA", "throwB",
]
HERO_COMBAT = [
    "atk1a", "atk1b", "atk1c", "atk2a", "atk2b", "atk2c",
    "atk3a", "atk3b", "atk3c", "airAtkA", "airAtkB", "airKick",
    "kickA", "kickB", "kickC", "dashAtk", None, None,
]
ENEMIES = [
    "robot_idle", "robot_walk0", "robot_walk1", "robot_windup", "robot_slam",
    "robot_hurt", "robot_down", "robot_getup", "android_idle", "android_run0",
    "android_run1", "android_windup", "android_lunge", "android_jump",
    "android_hurt", "android_down", "android_getup", "mercenary_idle",
    "mercenary_walk0", "mercenary_walk1", "mercenary_aim", "mercenary_shoot",
    "mercenary_hurt", "mercenary_down", "mercenary_getup",
]
PROP_NAMES = ["gem", "tech", "portal", "switch", "generator", "gate",
              "orb", "shuriken", "arc_orange", "arc_purple"]
PROP_H = {"gem": 20, "tech": 20, "portal": 76, "switch": 26,
          "generator": 42, "gate": 34, "orb": 16, "shuriken": 16,
          "arc_orange": 40, "arc_purple": 40}


def build_backgrounds(strips_im, pal):
    """3 areas x (far 960x270 + mid silhueta) + foreground + tiles de chao."""
    bounds = strip_bounds(strips_im)
    areas = ["blue", "magenta", "red"]
    for i, area in enumerate(areas):
        strip = strips_im.crop((0, bounds[i][0], strips_im.width, bounds[i][1]))
        # recorte central na proporcao 960x270, pixelizado direto p/ nativo
        cw = int(strip.height * 960 / 270)
        x0 = (strip.width - cw) // 2
        far = strip.crop((x0, 0, x0 + cw, strip.height)).resize((960, 270), Image.LANCZOS)
        far = apply_palette(far.convert("RGBA"), pal).convert("RGB")
        far.save(OUT / f"backdrop_{area}_far.png")
        # mid: silhuetas escuras da metade inferior, escurecidas, c/ alfa
        arr = np.array(far).astype(int)
        lum = arr.mean(axis=2)
        alpha = np.zeros((270, 960), np.uint8)
        zone = np.zeros((270, 960), bool)
        zone[110:, :] = True
        alpha[zone & (lum < 70)] = 255
        mid_rgb = (arr * 0.45).astype(np.uint8)
        mid = Image.fromarray(np.dstack([mid_rgb, alpha]), "RGBA")
        mid = apply_palette(mid, pal)
        mid.save(OUT / f"backdrop_{area}_mid.png")
        # tile de chao 1:1 recortado da base do proprio cenario
        tile = far.crop((384, 238, 576, 270))
        tile.save(OUT / f"ground_{area}.png")
    # foreground: formas mais escuras da base da faixa vermelha
    red = Image.open(OUT / "backdrop_red_far.png")
    arr = np.array(red).astype(int)
    lum = arr.mean(axis=2)
    alpha = np.zeros((270, 960), np.uint8)
    zone = np.zeros((270, 960), bool)
    zone[215:, :] = True
    alpha[zone & (lum < 42)] = 200
    fg = Image.fromarray(
        np.dstack([(arr * 0.3).astype(np.uint8), alpha]), "RGBA")
    apply_palette(fg, pal).save(OUT / "foreground.png")


def build_props(strips_im, pal):
    bounds = strip_bounds(strips_im)
    strip = strips_im.crop((0, bounds[3][0], strips_im.width, bounds[3][1]))
    cw = strip.width // 10
    props, rects = {}, {}
    x = 0
    shelf = Image.new("RGBA", (640, 96), (0, 0, 0, 0))
    for i, name in enumerate(PROP_NAMES):
        cell = strip.crop((i * cw, 0, (i + 1) * cw, strip.height))
        arr = np.array(cell)
        alpha = np.where(green_mask(arr), 0, 255).astype(np.uint8)
        rgba = Image.fromarray(np.dstack([arr, alpha]), "RGBA")
        bbox = rgba.getchannel("A").getbbox()
        crop = rgba.crop(bbox)
        th = PROP_H[name]
        tw = max(1, round(crop.width * th / crop.height))
        small = crop.resize((tw, th), Image.LANCZOS)
        a = np.array(small)
        a[a[:, :, 3] < 110, 3] = 0
        a[a[:, :, 3] >= 110, 3] = 255
        sprite = apply_palette(Image.fromarray(a, "RGBA"), pal)
        props[name] = sprite
        shelf.alpha_composite(sprite, (x, 96 - th))
        rects[name] = [x, 96 - th, tw, th]
        x += tw + 4
    shelf.save(OUT / "props.png")
    (OUT / "props.json").write_text(json.dumps(rects, indent=1))
    return props


def palette_colors(pal):
    raw = pal.getpalette()[:128 * 3]
    return [tuple(raw[i:i + 3]) for i in range(0, len(raw), 3)]


def export_palette_docs(pal):
    """PALETA-MESTRA unica (ordem do Ireno): documentada e exportada.
    Todo asset e quantizado SOMENTE nestas 128 cores; HUD/efeitos usam
    os hexadecimais daqui. Familias: kimono creme, sombra azulada,
    hakama azul-marinho, laranja da faixa, escuros dos inimigos,
    vermelho das luzes e rampas de cenario azul / magenta-roxo /
    vermelho-laranja — tudo dentro da mesma paleta."""
    import colorsys
    cols = palette_colors(pal)

    def family(c):
        r, g, b = [v / 255 for v in c]
        h, s, v = colorsys.rgb_to_hsv(r, g, b)
        if v > 0.82 and s < 0.35:
            return "Kimono (brancos/cremes)"
        if v < 0.16:
            return "Escuros (inimigos/contorno)"
        if s < 0.18:
            return "Neutros azulados (sombra/metal)"
        deg = h * 360
        if deg < 18 or deg >= 345:
            return "Vermelho (luzes/perigo)"
        if deg < 48:
            return "Laranja (faixa/acento/cenario quente)"
        if deg < 75:
            return "Amarelo (brilho/neon)"
        if deg < 165:
            return "Verde (orbe/tecnologia)"
        if deg < 200:
            return "Ciano (tecnologia/neon azul)"
        if deg < 262:
            return "Azul (hakama/cenario azul)"
        if deg < 300:
            return "Roxo (cenario magenta/roxo)"
        return "Magenta (cenario magenta)"

    fams = {}
    for c in cols:
        fams.setdefault(family(c), []).append(c)
    for v in fams.values():
        v.sort(key=lambda c: sum(c))

    lines = [
        "# Paleta-mestra — Samurai do Futuro",
        "",
        "Paleta unica de **128 cores**, derivada da amostra aprovada pelo",
        "Ireno e das referencias dele. **Todo** asset do jogo — heroi,",
        "inimigos, cenario, props, HUD e efeitos — usa somente estas",
        "cores. Nenhuma cor fora da paleta. Junto com a grade unica de",
        "pixel (1px de arte = 1px no viewport 480x270), e a garantia de",
        "uniformidade visual do jogo.",
        "",
        "Gerada por `tools/build_production_art.py` (nao editar na mao;",
        "mudar a paleta = mudar as fontes aprovadas e regenerar).",
        "Arquivos: `palette.gpl` (GIMP/Aseprite), `palette.json`,",
        "`master_palette.png` (amostra visual).",
        "",
        "## Trocar a paleta (facil, sem refazer desenho)",
        "",
        "Como todo asset so usa estas cores, trocar a paleta e remapear",
        "cor -> cor em todos os PNGs de uma vez:",
        "",
        "    python3 tools/swap_palette.py assets/palette_noturna.json",
        "    python3 tools/swap_palette.py --map \"#e8641e=#31e6ff\"",
        "",
        "`palette_noturna.json` e uma variacao de exemplo (azul noturno,",
        "acentos quentes viram ciano). A ordem das 128 cores se mantem,",
        "entao a troca e reversivel com outra paleta no mesmo formato.",
        "",
    ]
    for fam in sorted(fams):
        hexes = ["#%02x%02x%02x" % c for c in fams[fam]]
        lines.append(f"## {fam} ({len(hexes)})")
        lines.append("")
        lines.append(" ".join(f"`{h}`" for h in hexes))
        lines.append("")
    (OUT / "PALETTE.md").write_text("\n".join(lines))
    gpl = ["GIMP Palette", "Name: Samurai do Futuro", "Columns: 16", "#"]
    gpl += [f"{r} {g} {b}\t#{r:02x}{g:02x}{b:02x}" for r, g, b in cols]
    (OUT / "palette.gpl").write_text("\n".join(gpl) + "\n")
    (OUT / "palette.json").write_text(json.dumps(
        ["#%02x%02x%02x" % c for c in cols], indent=1))


def main():
    move = load("938c5779")
    combat = load("49351da0")
    enemies = load("8db3f8db")
    strips = load("9f1df291")
    pal = master_palette([move, combat, enemies, strips])

    poses = {}
    poses.update(slice_sheet(move, 7, 3, HERO_MOVE, HERO_H, ref_index=0))
    poses.update(slice_sheet(combat, 6, 3, HERO_COMBAT, HERO_H, ref_index=5))
    # inimigos gerados olhando p/ esquerda; no jogo a base e p/ direita
    poses.update(slice_sheet(enemies, 5, 5, ENEMIES, MECH_H, ref_index=0, flip=True))
    poses = {k: apply_palette(v, pal) for k, v in poses.items()}

    names = sorted(poses)
    cols = 8
    rows = (len(names) + cols - 1) // cols
    atlas = Image.new("RGBA", (cols * CELL_W, rows * CELL_H), (0, 0, 0, 0))
    rects = {}
    for i, name in enumerate(names):
        x, y = (i % cols) * CELL_W, (i // cols) * CELL_H
        atlas.alpha_composite(poses[name], (x, y))
        rects[name] = [x, y, CELL_W, CELL_H]
    atlas.save(OUT / "samurai_atlas.png")
    (OUT / "samurai_atlas.json").write_text(json.dumps(rects, indent=1))

    build_backgrounds(strips, pal)
    props = build_props(strips, pal)

    # icone do jogo: heroi idle na grade, fundo escuro
    icon = Image.new("RGBA", (128, 128), (20, 16, 33, 255))
    hero = poses["idle0"].resize((112, 88), Image.NEAREST)
    icon.alpha_composite(hero, (8, 24))
    icon.save(OUT / "icon.png")

    pal_img = Image.new("P", (16, 16))
    pal_img.putpalette(pal.getpalette())
    pal_img.convert("RGB").resize((256, 256), Image.NEAREST).save(
        OUT / "master_palette.png")
    export_palette_docs(pal)
    print(f"poses={len(names)} atlas={atlas.size} props={len(props)}")


if __name__ == "__main__":
    main()
