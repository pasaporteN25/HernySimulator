#!/usr/bin/env python3
"""Genera el arte placeholder en assets/gen/. Nunca toca assets/characters/ (arte final)."""
import json
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "gen"
FONT = json.loads((ROOT / "data" / "font.json").read_text())
GAME = json.loads((ROOT / "data" / "game.json").read_text())
LEVEL = json.loads((ROOT / "data" / "level_01.json").read_text())
OUTLINE = (22, 14, 30, 255)
GROUND = 184
H = 216


def rgb(hex_color):
    return tuple(int(hex_color[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def shade(color, f):
    return tuple(max(0, min(255, int(c * f))) for c in color[:3]) + (255,)


def text(d, x, y, s, color, scale=1, center=True):
    s = s.upper()
    width = sum(len(FONT.get(c, FONT[" "])[0]) + 1 for c in s) * scale - scale
    if center:
        x -= width // 2
    for c in s:
        rows = FONT.get(c, FONT[" "])
        for j, row in enumerate(rows):
            for i, bit in enumerate(row):
                if bit == "1":
                    d.rectangle([x + i * scale, y + j * scale, x + (i + 1) * scale - 1, y + (j + 1) * scale - 1], fill=color)
        x += (len(rows[0]) + 1) * scale


def outline(img):
    src = img.load()
    w, h = img.size
    edge = []
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    if 0 <= x + dx < w and 0 <= y + dy < h and src[x + dx, y + dy][3] > 0:
                        edge.append((x, y))
                        break
    for p in edge:
        src[p] = OUTLINE
    return img


# ---------------------------------------------------------------- personajes
FW, FH = 40, 48
# fila: (animación, cuadros)
ANIMS = [("idle", 2), ("run", 6), ("jump", 2), ("crouch", 2), ("die", 4), ("tied", 2)]
BODIES = {
    "hero_celeste":    {"shirt": "7ac6f0", "pants": "2f4a8a", "shoes": "2b2330", "stripe": "f4f4f4"},
    "hero_rojo":       {"shirt": "d8453c", "pants": "3a3550", "shoes": "e8e8e8", "stripe": "f2c14e"},
    # Outfits de las fotos de HERNY (ver docs/ASSETS.md)
    "hero_negro":      {"shirt": "1f1f2b", "pants": "2f3b57", "shoes": "2b2330", "stripe": "3a3a4c"},
    "hero_palmeras":   {"shirt": "6f86b8", "pants": "c9b99a", "shoes": "f0f0f0", "stripe": "e8e4d8"},
    "hero_gris":       {"shirt": "8a8d92", "pants": "3a3a40", "shoes": "2b2330", "stripe": "b8bac0"},
    "hero_blanco":     {"shirt": "e9e4d8", "pants": "3a3550", "shoes": "2b2330", "stripe": "c9a98a"},
    # Outfits de las fotos de PAKO
    "pako_fiesta":     {"shirt": "9a8fb0", "pants": "2a2a33", "shoes": "2b2330", "stripe": "b25a64"},
    "pako_vaso":       {"shirt": "e4e0d8", "pants": "3a3550", "shoes": "2b2330", "stripe": "5b4a8c"},
    "pako_siesta":     {"shirt": "2f3566", "pants": "1c1c22", "shoes": "f0f0f0", "stripe": "4a5190"},
    "pako_capucha":    {"shirt": "5a5f98", "pants": "36456b", "shoes": "2f6fd0", "stripe": "2b2f55"},
    # Outfits de las fotos de JONY (el villano)
    "boss_jony":       {"shirt": "15121a", "pants": "1c1c22", "shoes": "111014", "stripe": "6a2a2a", "wide": 2},
    "jony_polo":       {"shirt": "1f2540", "pants": "2f3b57", "shoes": "2b2330", "stripe": "a05a8a"},
    "jony_teatro":     {"shirt": "8a8a8a", "pants": "27324a", "shoes": "3a2a22", "stripe": "6a6a6a"},
    "jony_cama":       {"shirt": "9fa3aa", "pants": "6b6f76", "shoes": "2b2330", "stripe": "d8d8dc"},
    "jony_espejo":     {"shirt": "1d2030", "pants": "2a2a33", "shoes": "111014", "stripe": "2f3550"},
    "civil_verde":     {"shirt": "5fa35a", "pants": "6b5338", "shoes": "2b2330"},
    "civil_violeta":   {"shirt": "8d62b8", "pants": "384a63", "shoes": "d9d0c0"},
    "civil_naranja":   {"shirt": "e88b3a", "pants": "4d4d5c", "shoes": "5a3a28"},
    "enemy_verde":     {"shirt": "6d7c3a", "pants": "4a5230", "shoes": "1e1a1a", "stripe": "3b421f"},
    "enemy_deportivo": {"shirt": "35356e", "pants": "35356e", "shoes": "f0f0f0", "stripe": "e8e8f0"},
    "enemy_delantal":  {"shirt": "b0483f", "pants": "40364a", "shoes": "2b2330", "apron": "d8cfae"},
    "enemy_patovica":  {"shirt": "23222b", "pants": "23222b", "shoes": "111014", "wide": 4},
    "boss_asador":     {"shirt": "8a2f2f", "pants": "2c2c38", "shoes": "1e1a1a", "apron": "f1ece0", "wide": 2},
}


def limb(d, points, color, width=4):
    d.line(points, fill=color, width=width)
    for x, y in points:
        d.rectangle([x - width // 2 + 1, y - width // 2 + 1, x + width // 2 - 1, y + width // 2 - 1], fill=color)


def body_frame(style, anim, i):
    """Devuelve (imagen, ancla del cuello). El brazo armado lo dibuja el juego."""
    p = {k: (rgb(v) if isinstance(v, str) else v) for k, v in style.items()}
    img = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wide = p.get("wide", 0)
    cx, foot = 20, 45
    bob = 0
    hip = 35
    legs = [[(cx - 3, hip), (cx - 4, 40), (cx - 4, foot)], [(cx + 3, hip), (cx + 4, 40), (cx + 4, foot)]]
    if anim == "idle":
        bob = i
    elif anim == "run":
        phase = i / 6 * math.tau
        bob = 1 if i % 3 == 0 else 0
        legs = []
        for k in (math.pi, 0):
            s, c = math.sin(phase + k), math.cos(phase + k)
            fx = cx + round(s * 8)
            fy = foot - max(0, round(c * 6))
            knee = (cx + round(s * 5) + 2, 40 - max(0, round(c * 3)))
            legs.append([(cx, hip), knee, (fx, fy)])
    elif anim == "jump":
        spread = 3 if i == 0 else 0
        legs = [[(cx - 3, hip), (cx - 8 - spread, 38), (cx - 7 - spread, 43)],
                [(cx + 3, hip), (cx + 8, 37), (cx + 5 + spread, 42)]]
    elif anim == "crouch":
        hip = 41
        bob = i
        legs = [[(cx - 3, hip), (cx - 9, 42), (cx - 8, foot)], [(cx + 3, hip), (cx + 8, 39), (cx + 8, foot)]]
    elif anim == "tied":
        bob = i

    if anim == "die" and i >= 2:  # tirado en el piso
        y = 41
        limb(d, [(cx + 4, y + 2), (cx + 15, y + 3)], shade(p["pants"], .75), 5)
        d.rectangle([cx - 8, y - 3, cx + 5, y + 5], fill=p["shirt"])
        d.rectangle([cx + 14, y + 1, cx + 18, y + 5], fill=p["shoes"])
        return outline(img), [cx - 12, y + 6]

    lean = 0
    if anim == "die":
        lean = -3 - i * 3
        hip = 37 + i * 2
        legs = [[(cx - 3, hip), (cx + 2, 41), (cx + 6, foot)], [(cx + 1, hip), (cx + 8, 40), (cx + 12, foot - 2)]]

    top = hip - 12 + bob
    back, front = legs
    limb(d, back, shade(p["pants"], .72), 5)
    d.rectangle([back[-1][0] - 2, back[-1][1] - 1, back[-1][0] + 3, back[-1][1] + 2], fill=shade(p["shoes"], .75))
    # brazo trasero
    limb(d, [(cx - 3 + lean, top + 3), (cx - 7 + lean - wide // 2, top + 9)], shade(p["shirt"], .72), 4)
    torso = [(cx - 6 - wide + lean, top), (cx + 6 + wide + lean, top), (cx + 5 + wide // 2, hip + 1), (cx - 5 - wide // 2, hip + 1)]
    d.polygon(torso, fill=p["shirt"])
    d.polygon([torso[0], (torso[0][0] + 3, top), (torso[3][0] + 3, hip + 1), torso[3]], fill=shade(p["shirt"], .8))
    if "stripe" in p:
        for sx in (-2, 3):
            d.line([(cx + sx + lean, top + 1), (cx + sx, hip - 1)], fill=p["stripe"], width=2)
    if "apron" in p:
        d.polygon([(cx - 3 + lean, top + 3), (cx + 5 + lean, top + 3), (cx + 6, hip + 5), (cx - 4, hip + 5)], fill=p["apron"])
    d.line([(cx - 5, hip), (cx + 5, hip)], fill=shade(p["pants"], .55), width=2)
    limb(d, front, p["pants"], 5)
    d.rectangle([front[-1][0] - 2, front[-1][1] - 1, front[-1][0] + 4, front[-1][1] + 2], fill=p["shoes"])
    if anim == "tied":
        for ry in (top + 4, top + 8):
            d.line([(cx - 7 - wide, ry), (cx + 7 + wide, ry + 1)], fill=rgb("caa15a"), width=2)
    return outline(img), [cx + lean, top + 1]


def make_bodies():
    (OUT / "bodies").mkdir(parents=True, exist_ok=True)
    anchors = {"frame": [FW, FH], "anims": {}}
    for name, style in BODIES.items():
        sheet = Image.new("RGBA", (FW * 6, FH * len(ANIMS)), (0, 0, 0, 0))
        for row, (anim, count) in enumerate(ANIMS):
            neck = []
            for i in range(count):
                frame, anchor = body_frame(style, anim, i)
                sheet.paste(frame, (i * FW, row * FH))
                neck.append(anchor)
            anchors["anims"][anim] = {"row": row, "frames": count, "neck": neck}
        sheet.save(OUT / "bodies" / f"{name}.png")
    (OUT / "bodies" / "anchors.json").write_text(json.dumps(anchors))


def make_head(char_id, index):
    rng = random.Random(char_id)
    skin = rgb(["f1c39a", "d99e73", "b97a50", "f6d2b0"][index % 4])
    hair = rgb(["3a2418", "17131c", "c98a2e", "7a3b22", "8d8d95"][(index * 3 + 1) % 5])
    img = Image.new("RGBA", (18, 18), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([2, 2, 15, 16], fill=skin)
    style = rng.randrange(4)
    if style == 0:
        d.chord([1, 0, 15, 12], 180, 360, fill=hair)
    elif style == 1:
        d.ellipse([1, 1, 14, 8], fill=hair)
        d.rectangle([1, 5, 4, 13], fill=hair)
    elif style == 2:
        d.chord([2, 1, 15, 11], 180, 360, fill=rgb(rng.choice(["d8453c", "3c6bd8", "2f2f38"])))
        d.rectangle([11, 5, 17, 6], fill=rgb("2f2f38"))
    else:
        d.arc([2, 2, 15, 12], 150, 260, fill=hair, width=3)
    for ex in (8, 12):
        d.rectangle([ex, 8, ex + 1, 9], fill=OUTLINE)
    if rng.random() < .3:
        d.rectangle([6, 7, 15, 10], outline=rgb("2f2f38"))
    if rng.random() < .45 or char_id == "boss_final":
        d.chord([5, 8, 15, 17], 0, 180, fill=hair)
    d.line([(9, 13), (12, 13)], fill=rgb("7a2f34"))
    if char_id.startswith("boss") or char_id.startswith("enemy"):
        d.line([(7, 6), (9, 7)], fill=OUTLINE)
        d.line([(11, 7), (14, 6)], fill=OUTLINE)
    return outline(img)


def make_heads():
    (OUT / "heads").mkdir(parents=True, exist_ok=True)
    for i, char_id in enumerate(GAME["characters"]):
        make_head(char_id, i).save(OUT / "heads" / f"{char_id}.png")


# ---------------------------------------------------------------- fondos
def make_sky():
    stops = [(0, "241747"), (50, "5b2a6e"), (95, "b3456b"), (130, "ee7b52"), (165, "fbc06a"), (216, "fbd98a")]
    img = Image.new("RGBA", (384, H))
    px = img.load()
    bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
    for y in range(H):
        for x in range(384):
            yy = y + (bayer[y % 4][x % 4] / 16 - .5) * 14
            col = rgb(stops[0][1])
            for py, c in stops:
                if yy >= py:
                    col = rgb(c)
            px[x, y] = col
    d = ImageDraw.Draw(img)
    d.ellipse([262, 96, 306, 140], fill=rgb("ffe9a8"))
    for k, y in enumerate(range(120, 142, 5)):
        d.rectangle([258, y, 310, y + k // 2], fill=rgb("ee7b52"))
    img.save(OUT / "sky.png")


def make_skyline():
    rng = random.Random(7)
    img = Image.new("RGBA", (768, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for color, base, lo, hi in (("6a3466", 150, 30, 75), ("472452", 160, 18, 55)):
        x = 0
        while x < 768:
            w = rng.randrange(24, 60)
            w = 768 - x if 768 - x < w + 24 else w  # el último edificio cierra el mosaico
            top = base - rng.randrange(lo, hi)
            d.rectangle([x, top, x + w - 2, H], fill=rgb(color))
            if rng.random() < .3:  # tanque de agua
                d.rectangle([x + 6, top - 8, x + 16, top - 3], fill=rgb(color))
                d.line([(x + 8, top - 3), (x + 8, top)], fill=rgb(color))
                d.line([(x + 14, top - 3), (x + 14, top)], fill=rgb(color))
            for wy in range(top + 5, base, 9):
                for wx in range(x + 4, x + w - 6, 8):
                    if rng.random() < .18:
                        d.rectangle([wx, wy, wx + 2, wy + 3], fill=rgb("f7c76b"))
            x += w
    img.save(OUT / "skyline.png")


def bricks(d, x0, y0, x1, y1, color):
    d.rectangle([x0, y0, x1, y1], fill=color)
    for row, y in enumerate(range(y0 + 4, y1, 5)):
        d.line([(x0, y), (x1, y)], fill=shade(color, .82))
        for x in range(x0 + (row % 2) * 6, x1, 12):
            d.line([(x, y - 4), (x, y)], fill=shade(color, .82))


def window(d, x, y, w, h, rng, bars=True):
    d.rectangle([x - 2, y - 2, x + w + 2, y + h + 2], fill=rgb("d9c9a8"))
    lit = rng.random() < .45
    d.rectangle([x, y, x + w, y + h], fill=rgb("ffd77a" if lit else "34304f"))
    d.line([(x + w // 2, y), (x + w // 2, y + h)], fill=rgb("6b5a48"))
    if bars:
        for bx in range(x + 2, x + w, 4):
            d.line([(bx, y), (bx, y + h)], fill=OUTLINE)
        d.line([(x, y + h // 2), (x + w, y + h // 2)], fill=OUTLINE)


def door(d, x, color):
    d.rectangle([x - 2, GROUND - 36, x + 18, GROUND], fill=rgb("d9c9a8"))
    d.rectangle([x, GROUND - 34, x + 16, GROUND], fill=color)
    d.rectangle([x + 2, GROUND - 30, x + 14, GROUND - 18], fill=shade(color, .75))
    d.point((x + 13, GROUND - 14), fill=rgb("ffd77a"))


def house(d, x, w, rng):
    color = rgb(rng.choice(["c76b58", "d9a066", "8fae8b", "9a86b5", "c9b27a", "7d9fb8"]))
    h = rng.randrange(62, 108)
    top = GROUND - h
    if rng.random() < .3:
        bricks(d, x, top, x + w, GROUND, rgb("a9543f"))
        color = rgb("a9543f")
    else:
        d.rectangle([x, top, x + w, GROUND], fill=color)
        for _ in range(w // 8):  # revoque saltado
            px, py = rng.randrange(x, x + w - 4), rng.randrange(top, GROUND - 4)
            d.rectangle([px, py, px + rng.randrange(1, 5), py + 1], fill=shade(color, .85))
    d.rectangle([x - 1, top - 4, x + w + 1, top], fill=shade(color, .6))
    d.rectangle([x, top, x + 1, GROUND], fill=shade(color, 1.2))
    d.rectangle([x + w - 2, top, x + w, GROUND], fill=shade(color, .7))
    dx = x + rng.randrange(8, max(9, w - 28))
    door(d, dx, rgb(rng.choice(["5a3a28", "2f5d50", "6b2f3a"])))
    for wx in range(x + 8, x + w - 22, 34):
        if abs(wx - dx) > 26:
            window(d, wx, GROUND - 32, 18, 18, rng)
        if h > 82:
            window(d, wx, GROUND - 74, 18, 18, rng, bars=False)


def shop(d, x, w, name, wall, sign, rng):
    wall, sign = rgb(wall), rgb(sign)
    top = GROUND - rng.randrange(70, 100)
    d.rectangle([x, top, x + w, GROUND], fill=wall)
    d.rectangle([x - 1, top - 4, x + w + 1, top], fill=shade(wall, .6))
    d.rectangle([x + 6, GROUND - 56, x + w - 6, GROUND - 41], fill=sign)
    d.rectangle([x + 6, GROUND - 56, x + w - 6, GROUND - 41], outline=OUTLINE)
    text(d, x + w // 2, GROUND - 53, name, rgb("fff3d6"))
    d.rectangle([x + 10, GROUND - 36, x + w - 30, GROUND - 8], fill=rgb("ffdd8f"))
    for sy in range(GROUND - 28, GROUND - 8, 9):
        d.line([(x + 10, sy), (x + w - 30, sy)], fill=rgb("8a5a34"))
        for px in range(x + 13, x + w - 33, 6):
            d.rectangle([px, sy - 5, px + 3, sy - 1], fill=rgb(rng.choice(["d8453c", "3c8bd8", "5fa35a", "8d62b8"])))
    d.rectangle([x + 10, GROUND - 36, x + w - 30, GROUND - 8], outline=OUTLINE)
    door(d, x + w - 23, shade(sign, .8))
    if top < GROUND - 80:
        for wx in range(x + 12, x + w - 24, 32):
            window(d, wx, top + 8, 16, 14, rng, bars=False)


def personal_shop(d, x):
    """Local telefónico de barrio para la referencia interna a Personal."""
    w = 132
    top = GROUND - 88
    wall = rgb("d9dce1")
    d.rectangle([x, top, x + w, GROUND], fill=wall, outline=OUTLINE)
    d.rectangle([x, top, x + w, top + 5], fill=rgb("334b70"))
    d.rectangle([x + 7, GROUND - 60, x + w - 7, GROUND - 42], fill=rgb("173a66"), outline=OUTLINE)
    d.rectangle([x + 10, GROUND - 57, x + w - 10, GROUND - 45], fill=rgb("167fc1"))
    text(d, x + w // 2, GROUND - 55, "PERSONAL", rgb("fff3d6"))
    # Aro de cobertura y punto verde como detalle del frente.
    d.arc([x + w - 25, GROUND - 38, x + w - 12, GROUND - 25], 205, 320, fill=rgb("56b96c"), width=2)
    d.arc([x + w - 22, GROUND - 35, x + w - 15, GROUND - 28], 205, 320, fill=rgb("56b96c"), width=1)
    d.rectangle([x + 10, GROUND - 36, x + 78, GROUND - 7], fill=rgb("76b4c8"), outline=OUTLINE)
    d.line([(x + 43, GROUND - 36), (x + 43, GROUND - 7)], fill=rgb("f4ead2"))
    d.rectangle([x + 87, GROUND - 36, x + 120, GROUND - 8], fill=rgb("4c5360"), outline=OUTLINE)
    d.rectangle([x + 91, GROUND - 31, x + 116, GROUND - 13], fill=rgb("22364e"))
    d.rectangle([x + 96, GROUND - 28, x + 111, GROUND - 16], fill=rgb("50b6d8"))
    d.rectangle([x + 4, GROUND - 3, x + w - 4, GROUND], fill=rgb("334b70"))


def tree(d, x, rng):
    d.rectangle([x - 3, GROUND - 40, x + 3, GROUND + 2], fill=rgb("5a3d2e"))
    d.rectangle([x - 3, GROUND - 40, x - 1, GROUND + 2], fill=rgb("7a5540"))
    for color, n, r in (("2f5a45", 14, 13), ("3f7550", 10, 10), ("5c9458", 6, 6)):
        for _ in range(n):
            cx = x + rng.randrange(-18, 19)
            cy = GROUND - 56 + rng.randrange(-14, 12) - (13 - r)
            d.ellipse([cx - r, cy - r // 1.4, cx + r, cy + r // 1.4], fill=rgb(color))


def pole(d, x):
    d.rectangle([x, 34, x + 3, GROUND + 4], fill=rgb("4a3b45"))
    d.rectangle([x - 8, 40, x + 11, 42], fill=rgb("4a3b45"))


def cables(d, poles, rng):
    for a, b in zip(poles, poles[1:]):
        for off, sag in ((-8, 12), (10, 18)):
            pts = [(a + off + (b - a) * t / 16, 40 + math.sin(math.pi * t / 16) * sag) for t in range(17)]
            d.line(pts, fill=(30, 18, 40, 255))
        if rng.random() < .4:  # zapatillas colgadas
            mx = (a + b) // 2
            d.line([(mx, 56), (mx, 62)], fill=rgb("e8e8e8"))
            d.rectangle([mx - 4, 62, mx - 1, 65], fill=rgb("e8e8e8"))
            d.rectangle([mx + 1, 61, mx + 4, 64], fill=rgb("d8453c"))


def street(d, w, kind, rng):
    if kind == "grass":
        d.rectangle([0, GROUND, w, H], fill=rgb("4f7a3a"))
        d.rectangle([0, GROUND, w, GROUND + 2], fill=rgb("7fae52"))
        d.rectangle([0, 200, w, H], fill=rgb("8a6444"))
        for _ in range(w):
            x, y = rng.randrange(w), rng.randrange(GROUND + 3, H)
            d.line([(x, y), (x, y - 2)], fill=rgb("6d9a46" if y < 200 else "6f4e36"))
        return
    d.rectangle([0, GROUND, w, 197], fill=rgb("b9a89a"))  # vereda
    d.line([(0, GROUND), (w, GROUND)], fill=rgb("e3d6c4"))
    for x in range(0, w, 16):
        d.line([(x, GROUND + 1), (x - 4, 197)], fill=rgb("93847c"))
    d.line([(0, 190), (w, 190)], fill=rgb("93847c"))
    d.rectangle([0, 198, w, 201], fill=rgb("d9d2c6"))
    d.rectangle([0, 202, w, H], fill=rgb("45404f"))
    for _ in range(w // 2):
        d.point((rng.randrange(w), rng.randrange(203, H)), fill=rgb("59536a"))
    for x in range(10, w, 56):
        d.rectangle([x, 209, x + 24, 210], fill=rgb("e8c65a"))


def banner_flags(d, x0, x1, y, rng):
    for x in range(x0, x1, 14):
        yy = y + int(math.sin((x - x0) / (x1 - x0) * math.pi) * 8)
        d.line([(x, yy), (x + 14, yy)], fill=OUTLINE)
        d.polygon([(x + 2, yy), (x + 12, yy), (x + 7, yy + 9)], fill=rgb(rng.choice(["7ac6f0", "f4f4f4", "f2c14e", "d8453c"])))


def make_zone(index, width):
    zone = LEVEL["zones"][index - 1]
    rng = random.Random(100 + index)
    img = Image.new("RGBA", (width, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if index == 1:
        x = 0
        shops = {420: ("KIOSCO 24HS", "d9a066", "b0483f"), 1520: ("ALMACÉN DON TITO", "8fae8b", "2f5d50")}
        while x < width:
            hit = next((k for k in shops if x <= k < x + 110), None)
            if hit is not None:
                shop(d, x, 140, *shops.pop(hit), rng)
                x += 141
                continue
            w = rng.randrange(70, 124)
            house(d, x, w, rng)
            x += w + 1
        if zone.get("graffiti"):
            text(d, 880, GROUND - 22, zone["graffiti"], rgb("f4f4f4"))
        text(d, 250, GROUND - 46, "FELIZ CUMPLE?", rgb("ffe066"))
        poles = list(range(60, width + 200, 260))
        cables(d, poles, rng)
        for px in poles:
            pole(d, px)
        for tx in (330, 760, 1100, 1450):
            tree(d, tx, rng)
        for store_x in zone.get("personal_stores", []):
            personal_shop(d, store_x - zone["x"])
        street(d, width, "street", rng)
    elif index == 2:
        names = [("PIZZERÍA LA MUZZA", "c9b27a", "b0483f"), ("PANADERÍA", "9a86b5", "6b4a2f"),
                 ("VERDULERÍA", "8fae8b", "3f7550"), ("HELADERÍA POLO", "7d9fb8", "35588a"),
                 ("FERRETERÍA", "c76b58", "3a3550"), ("COTILLÓN FIESTA", "d9a066", "8d3f8f"),
                 ("LOTERÍA", "a8b0b8", "2f5d50"), ("ROTISERÍA", "c9b27a", "8a2f2f")]
        x, k = 0, 0
        while x < width:
            if k % 3 == 2:
                w = rng.randrange(70, 100)
                house(d, x, w, rng)
            else:
                w = rng.randrange(128, 160)
                shop(d, x, w, *names[(k - k // 3) % len(names)], rng)
            x += w + 1
            k += 1
        for sx in (180, 900, 1560):  # paradas de bondi
            d.rectangle([sx, GROUND - 46, sx + 2, GROUND + 4], fill=rgb("c8c8d0"))
            d.rectangle([sx - 18, GROUND - 67, sx + 20, GROUND - 46], fill=rgb("2f58a8"), outline=OUTLINE)
            text(d, sx + 1, GROUND - 67, zone["bus_stop_label"], rgb("f4f4f4"), scale=2)
        poles = list(range(40, width + 200, 300))
        cables(d, poles, rng)
        for px in poles:
            pole(d, px)
        for tx in (520, 1240):
            tree(d, tx, rng)
        for store_x in zone.get("personal_stores", []):
            personal_shop(d, store_x - zone["x"])
        street(d, width, "street", rng)
    else:
        bricks(d, 0, GROUND - 48, width, GROUND, rgb("8e4a3c"))
        for x in range(0, width, 90):
            d.rectangle([x, GROUND - 56, x + 8, GROUND], fill=rgb("c9b27a"), outline=OUTLINE)
        # sede del club
        d.rectangle([260, 60, 620, GROUND], fill=rgb("d9cfae"), outline=OUTLINE)
        d.polygon([(252, 60), (440, 28), (628, 60)], fill=rgb("8a2f2f"), outline=OUTLINE)
        d.rectangle([290, 68, 590, 104], fill=rgb("35588a"), outline=OUTLINE)
        text(d, 440, 74, zone["club_type"], rgb("f4f4f4"))
        text(d, 440, 82, zone["name"], rgb("ffe066"), scale=2)
        for wx in range(292, 580, 56):
            window(d, wx, 112, 30, 26, rng)
        door(d, 428, rgb("5a3a28"))
        if zone.get("graffiti"):
            text(d, 558 + 1, 149 + 1, zone["graffiti"], rgb("5a3a28"), scale=2)
            text(d, 558, 149, zone["graffiti"], rgb("8a2f2f"), scale=2)
        # mural
        d.rectangle([760, GROUND - 46, 1010, GROUND - 8], fill=rgb("7ac6f0"))
        d.ellipse([862, GROUND - 40, 906, GROUND - 14], fill=rgb("f2c14e"))
        text(d, 885, GROUND - 22, "SOMOS DEL BARRIO", rgb("f4f4f4"))
        for gx in (1150, 1900):  # parrillas con humo
            d.rectangle([gx, GROUND - 22, gx + 40, GROUND - 14], fill=rgb("2f2b33"), outline=OUTLINE)
            for lx in (gx + 3, gx + 36):
                d.rectangle([lx, GROUND - 14, lx + 2, GROUND], fill=rgb("2f2b33"))
            for i in range(7):
                r = 4 + i
                d.ellipse([gx + 16 - r + i * 4, GROUND - 32 - i * 11 - r, gx + 16 + r + i * 4, GROUND - 32 - i * 11 + r], fill=(210, 196, 210, 150))
        for fx in range(40, width - 200, 240):
            banner_flags(d, fx, fx + 200, 46 + rng.randrange(20), rng)
        for tx in (120, 700, 1080, 1400, 1760, 2040):
            tree(d, tx, rng)
        for lx in (1300, 1700):
            pole(d, lx)
        street(d, width, "grass", rng)
    img.save(OUT / f"zone{index}.png")


def make_zones():
    xs = [z["x"] for z in LEVEL["zones"]] + [LEVEL["length"]]
    for i in range(len(LEVEL["zones"])):
        make_zone(i + 1, xs[i + 1] - xs[i])


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    make_bodies()
    make_heads()
    make_sky()
    make_skyline()
    make_zones()
    print("arte generado en", OUT)
