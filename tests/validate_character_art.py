"""Static v2.3 tests: confirms sprite faces were not replaced and glow atlases align."""
from pathlib import Path
from PIL import Image

R = Path(__file__).resolve().parents[1]
failures = []
checks = 0


def check(condition, label):
    global checks
    checks += 1
    if not condition:
        failures.append(label)
    print(("PASS " if condition else "FAIL ") + label)


for basename, w, h in (("princess", 208, 316), ("tooth_puller", 236, 285)):
    source = Image.open(R / "art" / f"{basename}.png").convert("RGBA")
    walk = Image.open(R / "art" / f"{basename}_walk.png").convert("RGBA")
    glow = Image.open(R / "art" / f"{basename}_glow_walk.png").convert("RGBA")
    check(source.size == (w, h), f"{basename} original portrait size")
    check(walk.size == (w * 8, h), f"{basename} original walk frames unchanged")
    check(glow.size == walk.size, f"{basename} glow matches walk atlas")
    check(glow.getchannel("A").getbbox() is not None, f"{basename} glow has visible outline")
    check(source.crop((0, 0, w, min(180, h))).tobytes() == walk.crop((0, 0, w, min(180, h))).tobytes(), f"{basename} original facial artwork retained in first frame")
    for i in range(8):
        frame = glow.crop((w * i, 0, w * (i + 1), h))
        check(frame.getchannel("A").getbbox() is not None, f"{basename} glow frame {i+1} visible")

for i in range(1, 4):
    costume = Image.open(R / "art" / f"princess_costume_{i}.png").convert("RGBA")
    base = Image.open(R / "art" / "princess.png").convert("RGBA")
    check(costume.getchannel("A").tobytes() == base.getchannel("A").tobytes(), f"costume {i} unchanged transparency")

for filename in ("character_effects.gd", "player.gd", "chaser.gd"):
    check((R / "scripts" / filename).exists(), f"{filename} exists")
print(f"CHARACTER STATIC CHECKS: {checks}, errors: {len(failures)}")
if failures:
    raise SystemExit(1)
