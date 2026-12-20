#!/usr/bin/env python3
"""Blade Runner procedural parallax background, native-pixel edition.

Drawn directly on the pixel grid: no generated image, no downscale, no filter.
Layers are 960x270 so the 480x270 game view can scroll with real parallax.
Palette is locked to the sprites' 20 colors + 5 night blues. Detail and neon
ads sit mostly above the character band; the lower midground is muted with
fog/dark values so the fighters keep contrast.
"""

from pathlib import Path
from PIL import Image, ImageDraw

W, H, VIEW = 960, 270, 480
BASE = Path(__file__).resolve().parents[1]
OUT = BASE / "assets" / "background_v2"
OUT.mkdir(parents=True, exist_ok=True)

C = {
    "ink": "#181a1f", "gray_dark": "#3b3c3f", "gray": "#545559",
    "gray_mid": "#6a696b", "gray_light": "#807f7f", "gray_pale": "#a09d9d",
    "bone": "#cbc5c2", "offwhite": "#ece5e1", "white": "#fafafa",
    "orange": "#f97606", "orange_light": "#f88e37", "orange_dark": "#d77622",
    "peach": "#f8b772", "brown_dark": "#402c1c", "brown": "#8f5114",
    "blue_0": "#0d1524", "blue_1": "#16233a", "blue_2": "#22375a",
    "blue_3": "#37537e", "blue_4": "#5d82ad",
}

FONT = {
    "A": ["010","101","111","101","101"], "B": ["110","101","110","101","110"],
    "C": ["011","100","100","100","011"], "D": ["110","101","101","101","110"],
    "E": ["111","100","110","100","111"], "H": ["101","101","111","101","101"],
    "I": ["111","010","010","010","111"], "J": ["001","001","001","101","010"],
    "K": ["101","101","110","101","101"], "L": ["100","100","100","100","111"],
    "M": ["10001","11011","10101","10001","10001"],
    "N": ["1001","1101","1011","1001","1001"],
    "O": ["010","101","101","101","010"], "P": ["110","101","110","100","100"],
    "R": ["110","101","110","101","101"], "S": ["011","100","010","001","110"],
    "T": ["111","010","010","010","010"], "U": ["101","101","101","101","111"],
    "V": ["101","101","101","101","010"], "X": ["101","101","010","101","101"],
    "Y": ["101","101","010","010","010"], "2": ["010","101","001","010","111"],
    "4": ["101","101","111","001","001"], " ": ["000","000","000","000","000"],
}


def layer():
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


def rect(d, box, color):
    d.rectangle(box, fill=C[color])


def poly(d, points, color):
    d.polygon(points, fill=C[color])


def line(d, points, color, width=1):
    d.line(points, fill=C[color], width=width, joint="curve")


def curve(d, p0, p1, sag, color, width=1):
    x0, y0 = p0; x1, y1 = p1
    steps = max(abs(x1 - x0), 1)
    prev = None
    for i in range(steps + 1):
        t = i / steps
        p = (round(x0 + (x1 - x0) * t),
             round(y0 + (y1 - y0) * t + sag * 4 * t * (1 - t)))
        if prev:
            line(d, [prev, p], color, width)
        prev = p


def text_width(s, scale=2):
    if not s:
        return 0
    return sum(len(FONT.get(ch, FONT[" "])[0]) * scale + scale
               for ch in s.upper()) - scale


def draw_text(d, x, y, s, color="orange", scale=2):
    cx = x
    for ch in s.upper():
        glyph = FONT.get(ch, FONT[" "])
        for gy, row in enumerate(glyph):
            for gx, bit in enumerate(row):
                if bit == "1":
                    rect(d, (cx + gx * scale, y + gy * scale,
                             cx + gx * scale + scale - 1,
                             y + gy * scale + scale - 1), color)
        cx += (len(glyph[0]) + 1) * scale
    return cx - scale


