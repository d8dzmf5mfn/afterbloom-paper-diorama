"""Read-only pixel checks for Tidepost. Requires Pillow."""
from pathlib import Path
from PIL import Image
import re
ROOT=Path(__file__).resolve().parent
ISO=ROOT/'godot/assets/iso'
gpl=(ROOT/'aseprite/palettes/afterbloom_iso_paper.gpl').read_text()
palette={tuple(map(int,row)) for row in re.findall(r'^\s*(\d+)\s+(\d+)\s+(\d+)\s+',gpl,re.M)}
assert len(palette)==96
palette.remove((198,63,53))
def read(file):
    return Image.open(file).convert("RGBA")
def test(img):
    for r,g,b,a in set(img.get_flattened_data()):
        assert a in (0,255), "partial alpha"
        if a: assert (r,g,b) in palette, (r,g,b)
def chart(path,emit=True):
    day=read(path.with_suffix('.png'))
    normal=read(path.with_name(path.name+'_n.png'))
    assert day.size == normal.size
    assert day.getchannel('A').tobytes()==normal.getchannel('A').tobytes(),path.name
    test(day)
    if emit:
        lamp=read(path.with_name(path.name+'_emit.png'))
        assert lamp.size==day.size
        test(lamp)
        assert all(p[3] or not q[3] for p,q in zip(day.get_flattened_data(),lamp.get_flattened_data()))
    print(path.name,day.size, "registered")
for key in ['north_light','packet','pier','rail']:
    chart(ISO/'harbor'/key,emit=key!="rail")
tiles=ISO/'tiles'
ground=read(tiles/'diorama_ground_day.png')
test(ground)
test(read(tiles/'diorama_river_bed.png'))
assert ground.getchannel("A").tobytes()==read(tiles/'diorama_ground_n.png').getchannel("A").tobytes()
sea=read(tiles/'diorama_river_mask.png')
depth=read(ISO.parent/'data/shore_distance.png')
assert depth.size==sea.size and len(set(depth.getchannel("R").tobytes()))>50
for sample,mask in zip(depth.get_flattened_data(),sea.get_flattened_data()):
    assert sample[1:3]==(0,0) and sample[3] in (0,255)
    assert sample[3] or not mask[3]
for x in range(-68,62):
    for i in range(-28,29):
        assert sea.getpixel((x+i+256,54+144))[3], "hull crosses terrain"
packet=read(ISO/'harbor/packet.png')
assert len({packet.crop((x,0,x+80,56)).tobytes() for x in range(0,640,80)})==8
print("Terrain registered, ferry channel clear, eight distinct poses")
