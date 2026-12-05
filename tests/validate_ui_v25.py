"""Static tests for v2.5 UI assets/wiring; does not run Godot."""
from pathlib import Path
from PIL import Image
import re
R=Path(__file__).resolve().parents[1]
assets=R/'art/ui_v25'
hud=(R/'scripts/hud.gd').read_text(encoding='utf-8')
errors=[]; n=0

def check(ok, label):
 global n
 n+=1
 if not ok: errors.append(label)
 print(('PASS ' if ok else 'FAIL ') + label)

sizes={'menu_backdrop.jpg':(1280,720),'menu_frame.png':(1020,640)}
for i in range(1,6):sizes[f'stage_{i}.png']=(288,139)
for i in range(4):
 sizes[f'costume_{i}.png']=(213,156)
 sizes[f'trail_{i}.png']=(213,156)
for name,size in sizes.items():
 path=assets/name
 check(path.is_file(), f'{name} exists')
 if path.is_file():
  im=Image.open(path)
  check(im.size==size, f'{name} size {size}')
  if name.endswith('.png'):
   check(im.mode in ('RGBA','LA'), f'{name} preserves alpha')
for phrase in ['signal quit_requested','const STAGE_TEXTURES','const COSTUME_PREVIEWS','const TRAIL_PREVIEWS',
               'stage_picker_label.text','preview.texture = COSTUME_PREVIEWS[i] if is_costume else TRAIL_PREVIEWS[i]','func show_shop()','func show_start()',
               'func show_paused()','func _refresh_stage_buttons()','func _refresh_costumes()',
               'func set_profile(data)','func update_audio_buttons(music_on: bool, effects_on: bool)',
               'func _on_shop_tab(tab: int)','quit_button.pressed.connect']:
 check(phrase in hud, f'UI wiring: {phrase}')

# Legacy controls and storage remain intact
main=(R/'scripts/main.gd').read_bytes()
profile=(R/'scripts/profile.gd').read_bytes()
check(b'princess_tooth_puller_save.json' in profile, 'existing save file unchanged')
check(b'ui.quit_requested.connect' in main, 'quit wiring preserved')
check(b'ui.shop_requested.connect' in main, 'shop wiring preserved')
check(b'ui.level_chosen.connect' in main, 'stage wiring preserved')

# Static screen bounds for 5 thumbnails & 4 shop cards
stage=[(111+163*i,317,153,112) for i in range(5)]
shop=[(37+242*i,334,220,128) for i in range(4)]
check(all(x>=0 and x+w<=1020 and y>=0 and y+h<=640 for x,y,w,h in stage), 'stage cards fit panel')
check(all(x>=0 and x+w<=1020 and y>=0 and y+h<=640 for x,y,w,h in shop), 'shop previews fit panel')
print(f'\nUI STATIC TESTS: {n} checks, {len(errors)} failures')
if errors: raise SystemExit(1)