def sign_h(d, x, y, s, scale=2, fg="orange", bg="blue_0", border="orange_dark"):
    w = text_width(s, scale) + 10
    h = 5 * scale + 8
    rect(d, (x, y, x + w, y + h), bg)
    d.rectangle((x, y, x + w, y + h), outline=C[border], width=2)
    draw_text(d, x + 5, y + 4, s, fg, scale)
    return w, h


def sign_v(d, x, y, s, scale=2, fg="orange", bg="blue_0", border="orange_dark"):
    w = 3 * scale + 10
    h = len(s) * (5 * scale + 4) + 6
    rect(d, (x, y, x + w, y + h), bg)
    d.rectangle((x, y, x + w, y + h), outline=C[border], width=2)
    cy = y + 5
    for ch in s:
        draw_text(d, x + 5, cy, ch, fg, scale)
        cy += 5 * scale + 4
    return w, h


def antenna(d, x, y, height=20):
    line(d, [(x, y), (x, y - height)], "blue_3", 2)
    line(d, [(x - 6, y - height + 6), (x + 6, y - height + 6)], "blue_3", 1)
    line(d, [(x - 4, y - height + 11), (x + 4, y - height + 11)], "blue_3", 1)
    rect(d, (x - 1, y - height - 3, x + 1, y - height - 1), "orange")


def steam(d, x, y, w=34, color="blue_3"):
    # stepped vapor clusters, kept chunky so they read as pixel art
    for i, (dx, dy, ww) in enumerate(((0,0,w),(6,-5,w-12),(14,-10,w-22))):
        d.ellipse((x + dx, y + dy, x + dx + ww, y + dy + 9), fill=C[color if i < 2 else "gray"])


