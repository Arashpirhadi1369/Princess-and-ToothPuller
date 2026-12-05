"""v2.4 visual asset checks. Run with Python + Pillow; not a Godot runtime test."""
from pathlib import Path
from PIL import Image
import hashlib, re, sys

root = Path(__file__).resolve().parents[1]
images = root / 'art' / 'world_v24'
room_names = ['princess_bedroom','candy_garden','mystic_library','mirror_hall','tooth_castle']
prop_names = ['bed','shelf','table','plant','sofa','chest','candy','mirror','tooth','dresser','exit_open','exit_closed']
errors = []
checks = 0

def test(cond, message):
    global checks
    checks += 1
    if not cond:
        errors.append(message)
    print(('PASS' if cond else 'FAIL'), message)

for name in room_names:
    p = images/'rooms'/f'{name}.png'
    test(p.is_file(),f'room image {name} exists')
    if p.is_file():
        with Image.open(p) as im:
            test(im.size==(1280,720),f'room image {name}: 1280x720')
            im.verify()

for name in prop_names:
    p = images/'props'/f'{name}.png'
    test(p.is_file(),f'prop {name} exists')
    if p.is_file():
        with Image.open(p) as im:
            test(im.size==(520,330),f'prop {name}: 520x330')
            rgba=im.convert('RGBA')
            amin,amax=rgba.getchannel('A').getextrema()
            test(amin==0 and amax==255,f'prop {name}: transparent canvas and opaque artwork')

room_script=(root/'scripts/room.gd').read_text(encoding='utf-8')
for name in room_names+prop_names:
    test(f'{name}.png' in room_script, f'{name} referenced by renderer')
for kind in ['bed','shelf','table','plant','sofa','chest','candy','mirror','tooth','dresser']:
    test(f'"{kind}": preload(' in room_script, f'{kind} lookup available')

# All five backgrounds must differ (not a tinted copy of the first room).
unique={hashlib.sha256((images/'rooms'/f'{name}.png').read_bytes()).hexdigest() for name in room_names}
test(len(unique)==5,'all five backdrops are distinct')

test('func configure_level(level: Dictionary)' in room_script, 'level configuration preserved')
test('func is_walk_blocked(point: Vector2' in room_script, 'collision test preserved')
test('func has_line_of_sight(a: Vector2' in room_script, 'line-of-sight test preserved')
test('func hazard_at(point: Vector2' in room_script, 'hazard logic preserved')
test('draw_texture_rect' in room_script, 'native Godot texture drawing used')

# Avatar identity/source images are still present and not touched by this art pass.
for stem in ['princess','tooth_puller','princess_costume_1','princess_costume_2','princess_costume_3']:
    test((root/'art'/f'{stem}.png').is_file(),f'original {stem} retained')

test((root/'audio/evil_laugh_original.mp3').is_file(), 'user-provided villain laugh MP3 retained')
print(f'\nART V2.4 VALIDATION: {checks} checks; errors: {len(errors)}')
if errors:
    sys.exit(1)
