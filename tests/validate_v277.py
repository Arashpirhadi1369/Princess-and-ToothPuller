#!/usr/bin/env python3
"""Static structural checks for the separate intro and reference-image-aligned menu."""
from pathlib import Path
from PIL import Image
import re
ROOT = Path(__file__).resolve().parents[1]
errors=[]
checks=0

def test(ok, msg):
    global checks
    checks += 1
    if not ok:
        errors.append(msg)
    print(('PASS' if ok else 'FAIL')+' '+msg)

p=(ROOT/'project.godot').read_text(encoding='utf-8')
boot=(ROOT/'scripts/boot.gd').read_text(encoding='utf-8')
hud=(ROOT/'scripts/hud.gd').read_text(encoding='utf-8')
menu=(ROOT/'scripts/menu_skin.gd').read_text(encoding='utf-8')
scene=(ROOT/'scenes/intro.tscn').read_text(encoding='utf-8')
test('run/main_scene="res://scenes/intro.tscn"' in p, 'main scene is independent intro')
test('window/stretch/mode="viewport"' in p, 'fixed logical resolution')
test('window/size/mode=2' in p, 'desktop starts maximized to prevent offscreen crop')
test('window/stretch/aspect="keep"' in p, 'keep 16:9 aspect ratio')
test('script = ExtResource("1_boot")' in scene,'intro scene references boot.gd')
test('func _input(event: InputEvent)' in boot,'intro accepts physical input')
test('get_tree().change_scene_to_file(GAME_SCENE_PATH)' in boot, 'intro navigates into game')
test('INTRO_MINIMUM_MS: int = 1400' in boot,'intro initially remains on screen')
test('"res://scenes/main.tscn"' in boot, 'after intro the correct game scene opens')
test('func _build_splash(' not in hud,'obsolete HUD overlay splash removed')
test('intro_active' not in hud,'obsolete splash state removed')
test('main_menu_layer = CanvasLayer.new()' in hud,'menu renders on dedicated independent canvas')
test('main_menu_layer.layer = 20' in hud,'menu canvas above HUD')
test('main_menu_layer.visible = show_reference' in hud,'menu visibility follows UI state')
test('menu_background.visible = not show_reference' in hud,'old backdrop hidden on start')
test('card.visible = not show_reference' in hud,'old card hidden on start')
test('main_menu_skin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)' in hud,'menu fills visible canvas')
test('func _bind_to_image_rect(' in menu,'hotspots use normalized image rects')
test('_bind_to_image_rect(btn, bounds)' in menu, 'clickable buttons inherit same image coordinate transform')
test('artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)' in menu, 'full image scales with its container')
test('artwork.stretch_mode = TextureRect.STRETCH_SCALE' in menu,'image display retains same normalized geometry as hotspots')
test('intro_clean.jpg' in boot,'clean user approved poster used for intro')
img=Image.open(ROOT/'art/ui_v274/main_menu_reference.png')
test(img.size==(1280,720), 'main menu artwork exactly 1280x720 pixels')
test(Image.open(ROOT/'art/ui_v273/intro_clean.jpg').size==(1280,720),'intro poster exactly 1280x720 pixels')
test('Princess & ToothPuller' in p and 'Princess & ToothPuller' in boot,'game title consistent')
for idx in range(1,6):
    test((ROOT/f'art/ui_v25/stage_{idx}.png').exists(),f'stage {idx} art preserved')
for f in ['scenes/main.tscn','scripts/main.gd','scripts/profile.gd','scripts/room.gd','audio/evil_laugh.wav']:
    test((ROOT/f).exists(),f'gameplay file preserved {f}')
print(f'v2.7.7 static checks: {checks}, failures: {len(errors)}')
if errors: raise SystemExit(1)
