#!/usr/bin/env python3
"""Generate reproducible, poster-inspired vector game art and export native PNG textures.
No network or third-party art needed. Uses CairoSVG to rasterize local SVG designs.
Run from the project root: python tools/generate_art_v24.py
"""
from pathlib import Path
import math, random
import cairosvg

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'art' / 'world_v24'
(OUT/'rooms').mkdir(parents=True,exist_ok=True)
(OUT/'props').mkdir(parents=True,exist_ok=True)

DEFS='''<defs>
<linearGradient id="gold" x1="0" x2="0.75" y1="0" y2="1"><stop stop-color="#fff2ad"/><stop offset=".45" stop-color="#ffcf58"/><stop offset="1" stop-color="#e69a25"/></linearGradient>
<linearGradient id="pink" x1="0" x2=".8" y1="0" y2="1"><stop stop-color="#fff3f9"/><stop offset=".5" stop-color="#ffa9d1"/><stop offset="1" stop-color="#d66ba9"/></linearGradient>
<linearGradient id="purple" x1="0" x2=".6" y1="0" y2="1"><stop stop-color="#f1c9ff"/><stop offset=".5" stop-color="#bc84d9"/><stop offset="1" stop-color="#8255b1"/></linearGradient>
<linearGradient id="wood" x1="0" x2=".9" y1="0" y2="1"><stop stop-color="#f9cf9c"/><stop offset=".45" stop-color="#d9996a"/><stop offset="1" stop-color="#b16b55"/></linearGradient>
<linearGradient id="sea" x1="0" x2="1" y1="0" y2="1"><stop stop-color="#f4ffff"/><stop offset=".52" stop-color="#b2edfb"/><stop offset="1" stop-color="#72b7e3"/></linearGradient>
<linearGradient id="leaf" x1="0" x2="1" y1="0" y2="1"><stop stop-color="#a2f2a6"/><stop offset=".5" stop-color="#5dcc93"/><stop offset="1" stop-color="#319777"/></linearGradient>
<linearGradient id="cherry" x1="0" x2="1" y1="0" y2="1"><stop stop-color="#ffbfdc"/><stop offset=".5" stop-color="#f77aaa"/><stop offset="1" stop-color="#c44d8d"/></linearGradient>
<filter id="drop" x="-.3" y="-.4" width="1.8" height="2"><feGaussianBlur stdDeviation="9"/></filter>
<filter id="soft" x="-.3" y="-.3" width="1.8" height="1.8"><feGaussianBlur stdDeviation="4"/></filter>
</defs>'''


def wrap(w,h,s):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{DEFS}{s}</svg>'

def rect(x,y,w,h,rad,fill,stroke='#78538e',sw=8,extra=''):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rad}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" {extra}/>'

def ellipse(cx,cy,rx,ry,fill,stroke='none',sw=0,extra=''):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" {extra}/>'

def path(d,fill,stroke='none',sw=0,extra=''):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'

def line(x1,y1,x2,y2,color,sw=6):
    return f'<path d="M{x1},{y1} L{x2},{y2}" fill="none" stroke="{color}" stroke-linecap="round" stroke-width="{sw}"/>'

def star(cx,cy,r=14,fill='url(#gold)',border='#e09e40',sw=4):
    p=[]
    for i in range(10):
        a=-math.pi/2+i*math.pi/5
        rr=r if i%2==0 else r*.46
        p.append(f'{cx+math.cos(a)*rr:.2f},{cy+math.sin(a)*rr:.2f}')
    return f'<polygon points="{" ".join(p)}" fill="{fill}" stroke="{border}" stroke-width="{sw}" stroke-linejoin="round"/>'

def crown(cx,cy,s=1):
    return f'<g transform="translate({cx},{cy}) scale({s})">' + path('M-58,25 L-65,-34 L-32,-13 L0,-52 L30,-14 L65,-34 L58,25 Z','url(#gold)','#b46b6b',6)+rect(-57,23,114,18,5,'#f5a8d6','#b66b98',4)+ellipse(0,-27,9,10,'#ed6b96','#c34180',3)+ellipse(-33,-5,5,6,'#fff4ad')+ellipse(35,-5,5,6,'#fff4ad')+'</g>'

