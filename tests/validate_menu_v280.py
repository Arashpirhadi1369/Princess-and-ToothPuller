#!/usr/bin/env python3
"""v2.8 menu static checks; no claim of Godot compilation/runtime."""
from pathlib import Path
from PIL import Image
import re
import sys

root = Path(__file__).resolve().parents[1]
menu = (root/'scripts/menu_skin.gd').read_text(encoding='utf-8')
hud = (root/'scripts/hud.gd').read_text(encoding='utf-8')
project = (root/'project.godot').read_text(encoding='utf-8')
exports = (root/'export_presets.cfg').read_text(encoding='utf-8')
checks = 0
errors = []

def check(valid, what):
    global checks
    checks += 1
    if not valid:
        errors.append(what)

for item in ['extends Control', 'func _build_design()', 'func _build_stage_cards()', 'func _build_difficulty()', 'func _build_action_buttons()', 'func _refresh_difficulty_buttons()', 'func _refresh_sound_button()', 'func refresh()', 'func _on_stage(', 'func _on_difficulty(', 'func _on_start()', 'func _on_bottom(', 'func _build_modal()', 'func close_dialog()', 'func set_game_state(', 'func set_sound_state(']:
    check(item in menu, 'menu feature missing: '+item)
for item in ['stage_pressed.emit(index)', 'difficulty_pressed.emit(index)', 'start_pressed.emit()', 'shop_pressed.emit()', 'effects_pressed.emit()', 'quit_pressed.emit()', 'music_pressed.emit()', 'low_fx_pressed.emit()', 'handedness_pressed.emit()']:
    check(item in menu, 'unconnected signal: '+item)
for item in ['Button.new()', 'Panel.new()', 'TextureRect.new()', 'Label.new()', 'b.add_theme_stylebox_override("normal"', 'b.add_theme_stylebox_override("hover"', 'b.add_theme_stylebox_override("pressed"', 'b.add_theme_stylebox_override("disabled"', 'b.disabled = locked', 'i == selected_difficulty', 'stage_stars[i].text', 'selected_stage_label.text']:
    check(item in menu, 'native control/state missing: '+item)
for obsolete in ['UserSelectedMainMenuImage', 'func _add_hotspot(', 'main_menu_reference.png', 'StyleBoxEmpty.new()', 'STAGE_BOUNDS', 'BOTTOM_BOUNDS']:
    check(obsolete not in menu, 'baked old menu still in use: '+obsolete)
for item in ['menu_skin.stage_pressed.connect(_on_stage_button)', 'menu_skin.difficulty_pressed.connect(_on_difficulty)', 'menu_skin.start_pressed.connect(_on_primary)', 'menu_skin.shop_pressed.connect(_on_shop_button)', 'menu_skin.quit_pressed.connect(_on_quit_button)', 'menu_skin.set_game_state(', 'menu_skin.set_sound_state(']:
    check(item in hud, 'HUD callback missing: '+item)
check('run/main_scene="res://scenes/intro.tscn"' in project,'intro must be the project starting scene')
check((root/'scripts/boot.gd').is_file(),'standalone intro boot script missing')
check('version/name="2.9.0"' in exports,'Android release version not updated')
check('version/code=33' in exports,'Android release version code not updated')
check('package/unique_name="org.princesstp.escape"' in exports, 'Android package ID must stay the same')
check('application/product_version="2.9.0.0"' in exports,'Windows version not updated')
check((root/'tests/menu_v280_smoke_test.gd').is_file(),'runtime test missing')
check((root/'art/ui_v274/main_menu_reference.png').is_file(),'approved reference art lost')
menu_assets = root/'art/ui_v28'
for name,size in [('palace_background.jpg',(1280,720)), *[(f'chapter_{i}.png',(320,216)) for i in range(1,6)]]:
    asset = menu_assets/name
    check(asset.is_file(), 'missing art: '+name)
    if asset.is_file():
        with Image.open(asset) as im:
            check(im.size == size, f'bad image size for {name}: {im.size}')
            if name.endswith('.png'):
                check(im.mode == 'RGBA','chapter picture is not independently masked: '+name)

# Verify no GDScript resource reference points to a missing constant file.
for rel in re.findall(r'preload\("res://([^\"]+)"\)',menu):
    check((root/rel).is_file(), 'missing preloaded menu resource: '+rel)

# Guard against accidentally changing gameplay or vendor/user-supplied content by bundling as a patch.
for path in ['scripts/main.gd','scripts/player.gd','scripts/chaser.gd','scripts/level_data.gd', 'scripts/profile.gd', 'scripts/room.gd','audio/evil_laugh.wav','art/princess.png','art/tooth_puller.png']:
    check((root/path).is_file(), 'missing original resource: '+path)

print(f'MENU v2.8 STATIC: {checks} checks, {len(errors)} issues')
for message in errors: print('FAIL', message)
sys.exit(1 if errors else 0)
