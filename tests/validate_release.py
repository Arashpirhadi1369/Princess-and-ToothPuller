"""Static asset and geometry checks. Requires Python 3, Pillow and numpy; NOT a Godot runtime test."""
from pathlib import Path
import hashlib, re, math, wave
from collections import deque
import numpy as np
from PIL import Image

R=Path(__file__).resolve().parents[1]
failures=[]
checks=0

def check(ok, description):
 global checks
 checks+=1
 if not ok: failures.append(description)
 print(('PASS' if ok else 'FAIL'),description)

p=(R/'scripts/level_data.gd').read_text(encoding='utf-8')
sections=['"title": '+x for x in p.split('"title": ')[1:]]
check(len(sections)==5,'Five stage definitions exist')
for name in ['player','chaser','main']:
 txt=(R/'scenes'/f'{name}.tscn').read_text(encoding='utf-8')
 for path in re.findall(r'(?:res://)[a-zA-Z0-9_.\-/]+',txt):
  check((R/path[6:]).exists(),f'{name} scene has resource {path}')
for gd in (R/'scripts').glob('*.gd'):
 txt=gd.read_text(encoding='utf-8')
 for path in re.findall(r'res://[A-Za-z0-9_.\-/]+',txt):
  check((R/path[6:]).exists(),f'{gd.name} resolves {path}')
 # Delimiter audit ignoring comments and double-quoted strings, rudimentary but useful.
 stripped=[]
 for line in txt.splitlines():
  # Keep the # inside string literal intact.
  chars=[]; in_str=False; escape=False
  for c in line:
   if in_str:
    if escape: escape=False
    elif c=='\\': escape=True
    elif c=='"': in_str=False
   else:
    if c=='"':in_str=True
    elif c=='#':break
    else:chars.append(c)
  stripped.append(''.join(chars))
 code='\n'.join(stripped)
 for op,cl in [('(',')'),('[',']'),('{','}')]:
  check(code.count(op)==code.count(cl),f'{gd.name} {op}{cl} balance')

for stem,w,h in [('princess',208,316),('princess_costume_1',208,316),('princess_costume_2',208,316),('princess_costume_3',208,316),('tooth_puller',236,285)]:
 face_limit = 202 if stem == "tooth_puller" else 218
 src=np.asarray(Image.open(R/'art'/f'{stem}.png').convert('RGBA'))
 spr=np.asarray(Image.open(R/'art'/f'{stem}_walk.png').convert('RGBA'))
 check(spr.shape==(h,w*8,4),f'{stem} has eight walk frames')
 check(np.array_equal(src[:face_limit],spr[:face_limit,:w]),f'{stem} first frame retains face region exactly')
 check(np.array_equal(src[:face_limit],spr[:face_limit,w*3:w*4]),f'{stem} fourth frame retains face region exactly')
 check(np.any(spr[:,:,3]==0),f'{stem} walk frames transparent')
 check(np.any(spr[:,w*2:w*3]!=spr[:,:w]),f'{stem} moving body pixels differ')

base=np.asarray(Image.open(R/'art/princess.png').convert('RGBA'))
for i in range(1,4):
 c=np.asarray(Image.open(R/'art'/f'princess_costume_{i}.png').convert('RGBA'))
 check(np.array_equal(c[:,:,3],base[:,:,3]),f'costume {i} preserves original alpha')
 check(np.array_equal(c[80:177,48:175,:],base[80:177,48:175,:]),f'costume {i} preserves original face')

for filename in ['evil_laugh.wav','music_loop.wav','spotted.wav','mission.wav','boss_charge.wav']:
 with wave.open(str(R/'audio'/filename),'rb') as f:
  check(f.getnframes()>2000 and f.getframerate() in (22050,44100,48000),f'{filename} valid PCM WAV')

