"""Maintainer-only extraction of the four local, lossless fjord backgrounds.
The normal workshop does not use the larger Atlas."""
import sys
import json
from pathlib import Path
from hashlib import sha256
from PIL import Image

def build(atlas, out):
    out.mkdir(parents=True, exist_ok=False)
    names={line[66:]:line[:64] for line in (atlas/'Terrain-Data.sha256').read_text().splitlines()}
    prefix='godot/assets/iso/tiles/fjord/'
    def source(item):
        p=atlas/item
        if sha256(p.read_bytes()).hexdigest()!=names[item]:
            raise ValueError('Unexpected Terrain-Data member '+item)
        return p
    profile=json.loads(source(prefix+'profile.json').read_text())
    manifest=json.loads(source('godot/assets/iso/tiles/atlantic/continent_slab_manifest.json').read_text())
    w,h=manifest['plate_size']
    x,y=manifest['world_origin']
    weather=json.loads(source('godot/assets/iso/weather_maps/atlantic/weather_bake_manifest.json').read_text())
    distances=[weather['continent_rotations'][str(i)]['dist_scale'] for i in range(4)]
    (out/'scales.json').write_text(json.dumps(distances)+'\n')
    # Grid projection of the sample anchor at each turn. No resampling.
    for r,(px,py) in enumerate(((2160,-1472),(2944,1080),(-2160,1472),(-2944,-1080))):
        for layer in ('ground','ground_n','river_mask','river_bed','ice'):
            plate=Image.new('RGBA',(960,600))
            for stem in profile['plates'][str(r)]:
                u,v=map(int,stem[1:].split('_'))
                tile=source('godot/assets/iso/weather_maps/fjord/'+f'r{r}_{stem}_ice.png' if layer=='ice' else prefix+f'plates/r{r}_{stem}_{layer}.png')
                with Image.open(tile) as im:
                    assert im.size==(w,h)
                    plate.paste(im,(x+w*u-px+480,y+h*v-py+310))
            if layer=='ice':
                # Only the distance channel is used by the open-water shader.
                plate=plate.getchannel('R')
                layer='depth'
            plate.save(out/f'{layer}{r}.png',compress_level=9)
    for i,key in enumerate(('fjord_tall','fjord_short')):
        for suffix in ('','_n'):
            src=source('godot/assets/iso/weather_maps/trees/grove/'+key+suffix+'.png')
            with Image.open(src) as im:
                im.crop((0,0,im.width,64)).save(out/f'pine{i}{suffix}.png')


if __name__=='__main__':
    build(Path(sys.argv[1]), Path(sys.argv[2]))
