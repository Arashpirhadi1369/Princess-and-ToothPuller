#!/usr/bin/env python3
"""v2.9.0 FINAL non-runtime release checks. Requires Pillow; engine tests separate."""
from pathlib import Path
from hashlib import sha256
from PIL import Image
import re
import sys
import json

root = Path(__file__).resolve().parents[1]
failures = []
count = 0

def check(ok, msg):
    global count
    count += 1
    if not ok:
        failures.append(msg)

project = (root/'project.godot').read_text(encoding='utf-8')
export = (root/'export_presets.cfg').read_text(encoding='utf-8')
menu = (root/'scripts/menu_skin.gd').read_text(encoding='utf-8')
boot = (root/'scripts/boot.gd').read_text(encoding='utf-8')
profile = (root/'scripts/profile.gd').read_text(encoding='utf-8')

check('config/name="Princess & ToothPuller"' in project, 'English game title')
check('run/main_scene="res://scenes/intro.tscn"' in project, 'intro default scene')
check('window/stretch/aspect="keep"' in project, '16:9 aspect retained')
check('window/stretch/mode="viewport"' in project, 'viewport scaling retained')
check('config/quit_on_go_back=false' in project, 'Android Back remains controlled')
check('"Windows Desktop"' in export and '"Android"' in export, 'both export presets present')
check('version/name="2.9.0"' in export, 'Android release version')
check('version/code=33' in export, 'Android version code increased above v2.8.3')
check('application/file_version="2.9.0.0"' in export, 'Windows file version')
check('application/product_version="2.9.0.0"' in export, 'Windows product version')
check('package/unique_name="org.princesstp.escape"' in export, 'Android upgrade-compatible package id')
check('"user://princess_tooth_puller_save.json"' in profile, 'stable user save location')
check('save_path + ".bak"' in profile, 'save backup fallback retained')
check('const GAME_SCENE_PATH: String = "res://scenes/main.tscn"' in boot, 'intro routes to game')
check('get_tree().change_scene_to_file(GAME_SCENE_PATH)' in boot, 'intro transition')
check('"[Princess & ToothPuller v2.9.0 FINAL]' in boot and '"[Princess & ToothPuller v2.9.0 FINAL]' in menu, 'visible version diagnostics')

for token in ('func _build_stage_cards()', 'func _build_difficulty()', 'func _build_action_buttons()',
              'func _apply_button_skin(', 'StyleBoxFlat.new()', 'b.disabled = locked',
              'stage_images[i].modulate =', 'STRETCH_KEEP_ASPECT_CENTERED',
              'picture_frame.clip_contents = true', 'b.clip_contents = true',
              'BUTTON_GREEN if active else BUTTON_PURPLE', 'func _build_modal()',
              'start_pressed.emit()', 'shop_pressed.emit()', 'difficulty_pressed.emit(index)',
              'effects_pressed.emit()', 'quit_pressed.emit()'):
    check(token in menu, 'interactive menu feature: '+token)
for token in ('UserSelectedMainMenuImage','StyleBoxEmpty.new()', 'func _add_hotspot('):
    check(token not in menu, 'no legacy baked-button UI: '+token)
for i in range(1, 6):
    p = root/f'art/ui_v282/chapter_full_{i}.png'
    check(p.is_file(), f'chapter art {i} exists')
    if p.is_file():
        with Image.open(p) as im:
            check(im.size == (468, 396), f'chapter art {i} size')
            check(im.mode == 'RGBA', f'chapter art {i} alpha')
for img, dims in (('art/ui_v28/palace_background.jpg', (1280,720)),
                  ('art/ui_v273/intro_clean.jpg', (1280,720))):
    p = root/img
    check(p.is_file(), 'resource present '+img)
    if p.is_file():
        with Image.open(p) as im: check(im.size == dims, 'image size '+img)
for f in ('art/princess.png', 'art/tooth_puller.png', 'audio/evil_laugh.wav',
          'scenes/intro.tscn', 'scenes/main.tscn', 'scripts/main.gd',
          'scripts/level_data.gd', 'scripts/profile.gd'):
    check((root/f).is_file(), 'preserved component '+f)
for p in (root/'scripts').glob('*.gd'):
    for rel in re.findall(r'(?:preload|load)\("res://([^"]+)"\)', p.read_text(encoding='utf-8')):
        check((root/rel).is_file(), f'GDScript resource {p.name}: {rel}')
for p in (root/'scenes').glob('*.tscn'):
    for rel in re.findall(r'path="res://([^"]+)"', p.read_text(encoding='utf-8')):
        check((root/rel).is_file(), f'scene resource {p.name}: {rel}')

manifest_path = root/'docs'/'PRESERVED_CORE_SHA256.json'
check(manifest_path.is_file(), 'preserved core hash manifest')
if manifest_path.is_file():
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    for rel, expected in manifest.items():
        p = root/rel
        check(p.is_file() and sha256(p.read_bytes()).hexdigest() == expected, 'untouched v2.8.3 component: '+rel)
for f in ('tools/export_windows.bat', 'tools/export_android.bat',
          'tools/export_android_release.bat','tools/run_final_qa_windows.bat',
          'tests/release_v290_smoke_test.gd','docs/FINAL_RELEASE_V290_FA.md'):
    check((root/f).is_file(), 'release deliverable '+f)

print(f'FINAL v2.9.0 STATIC QA: {count} checks, {len(failures)} issues')
for msg in failures: print('FAIL', msg)
sys.exit(1 if failures else 0)
