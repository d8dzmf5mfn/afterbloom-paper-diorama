"""Build the independent skills and combined kit from the reviewed, local file list."""
from hashlib import sha256
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
TOWN = ROOT / "examples/PaperTown"
PREFIX = "afterbloom-paper-"
KIT = "Afterbloom-Paper-Kit"
BASE_FILES = ("README.md", "SKILL.md", "agents/openai.yaml")
# The repository copies are usable directly. Each is checked against Paper Town
# before packaging. New files need an explicit entry here or in BASE_FILES.
B = "godot/assets/iso/buildings/bldg_cottage_algarve"
T = "godot/assets/iso/tiles/diorama_"
U = "godot/assets/iso/ui/"
REFS = {
    "art": (
        "proof/dusk.png", "aseprite/iso/bldg_cottage_algarve.aseprite",
        B + ".png", B + "_n.png", B + "_emit.png", "aseprite/palettes/afterbloom_iso_paper.gpl",
    ),
    "terrain": (
        "proof/start.png", "aseprite/iso/diorama_canvas.aseprite",
        *(T + stem + ".png" for stem in ("ground_day", "ground_n", "river_bed", "river_mask", "island_clip")),
        *("godot/shaders/iso/iso_" + name + ".gdshader" for name in (
            "paper_backdrop", "diorama_grade", "water_reflection", "shadow_composite", "atmosphere_overlay")),
    ),
    "ui": (
        "proof/tray.png", "aseprite/iso/ui_tools.aseprite", U + "ui_tools.png",
        U + "ui_pixel_font_reg.png", U + "ui_pixel_font_reg.json",
        "godot/scripts/iso/ui/iso_hud_shelf_state.gd", "godot/scripts/iso/ui/iso_tray_motion.gd",
    ),
    "construction": (
        "proof/route.png", "godot/scripts/board.gd", "godot/scripts/iso/iso_grid_math.gd",
    ),
    "wonders": (),
    "earth": (),
    "furniture": (),
    "music": ("MUSIC.md",),
}


# Only these workshop inputs are eligible for redistribution. The repository
# reuses the existing files. Offline archives include the exact pinned copies.
WONDERS = (
    "LICENSES.md",
    "example/grove.json",
    "example/inlet.gd",
    "example/inlet.tscn",
    "example/project.template",
    "inputs.json",
    "recipes/classic.json",
    "recipes/saddle.json",
    "reference.json",
    "saddle.png",
    "scripts/portable.lua",
    "scripts/shore.py",
    "scripts/workshop.py",
    "shore/depth0.png",
    "shore/depth1.png",
    "shore/depth2.png",
    "shore/depth3.png",
    "shore/ground0.png",
    "shore/ground1.png",
    "shore/ground2.png",
    "shore/ground3.png",
    "shore/ground_n0.png",
    "shore/ground_n1.png",
    "shore/ground_n2.png",
    "shore/ground_n3.png",
    "shore/pine0.png",
    "shore/pine0_n.png",
    "shore/pine1.png",
    "shore/pine1_n.png",
    "shore/river_bed0.png",
    "shore/river_bed1.png",
    "shore/river_bed2.png",
    "shore/river_bed3.png",
    "shore/river_mask0.png",
    "shore/river_mask1.png",
    "shore/river_mask2.png",
    "shore/river_mask3.png",
    "shore/scales.json",
)
SHARED = (
    "aseprite/atlantic/fjord/banks.json",
    "aseprite/atlantic/fjord/build.lua",
    "aseprite/atlantic/fjord/fjord_pines.lua",
    "aseprite/atlantic/fjord/fjord_sources.lua",
    "aseprite/palettes/afterbloom_iso_paper.gpl",
    "aseprite/scripts_iso/iso_lib.lua",
    "raster.lua",
    "shaders/iso_diorama_grade.gdshader",
    "shaders/iso_shadow_composite.gdshader",
    "shaders/iso_water_reflection.gdshader",
)

def copies(key):
    folder = "references" if key == "music" else "assets"
    return {folder + "/" + Path(rel).name: rel for rel in REFS[key]}


def digest(data):
    return sha256(data).hexdigest()


def read(root, rel):
    p = root / rel
    if (not p.is_file() or p.is_symlink() or p.resolve() != root.resolve() / rel
            or Path(rel).is_absolute() or "\\" in rel or Path(rel).as_posix() != rel
            or any(part.startswith(".") for part in Path(rel).parts)):
        raise ValueError(f"Invalid source {rel}")
    return p.read_bytes()