def sparkle(cx,cy,k=1):
    return path(f'M {cx} {cy-11*k} Q {cx+2*k} {cy-2*k} {cx+11*k} {cy} Q {cx+2*k} {cy+2*k} {cx} {cy+11*k} Q {cx-2*k} {cy+2*k} {cx-11*k} {cy} Q {cx-2*k} {cy-2*k} {cx} {cy-11*k}', '#fff8d9')

def shadow(cx,cy,rx,ry):
    return ellipse(cx,cy,rx,ry,'#51265a',extra='opacity=".16" filter="url(#drop)"')

def book(x,y,w=32,h=57,c='#e77baa'):
    return rect(x,y,w,h,5,c,'#fff4c7',3)+line(x+6,y+7,x+6,y+h-8,'#ffeac2',3)+rect(x+8,y+h*.72,w-16,8,2,'#ffd779','#ffffff',1)

def candy(cx,cy,s=1,color='url(#cherry)'):
    return f'<g transform="translate({cx},{cy}) scale({s}) rotate(-12)">' + path('M-52,0 L-82,-23 L-85,23 Z','#ffbae1','#d36ea9',5)+path('M52,0 L82,-23 L85,23 Z','#ffbae1','#d36ea9',5)+rect(-54,-34,108,68,30,color,'#a3539d',7)+path('M-24,-32 Q-8,-8 -24,22 M16,-32 Q35,-8 16,22','none','#fff2fa',8)+'</g>'

def prop_bed():
    s=shadow(259,285,219,41)
    s+=rect(42,32,436,276,38,'#a973b8','#664d94',13)
    s+=rect(64,57,392,240,26,'url(#pink)','#fff2fd',7)
    s+=rect(91,73,337,72,23,'#fff5fa','#eeb1d8',6)
    s+=ellipse(182,112,63,30,'#fff9fb','#f0d3e8',4)+ellipse(331,112,63,30,'#fff9fb','#f0d3e8',4)
    s+=rect(91,149,338,126,30,'#f7a9d4','#d06bb3',5)
    s+=path('M110,220 Q200,178 259,217 T416,220','none','#ffe8f4',9)
    s+=ellipse(260,206,29,25,'#f7d1e8','#ea7db3',5)
    s+=path('M260,220 C219,196 227,173 249,175 C258,177 260,186 260,186 C275,167 299,179 290,202 Z','#ea6d9a')
    for x in (72,446): s+=ellipse(x,63,12,14,'url(#gold)','#bd7c55',3)
    return s

def prop_shelf():
    s=shadow(256,284,221,27)
    s+=rect(31,48,458,228,22,'#79528b','#55386a',15)
    s+=rect(45,57,430,205,15,'url(#wood)','#e9b381',7)
    s+=rect(60,73,400,77,10,'#865070','#633d66',7)
    s+=rect(60,163,400,77,10,'#865070','#633d66',7)
    palette=['#e071a9','#6dcbb7','#ad8dde','#efc86e','#e8909d','#8dbce3','#d9a3f1']
    for row in range(2):
        for i in range(10):
            x=70+i*38
            s+=book(x,81+row*90,30,57,palette[(i+row*3)%len(palette)])
    s+=line(57,157,464,157,'#f8d098',12)
    s+=rect(45,49,430,26,11,'#f2ba82','#bd785b',5)
    s+=ellipse(260,60,19,9,'url(#gold)','#bd8540',3)
    return s

def prop_dresser():
    s=shadow(257,289,207,36)+rect(64,15,391,280,29,'#885a9c','#61417c',15)+rect(76,25,367,255,22,'url(#wood)','#f8c98b',9)
    for i in range(3):
        y=47+i*76
        s+=rect(95,y,331,58,13,'url(#purple)','#8d68ad',5)
        s+=rect(108,y+8,306,10,5,'#ffddf4','none',0,extra='opacity=".68"')
        s+=ellipse(260,y+35,15,11,'url(#gold)','#c07e47',4)
    s+=rect(81,15,360,22,9,'url(#gold)','#b78064',5)
    return s

