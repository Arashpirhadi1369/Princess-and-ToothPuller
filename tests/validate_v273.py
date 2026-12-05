#!/usr/bin/env python3
"""Validate important v2.7.3 visual/behavioral contracts without a Godot runtime."""
from pathlib import Path
from PIL import Image
import hashlib, sys, zipfile
base = Path(__file__).resolve().parents[1]
old = Path('/mnt/data/Princess_Tooth_Puller_Godot47_v2.7.2_SPLASH_THUMBNAIL_HOTFIX_FULL.zip')
passed = 0

def check(condition, label):
    global passed
    if not condition:
        raise AssertionError(label)
    passed += 1

hud = (base/'scripts/hud.gd').read_text(encoding='utf-8')
gen = (base/'tools/generate_art_v24.py').read_text(encoding='utf-8')
project = (base/'project.godot').read_text(encoding='utf-8')
check('config/name="Princess & ToothPuller"' in project, 'game name')
check('menu_backdrop.jpg' in hud, 'original menu backdrop is used')
check('preload("res://art/ui_v273/intro_clean.jpg")' in hud, 'clean image used')
check('show_intro_splash' not in hud, 'no timer-driven splash')
check('create_timer(2.5)' not in hud, 'no timed transition')
check('intro_active = false' in hud, 'intro can finish')
check('InputEventScreenTouch' in hud and 'InputEventKey' in hud and 'InputEventMouseButton' in hud, 'touch and key')
check('FirstLaunchIntro' in hud and 'hud_root.add_child(splash_overlay)' in hud, 'separate splash layer')
check('intro_poster' not in hud, 'poster removed from the menu card')
check('for ix,x in enumerate(range(64,1217,48))' not in gen, 'generator has no checkerboard tiling loop')
check('floor_v273' in gen, 'smooth floor generator is reproducible')
check((base/'art/ui_v273/intro_clean.jpg').exists(), 'clean splash exists')

paths=sorted((base/'art/world_v24/rooms').glob('*.png'))
check(len(paths)==5, '5 game backgrounds')
for file in paths:
    im=Image.open(file).convert('RGB')
    check(im.size==(1280,720), f'{file.name}: full canvas')
    # Floor 120..360 at row 300 has no square-alternation jumps as in the old tiles.
    lum=[sum(im.getpixel((x,300))) / 3.0 for x in (120,168,216,264,312,360)]
    check(max(abs(lum[i+1]-lum[i]) for i in range(5))<8, f'{file.name}: no visible 48px checkerboard')
    check(im.getpixel((115,305)) != (0,0,0), f'{file.name}: opaque floor')
for i in range(1,6):
    p=base/f'art/ui_v25/stage_{i}.png'
    im=Image.open(p)
    check(im.size==(288,139), f'stage card {i} new')

if old.exists():
    with zipfile.ZipFile(old) as z:
        path=next(n for n in z.namelist() if n.endswith('art/ui_v25/menu_backdrop.jpg'))
        check(z.read(path)==(base/'art/ui_v25/menu_backdrop.jpg').read_bytes(), 'old menu background identical bytes')
        for item in ['scripts/main.gd','scripts/level_data.gd','scripts/profile.gd','scripts/chaser.gd','scripts/player.gd','audio/evil_laugh.wav']:
            name=next(n for n in z.namelist() if n.endswith(item))
            check(z.read(name)==(base/item).read_bytes(), f'{item} preserved')
check('version/name="2.7.3"' in (base/'export_presets.cfg').read_text(encoding='utf-8'), 'version updated')
print(f'v2.7.3 STATIC TESTS: {passed} PASS, 0 failures')
