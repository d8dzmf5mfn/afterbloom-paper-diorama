"""Execute the ten builders in a clean tree, then compare decoded pixels."""
from argparse import ArgumentParser
from pathlib import Path
from shutil import copytree
from struct import pack, unpack
from subprocess import run
from zlib import compress
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
STAGES = ["build_iso_terrain", "build_iso_atlantic_cottages", "finish_iso_buildings",
          "build_iso_leaf_crowns", "build_iso_grove", "build_iso_diorama_canvas",
          "build_iso_ui_fonts", "build_iso_vellum", "build_iso_tools", "build_iso_meadow"]


def chunk(code, data):
    return pack("<IH", 6 + len(data), code) + data


def unpack_planes(path):
    """Write RGB .aseprite with one compressed cel per layer, or a flattened PNG."""
    target = path.with_suffix("")
    with path.open("rb") as stream:
        w, h, count = unpack("<HHH", stream.read(6))
        if not count:
            Image.frombytes("RGBA", (w, h), stream.read(w*h*4)).save(target)
            return
        layers, cels = [], []
        for i in range(count):
            visible, size = unpack("<BH", stream.read(3))
            name = stream.read(size)
            plane = stream.read(w*h*4)
            if len(plane) != w*h*4:
                raise ValueError("Truncated layer")
            layers.append(chunk(0x2004, pack("<6HB3xH", visible | 2, 0, 0, 0, 0, 0, 255, size) + name))
            cels.append(chunk(0x2005, pack("<HhhBHh5xHH", i, 0, 0, 255, 2, 0, w, h) + compress(plane)))
    body = b"".join(layers+cels)
    frame = pack("<IHHH2xI", 16+len(body), 0xF1FA, 2*count, 100, 2*count) + body
    header = pack("<I5HIH12xHBB", 128+len(frame), 0xA5E0, 1, w, h, 32, 1, 100, 256, 1, 1)
    target.write_bytes(header.ljust(128, b"\0") + frame)


def build(out, lua, aseprite):
    if out.exists() or ROOT in out.parents:
        raise ValueError("Choose a new output folder outside this example")
    for folder in ("aseprite/scripts_iso", "aseprite/palettes"):
        copytree(ROOT/folder, out/folder)
    for folder in ("aseprite/iso/grove", "godot/assets/iso/weather_maps/trees/grove",
                   "godot/assets/iso/tiles", "godot/assets/iso/buildings", "godot/assets/iso/sprites",
                   "godot/assets/iso/ui"):
        (out/folder).mkdir(parents=True, exist_ok=True)
    if aseprite:
        cmd = [aseprite, "-b"]
        for stage in STAGES:
            cmd.extend(["--script", str(out/"aseprite/scripts_iso"/(stage+".lua"))])
        run(cmd, cwd=out, check=True)
    else:
        run([lua, ROOT/"tools/raster.lua", *STAGES], cwd=out, check=True)
        for path in sorted(out.rglob("*.planes")):
            unpack_planes(path)
            path.unlink()
    failures = []
    expected = sorted((ROOT/"godot/assets").rglob("*.png"))
    for ref in expected:
        name = ref.relative_to(ROOT)
        with Image.open(ref) as source, Image.open(out/name) as actual:
            a, b = source.convert("RGBA"), actual.convert("RGBA")
            if a.size != b.size or a.tobytes() != b.tobytes():
                failures.append(str(name))
    masters = list((out/"aseprite/iso").rglob("*.aseprite"))
    for ref in sorted((ROOT/"godot/assets").rglob("*.json")):
        name = ref.relative_to(ROOT)
        if ref.read_bytes() != (out/name).read_bytes():
            failures.append(str(name))
    if len(masters) != 14 or failures:
        raise SystemExit(f"Found {len(masters)} masters. Pixel mismatches {failures}")
    print(f"PASS  {len(masters)} editable masters, {len(expected)} runtime sheets match in RGBA")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--lua", default="lua5.4")
    mode.add_argument("--aseprite", help="Aseprite executable name or absolute path")
    args = parser.parse_args()
    build(args.out.resolve(), args.lua, args.aseprite)