def facade(d, x, top, w, seed=0, base=222, dense=True):
    """Worked facade texture: seams, windows, blinds, AC units, pipes."""
    # vertical/horizontal panel seams
    for sx in range(x + 14, x + w - 4, 16):
        line(d, [(sx, top + 4), (sx, base)], "blue_1", 1)
    for sy in range(top + 22, base - 6, 24):
        line(d, [(x + 3, sy), (x + w - 3, sy)], "blue_1", 1)
    cols = max(1, (w - 14) // 13)
    rows = max(1, (base - top - 16) // 16)
    for r in range(rows):
        for c in range(cols):
            wx = x + 7 + c * 13
            wy = top + 9 + r * 16
            code = (c * 13 + r * 17 + seed * 7) % 13
            if code in (0, 3, 7):
                rect(d, (wx, wy, wx + 5, wy + 7), "orange" if code == 0 else "peach" if code == 3 else "orange_dark")
                rect(d, (wx, wy + 3, wx + 5, wy + 3), "brown_dark")  # blind line
            elif code in (5, 10):
                rect(d, (wx, wy, wx + 5, wy + 7), "blue_3" if code == 5 else "blue_2")
                rect(d, (wx + 1, wy + 1, wx + 2, wy + 2), "blue_4")
            elif code == 11 and dense:
                # AC unit under an unlit window
                rect(d, (wx, wy, wx + 5, wy + 6), "blue_1")
                rect(d, (wx - 1, wy + 7, wx + 6, wy + 10), "gray_dark")
                rect(d, (wx, wy + 8, wx + 5, wy + 8), "ink")
    if dense and w >= 64:
        # external pipe with joints and a valve
        px = x + w - 9
        line(d, [(px, top + 8), (px, base - 8)], "gray_dark", 3)
        line(d, [(px - 1, top + 8), (px - 1, base - 8)], "gray", 1)
        for py in range(top + 30, base - 16, 34):
            rect(d, (px - 3, py, px + 3, py + 3), "gray")
        d.ellipse((px - 4, base - 34, px + 4, base - 26), outline=C["orange_dark"], width=2)


def building(d, x, top, w, seed=0, body="ink", edge="blue_3", base=222):
    rect(d, (x, top, x + w, base), body)
    rect(d, (x, top, x + w, top + 2), edge)
    rect(d, (x, top, x + 2, base), edge)
    rect(d, (x + w - 2, top, x + w, base), "blue_1")
    # setback crown + roof clutter
    inset = 8 + (seed % 3) * 5
    rect(d, (x + inset, top - 10, x + w - inset, top), body)
    rect(d, (x + inset, top - 10, x + w - inset, top - 8), edge)
    if seed % 3 == 0:
        antenna(d, x + w // 2, top - 10, 18 + seed % 8)
    if seed % 4 == 1:
        rect(d, (x + 10, top - 18, x + 30, top - 10), "gray_dark")
        poly(d, [(x+7,top-18),(x+33,top-18),(x+28,top-24),(x+12,top-24)], "ink")
    facade(d, x, top + 3, w, seed=seed, base=base)


def fire_escape(d, x, y, floors=3):
    for i in range(floors):
        yy = y + i * 28
        rect(d, (x, yy, x + 34, yy + 2), "gray_dark")
        for px in range(x, x + 35, 6):
            line(d, [(px, yy - 7), (px, yy)], "gray", 1)
        line(d, [(x, yy - 7), (x + 34, yy - 7)], "gray", 1)
        if i < floors - 1:
            line(d, [(x + 4, yy + 2), (x + 30, yy + 28)], "gray_dark", 2)
            for s in range(5):
                rect(d, (x + 6 + s * 5, yy + 6 + s * 5, x + 11 + s * 5, yy + 7 + s * 5), "gray")


def vehicle(d, x, y, s=1, flip=False, body="ink", light="orange"):
    direction = -1 if flip else 1
    for i, length in enumerate((30, 21, 12)):
        yy = y + 2 + i * 2
        line(d, [(x - direction * length * s, yy), (x - direction * 11 * s, yy)],
             light if i == 1 else "orange_dark", 1)
    pts = [(-16,3),(-11,0),(-5,-3),(5,-3),(11,0),(18,2),(13,5),(-10,5)]
    body_pts = [(x + direction * px * s, y + py * s) for px, py in pts]
    poly(d, body_pts, body)
    canopy = [(-2,-2),(4,-2),(7,0),(-4,0)]
    poly(d, [(x + direction * px * s, y + py * s) for px, py in canopy], "blue_4")
    lx0 = x + direction * 14 * s - 1
    lx1 = x + direction * 16 * s
    rect(d, (min(lx0, lx1), y + 2 * s, max(lx0, lx1), y + 3 * s), light)
    rect(d, (x - 7 * s, y + 5 * s, x + 8 * s, y + 6 * s), "orange_dark")
    rect(d, (x - 12 * s, y + 1 * s, x - 9 * s, y + 2 * s), "peach")


def torii(d, cx, base=222):
    rect(d, (cx - 42, 112, cx - 31, base), "ink")
    rect(d, (cx + 31, 112, cx + 42, base), "ink")
    rect(d, (cx - 42, 112, cx - 40, base), "blue_3")
    rect(d, (cx + 31, 112, cx + 33, base), "blue_3")
    rect(d, (cx - 33, 112, cx - 31, base), "brown")
    rect(d, (cx + 40, 112, cx + 42, base), "brown_dark")
    rect(d, (cx - 47, 130, cx + 47, 137), "ink")
    rect(d, (cx - 47, 130, cx + 47, 132), "orange_dark")
    rect(d, (cx - 4, 106, cx + 4, 130), "ink")
    poly(d, [(cx-61,102),(cx-47,94),(cx+47,94),(cx+61,102),(cx+55,110),(cx-55,110)], "ink")
    line(d, [(cx-59,101),(cx-45,95),(cx+45,95),(cx+59,101)], "orange", 2)
    for lx in (cx - 20, cx + 20):
        line(d, [(lx, 137), (lx, 146)], "ink", 1)
        rect(d, (lx - 3, 146, lx + 3, 154), "orange")
        rect(d, (lx - 1, 148, lx + 1, 152), "peach")


def pagoda(d, cx, base=222):
    rect(d, (cx - 20, 108, cx + 20, base), "ink")
    rect(d, (cx - 20, 108, cx - 17, base), "blue_3")
    rect(d, (cx + 17, 108, cx + 20, base), "brown_dark")
    for i, (y, half) in enumerate(((104, 36), (132, 32), (160, 28))):
        poly(d, [(cx-half,y+10),(cx-half+10,y+2),(cx+half-10,y+2),(cx+half,y+10),
                 (cx+half-8,y+14),(cx-half+8,y+14)], "ink")
        line(d, [(cx-half+2,y+9),(cx-half+11,y+3),(cx+half-11,y+3),(cx+half-2,y+9)],
             "orange_dark" if i == 0 else "blue_3", 1)
        rect(d, (cx - 4, y + 19, cx + 4, y + 27), "orange" if i != 1 else "peach")
        rect(d, (cx - 13, y + 19, cx - 9, y + 25), "orange_dark")
        rect(d, (cx + 9, y + 19, cx + 13, y + 25), "orange_dark")
    line(d, [(cx, 104), (cx, 80)], "blue_3", 2)
    rect(d, (cx - 2, 76, cx + 2, 80), "orange")
    facade(d, cx - 20, 186, 40, seed=9, base=base, dense=False)


def make_sky():
    im = layer(); d = ImageDraw.Draw(im)
    rect(d, (0, 0, W, 70), "blue_0")
    rect(d, (0, 70, W, 130), "blue_1")
    rect(d, (0, 130, W, 222), "blue_2")
    for y, color in ((68, "blue_1"), (128, "blue_2")):
        for x in range(0, W, 8):
            if (x // 8) % 2 == 0:
                rect(d, (x, y, x + 3, y + 1), color)
                rect(d, (x + 4, y + 2, x + 7, y + 3), color)
    for i in range(70):
        x = (i * 137 + 23) % W
        y = (i * 41 + 11) % 92
        rect(d, (x, y, x + (1 if i % 6 == 0 else 0), y), "offwhite" if i % 3 else "blue_4")
    # moon sits in the still crop; sky layer scrolls slowest in game
    d.ellipse((646, 14, 688, 58), fill=C["offwhite"])
    d.ellipse((660, 8, 700, 54), fill=C["blue_0"])
    rect(d, (650, 48, 659, 50), "bone")
    for points, color in [
        ([(0,50),(120,50),(140,58),(260,58),(278,66),(0,66)], "blue_1"),
        ([(430,38),(560,38),(580,46),(700,46),(716,54),(430,54)], "blue_1"),
        ([(120,86),(250,86),(268,93),(390,93),(404,100),(120,100)], "blue_2"),
        ([(700,82),(830,82),(850,90),(960,90),(960,102),(700,102)], "blue_2"),
    ]:
        poly(d, points, color)
    return im


def make_far():
    im = layer(); d = ImageDraw.Draw(im)
    # searchlights behind the skyline
    for x0, x1 in ((150, 250), (560, 470), (850, 760)):
        for i in range(36):
            t = i / 35
            x = round(x0 + (x1 - x0) * t); y = round(216 - 176 * t)
            wdt = 2 + int(6 * t)
            if i % 2 == 0:
                rect(d, (x - wdt // 2, y, x + wdt // 2, y + 2), "blue_2")
    towers = [(-20,64,118),(38,44,86),(80,72,128),(148,48,76),(192,78,108),
              (266,52,84),(314,74,122),(384,50,72),(430,82,104),(508,54,88),
              (558,76,126),(630,50,78),(676,84,110),(756,54,86),(806,76,124),
              (878,58,92),(930,52,116)]
    for i, (x, w, top) in enumerate(towers):
        color = "blue_2" if i % 2 else "blue_1"
        rect(d, (x, top, x + w, 222), color)
        rect(d, (x, top, x + w, top + 2), "blue_3")
        inset = 7 + (i % 3) * 4
        rect(d, (x + inset, top - 12, x + w - inset, top), color)
        rect(d, (x + inset, top - 12, x + w - inset, top - 10), "blue_3")
        if i % 4 == 1:
            poly(d, [(x+inset,top-12),(x+w//2,top-26),(x+w-inset,top-12)], color)
        if i % 3 == 0:
            antenna(d, x + w // 2, top - 12, 16 + (i % 2) * 7)
        for r in range((222 - top) // 20):
            for c in range(max(1, w // 16)):
                if (r * 5 + c * 7 + i) % 8 in (0, 4):
                    wx = x + 7 + c * 16; wy = top + 11 + r * 20
                    rect(d, (wx, wy, wx + 3, wy + 4), "orange_dark" if (r + c) % 3 else "peach")
    # elevated metro crossing the far layer, above the fighters' heads
    rect(d, (0, 150, W, 153), "blue_1")
    rect(d, (0, 150, W, 151), "blue_3")
    for x in range(18, W, 72):
        rect(d, (x, 153, x + 5, 222), "blue_1")
    for tx in (96, 470, 812):
        rect(d, (tx, 136, tx + 118, 150), "ink")
        rect(d, (tx, 136, tx + 118, 138), "blue_3")
        for wx in range(tx + 8, tx + 108, 14):
            rect(d, (wx, 141, wx + 8, 146), "peach" if (wx // 14) % 3 else "orange")
        draw_text(d, tx + 42, 138, "METRO", "orange", 1)
    # distant traffic lanes
    vehicle(d, 150, 54, 1); vehicle(d, 360, 42, 1, flip=True)
    vehicle(d, 620, 60, 1); vehicle(d, 880, 46, 1, flip=True)
    vehicle(d, 500, 82, 1); vehicle(d, 230, 92, 1, flip=True)
    # restrained rain in the far layer only
    for i in range(90):
        x = (i * 89 + 31) % W; y = (i * 53 + 17) % 190
        line(d, [(x, y), (x - 3, y + 6)], "blue_3", 1)
    return im


def make_mid():
    im = layer(); d = ImageDraw.Draw(im)

    building(d, -18, 80, 96, seed=2)
    sign_v(d, 52, 92, "HOTEL", 2, "orange")
    fire_escape(d, 2, 150, 3)

    building(d, 78, 118, 82, seed=4)
    sign_h(d, 84, 126, "RAMEN", 2, "peach")
    sign_h(d, 104, 148, "24H", 2, "orange")

    torii(d, 205)

    building(d, 262, 94, 90, seed=6)
    sign_v(d, 326, 104, "CYBER", 2, "orange_light")
    fire_escape(d, 272, 142, 3)

    building(d, 352, 124, 88, seed=3)
    sign_h(d, 356, 132, "SUSHI BAR", 2, "orange")
    steam(d, 372, 116, 40)

    building(d, 440, 76, 104, seed=8)
    # big NEO KYOTO billboard with rising sun
    rect(d, (450, 88, 534, 140), "blue_0")
    d.rectangle((450, 88, 534, 140), outline=C["orange"], width=2)
    d.ellipse((478, 94, 506, 122), fill=C["orange"])
    d.ellipse((485, 101, 499, 115), fill=C["peach"])
    draw_text(d, 458, 126, "NEO KYOTO", "offwhite", 2)
    sign_v(d, 520, 148, "BAR", 2, "orange")

    pagoda(d, 578)

    building(d, 612, 112, 88, seed=5)
    sign_h(d, 620, 120, "UDON 24H", 2, "peach")
    steam(d, 636, 100, 42)

    building(d, 700, 86, 100, seed=7)
    # KAIJU COLA advertisement with a can
    rect(d, (708, 98, 792, 148), "blue_0")
    d.rectangle((708, 98, 792, 148), outline=C["orange"], width=2)
    rect(d, (716, 106, 732, 138), "orange")
    rect(d, (716, 106, 732, 110), "bone")
    rect(d, (720, 116, 728, 130), "blue_0")
    draw_text(d, 724, 119, "K", "peach", 2)
    draw_text(d, 738, 108, "KAIJU", "offwhite", 2)
    draw_text(d, 738, 124, "COLA", "orange", 2)
    fire_escape(d, 716, 164, 2)

    building(d, 800, 120, 82, seed=9)
    sign_v(d, 852, 128, "BAR", 2, "orange_light")
    sign_h(d, 806, 132, "HOTEL", 2, "peach")

    building(d, 882, 92, 96, seed=10)
    sign_h(d, 890, 102, "TAXI", 2, "orange")
    sign_h(d, 884, 126, "CYBER", 2, "offwhite")

    # nearer traffic, still above the character band
    vehicle(d, 300, 66, 1, body="gray_dark")
    vehicle(d, 540, 52, 1, flip=True, body="ink")
    vehicle(d, 760, 70, 1, body="gray_dark")
    vehicle(d, 120, 104, 1, flip=True, body="ink")
    vehicle(d, 660, 96, 1, body="ink")

    # cables + hanging lanterns between landmarks
    curve(d, (160, 104), (262, 104), 12, "ink", 1)
    curve(d, (352, 118), (440, 96), 10, "ink", 1)
    curve(d, (544, 96), (612, 112), 10, "ink", 1)
    curve(d, (700, 100), (800, 120), 12, "ink", 1)
    for lx, ly in ((208, 116), (396, 112), (576, 108), (748, 116)):
        line(d, [(lx, ly), (lx, ly + 8)], "ink", 1)
        rect(d, (lx - 3, ly + 8, lx + 3, ly + 16), "orange")
        rect(d, (lx - 1, ly + 10, lx + 1, ly + 14), "peach")

    # fog/dark mute over the lower midground: detail stays, contrast returns
    for x in range(0, W, 24):
        hgt = 14 + ((x // 24) % 3) * 6
        poly(d, [(x,222),(x,hgt+178),(x+12,hgt+172),(x+24,hgt+178),(x+24,222)], "blue_1")
    for x in range(0, W, 16):
        if (x // 16) % 2 == 0:
            rect(d, (x, 196, x + 9, 198), "blue_2")
    return im


def make_foreground():
    im = layer(); d = ImageDraw.Draw(im)
    # railing
    rect(d, (0, 204, W, 206), "blue_3")
    rect(d, (0, 214, W, 215), "blue_2")
    for x in range(6, W, 34):
        rect(d, (x, 202, x + 3, 222), "ink")
        rect(d, (x, 202, x + 3, 204), "orange" if x % 102 == 6 else "gray")

    # rooftop props repeated with variation along the scroll
    for base_x, kind in ((8,0),(238,1),(468,2),(698,0),(878,1)):
        if kind == 0:  # AC unit
            rect(d, (base_x, 196, base_x + 50, 222), "gray_dark")
            d.rectangle((base_x, 196, base_x + 50, 222), outline=C["ink"], width=2)
            rect(d, (base_x, 196, base_x + 50, 199), "gray_light")
            d.ellipse((base_x+6,202,base_x+24,218), outline=C["gray_pale"], width=2)
            line(d, [(base_x+15,203),(base_x+15,217)], "gray_pale", 1)
            line(d, [(base_x+7,210),(base_x+23,210)], "gray_pale", 1)
            for yy in (204, 209, 214):
                rect(d, (base_x + 30, yy, base_x + 45, yy + 2), "ink")
            steam(d, base_x + 8, 188, 34, "blue_2")
        elif kind == 1:  # pipes + tank + warning light
            rect(d, (base_x, 198, base_x + 44, 222), "gray_dark")
            d.rectangle((base_x, 198, base_x + 44, 222), outline=C["ink"], width=2)
            rect(d, (base_x, 198, base_x + 44, 201), "gray_light")
            for yy in (206, 211, 216):
                rect(d, (base_x + 8, yy, base_x + 24, yy + 2), "ink")
            rect(d, (base_x + 30, 206, base_x + 38, 214), "orange")
            rect(d, (base_x + 32, 208, base_x + 36, 212), "peach")
            line(d, [(base_x-10,222),(base_x-10,210),(base_x,210)], "gray", 3)
            line(d, [(base_x+38,198),(base_x+38,184)], "gray", 3)
            rect(d, (base_x+35,180,base_x+41,185), "orange")
        else:  # terminal / shrine box with a tiny ad screen
            rect(d, (base_x, 200, base_x + 34, 222), "ink")
            d.rectangle((base_x, 200, base_x + 34, 222), outline=C["blue_3"], width=2)
            rect(d, (base_x+5, 205, base_x+29, 214), "blue_2")
            draw_text(d, base_x+8, 207, "24H", "orange", 1)
            rect(d, (base_x+13, 216, base_x+21, 219), "orange_dark")

    # floor: clear walking edge, worked panels, drains, cracks, puddles
    rect(d, (0, 222, W, 226), "gray_pale")
    rect(d, (0, 226, W, 228), "gray")
    rect(d, (0, 228, W, H), "gray_dark")
    for i, x in enumerate(range(0, W, 64)):
        if i % 2:
            poly(d, [(x,228),(x+64,228),(x+54,H),(x-10,H)], "gray")
    rect(d, (0, 228, W, 232), "gray")
    for x in range(0, W + 1, 64):
        line(d, [(x, 228), (x - 10, H)], "ink", 1)
    line(d, [(0, 248), (W, 248)], "ink", 1)
    line(d, [(0, 249), (W, 249)], "gray", 1)
    for x in range(32, W, 64):
        for y in (234, 242, 256, 264):
            rect(d, (x, y, x + 1, y + 1), "gray_light")
    for x in range(48, W, 128):  # drains
        rect(d, (x, 252, x + 22, 256), "ink")
        for dx in range(x + 3, x + 20, 5):
            rect(d, (dx, 253, dx + 2, 255), "gray")
    for x, y in ((150,238),(410,256),(640,240),(850,258)):  # stepped cracks
        line(d, [(x,y),(x+12,y+3),(x+20,y+2),(x+32,y+6)], "ink", 1)
    puddles = [(58,236,178,247,118),(300,251,430,263,366),(520,238,650,250,586),
               (724,252,852,263,790)]
    for x0, y0, x1, y1, rx in puddles:
        d.ellipse((x0, y0, x1, y1), fill=C["blue_2"])
        d.ellipse((x0+10, y0+1, x1-16, y1-2), fill=C["blue_3"])
        for i, yy in enumerate(range(y0 + 1, y1, 2)):
            half = (13, 8, 15, 9, 12, 7)[i % 6]
            offset = (-3, 2, -1, 3, -2, 1)[i % 6]
            rect(d, (rx+offset-half, yy, rx+offset+half, yy),
                 "orange" if i % 2 == 0 else "orange_dark")
        rect(d, (x0+12, y0+2, x0+34, y0+3), "blue_4")
    return im


def compose(sky, far, mid, fg, cam, sprites=False):
    view = sky.crop((0, 0, VIEW, H)).copy()
    view.alpha_composite(far.crop((int(cam*0.25), 0, int(cam*0.25)+VIEW, H)))
    view.alpha_composite(mid.crop((int(cam*0.55), 0, int(cam*0.55)+VIEW, H)))
    view.alpha_composite(fg.crop((cam, 0, cam+VIEW, H)))
    if sprites:
        d = ImageDraw.Draw(view)
        for name, x in [("samurai.png",58),("androide.png",190),
                        ("mercenario.png",305),("robo.png",405)]:
            sp = Image.open(BASE / name).convert("RGBA")
            d.ellipse((x-4, 219, x+sp.width+4, 225), fill=C["ink"])  # contact shadow
            view.alpha_composite(sp, (x, 222 - sp.height))
    return view


def main():
    sky, far, mid, fg = make_sky(), make_far(), make_mid(), make_foreground()
    sky.save(OUT / "bg_sky.png")
    far.save(OUT / "bg_far.png")
    mid.save(OUT / "bg_mid.png")
    fg.save(OUT / "bg_foreground.png")
    still = compose(sky, far, mid, fg, cam=120, sprites=False)
    still.convert("RGB").save(OUT / "bg_preview_480x270.png")
    colors = still.convert("RGB").getcolors(maxcolors=100000)
    print("background v2 layers 960x270 ->", OUT)
    print("preview 480x270, cores:", len(colors))


if __name__ == "__main__":
    main()