def prop_table():
    s=shadow(260,267,222,39)
    s+=ellipse(260,175,214,116,'#845a78','#61466d',14)
    s+=ellipse(260,160,202,109,'url(#wood)','#f9d9a1',9)
    s+=ellipse(260,160,162,85,'#e7af83','#f9d09e',4)
    # tea service & donuts
    s+=ellipse(212,151,56,47,'#fff1f1','#c9a1c6',5)
    s+=ellipse(212,151,37,31,'#ffe0ca','#e3bca0',3)
    s+=ellipse(212,151,19,15,'#ca7c6f','#fff7e8',4)
    s+=ellipse(300,167,38,35,'#fffdfc','#d6b5d9',5)
    s+=ellipse(301,163,26,23,'#8b5c81','#f8dfb1',3)
    s+=ellipse(304,159,9,6,'#fff5db')
    s+=path('M334,157 C365,144 361,191 337,183','none','#fff0ef',10)
    s+=ellipse(364,109,31,24,'url(#pink)','#c47eaa',4)
    return s

def prop_plant():
    s=shadow(258,294,159,28)
    s+=path('M183,206 L335,206 L310,299 Q258,327 202,299 Z','url(#wood)','#9e6d6b',12)
    s+=ellipse(258,211,82,29,'#8c5b86','#e3a9aa',8)
    for i in range(13):
        a=i*math.tau/13
        cx=257+math.cos(a)*83
        cy=174+math.sin(a)*69
        ang=math.degrees(a)+30
        s+=f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="50" ry="31" fill="url(#leaf)" stroke="#397c6e" stroke-width="7" transform="rotate({ang:.2f} {cx:.1f} {cy:.1f})"/>'
        s+=line(cx-10,cy-7,cx+10,cy+7,'#d2ffd1',3)
    s+=ellipse(259,163,63,50,'url(#leaf)','#4cae7e',5)
    s+=sparkle(213,108,.75)+sparkle(331,126,.48)
    return s

def prop_sofa():
    s=shadow(260,283,229,30)
    s+=rect(27,89,467,190,38,'#8160a7','#66478f',14)
    s+=rect(46,104,426,153,30,'url(#purple)','#f5d5ff',9)
    s+=rect(76,118,173,110,24,'#f8bfdf','#c98fd2',7)
    s+=rect(272,118,173,110,24,'#f8bfdf','#c98fd2',7)
    s+=rect(47,66,428,59,23,'#eab5ec','#9b70b8',9)
    for x in (49,446): s+=rect(x,105,29,125,12,'#c98dcc','#774fa6',6)
    s+=ellipse(261,179,8,7,'url(#gold)','#c38a54',2)
    return s

def prop_chest():
    s=shadow(256,278,208,34)
    s+=rect(55,61,412,226,33,'#8c4a82','#63366e',14)
    s+=rect(69,68,382,203,22,'url(#gold)','#ffe3a0',9)
    s+=rect(95,81,330,163,16,'#f5aa58','#bb704e',7)
    s+=rect(104,95,312,135,12,'#ffd268','#eeac45',5)
    s+=rect(150,72,47,190,8,'#b75c97','#863e7b',6)
    s+=rect(324,72,47,190,8,'#b75c97','#863e7b',6)
    s+=rect(220,136,81,91,12,'url(#gold)','#bd7e5a',6)
    s+=rect(242,155,36,25,10,'#f2a3be','#ba6c96',4)
    s+=path('M250,193 L270,193 L263,211 L256,211 Z','#7b5078')
    s+=star(108,109,14,sw=3)+star(410,111,14,sw=3)
    return s

