"""Offline compatibility and lifecycle audit. Does not replace Godot compilation."""
from pathlib import Path
import hashlib, re, zipfile
root=Path(__file__).resolve().parents[1]
base=Path(__file__).resolve().parents[3]/"Princess_Tooth_Puller_Godot47_v2.5.0_MENU_SHOP_FULL.zip"
errors=[]
count=0

def check(condition, label):
 global count
 count += 1
 if not condition: errors.append(label)
 print(("PASS" if condition else "FAIL"), label)

scripts={p.name:p.read_text(encoding='utf-8') for p in (root/'scripts').glob('*.gd')}
for name in ['main.gd','room.gd','room_dynamic.gd','fx.gd','sound.gd','hud.gd']:
 check(name in scripts, f'{name} exists')
for path in (root/'scripts').glob('*.gd'):
 for res in re.findall(r'res://[a-zA-Z0-9_./-]+',path.read_text(encoding='utf-8')):
  check((root/res[6:]).exists(),f'{path.name} reference {res}')
room=scripts['room.gd']
dynamic=scripts['room_dynamic.gd']
check('DYNAMIC_SCRIPT' in room and 'RoomDynamicFX' in room,'static room owns separate overlay')
check('draw_texture_rect(room_texture' in room,'room image remains static')
check('for spec in hazards:' not in room[room.index('func _draw()'):], 'static draw excludes hazards')
check('for spec in room.hazards:' in dynamic,'dynamic overlay renders hazards')
check('room.hide_spots' in dynamic and 'room.boss_warning_active' in dynamic,'dynamic layer keeps hides and boss warnings')
check('dynamic_layer.queue_redraw()' in room,'animation triggers redraw of overlay only')
check('MAX_PARTICLES' in scripts['fx.gd'] and 'count = mini(' in scripts['fx.gd'],'particle ceiling is enforced')
check('catch_epoch' in scripts['main.gd'] and 'this_catch != catch_epoch' in scripts['main.gd'],'await cancellation guards installed')
check('_pause_for_background' in scripts['main.gd'],'mobile background interrupt guarded')
check('350' in scripts['main.gd'] and 'last_android_back_ms' in scripts['main.gd'],'back request debounce installed')
check('set_backgrounded' in scripts['sound.gd'],'audio background handling installed')
settings=(root/'project.godot').read_text(encoding='utf-8')
check('config/quit_on_go_back=false' in settings,'Android back not auto-quit')
check('window/handheld/orientation=0' in settings,'landscape orientation')
check('version/code=26' in (root/'export_presets.cfg').read_text(encoding='utf-8'),'Android versionCode incremented')
check((root/'tests/polish_v26_smoke_test.gd').exists(),'Godot runtime test included')

# Full source archive from previous turn is authoritative for unchanged gameplay & user assets.
if base.exists():
 with zipfile.ZipFile(base) as z:
  names=z.namelist()
  pref=next((n.split('scripts/main.gd')[0] for n in names if n.endswith('scripts/main.gd')),None)
  if pref is not None:
   for rel in ['scripts/level_data.gd','scripts/profile.gd','scripts/player.gd','scripts/chaser.gd',
               'scripts/hud.gd','audio/evil_laugh.wav','audio/evil_laugh_original.mp3',
               'art/princess.png','art/princess_costume_1.png','art/princess_costume_2.png','art/princess_costume_3.png']:
    current=(root/rel).read_bytes()
    old=z.read(pref+rel)
    check(current==old,'unchanged gameplay/save/portrait/custom sound: '+rel)
print(f'V2.6 STATIC POLISH TEST: {count} checks, {len(errors)} failures')
if errors:
 raise SystemExit(1)
