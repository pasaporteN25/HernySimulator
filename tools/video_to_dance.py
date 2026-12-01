#!/usr/bin/env python3
"""Convierte cuadros ya recortados (PNG con transparencia) en una tira de baile 16 bits.

Uso: python3 tools/video_to_dance.py carpeta_con_c00.png... hero1 [--frames 12]
Los cuadros salen de recortar el fondo del video (rembg). Deja assets/characters/<id>/dance.png:
una fila de cuadros de 40x48 con paleta común y contorno oscuro.
"""
import argparse, glob
from pathlib import Path
import numpy as np
from PIL import Image, ImageChops, ImageEnhance, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUTLINE = (22, 14, 30, 255)
FW, FH = 40, 48


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("folder")
    ap.add_argument("character")
    ap.add_argument("--frames", type=int, default=12)
    ap.add_argument("--colors", type=int, default=28)
    a = ap.parse_args()
    files = sorted(glob.glob(str(Path(a.folder) / "*.png")))
    idx = np.linspace(0, len(files) - 1, a.frames).round().astype(int)
    src = [Image.open(files[i]).convert("RGBA") for i in idx]
    H = src[0].height
    cw = round(H * FW / FH)
    # centro horizontal de cada cuadro, suavizado, para que no salte
    cx = []
    for im in src:
        al = np.array(im.getchannel("A")) > 128
        xs = np.nonzero(al.any(axis=0))[0]
        cx.append((xs.min() + xs.max()) / 2 if len(xs) else im.width / 2)
    k = np.convolve(np.pad(cx, 1, mode="edge"), [0.25, 0.5, 0.25], mode="valid")
    small = []
    for im, c in zip(src, k):
        x0 = int(round(c - cw / 2))
        crop = Image.new("RGBA", (cw, H), (0, 0, 0, 0))
        crop.paste(im, (-x0, 0))
        s = crop.resize((FW - 2, FH - 2), Image.LANCZOS)
        rgb = ImageEnhance.Color(ImageEnhance.Contrast(s.convert("RGB")).enhance(1.2)).enhance(1.2)
        rgb = rgb.filter(ImageFilter.UnsharpMask(radius=1, percent=80, threshold=1))
        small.append((rgb, s.getchannel("A").point(lambda v: 255 if v > 127 else 0)))
    # paleta común
    sheet = Image.new("RGB", ((FW - 2) * len(small), FH - 2))
    for i, (rgb, _) in enumerate(small):
        sheet.paste(rgb, (i * (FW - 2), 0))
    pal = sheet.quantize(colors=a.colors, method=Image.MEDIANCUT, dither=Image.Dither.NONE)
    out = Image.new("RGBA", (FW * len(small), FH), (0, 0, 0, 0))
    for i, (rgb, al) in enumerate(small):
        q = rgb.quantize(palette=pal, dither=Image.Dither.NONE).convert("RGBA")
        q.putalpha(al)
        fr = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
        fr.paste(q, (1, 1))
        m = fr.getchannel("A")
        border = ImageChops.subtract(m.filter(ImageFilter.MaxFilter(3)), m)
        fr.paste(Image.new("RGBA", fr.size, OUTLINE), (0, 0), border)
        out.paste(fr, (i * FW, 0))
    dest = ROOT / "assets" / "characters" / a.character
    dest.mkdir(parents=True, exist_ok=True)
    out.save(dest / "dance.png")
    prev = Image.new("RGBA", (out.width * 4, out.height * 4), (60, 120, 90, 255))
    big = out.resize((out.width * 4, out.height * 4), Image.NEAREST)
    prev.paste(big, (0, 0), big)
    (ROOT / "build").mkdir(exist_ok=True)
    prev.save(ROOT / "build" / f"preview_{a.character}_dance.png")
    print("baile guardado en", dest / "dance.png")


if __name__ == "__main__":
    main()