def prop_candy():
    s=shadow(257,280,224,27)
    s+=rect(42,63,435,208,33,'#a27bbb','#715196',12)
    s+=rect(56,75,407,182,26,'#ffe2ef','#fef3fc',7)
    s+=candy(165,167,0.98)
    s+=candy(349,162,.85,'url(#gold)')
    s+=ellipse(258,185,47,37,'#e9b7c8','#bf7392',5)
    s+=ellipse(258,168,39,33,'#fff3e1','#e6b1d5',5)
    s+=path('M229,168 Q233,114 250,119 Q262,81 277,124 Q289,122 287,170 Z','url(#pink)','#d478a8',5)
    s+=ellipse(258,121,7,7,'#e75170','#b73863',3)
    for x,y in [(101,112),(410,220)]: s+=star(x,y,12,sw=3)
    return s

def prop_mirror():
    s=shadow(261,290,223,25)
    s+=rect(33,30,452,268,27,'#80529e','#533b84',15)
    s+=rect(49,42,423,241,21,'url(#purple)','#f9dafb',9)
    s+=rect(66,60,388,207,18,'url(#sea)','#d8f6ff',7)
    s+=path('M100,237 L251,68 L311,68 L144,256 Z','#ffffff',extra='opacity=".29"')
    s+=path('M302,258 L407,111 L431,111 L353,258 Z','#ffffff',extra='opacity=".31"')
    s+=sparkle(360,114,1.15)+sparkle(196,180,.65)
    s+=ellipse(260,31,15,11,'url(#gold)','#b78a49',3)
    return s

def prop_tooth():
    s=shadow(261,287,214,28)
    s+=rect(28,40,465,248,35,'#8e617c','#613b66',14)
    s+=rect(46,54,429,217,23,'#edbfd5','#f6dce7',8)
    s+=path('M185,110 C153,77 136,118 150,164 Q168,216 173,227 Q190,252 214,217 L238,187 Q260,178 280,196 L309,228 Q339,248 346,217 L366,155 Q388,89 346,84 Q312,70 279,97 Q245,109 224,95 Q199,87 185,110 Z','#fffdfa','#b2a1c4',8)
    s+=ellipse(224,145,8,11,'#4f3a61')+ellipse(309,145,8,11,'#4f3a61')
    s+=path('M238,179 Q266,201 296,177','none','#f4a5bd',8)
    s+=ellipse(200,169,18,10,'#ffd6e5',extra='opacity=".85"')+ellipse(326,169,18,10,'#ffd6e5',extra='opacity=".85"')
    s+=sparkle(89,100,1.0)+sparkle(435,220,.7)
    return s

def prop_door(opened):
    s=shadow(259,289,220,25)
    frame='url(#gold)' if opened else '#9362a9'
    pane='#74ecd5' if opened else '#665077'
    s+=rect(75,18,370,290,31,frame,'#604579',15)
    s+=rect(98,38,327,247,22,pane,'#f5e5ee' if opened else '#b19bc6',9)
    s+=rect(120,57,272,209,16,'#a6fff2' if opened else '#64537a','#e4f7e7' if opened else '#7f6699',3)
    s+=path('M257,45 L257,280','none','#ffe4ac' if opened else '#a994bc',8)
    s+=ellipse(287,182,13,15,'url(#gold)','#ba8a5d',4)
    if opened:
        s+=sparkle(257,128,1.6)+sparkle(358,92,.6)
    return s

PROPS={
 'bed':prop_bed,'shelf':prop_shelf,'dresser':prop_dresser,
 'table':prop_table,'plant':prop_plant,'sofa':prop_sofa,
 'chest':prop_chest,'candy':prop_candy,'mirror':prop_mirror,
 'tooth':prop_tooth,'exit_closed':lambda:prop_door(False),'exit_open':lambda:prop_door(True)
}

# Furniture is intentionally generous on transparency but contains no colored background.
for name, generator in PROPS.items():
    svg=wrap(520,330,generator())
    cairosvg.svg2png(bytestring=svg.encode('utf8'), write_to=str(OUT/'props'/f'{name}.png'),output_width=520,output_height=330)

