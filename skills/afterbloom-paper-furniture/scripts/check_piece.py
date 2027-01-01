"""Check an exported workbench piece without drawing any pixels. Requires Pillow."""
from pathlib import Path
import argparse
import json
import struct
from PIL import Image


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def check(root):
    source = root / "sprites"
    meta = json.loads((source / "manifest.json").read_text(encoding="utf8"))
    palette = {tuple(map(int,line.split()[:3])) for line in
               (root / "afterbloom_iso_paper.gpl").read_text().splitlines()
               if line.strip() and line.strip()[0].isdigit()}
    require(len(palette)==96, "expected 96 palette entries")
    palette.remove((198,63,53))
    n = meta["steps"]+1
    w,h = meta["size"]
    c,r = meta["columns"],meta["rows"]
    require(meta["anchor"]==[112,104] and meta["rotations"]==[0,90,180,270], "registration")
    require(len(meta["durations_ms"])==n and meta["travel_ms"]>0, "timing")
    distinct = []
    for turn in range(4):
        key = f"{meta['id']}_{turn}"
        master = (root/"masters"/(key+".aseprite")).read_bytes()
        require(struct.unpack_from("<I5H",master)==(len(master),0xa5e0,n,w,h,32),key+" master")
        sheets = [Image.open(source/(key+suffix+".png")).convert("RGBA")
                  for suffix in ("","_n","_cast")]
        require(all(im.size==(c*w,r*h) for im in sheets),key+" sheet dimensions")
        for layer in (sheets[0],sheets[2]):
            colors = layer.getcolors(w*h*c*r)
            require(all(a==0 or (a==255 and (red,g,b) in palette)
                        for _,(red,g,b,a) in colors),key+" palette or alpha")
        require(sheets[0].getchannel("A").tobytes()==sheets[1].getchannel("A").tobytes(),
                key+" normal registration")
        frames = set()
        for i in range(n):
            x,y = (i%c)*w,(i//c)*h
            rect = (x,y,x+w,y+h)
            ink = sheets[0].crop(rect)
            for layer in (ink,sheets[2].crop(rect)):
                box = layer.getbbox()
                require(box and box[0]>0 and box[1]>0 and box[2]<w and box[3]<h,
                        f"{key} frame {i} empty or clipped")
            frames.add(ink.tobytes())
        distinct.append(len(frames))
    require(max(distinct)>1, "No visible motion in any view")
    with Image.open(root/"motion.gif") as movie:
        require(movie.n_frames>1,"Static review GIF")
        for i in range(movie.n_frames):
            movie.seek(i)
            movie.load()
    print(f"{n*4} poses verified. Distinct paint frames by turn: {distinct}")
    print("Inspect real fit, light, clearance, hand contact and silhouette separately.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder",type=Path)
    check(parser.parse_args().folder)
