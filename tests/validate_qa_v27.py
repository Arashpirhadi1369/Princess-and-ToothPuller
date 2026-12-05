#!/usr/bin/env python3
"""Static release regression checks. This does NOT compile or run GDScript."""
from pathlib import Path
from PIL import Image
import re, wave, sys
root=Path(__file__).resolve().parents[1]
errors=[]; checks=0

def check(condition, msg):
    global checks
    checks+=1
    if not condition: errors.append(msg)

def read(name): return (root/name).read_text(encoding='utf-8')

project=read('project.godot')
exports=read('export_presets.cfg')
profile=read('scripts/profile.gd')
main=read('scripts/main.gd')
hud=read('scripts/hud.gd')
check('version/code=27' in exports, 'Android version code not advanced to 27')
check('version/name="2.7.0"' in exports, 'Android version name wrong')
check('application/product_version="2.7.0.0"' in exports, 'Windows version wrong')
check('package/unique_name="org.princesstp.escape"' in exports, 'Android package ID changed')
check('config/quit_on_go_back=false' in project, 'Android Back automatic exit must stay disabled')
check('run/main_scene="res://scenes/main.tscn"' in project, 'main scene changed')
check('func show_quit_confirmation()' in hud and 'func cancel_quit_confirmation()' in hud, 'quit confirmation missing')
check('"quit": quit_requested.emit()' in hud and '"quit": cancel_quit_confirmation()' in hud, 'quit buttons wiring wrong')
check('ui.show_quit_confirmation()' in main, 'Android Back bypasses confirmation')
check('if ui != null and ui.overlay_mode == "quit":' in main, 'Android Back cannot cancel confirmation')
check('var save_path: String = SAVE_PATH' in profile, 'save path override missing for isolated QA')
check('func _valid_save_document(path: String) -> Dictionary:' in profile, 'valid save detector missing')
check('data = _valid_save_document(save_path + ".bak")' in profile, 'save fallback missing')
check('backup.store_string(old_text)' in profile, 'backup save write missing')
check('"version": 2' in profile, 'save schema unexpectedly changed')
check((root/'tests/qa_v27_smoke_test.gd').is_file(), 'runtime QA missing')
# Resource existence (Godot's static preload + text-based res paths)
for gd in list((root/'scripts').glob('*.gd')) + list((root/'scenes').glob('*.tscn')):
    source=gd.read_text(encoding='utf-8')
    for rel in re.findall(r'res://([^"\s]+\.(?:gd|tscn|png|jpg|wav|mp3|ico))',source):
        if '%' in rel:
            continue # runtime string template; check concrete assets below
        check((root/rel).exists(), f'missing res://{rel} referenced by {gd.name}')

# Dynamic touch templates and cue templates: validate every concrete name.
for name in ['trap', 'cloak', 'hide', 'dash']:
    for ending in ['.png', '_pressed.png']:
        check((root/f'art/touch/{name}{ending}').is_file(),f'missing touch {name}{ending}')
for name in re.findall(r'"(pickup|dash|hide|cloak|trap|stun|hurt|evil_laugh|tease|spotted|mission|boss_charge|win|lose|shield)"',read('scripts/sound.gd')):
    check((root/f'audio/{name}.wav').is_file(),f'missing audio {name}')

# Source visual preservation: alpha and face original for costumes, assets and logos.
base=Image.open(root/'art/princess.png').convert('RGBA')
for j in range(1,4):
    costume=Image.open(root/f'art/princess_costume_{j}.png').convert('RGBA')
    check(costume.size==base.size, f'costume {j} size changed')
    check(costume.getchannel('A').tobytes()==base.getchannel('A').tobytes(), f'costume {j} alpha changed')
for asset in ['art/app_icon.png','art/android_launcher_192.png','art/world_v24/rooms/princess_bedroom.png','art/world_v24/rooms/tooth_castle.png']:
    check((root/asset).is_file(), f'missing {asset}')
for asset in sorted((root/'art/world_v24/props').glob('*.png')):
    im=Image.open(asset)
    check(im.mode in ('RGBA','LA'), f'prop {asset.name} missing alpha')
# 5 stages, keep dynamic game mapping and laughter sample unchanged (compared in release build).
level=read('scripts/level_data.gd')
check(level.count('"title":') == 5,'not 5 stage titles')
check(level.count('"props":') == 5,'not 5 stage prop sets')
for name in ['evil_laugh','hurt','pickup','music_loop','boss_charge']:
    path=root/f'audio/{name}.wav'
    check(path.exists(),f'missing audio/{name}.wav')
    if path.exists():
        with wave.open(str(path)) as wf:
            check(wf.getnframes()>100 and wf.getframerate()>0,f'bad audio/{name}.wav')
check(read('scripts/main.gd').count('func _on_caught(')==1,'unexpected catch logic duplication')
check('NOTIFICATION_APPLICATION_PAUSED' in main,'mobile background handling lost')
check('set_touch_enabled(false)' in hud,'touch control disabling lost')
print(f'v2.7 STATIC VALIDATION: {checks} checks, {len(errors)} error(s)')
for e in errors: print('FAIL',e)
sys.exit(1 if errors else 0)