STAGES=[
 {'frame':'#a16ac9','wall':'#f4c2e8','wall_dark':'#9f6cb5','a':'#fff3e3','b':'#ffebd8','accent':'#f69cce','accent2':'#ffd169','name':'princess_bedroom'},
 {'frame':'#72ac8f','wall':'#bcf1bc','wall_dark':'#599f88','a':'#fff3de','b':'#feead2','accent':'#f3a6c1','accent2':'#a8eab1','name':'candy_garden'},
 {'frame':'#9272b7','wall':'#d6b5e6','wall_dark':'#78549b','a':'#fff3e6','b':'#f7e5d9','accent':'#b7b0e5','accent2':'#ffdc88','name':'mystic_library'},
 {'frame':'#719db9','wall':'#b9e3ee','wall_dark':'#6686b7','a':'#effaff','b':'#e0eefc','accent':'#b0d3f0','accent2':'#e5d2f6','name':'mirror_hall'},
 {'frame':'#ae668b','wall':'#efb2cc','wall_dark':'#754477','a':'#fff0e1','b':'#f5dfd6','accent':'#e8a1b4','accent2':'#ffd47d','name':'tooth_castle'}
]

def rectstroke(x,y,w,h,fill,r=0,stroke=None,sw=4):
    return rect(x,y,w,h,r,fill,stroke or fill,sw)

