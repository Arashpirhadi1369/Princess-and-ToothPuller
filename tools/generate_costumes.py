"""Regenerate costume textures while preserving the original princess transparency.

Only the lower dress fabric is recolored. RGB and alpha of the upper character,
face and background pixels are kept exactly as in the source image.
Run: python tools/generate_costumes.py
"""
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parent.parent / "art"
src = Image.open(root / "princess.png").convert("RGBA")
w, h = src.size
palettes = [(154, 230, 202), (255, 207, 104), (184, 174, 255)]

for index, color in enumerate(palettes, 1):
    out = src.copy()
    pixels, originals = out.load(), src.load()
    changed = 0
    for y in range(222, min(h, 285)):
        # Tapered skirt mask, excluding the character's head, face and bow.
        cy = (y - 222) / 63.0
        left = 58 - int(11 * min(1, cy * 2))
        right = 151 + int(11 * min(1, cy * 2))
        for x in range(max(0, left), min(w, right + 1)):
            r, g, b, a = originals[x, y]
            if a == 0:
                continue
            # Keep outlines, purple bow, skin and highlights untouched.
            if not (r > 190 and g > 162 and b > 96 and r > b * 1.22 and g > b * 1.06 and r >= g * 0.98):
                continue
            shade = max(0.73, min(1.10, (r + g + b) / 3 / 210))
            rgb = tuple(min(255, max(0, round(channel * shade * 0.85 + original * 0.15)))
                        for channel, original in zip(color, (r, g, b)))
            pixels[x, y] = (rgb[0], rgb[1], rgb[2], a)
            changed += 1
    # Alpha must remain bit-for-bit identical, including antialiased edges.
    assert out.getchannel("A").tobytes() == src.getchannel("A").tobytes()
    assert out.crop((0, 0, w, 222)).tobytes() == src.crop((0, 0, w, 222)).tobytes()
    out.save(root / f"princess_costume_{index}.png", optimize=True)
    print(f"Costume {index}: {changed} recolored pixels; alpha preserved")
