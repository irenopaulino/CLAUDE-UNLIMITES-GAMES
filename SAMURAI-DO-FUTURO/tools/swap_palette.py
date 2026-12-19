#!/usr/bin/env python3
"""Troca a paleta-mestra do jogo inteiro SEM refazer desenho nenhum.

Como todo asset e quantizado somente nas 128 cores de
assets/palette.json, trocar a paleta e so remapear cor -> cor em
todos os PNGs de assets/ de uma vez. Desenho, grade e alfa intactos.

Uso:
  # aplicar uma paleta alternativa (arquivo com 128 hex, mesma ordem
  # de assets/palette.json; .json, .gpl ou .txt com um hex por linha)
  python3 tools/swap_palette.py assets/palette_noturna.json

  # trocar cores individuais (mapa antigo->novo)
  python3 tools/swap_palette.py --map "#e8641e=#31e6ff" "#b45cff=#59ffa0"

  # testar sem tocar nos assets (escreve em outra pasta)
  python3 tools/swap_palette.py assets/palette_noturna.json --out /tmp/teste

  # voltar pra paleta original depois de uma troca: guarde uma copia
  # de assets/palette.json antes, ou regenere com build_production_art.py

Apos aplicar de verdade, assets/palette.json e atualizado para a nova
paleta (a ordem das cores se mantem, entao da pra trocar de novo).
Cores hardcoded do HUD/efeitos nos scripts sao literais Color(r,g,b)
das cores da paleta — para troca completa de tema, regenere-as a
partir da nova paleta (sao poucos acentos: ver assets/PALETTE.md).
"""
import argparse
import json
import re
import shutil
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"


def hex2rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def load_palette(path):
    text = Path(path).read_text()
    if path.endswith(".json"):
        return [h.lower() for h in json.loads(text)]
    if path.endswith(".gpl"):
        cols = []
        for line in text.splitlines():
            m = re.match(r"\s*(\d+)\s+(\d+)\s+(\d+)", line)
            if m:
                cols.append("#%02x%02x%02x" % tuple(int(v) for v in m.groups()))
        return cols
    return [h.lower() for h in re.findall(r"#[0-9a-fA-F]{6}", text)]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("palette", nargs="?", help="paleta alternativa (.json/.gpl/.txt)")
    ap.add_argument("--map", nargs="*", default=[],
                    help='trocas individuais "#antiga=#nova"')
    ap.add_argument("--out", help="pasta de saida (padrao: assets/, no lugar)")
    args = ap.parse_args()

    current = [h.lower() for h in json.loads((ASSETS / "palette.json").read_text())]
    mapping = {}
    if args.palette:
        new = load_palette(args.palette)
        assert len(new) == len(current), \
            f"paleta nova tem {len(new)} cores, esperado {len(current)} (mesma ordem)"
        mapping.update(dict(zip(current, new)))
    for pair in args.map:
        old, new = pair.split("=")
        mapping[old.lower()] = new.lower()
    assert mapping, "informe uma paleta alternativa ou --map"

    # LUT 24-bit -> cor nova, so para cores da paleta atual
    lut = {}
    for old, new in mapping.items():
        lut[hex2rgb(old)] = hex2rgb(new)

    out_dir = Path(args.out) if args.out else ASSETS
    out_dir.mkdir(parents=True, exist_ok=True)
    changed = 0
    for png in sorted(ASSETS.glob("*.png")):
        if png.name == "master_palette.png":
            continue
        im = Image.open(png).convert("RGBA")
        arr = np.array(im)
        rgb = arr[:, :, :3].reshape(-1, 3)
        keys = (rgb[:, 0].astype(np.int32) << 16) | \
               (rgb[:, 1].astype(np.int32) << 8) | rgb[:, 2]
        for old, new in lut.items():
            mask = keys == ((old[0] << 16) | (old[1] << 8) | old[2])
            if mask.any():
                rgb[mask] = new
                changed += int(mask.sum())
        arr[:, :, :3] = rgb.reshape(arr.shape[:2] + (3,))
        Image.fromarray(arr, "RGBA").save(out_dir / png.name)

    if not args.out and args.palette:
        # paleta atual passa a ser a nova (mesma ordem = troca reversivel)
        new_pal = [mapping.get(h, h) for h in current]
        (ASSETS / "palette.json").write_text(json.dumps(new_pal, indent=1))
    print(f"OK: {changed} pixels recoloridos, desenho intacto.")


if __name__ == "__main__":
    main()