def room_background(theme):
    rng=random.Random(190+STAGES.index(theme))
    s='<rect width="1280" height="720" fill="#6c467e"/>'
    # border with pink masonry, top wall and bottom rail
    s+=rectstroke(20,79,1240,619,theme['frame'],18,theme['wall_dark'],10)
    s+=rectstroke(34,92,1212,588,theme['wall'],14,'#ffe8f7',5)
    s+=rectstroke(62,122,1155,539,theme['a'],3,theme['a'],0)
    # v2.7.3: a continuous, gentle fantasy floor -- NO checkerboard tiles.
    # Keep the exact playfield geometry, physics, landmarks and furniture unchanged.
    s+=f'<defs><linearGradient id="floor_v273" x1="0" y1="0" x2="1" y2="1">' \
        f'<stop offset="0" stop-color="{theme["a"]}"/>' \
        f'<stop offset=".52" stop-color="{theme["b"]}"/>' \
        f'<stop offset="1" stop-color="{theme["a"]}"/>' \
        f'</linearGradient></defs>'
    s+=rectstroke(62,122,1155,539,'url(#floor_v273)',3,'url(#floor_v273)',0)
    # Smooth radial lighting and ornamental curves, intentionally without a grid.
    s+=ellipse(570,350,560,245,theme['accent'],extra='opacity=".055"')
    s+=ellipse(965,536,260,115,theme['accent2'],extra='opacity=".075"')
    s+=ellipse(270,243,195,104,'#ffffff',extra='opacity=".15"')
    for shift in [0, 240, 480]:
        s+=path(f'M {80+shift} 585 Q {190+shift} 551 {300+shift} 602', 'none',theme['accent'],2.4,extra='opacity=".12"')
    # Tiny glints only at sparse, deterministic positions; no alternating squares.
    for i in range(30):
        x=rng.randrange(105,1188); y=rng.randrange(151,644)
        s+=ellipse(x,y,2.2,1.4,'#ffffff',extra='opacity=".32"')
    # subtle floor flecks
    for i in range(48):
        x=rng.randrange(85,1192); y=rng.randrange(142,650)
        s+=ellipse(x,y,1.4,1.4,theme['wall_dark'],extra='opacity=".19"')
    # decorative top border and columns
    s+=rectstroke(31,92,1218,30,theme['wall_dark'],9,theme['frame'],5)
    s+=rectstroke(35,93,1205,12,'#fdd4ee',5,'#ffeafd',2)
    s+=line(38,663,1240,663,'#fff3da',7)
    s+=rectstroke(34,678,1212,11,theme['frame'],6,'#784f90',3)
    # columns with jewel studs at edges
    for x in [44,1228]:
        for y in [150,272,393,514,634]:
            s+=ellipse(x,y,5,8,'url(#gold)','#a56ba9',2)
    # poster-style large scenic window top (keeps door area distinct)
    s+=rectstroke(706,118,140,65,'#a16ac9',15,'#6e477f',7)
    s+=rectstroke(717,125,120,48,'url(#sea)',9,'#f1faff',4)
    s+=line(775,128,775,168,'#fffdfb',5)+line(717,150,838,150,'#f5ffff',4)
    s+=path('M710,124 Q733,155 711,183 L740,175 Q748,153 740,121 Z','url(#cherry)','#c47fac',4)
    s+=path('M841,124 Q822,153 845,182 L812,176 Q805,152 812,122 Z','url(#cherry)','#c47fac',4)
    s+=ellipse(736,171,8,10,'url(#gold)')+ellipse(816,172,8,10,'url(#gold)')
    # small wall plaques with fleur-de-lys
    for x in [161,432,1019]:
        s+=rectstroke(x-24,92,50,25,'#c78bda',7,'#a16ab9',3)
        s+=star(x+1,104,7,fill='url(#gold)',sw=2)
    # stage-specific rug and visual landmarks (walkable, no physics)
    theme_id=STAGES.index(theme)
    if theme_id==0:
        s+=rectstroke(452,349,221,145,'#e890c2',23,'#b36ca8',9)
        s+=rectstroke(466,363,194,117,'#f6bfdc',17,'#fff1f7',5)
        s+=crown(562,417,.76)
        for x in [482,644]:
            for y in [373,468]: s+=star(x,y,9,sw=2)
    elif theme_id==1:
        s+=ellipse(564,426,98,90,'#b5e5a3','#79bc92',10)
        s+=ellipse(564,426,73,70,'#fae9a8','#f9c9a1',5)
        for i in range(10):
            a=i*math.tau/10
            x=564+math.cos(a)*77; y=426+math.sin(a)*68
            s+=ellipse(x,y,11,11,'#f6a7c9' if i%2 else '#fff4af','#fff7da',2)
        s+=candy(563,420,.55)
        for x,y in [(163,410),(1058,498),(771,239)]:s+=sparkle(x,y,.55)
    elif theme_id==2:
        s+=rectstroke(454,347,216,146,'#9d92d2',22,'#7168a1',9)
        s+=rectstroke(469,362,188,116,'#ded0fb',12,'#ffffff',4)
        s+=path('M485,379 Q526,362 560,379 L560,459 Q518,445 485,461 Z','#fff3ba','#ad94bd',5)
        s+=path('M560,379 Q607,361 642,379 L642,461 Q600,446 560,459 Z','#c3defa','#8d92bd',5)
        s+=line(560,381,560,460,'#8359a3',5)
    elif theme_id==3:
        s+=ellipse(559,424,98,75,'#83bbdf','#9b81c4',9)
        s+=ellipse(559,424,82,62,'url(#sea)','#f5fdff',7)
        for i in range(6): s+=line(495+i*20,381,540+i*20,468,'#ffffff',3)
        s+=star(565,426,25,fill='#d5effe',border='#a9c1ed',sw=3)
    else:
        s+=ellipse(565,420,99,94,'#a46a96','#7e4e7d',9)
        s+=ellipse(565,420,79,75,'#6f486e','#f7d9a5',7)
        s+=crown(565,415,.79)
        for i in range(12):
            a=i*math.tau/12
            s+=ellipse(565+math.cos(a)*90,420+math.sin(a)*85,5,5,'#f6ce80')
    return wrap(1280,720,s)

for stage in STAGES:
    cairosvg.svg2png(bytestring=room_background(stage).encode('utf8'), write_to=str(OUT/'rooms'/f'{stage["name"]}.png'), output_width=1280,output_height=720)

print('Generated',len(PROPS),'props and',len(STAGES),'room backgrounds in', OUT)
