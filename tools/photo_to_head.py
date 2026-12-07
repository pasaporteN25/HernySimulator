#!/usr/bin/env python3
"""Convierte una foto en una cabeza estilo 16 bits para un personaje.

Uso:
  python3 tools/photo_to_head.py foto.jpg hero1 --box 420,180,300,360
  --box x,y,ancho,alto : recorte de la cabeza en la foto (de la coronilla al mentón).
Si la foto ya es un PNG con fondo transparente se respeta; si no, se recorta con un óvalo.
La cara tiene que mirar a la derecha (usar --flip si mira a la izquierda).
"""
import argparse
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parent.parent
OUTLINE = (22, 14, 30, 255)


def convert(src: Image.Image, height: int, colors: int, flip: bool) -> Image.Image:
    inner_h = height - 2
    width = max(8, min(22, round(src.width * inner_h / src.height)))
    alpha = src.getchannel("A")
    if alpha.getextrema()[0] == 255:  # sin transparencia: máscara ovalada
        alpha = Image.new("L", src.size, 0)
        ImageDraw.Draw(alpha).ellipse([0, 0, src.width - 1, src.height - 1], fill=255)
    small = src.convert("RGB").resize((width, inner_h), Image.LANCZOS)
    small = ImageEnhance.Contrast(small).enhance(1.2)
    small = ImageEnhance.Color(small).enhance(1.2)
    small = small.filter(ImageFilter.UnsharpMask(radius=1, percent=90, threshold=1))
    small = small.quantize(colors=colors, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")
    small.putalpha(alpha.resize((width, inner_h), Image.LANCZOS).point(lambda a: 255 if a > 127 else 0))
    if flip:
        small = ImageOps.mirror(small)
    out = Image.new("RGBA", (width + 2, height), (0, 0, 0, 0))
    out.paste(small, (1, 1))
    mask = out.getchannel("A")
    grown = mask.filter(ImageFilter.MaxFilter(3))
    border = ImageChops.subtract(grown, mask)
    out.paste(Image.new("RGBA", out.size, OUTLINE), (0, 0), border)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("photo")
    ap.add_argument("character", help="id en data/game.json (hero1, friend1, boss_final...)")
    ap.add_argument("--box", help="x,y,ancho,alto")
    ap.add_argument("--height", type=int, default=22, help="alto final en píxeles (18-24)")
    ap.add_argument("--colors", type=int, default=24)
    ap.add_argument("--flip", action="store_true")
    ap.add_argument("--output", help="archivo de salida; por defecto head.png. Nunca sobrescribe un archivo existente")
    args = ap.parse_args()
    src = ImageOps.exif_transpose(Image.open(args.photo)).convert("RGBA")
    if args.box:
        x, y, w, h = map(int, args.box.split(","))
        src = src.crop((x, y, x + w, y + h))
    elif src.getchannel("A").getextrema()[0] < 255:
        src = src.crop(src.getchannel("A").getbbox())
    head = convert(src, args.height, args.colors, args.flip)
    dest = Path(args.output) if args.output else ROOT / "assets" / "characters" / args.character / "head.png"
    dest.parent.mkdir(parents=True, exist_ok=True)
    try:
        with dest.open("xb") as output:
            head.save(output, format="PNG")
    except FileExistsError:
        ap.error(f"Ya existe {dest}; elegí otra salida para no sobrescribir el arte propio")
    preview_dir = ROOT / "build"
    preview_dir.mkdir(exist_ok=True)
    with tempfile.NamedTemporaryFile(prefix=f"preview_{args.character}_", suffix=".png", dir=preview_dir, delete=False) as output:
        preview = Path(output.name)
        head.resize((head.width * 10, head.height * 10), Image.Resampling.NEAREST).save(output, format="PNG")
    print("cabeza guardada en", dest)
    print("vista ampliada en", preview)
    print("después: godot --headless --path . --import   (o ./tools/build.sh)")


if __name__ == "__main__":
    main()
