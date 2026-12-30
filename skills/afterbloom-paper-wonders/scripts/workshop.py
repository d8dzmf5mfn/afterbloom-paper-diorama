"""Build a standalone four-view cliff and falls set from a local recipe."""
from pathlib import Path
from hashlib import sha256
import argparse
import csv
import json
import shutil
import struct
import subprocess
import tempfile

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
VIEWS = range(4)


def digest(data):
    return sha256(data).hexdigest()


def read_inputs():
    """A checkout shares sources. A distribution carries just its pinned subset."""
    assets = {}
    for name, (source, expected) in json.loads((ROOT / 'inputs.json').read_text()).items():
        p = ROOT / 'shared' / name
        if not p.is_file():
            p = ROOT.parent.parent / source
        if not p.is_file():
            raise FileNotFoundError('Missing '+name+'. Use the complete repository or standalone ZIP.')
        body = p.read_bytes()
        if digest(body) != expected:
            raise ValueError('Unexpected source ' + source)
        assets[name] = body
    return assets


def recipe(path):
    obj = json.loads(path.read_text())
    if set(obj) != {'north_height','south_height','fracture_scale','pine_bias','north_widths','south_widths'}:
        raise ValueError('See recipes/classic.json for the exact fields')
    for k, lo, hi in [('north_height',0.84,1.12),('south_height',0.84,1.12),
                      ('fracture_scale',0.7,1.25),('pine_bias',-0.3,0.3)]:
        if type(obj[k]) not in (float,int) or not lo <= obj[k] <= hi:
            raise ValueError(f'{k} must be a number from {lo} to {hi}')
    for side in ('north','south'):
        widths = obj[side + '_widths']
        if type(widths) != list or len(widths) != 7 or not all(type(x) is int and 2 <= x <= 10 for x in widths):
            raise ValueError(f'{side} needs seven integer jet widths from 2 to 10')
    return obj


def adapt(work, config, turns):
    folder = work / 'aseprite/atlantic/fjord'
    banks = json.loads((folder / 'banks.json').read_text())
    # Validate the overlapping wet intervals before building a cutout.
    n, s = banks['north'], banks['south']
    if (len(n) != 30 or len(s) != 30
            or not all(max(n[i:i+2]) <= min(s[i:i+2]) for i in range(29))
            or sum(b-a+1 for a,b in zip(n,s)) != 284):
        raise ValueError('Invalid or disconnected bank survey')
    def vec(vals):
        return '{' + ','.join(map(str,vals)) + '}'
    (work / 'survey.lua').write_text('return {north='+vec(n)+',south='+vec(s)+'}')
    painter = folder / 'build.lua'
    code = painter.read_text()
    def patch(before, after):
        nonlocal code
        if code.count(before) != 1:
            raise ValueError('Wrong painter revision at ' + before)
        code = code.replace(before,after)
    # Keep the cliff pines. Omit only the two independent world tree atlas repaints.
    patch('Pines.woods(L,C,root,dir)', '')
    patch('for r=0,3 do export(r) end','for _,r in ipairs('+vec(turns)+')do export(r) end')
    patch('local far=step(', 'roof=roof*(side<0 and %s or %s)\n   local far=step(' %
          (config['north_height'],config['south_height']))
    patch('block+fractures+buttress','block+fractures*%s+buttress' % config['fracture_scale'])
    patch('pack+hero*.60>-.04', 'pack+hero*.60+(%s)>-.04' % config['pine_bias'])
    patch('local courses={}', '''
 local widths=side<0 and %s or %s
 for i,jet in ipairs(streams) do jet[2]=widths[i] end
 local courses={}
 ''' % (vec(config['north_widths']),vec(config['south_widths'])))
    patch('local path={}', 'assert(drop>0,"Nonpositive fall")\n  local path={}')
    if config != recipe(ROOT/'recipes/classic.json'):
        # Wide spray crosses the old tight frame. Grow the frame and move
        # its origin together so the authored streams stay registered.
        patch("pi,256,256","pi,320,320")
        patch("bx=bx-45;by=by-", "bx=bx-77;by=by-32-")
    # The original sixteenths-of-a-cell lattice before projection. Provide a
    # separate high precision morphology field for other 2D compositors.
    patch('local ramp={', """
local heights=assert(io.open(dir.."/height.u16","wb"))
for b=-319,320 do
 local row={}
 for a=-239,240 do
  row[#row+1]=string.pack("<I2",round(get(a,b)*256))
 end
 heights:write(table.concat(row))
end
heights:close()
local ramp={""")
    patch('local courses={}', 'local courses={}\n local reg=assert(io.open(dir.."/jets"..r..".csv","w"))\n reg:write("a,width,lip_x,lip_y,impact_x,impact_y\\n")')
    patch('courses[#courses+1]=', 'reg:write(table.concat({a,width,path[0][1]-ox,path[0][2]-oy,path[drop][1]-ox,path[drop][2]-oy},",").."\\n")\n  courses[#courses+1]=')
    patch('clean(refl,W,H,false)', 'reg:close()\n clean(refl,W,H,false)')
    painter.write_text(code)


def convert(art):
    for p in art.glob('*.raw'):
        raw = p.read_bytes()
        size = struct.unpack('<HH',raw[:4])
        if len(raw) != 4+size[0]*size[1]*4:
            raise ValueError('Truncated plane ' + p.name)
        Image.frombytes('RGBA',size,raw[4:]).save(p.with_suffix(''))
        p.unlink()


