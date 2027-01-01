"""Run a compact Godot copy of the Atlantic hemisphere without the full terrain pack."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser(description=__doc__)
p.add_argument("--out", type=Path, required=True)
p.add_argument("--godot",default=os.environ.get("GODOT","godot"))
p.add_argument("--pin",help="Place a marker at a logical x,y land cell")
p.add_argument("--film",action="store_true",help="Capture 192 PNG frames and compare water and land")
p.add_argument("--test",action="store_true")
p.add_argument("--view",action="store_true")
p.add_argument("--glb",action="store_true")
p.add_argument("--lang",choices=["en","ja","ko","zh-CN"])
a=p.parse_args()
out=a.out.resolve()
if out.exists() or out.is_relative_to(ROOT):
    p.error("Use a new directory outside this skill")
shutil.copytree(ROOT/"app",out)
(out/"project.template").rename(out/"project.godot")
cmd=[a.godot,"--path",str(out)]
if a.test or a.view or a.glb or a.film:
    subprocess.run(cmd+["--headless","--import"],check=True)
if a.test:
    subprocess.run(cmd+["--headless","--script","res://checks.gd"],check=True)
if a.glb:
    subprocess.run(cmd+["--script","res://export.gd"],check=True)
    if not (out/"Atlantic.glb").is_file():
        raise SystemExit("Model export failed")
if a.film:
    subprocess.run(cmd+["--script","res://proof.gd","--","--pin=114,225"],check=True)
    if len(list((out/"frames").glob("orbit-*.png")))!=192:
        raise SystemExit("Incomplete motion capture")
if a.view:
    flags = (["--lang="+a.lang] if a.lang else []) + (["--pin="+a.pin] if a.pin else [])
    subprocess.run(cmd+["--"]+flags,check=True)
