#!/usr/bin/env python3
"""Generate artwork for v2.8.2 native Godot controls (Pillow required).

No button labels are baked into the PNGs: their state and text stay live in Godot.
Source chapter images are preserved, without cropping or distortion.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageOps
import math

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/'art'/'ui_v282'
SRC = ROOT/'art'/'ui_v28'
OUT.mkdir(parents=True, exist_ok=True)


def rgb(s):
    s=s.lstrip('#'); return tuple(int(s[n:n+2],16) for n in (0,2,4))

def mix(a,b,t):
    return tuple(round(a[i]*(1-t)+b[i]*t) for i in range(3))

def skin(filename, top, bottom, edge, radius=28, dims=(256,96), edge_width=4, hover_gloss=True):
    W,H=dims
    base=Image.new('RGBA', (W,H),(0,0,0,0))
    # Small transparent border for a soft attached shadow.
    sh=Image.new('RGBA',(W,H),(0,0,0,0))
    sd=ImageDraw.Draw(sh)
    sd.rounded_rectangle((5,7,W-6,H-4),radius=radius,fill=(52,25,83,93))
    sh=sh.filter(ImageFilter.GaussianBlur(4))
    base.alpha_composite(sh)
    bounds=(4,4,W-5,H-8)
    mask=Image.new('L',(W,H),0)
    md=ImageDraw.Draw(mask)
    md.rounded_rectangle(bounds,radius=radius,fill=255)
    gradient=Image.new('RGBA',(W,H),(0,0,0,0))
    pix=gradient.load()
    tcol=rgb(top); bcol=rgb(bottom)
    for y in range(H):
        t=max(0,min(1,(y-5)/(H-14)))
        shade=mix(tcol,bcol, t**0.82)
        if hover_gloss:
            # upper enamel gleam and a soft violet ambient reflection.
            glow=max(0,1-abs(t-0.19)/0.17)*0.13
            shade=mix(shade,(255,255,255),glow)
        for x in range(W): pix[x,y]=(*shade,255)
    gradient.putalpha(mask)
    base.alpha_composite(gradient)
    d=ImageDraw.Draw(base, 'RGBA')
    d.rounded_rectangle(bounds,radius=radius, outline=(*rgb(edge),248),width=edge_width)
    d.arc((9,8,W-10,H-16),190,350,fill=(255,255,255,92),width=2)
    # top enamel line; deliberately outside the nine-patch center.
    d.rounded_rectangle((11,10,W-12,25),radius=9,fill=(255,255,255,16))
    base.save(OUT/filename,optimize=True)

palettes={
 'purple': {'normal':('#b888da','#71439f','#f4c8f3'), 'hover':('#d3a5ed','#8958ba','#fff1c7'), 'pressed':('#8052a5','#562b7e','#d7b5eb')},
 'green': {'normal':('#82e4bc','#2d9b86','#fff0b0'), 'hover':('#a4f3d0','#38af95','#ffffcb'), 'pressed':('#42a78e','#227965','#fff0b0')},
 'gold': {'normal':('#fff6b2','#f1b84c','#fff3ca'), 'hover':('#fff9cd','#ffd15d','#ffffff'), 'pressed':('#e7b947','#ca8f22','#ffeebd')},
 'gray': {'normal':('#e6dfed','#b1a1bb','#e5dbe9'), 'hover':('#e6dfed','#b1a1bb','#e5dbe9'), 'pressed':('#e6dfed','#b1a1bb','#e5dbe9')},
}
for key,palette in palettes.items():
 for state,colors in palette.items():
  skin(f'btn_{key}_{state}.png', *colors)

skin('banner_royal.png','#8658b3','#4e2585','#ffe3a6',radius=38,dims=(304,114),edge_width=5)

for name,top,bottom,edge in [
 ('card_normal','#fffdfb','#fff0f9','#d9b2dd'),
 ('card_selected','#fffbe8','#f8e4bc','#e7b344'),
 ('card_locked','#f4eef7','#d9cfdd','#c7b9cc'),
 ('card_hover','#fffbf3','#fff0d3','#ffc76c')]:
 skin(f'{name}.png',top,bottom,edge,radius=31,dims=(256,288),edge_width=6,hover_gloss=True)

# Full-scene composition: all nontransparent pixels of the source are included.
# The soft background fills the more portrait-like art frame without cropping.
pastels=['#f7d6ed','#d5edf3','#e9d6d7','#ddd9fa','#ddd1f6']
for idx in range(1,6):
    original=Image.open(SRC/f'chapter_{idx}.png').convert('RGBA')
    size=(468,396)
    # Preserve the source's complete 320x216 content. Composite alpha corners
    # over a matching pastel so the corners never look transparent/checkered.
    opaque=Image.new('RGBA',original.size,(*rgb(pastels[idx-1]),255))
    opaque.alpha_composite(original)
    fill=ImageOps.fit(opaque,size,method=Image.Resampling.LANCZOS,centering=(0.5,0.5)).filter(ImageFilter.GaussianBlur(26))
    overlay=Image.new('RGBA',size,(250,240,254,77))
    fill.alpha_composite(overlay)
    fit=ImageOps.contain(opaque,(452,382),method=Image.Resampling.LANCZOS)
    box=((size[0]-fit.width)//2,(size[1]-fit.height)//2)
    soft=Image.new('RGBA',size,(0,0,0,0))
    md=ImageDraw.Draw(soft)
    md.rounded_rectangle((box[0]-3,box[1]-3,box[0]+fit.width+2,box[1]+fit.height+2),radius=22,fill=(255,249,235,255),outline=(244,201,122,245),width=4)
    fill.alpha_composite(soft)
    fill.alpha_composite(fit,box)
    fill.save(OUT/f'chapter_full_{idx}.png',optimize=True)

print('Generated', len(list(OUT.glob('*.png'))), 'native-menu art resources in',OUT)
