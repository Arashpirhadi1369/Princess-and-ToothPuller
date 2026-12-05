"""Validate that all costume PNGs retain the original transparent background and face.

Usage: python tests/costume_alpha_check.py
Requires Pillow, which is also required by tools/generate_costumes.py.
"""
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parent.parent / "art"
source = Image.open(root / "princess.png").convert("RGBA")
for i in (1, 2, 3):
    image = Image.open(root / f"princess_costume_{i}.png").convert("RGBA")
    assert image.size == source.size, f"Size mismatch for costume {i}"
    assert image.getchannel("A").tobytes() == source.getchannel("A").tobytes(), f"Alpha mismatch for costume {i}"
    assert image.crop((0, 0, source.width, 222)).tobytes() == source.crop((0, 0, source.width, 222)).tobytes(), f"Face mismatch for costume {i}"
    print(f"Costume {i}: alpha and face preserved")
print("PASS: all costume images preserve original transparency and face")