def town():
    entries = {"SHA256SUMS": read(TOWN, "SHA256SUMS")}
    for line in entries["SHA256SUMS"].decode().splitlines():
        checksum, name = line.split("  ", 1)
        data = read(TOWN, name)
        if name in entries or digest(data) != checksum:
            raise ValueError(f"Invalid Paper Town manifest entry {name}")
        entries[name] = data
    return entries


def manifest(files):
    return "".join(f"{digest(files[n])}  {n}\n" for n in sorted(files)).encode()


def module(key, demo):
    root = ROOT / "skills" / (PREFIX + key)
    entries = {f: read(root, f) for f in BASE_FILES}
    if key in ("earth", "furniture"):
        listed = read(root, "SHA256SUMS")
        entries = {}
        for row in listed.decode("utf-8").splitlines():
            checksum, name = row.split("  ", 1)
            data = read(root, name)
            if digest(data) != checksum or name in entries or name == "SHA256SUMS":
                raise ValueError(f"Invalid {key} member {name}")
            entries[name] = data
        if manifest(entries) != listed or not set(BASE_FILES).issubset(entries):
            raise ValueError(f"Unexpected {key} manifest")
    if key == "wonders":
        entries.update({name: read(root, name) for name in WONDERS})
        shared = json.loads(entries["inputs.json"])
        if sorted(shared) != list(SHARED):
            raise ValueError("Unexpected Natural Wonders dependency set")
        for name, (source, expected) in shared.items():
            data = read(ROOT, source)
            if digest(data) != expected:
                raise ValueError(f"Unexpected Natural Wonders source {source}")
            entries["shared/" + name] = data
    for dest, source in copies(key).items():
        entries[dest] = read(root, dest)
        if entries[dest] != demo[source]:
            raise ValueError(f"{key}/{dest} differs from {source}")
    entries["SHA256SUMS"] = manifest(entries)
    return entries


def archive(out, folder, entries):
    path = out / (folder + ".zip")
    with ZipFile(path, "w") as z:
        for name, data in sorted(entries.items()):
            info = ZipInfo(folder + "/" + name, (1980, 1, 1, 0, 0, 0))
            info.create_system = 0
            info.external_attr = 0x20
            z.writestr(info, data, compress_type=ZIP_DEFLATED, compresslevel=9)
    print(path.name, len(entries), "files")
    return path


def build(out):
    demo = town()
    outputs = [archive(out, "PaperTown", demo)]
    readme = read(ROOT, "docs/kit/README.md").decode().replace("](../../", "](")
    kit = {"README.md": readme.encode()}
    for key in REFS:
        name = PREFIX + key
        files = module(key, demo)
        outputs.append(archive(out, name, files))
        kit.update({"skills/" + name + "/" + k: v for k, v in files.items()})
    kit.update({"examples/PaperTown/" + k: v for k, v in demo.items()})
    kit["SHA256SUMS"] = manifest(kit)
    outputs.append(archive(out, KIT, kit))
    lines = ["# Afterbloom Paper Diorama", "", "Open the README inside your chosen ZIP. "
             "The kit contains the eight skill folders and one copy of Paper Town.", "",
             "| Local download | Bytes |", "| --- | ---: |"]
    sums = []
    for p in [outputs[-1], *outputs[1:-1], outputs[0]]:
        lines.append(f"| [{p.name}]({p.name}) | {p.stat().st_size:,} |")
        sums.append(f"{digest(p.read_bytes())}  {p.name}\n")
    (out / "Paper-Kit.sha256").write_bytes("".join(sums).encode())
    lines.extend(["", "[Verify these ten ZIPs](Paper-Kit.sha256)", "",
                  "## Classic edition", "",
                  "Choose one language. All four editions use the same ID.", ""])
    for filename in ["Tidepost.zip"] + [f"afterbloom-paper-diorama-{locale}.zip"
                                      for locale in ("en", "ja", "ko", "zh-CN")]:
        lines.append(f"- [{filename}]({filename})")
    lines.extend(["", "[Classic checksums](SHA256SUMS) also list the two separately hosted "
                  "v1.1.0 terrain packs. Neither pack is needed for Paper Town.", ""])
    (out / "README.md").write_bytes("\n".join(lines).encode())