def generate(args):
    dest = args.out.resolve()
    if dest.exists() or ROOT in dest.parents:
        raise ValueError('Choose a fresh output directory outside this skill')
    if digest((ROOT/'recipes/classic.json').read_bytes())!='4ca6663d75f1f5b54d7a0aa20620fc1eb23a1692b4bcb0e069eed5082cc38301':
        raise ValueError('Restore recipes/classic.json and pass your copy with --recipe')
    spec = recipe(args.recipe)
    dest.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        work=Path(tmp)
        for rel,data in read_inputs().items():
            p=work/rel
            p.parent.mkdir(parents=True,exist_ok=True)
            p.write_bytes(data)
        turns = [args.turn] if args.turn is not None else list(VIEWS)
        adapt(work,spec,turns)
        art=work/'art'
        art.mkdir()
        if args.aseprite:
            subprocess.run([args.aseprite,'-b','--script-param','out='+str(art),'--script',
                            work/'aseprite/atlantic/fjord/build.lua'],cwd=work,check=True)
        else:
            subprocess.run([args.lua,ROOT/'scripts/portable.lua'],cwd=work,check=True)
            convert(art)
        height=art/'height.u16'
        plane=Image.frombytes('I;16',(480,640),height.read_bytes())
        plane.save(art/'height.png')
        height.unlink()
        check(art,turns,spec)
        output=work/'fjord'
        shutil.copytree(ROOT/'example',output,ignore=shutil.ignore_patterns('.godot','*.uid','*.import'))
        (output/'project.template').rename(output/'project.godot')
        art.rename(output/'art')
        (output/'art/.gdignore').touch()
        (output/'recipe.json').write_text(json.dumps(spec,indent=2)+'\n')
        (output/'turns.json').write_text(json.dumps(turns)+'\n')
        (work/'shaders').rename(output/'shaders')
        shutil.copytree(ROOT/'shore',output/'shore')
        (output/'shore/.gdignore').touch()
        if (ROOT/'LICENSES.md').exists():
            shutil.copyfile(ROOT/'LICENSES.md',output/'LICENSES.md')
        output.rename(dest)
    print('Open',dest/'project.godot')
    if args.view:
        subprocess.run([args.godot,'--path',dest],check=True)


def check(art,turns,spec):
    baseline = spec == recipe(ROOT/'recipes/classic.json')
    ref=json.loads((ROOT/'reference.json').read_text())
    size = 256 if baseline else 320
    distinct=set()
    for r in turns:
        with (art/f'jets{r}.csv').open(newline='') as table:
            jets = list(csv.DictReader(table))
        side = 'north' if r in (0,3) else 'south'
        if [int(j['width']) for j in jets] != spec[side+'_widths']:
            raise ValueError('The seven jet widths must match the visible bank')
        mask = Image.open(ROOT/'shore'/f'river_mask{r}.png').convert('RGBA')
        for jet in jets:
            x, y = 480+int(jet['impact_x']), 310+int(jet['impact_y'])
            if not (0 <= x < 960 and 0 <= y < 600 and y > 310+int(jet['lip_y'])
                    and mask.getpixel((x,y))[3] > 127):
                raise ValueError(f"Turn {r}, jet {jet['a']} must fall into the channel")
        pin=json.loads((art/f'pin{r}.json').read_text())
        if pin['count']!=24 or (pin['width'],pin['height'])!=(size,size):
            raise ValueError('Bad timing or frame geometry')
        if baseline and pin!=ref[str(r)]['pin']:
            raise ValueError('Original waterfall pivot drifted')
        for key in (f'rock{r}',f'rock{r}_n',f'reflection{r}',f'falls{r}'):
            im=Image.open(art/(key+'.png')).convert('RGBA')
            is_strip=key.startswith('falls')
            if im.size!=((size*24,size) if is_strip else (960,600)):
                raise ValueError('Wrong geometry for '+key)
            if baseline and digest(im.tobytes())!=ref[str(r)][key]:
                raise ValueError('Pixel mismatch against the classic set in '+key)
            if is_strip:
                distinct.add(digest(im.tobytes()))
                phases=set()
                for i in range(24):
                    frame=im.crop((size*i,0,size*(i+1),size))
                    box=frame.getbbox()
                    if not box or box[0]+480+pin['x']<0 or box[1]+310+pin['y']<0 or box[2]+480+pin['x']>960 or box[3]+310+pin['y']>600:
                        raise ValueError('Empty or unregistered phase')
                    phases.add(digest(frame.tobytes()))
                if len(phases)!=24:
                    raise ValueError('Expected 24 different waterfall phases')
        print('PASS turn',r,'24 phases, pin',pin['x'],pin['y'],'classic pixel match' if baseline else 'custom')
    if len(distinct)!=len(turns):
        raise ValueError('Duplicated waterfall direction')


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--recipe',type=Path,default=ROOT/'recipes/classic.json')
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--turn',type=int,choices=VIEWS)
    p.add_argument('--lua',default='lua5.4')
    p.add_argument('--aseprite')
    p.add_argument('--view',action='store_true')
    p.add_argument('--godot',default='godot')
    generate(p.parse_args())
