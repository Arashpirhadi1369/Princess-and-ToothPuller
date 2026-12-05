#!/usr/bin/env python3
"""Offline validation: v2.8.2 scene art, texture/state wiring & preservation."""
from pathlib import Path
from PIL import Image
import re,sys
R=Path(__file__).resolve().parents[1]
s=(R/'scripts/menu_skin.gd').read_text(encoding='utf8')
p=(R/'project.godot').read_text(encoding='utf8')
ex=(R/'export_presets.cfg').read_text(encoding='utf8')
failures=[]; total=0

def check(flag,msg):
 global total
 total+=1
 if not flag: failures.append(msg)

for t in [
 'extends Control','func _texture_style(', 'StyleBoxTexture.new()',
 'func _apply_button_skin(', 'texture_margin_left','texture_margin_top',
 'content_margin_left = 0.0', 'func _build_stage_cards()',
 'picture_frame.clip_contents = true', 'b.clip_contents = true',
 'TextureRect.STRETCH_KEEP_ASPECT_CENTERED',
 'picture_frame.add_child(picture)', 'func _build_difficulty()',
 'BUTTON_GREEN if active else BUTTON_PURPLE',
 '_apply_button_skin(start_button, BUTTON_GOLD)',
 '_apply_button_skin(b, BUTTON_PURPLE)',
 'CARD_SELECTED if selected else (CARD_LOCKED if locked else CARD_NORMAL)',
 'stage_stars[i].text', 'stage_badges[i].visible = locked',
 'func _build_modal()', 'effects_pressed.emit()', 'shop_pressed.emit()',
 'difficulty_pressed.emit(index)', 'start_pressed.emit()', 'quit_pressed.emit()'
]: check(t in s,'Missing UI behavior: '+t)
for forbidden in ['UserSelectedMainMenuImage', 'StyleBoxEmpty.new()', 'func _add_hotspot(']:
 check(forbidden not in s,'Old baked-menu technique present: '+forbidden)
for i in range(1,6):
 path=R/'art/ui_v282'/f'chapter_full_{i}.png'
 check(path.is_file(), 'Missing composed stage %d'%i)
 if path.is_file():
  with Image.open(path) as im:
   check(im.size == (468,396),f'Composed stage {i} wrong size')
   check(im.mode == 'RGBA',f'Composed stage {i} needs RGBA')
 check(f'res://art/ui_v282/chapter_full_{i}.png' in s, f'Stage {i} not wired')
 original=R/'art/ui_v28'/f'chapter_{i}.png'
 check(original.is_file(),f'Original stage {i} absent')
for flavor in ('purple','green','gold','gray'):
 for state in ('normal','hover','pressed'):
  path=R/'art/ui_v282'/f'btn_{flavor}_{state}.png'
  check(path.is_file(),f'Missing button skin: {path.name}')
  if path.is_file():
   with Image.open(path) as im: check(im.size==(256,96),f'Wrong skin size: {path.name}')
for kind in ('card_normal','card_selected','card_locked','card_hover','banner_royal'):
 check((R/'art/ui_v282'/f'{kind}.png').is_file(),'Missing card/banner skin: '+kind)
for resource in re.findall(r'preload\("res://([^\"]+)"\)',s):
 check((R/resource).is_file(),'Missing preloaded resource: '+resource)
for rel in ['art/princess.png','art/tooth_puller.png','audio/evil_laugh.wav','scripts/main.gd','scripts/profile.gd','scenes/intro.tscn','scripts/boot.gd']:
 check((R/rel).is_file(), 'Preserved game file missing: '+rel)
check('run/main_scene="res://scenes/intro.tscn"' in p,'Intro must remain startup scene')
check('version/code=33' in ex,'New Android versionCode absent')
check('version/name="2.9.0"' in ex,'Version name absent')
check('application/product_version="2.9.0.0"' in ex,'Windows version absent')
check((R/'tools/generate_menu_v282.py').is_file(),'Regeneration source missing')
check((R/'tests/menu_v282_smoke_test.gd').is_file(),'Runtime smoke test missing')
print(f'MENU v2.8.2 STATIC: {total} checks, {len(failures)} issues')
for e in failures: print('FAIL',e)
sys.exit(1 if failures else 0)
