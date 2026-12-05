"""Generate 8-frame body-motion walk strips, retaining original face pixels unchanged.
Requires Pillow and numpy only for asset regeneration; game runs with stock Godot.
"""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
for stem, face_cut in [('princess',218), ('princess_costume_1',218), ('princess_costume_2',218), ('princess_costume_3',218), ('tooth_puller',202)]:
    image = np.array(Image.open(ROOT/'art'/f'{stem}.png').convert('RGBA'), dtype=np.uint8)
    height, width = image.shape[:2]
    strip = Image.new('RGBA', (width*8,height))
    x_coords = np.arange(width, dtype=np.int32)[None,:]
    y_coords = np.arange(height, dtype=np.int32)[:,None]
    for frame in range(8):
        angle = 2*np.pi*frame/8
        strength = np.clip((y_coords-face_cut)/(height-face_cut),0,1)
        strength = strength*strength*(3-2*strength)
        # Clothing/arms sway while entire face and original upper portrait remain byte-for-byte identical.
        side_motion = (5.2*np.sin(angle)*strength + 3.3*np.sin(angle+np.pi)*strength*(x_coords > width/2)).astype(np.int32)
        # Alternating leg-steps, especially visible at the bottom of each sprite.
        legs = np.clip((y_coords-(height-69))/69,0,1)
        step_shift = (4.5*np.sin(angle)*(x_coords < width/2)-4.5*np.sin(angle)*(x_coords>=width/2))*legs
        sample_x = np.clip(x_coords - side_motion - step_shift.astype(np.int32), 0,width-1).astype(np.int32)
        sample_y = np.broadcast_to(y_coords, (height,width))
        result = image[sample_y,sample_x].copy()
        result[:face_cut] = image[:face_cut]
        # Blend y from face_cut to face_cut+16 for seamless joins.
        for y in range(face_cut,min(height,face_cut+16)):
            alpha = (y-face_cut)/16
            result[y] = (image[y].astype(float)*(1-alpha)+result[y].astype(float)*alpha).astype(np.uint8)
        strip.paste(Image.fromarray(result,'RGBA'),(width*frame,0))
    dest = ROOT/'art'/f'{stem}_walk.png'
    strip.save(dest, optimize=True)
    print(dest.name, strip.size)