# Level stage game-world grid connectivity. Model matches AStarGrid2D cell centers and obstacle radius 23.
for i,stage in enumerate(sections):
 def coord_pair(key):
  m=re.search(r'"'+key+r'": Vector2\(([0-9]+),\s*([0-9]+)\)',stage)
  return (float(m[1]),float(m[2])) if m else None
 props_part=stage.split('"props": [',1)[1].split('], "hazards"',1)[0]
 rects=[tuple(map(float,m)) for m in re.findall(r'Rect2\((\d+),(\d+),(\d+),(\d+)\)',props_part)]
 bounds=[(28,88,35,610),(1217,88,35,610),(28,88,1224,37),(28,661,1224,38)]
 rects+=bounds
 def blocked(x,y):
  if not (65+23<=x<1215-23 and 125+23<=y<660-23):return True
  return any(rx-23<=x<rx+rw+23 and ry-23<=y<ry+rh+23 for rx,ry,rw,rh in rects)
 def gridcell(point):
  return (min(37,max(0,int((point[0]-68)/30))),min(17,max(0,int((point[1]-126)/30))))
 def center(cell):return (68+(cell[0]+.5)*30,126+(cell[1]+.5)*30)
 def nearest_walkable(cell):
  if not blocked(*center(cell)):return cell
  for rad in range(1,4):
   for dx in range(-rad,rad+1):
    for dy in range(-rad,rad+1):
     pt=(min(37,max(0,cell[0]+dx)),min(17,max(0,cell[1]+dy)))
     if not blocked(*center(pt)):return pt
  return cell
 start=nearest_walkable(gridcell(coord_pair('player')))
 visited={start};q=deque([start]);dirs=[(-1,0),(1,0),(0,-1),(0,1)]
 while q:
  x,y=q.popleft()
  for dx,dy in dirs:
   pt=(x+dx,y+dy)
   if 0<=pt[0]<38 and 0<=pt[1]<18 and pt not in visited and not blocked(*center(pt)):
    q.append(pt);visited.add(pt)
 for key in ['player','enemy','exit','shield']:
  pt=coord_pair(key)
  check(pt is not None and not blocked(pt[0],pt[1]),f'stage {i+1} {key} spawn walkable')
  check(nearest_walkable(gridcell(pt)) in visited,f'stage {i+1} {key} reachable')
 star_section=stage.split('"stars": [',1)[1].split(']',1)[0]
 stars=[tuple(map(float,m)) for m in re.findall(r'Vector2\((\d+),\s*(\d+)\)',star_section)]
 check(len(stars)==5,f'stage {i+1} has five stars')
 for j,pt in enumerate(stars):
  check(nearest_walkable(gridcell(pt)) in visited,f'stage {i+1} star {j+1} reachable')
 coin_section=stage.split('"coins": [',1)[1].split(']',1)[0]
 coins=[tuple(map(float,m)) for m in re.findall(r'Vector2\((\d+),\s*(\d+)\)',coin_section)]
 check(len(coins)==8,f'stage {i+1} has eight coins')
 for j,pt in enumerate(coins):
  check(nearest_walkable(gridcell(pt)) in visited,f'stage {i+1} coin {j+1} reachable')
 hide_section=stage.split('"hides": [',1)[1].split(']',1)[0]
 hiding=[tuple(map(float,m)) for m in re.findall(r'Vector2\((\d+),\s*(\d+)\)',hide_section)]
 check(len(hiding)==5,f'stage {i+1} has five hiding spots')
 for j,pt in enumerate(hiding):
  check(nearest_walkable(gridcell(pt)) in visited,f'stage {i+1} hiding spot {j+1} reachable')
 check('"mission_type"' in stage,f'stage {i+1} has mission')
 if i==4:
  check(coord_pair('crown') is not None,'final stage has crown')
  check(nearest_walkable(gridcell(coord_pair('crown'))) in visited,'final crown reachable')

print('\nSTATIC RELEASE CHECKS:', checks,'checks; failures:',len(failures))
if failures:
 raise SystemExit(1)
