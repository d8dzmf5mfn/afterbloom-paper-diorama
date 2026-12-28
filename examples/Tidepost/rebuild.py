"""Rebuild all Tidepost masters and runtime textures with Aseprite batch mode."""
import os
import subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parent
for subdir in ['aseprite/iso','godot/assets/iso/buildings','godot/assets/iso/tiles','godot/assets/iso/sprites']:
    (ROOT/subdir).mkdir(parents=True,exist_ok=True)
for script in ['build_iso_atlantic_cottages','finish_iso_buildings','architecture/houses',
               'build_iso_grove','build_iso_maples','build_iso_characters',
               'build_spit','build_light','build_pier','build_packet']:
    subprocess.run([os.environ.get('ASEPRITE','aseprite'),'-b','--script',
                    'aseprite/scripts_iso/'+script+'.lua'],cwd=ROOT,check=True)
print("Rebuilt Tidepost")
