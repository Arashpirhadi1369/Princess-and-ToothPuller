"""Regenerate poster-inspired menu artwork from in-project local source art (Pillow)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import math

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/'art'/'ui_v25'
OUT.mkdir(parents=True, exist_ok=True)

def rgba(h, a=255):
    h=h.lstrip('#');return tuple(int(h[j:j+2],16) for j in (0,2,4))+(a,)

def blend(a,b,t):return tuple(round(a[k]*(1-t)+b[k]*t) for k in range(3))+(255,)
def grad(w,h, top,bottom):
    image=Image.new('RGBA',(w,h))
    d=ImageDraw.Draw(image)
    a=rgba(top);b=rgba(bottom)
    for y in range(h):d.line((0,y,w,y),fill=blend(a,b,y/h))
    return image

def shadowed_panel(img,rect,radius,fill,edge,width=3,shadow=8):
    x0,y0,x1,y1=rect
    mask=Image.new('L',img.size)
    m=ImageDraw.Draw(mask);m.rounded_rectangle((x0+2,y0+shadow,x1+2,y1+shadow),radius=radius,fill=150)
    shade=Image.new('RGBA',img.size,(52,25,75,0));shade.putalpha(mask.filter(ImageFilter.GaussianBlur(13)))
    img.alpha_composite(shade)
    d=ImageDraw.Draw(img)
    d.rounded_rectangle(rect,radius=radius,fill=rgba(fill),outline=rgba(edge),width=width)

def star(d,c,r,col):
    pts=[]
    for j in range(10):
        angle=-math.pi/2+j*math.pi/5
        rr=r if j%2==0 else r*.47
        pts.append((c[0]+math.cos(angle)*rr,c[1]+math.sin(angle)*rr))
    d.polygon(pts,fill=rgba(col),outline=rgba('#fff6c2'))

def cloud(d,x,y,s,alpha=215):
    for ox,oy,rx,ry in [(-47,13,42,20),(-20,-4,40,28),(18,0,42,28),(52,15,33,19)]:
        d.ellipse((x+(ox-rx)*s,y+(oy-ry)*s,x+(ox+rx)*s,y+(oy+ry)*s),fill=(255,249,253,alpha))

# Background: watercolor castle garden; deliberately avoids using poster text as a raster UI.
bg=grad(1280,720,'#8fe0ff','#ffe9cb')
d=ImageDraw.Draw(bg)
for x,y,s in [(150,90,1.3),(460,150,.75),(880,90,1.2),(1195,180,.7)]: cloud(d,x,y,s)
# distant green tree line
for x in range(-20,1330,55):
    y=404+18*math.sin(x/87)
    d.ellipse((x-75,y-68,x+75,y+85),fill=rgba('#b6e88b',220))
for x in range(-20,1330,70):
    y=467+19*math.cos(x/90)
    d.ellipse((x-95,y-58,x+95,y+91),fill=rgba('#89cf95',240))
d.rectangle((0,528,1280,720),fill=rgba('#7cc5a6'))
# decorative pathways
for y in range(530,730,42):
    d.rounded_rectangle((0,y,1280,y+13),radius=7,fill=rgba('#b2d9aa',100))
# castle towers on right behind panel
def tower(x,base,w,h):
    d.rounded_rectangle((x,base-h,x+w,base),radius=11,fill=rgba('#e7a8dc'),outline=rgba('#a266bb'),width=6)
    d.polygon([(x-20,base-h+3),(x+w/2,base-h-75),(x+w+20,base-h+3)],fill=rgba('#a978c5'),outline=rgba('#8057a4'))
    for yy in [base-h+38,base-h+86]:
        d.rounded_rectangle((x+w/2-12,yy,x+w/2+12,yy+31),radius=10,fill=rgba('#96dce7'),outline=rgba('#885eac'),width=3)
    d.line((x+w/2,base-h-75,x+w/2,base-h-112),fill=rgba('#8855a4'),width=4)
    d.polygon([(x+w/2,base-h-112),(x+w/2+35,base-h-104),(x+w/2,base-h-94)],fill=rgba('#f688ad'))
for tup in [(99,504,120,216),(1033,526,110,250),(1165,545,74,175)]: tower(*tup)
# candy flowers/star confetti
for i,(x,y) in enumerate([(35,610),(125,633),(1160,642),(1225,570),(870,592),(268,620)]):
    d.ellipse((x-11,y-11,x+11,y+11), fill=rgba('#f69fc5'))
    d.ellipse((x-5,y-5,x+5,y+5), fill=rgba('#ffe29b'))
for x,y,r in [(267,84,14),(1084,120,16),(1005,350,11),(58,286,12),(793,95,13)]: star(d,(x,y),r,'#ffe19b')
bg=bg.filter(ImageFilter.GaussianBlur(1.1))
# When available, a softly blurred crop from the user-provided concept poster
# replaces the procedural fallback, keeping text outside the cropped area.
poster_crop = OUT/'reference_scene.jpg'
if poster_crop.is_file():
    poster_img = Image.open(poster_crop).convert('RGB').resize((1280,720),Image.Resampling.LANCZOS)
    poster_img = poster_img.filter(ImageFilter.GaussianBlur(4.5))
    poster_img = Image.blend(poster_img,Image.new('RGB',poster_img.size,(245,219,250)),.16)
    poster_img.save(OUT/'menu_backdrop.jpg',quality=91,optimize=True)
else:
    bg.convert('RGB').save(OUT/'menu_backdrop.jpg',quality=94,optimize=True)

# Border frame overlay, translucent card center with header ornament.
frame=Image.new('RGBA',(1020,640),(0,0,0,0))
shadowed_panel(frame,(4,6,1015,633),35,'#fff6fc','#dba5e5',4,shadow=0)
d=ImageDraw.Draw(frame)
d.rounded_rectangle((14,15,1005,624),radius=29,outline=rgba('#ffffff',210),width=5)
d.rounded_rectangle((240,16,780,84),radius=27,fill=rgba('#9d62c1'),outline=rgba('#ffe6b9'),width=5)
# small crown icon instead of logo words
star(d,(262,45),17,'#ffe37d');star(d,(759,45),17,'#ffe37d')
for c in [(44,39),(974,43),(64,585),(951,586)]:star(d,c,13,'#ffdea0')
# subtle horizontal separators
d.line((221,301,929,301),fill=rgba('#dfb9e9'),width=3)
d.line((110,551,920,551),fill=rgba('#f1dce9'),width=2)
frame.save(OUT/'menu_frame.png',optimize=True)

# stage thumbnails: use real in-game backgrounds so cards match gameplay
stages=['princess_bedroom','candy_garden','mystic_library','mirror_hall','tooth_castle']
colors=['#edafd9','#a5d99a','#b6b7e4','#a4dcec','#e0a3b6']
for i,stage in enumerate(stages):
    src=Image.open(ROOT/'art'/'world_v24'/'rooms'/f'{stage}.png').convert('RGB')
    src=src.crop((70,120,1215,659)).resize((288,139),Image.Resampling.LANCZOS)
    card=Image.new('RGBA',(288,139),(0,0,0,0)); card.paste(src)
    # dark lower gradient band for text readability, drawn below label in Godot
    layer=Image.new('RGBA',(288,139),(0,0,0,0));ld=ImageDraw.Draw(layer)
    for y in range(86,139):
        a=int(55+(y-86)/53*120)
        ld.line((0,y,288,y),fill=(48,26,68,a))
    card=Image.alpha_composite(card,layer)
    mask=Image.new('L',(288,139)); ImageDraw.Draw(mask).rounded_rectangle((2,2,285,136),radius=18,fill=255)
    card.putalpha(mask)
    o=ImageDraw.Draw(card);o.rounded_rectangle((2,2,285,136),radius=18,outline=rgba(colors[i]),width=6)
    card.save(OUT/f'stage_{i+1}.png',optimize=True)

# Shop previews: present original costume PNG, not regenerated faces.
for i in range(4):
    tile=Image.new('RGBA',(213,156),(0,0,0,0));
    shadowed_panel(tile,(4,4,209,150),22,['#fff1f4','#e9fff5','#fff9df','#ecebff'][i],['#e8a8ce','#91d7b7','#e6c379','#b2a7e5'][i],4,shadow=0)
    char=Image.open(ROOT/'art'/(f'princess_costume_{i}.png' if i else 'princess.png')).convert('RGBA')
    char.thumbnail((112,138),Image.Resampling.LANCZOS)
    tile.alpha_composite(char,((213-char.width)//2,13))
    # very subtle sparkle
    dd=ImageDraw.Draw(tile); star(dd,(37,38),10,'#ffe198');star(dd,(174,97),8,'#ffe198')
    tile.save(OUT/f'costume_{i}.png',optimize=True)

for i in range(4):
    tile=Image.new('RGBA',(213,156),(0,0,0,0))
    palette=[('#fff3ed','#f2c68f','#d9a66e'),('#edfff8','#6ed5b5','#b2eced'),('#fff5e7','#f0c063','#f7b9e5'),('#eff8ff','#78cdeb','#acd4ff')][i]
    shadowed_panel(tile,(4,4,209,150),22,palette[0],palette[1],4,shadow=0)
    dd=ImageDraw.Draw(tile)
    for j in range(7):
        x=37+j*23; y=113-round(math.sin(j*.8)*25)
        radius=9+(j%3)*2
        dd.ellipse((x-radius,y-radius,x+radius,y+radius),fill=rgba(palette[1],190),outline=rgba(palette[2]),width=2)
        if i==2: star(dd,(x,y),8,palette[1])
        elif i==3:
            dd.arc((x-8,y-8,x+8,y+8),0,270,fill=rgba('#ffffff'),width=2)
        elif i==1:
            dd.ellipse((x-3,y-3,x+3,y+3),fill=rgba('#ffffff'))
    star(dd,(167,37),17,'#ffe8a7')
    tile.save(OUT/f'trail_{i}.png',optimize=True)

print('Generated:',len(list(OUT.iterdir())),'assets in',OUT)
