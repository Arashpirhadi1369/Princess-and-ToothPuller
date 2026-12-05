"""Generate the prebundled touch controller art (no runtime dependency)."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
root = Path(__file__).resolve().parent.parent/'art'/'touch'
root.mkdir(parents=True, exist_ok=True)
font_path='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
font = ImageFont.truetype(font_path, 43)
names={'up':'↑','down':'↓','left':'←','right':'→','dash':'»','hide':'E','trap':'F','cloak':'Q'}
for key,label in names.items():
 for pressed in (False,True):
  im=Image.new('RGBA',(96,96),(0,0,0,0))
  d=ImageDraw.Draw(im)
  bg=(82,168,144,205) if pressed else (60,35,98,154)
  rim=(255,241,171,235) if pressed else (242,203,248,175)
  d.ellipse((5,5,90,90),fill=bg,outline=rim,width=5)
  if key in ('up','down','left','right'):
   triangles={
    'up':[(48,25),(27,65),(69,65)],
    'down':[(27,31),(69,31),(48,71)],
    'left':[(25,48),(66,27),(66,69)],
    'right':[(30,27),(71,48),(30,69)]
   }
   d.polygon(triangles[key],fill=(255,244,220,255))
  else:
   bb=d.textbbox((0,0),label,font=font)
   x=(96-(bb[2]-bb[0]))/2-bb[0];y=(96-(bb[3]-bb[1]))/2-bb[1]
   d.text((x,y),label,font=font,fill=(255,245,220,255))
  im.save(root/f'{key}{"_pressed" if pressed else ""}.png',optimize=True)
