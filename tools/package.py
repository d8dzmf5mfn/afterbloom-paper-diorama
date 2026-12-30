"""Build the classic ZIPs, then the optional skill kit. Python 3.10+ standard library."""
from hashlib import sha256
from pathlib import Path
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]
NAME = "afterbloom-paper-diorama"
BASE = ROOT / "skills" / NAME
LANGS = ("en", "ja", "ko", "zh-CN")
OUTPUT = ROOT / "dist"


def digest(data):
    return sha256(data).hexdigest()


def read_source():
    files = {}
    for row in (BASE / "SHA256SUMS").read_text(encoding="utf-8").splitlines():
        checksum, rel = row.split("  ", 1)
        path = BASE / rel
        if not path.resolve().is_relative_to(BASE) or path.is_symlink() or rel in files:
            raise ValueError(f"Invalid path {rel}")
        files[rel] = path.read_bytes()
        if digest(files[rel]) != checksum:
            raise ValueError(f"Source hash mismatch for {rel}")
    return files


def localize(original, locale):
    files = original.copy()
    if locale != "en":
        for rel in files:
            if rel == "scripts/terrain.py":
                files[rel] = files[rel].replace(b'LANGUAGE = "en"', f'LANGUAGE = "{locale}"'.encode())
            path = BASE / rel
            if path.suffix not in {".md", ".yaml"}:
                continue
            source = path.with_suffix(f".{locale}{path.suffix}")
            text = source.read_text(encoding="utf-8")
            if path.suffix == ".md":
                text = text.replace(f".{locale}.md)", ".md)")
            files[rel] = text.encode("utf-8")
    for rel, data in files.items():
        if rel.endswith(".md"):
            for link in re.findall(r"\]\(([^)]+)\)", data.decode()):
                resolved = ((BASE / rel).parent / link).resolve().relative_to(BASE)
                if resolved.as_posix() not in files:
                    raise ValueError(f"Broken link in {locale} {rel} to {link}")
    files["SHA256SUMS"] = "".join(
        f"{digest(files[p])}  {p}\n" for p in sorted(files)
    ).encode("utf-8")
    return files


def example():
    # Ship the two filmed views with the example, without a second game checkout.
    scene = ROOT / "examples/Tidepost"
    prefix = "Tidepost/"
    assets = {}
    for path in sorted(scene.rglob("*")):
        if not path.is_file() or path.is_symlink():
            continue
        rel = path.relative_to(scene)
        if any(p.startswith(".") for p in rel.parts):
            continue
        if len(rel.parts) == 1 and rel.name not in {
            "README.md", "README.ja.md", "README.ko.md", "README.zh-CN.md",
            "check_art.py", "rebuild.py",
        }:
            continue
        if rel.parts[0] == "proof" and path.stem not in {
            "Tidepost", "west", "approach", "east", "home", "day", "dusk", "night"
        }:
            continue
        if path.suffix in {".png", ".mp4", ".lua", ".gdshader", ".gd", ".aseprite",
                           ".gpl", ".py", ".md", ".godot", ".tscn"}:
            assets[rel.as_posix()] = path.read_bytes()
    if len(assets) != 139:
        raise ValueError("Check the Tidepost file inventory before distributing")
    viewer = (ROOT / "preview/index.html").read_text(encoding="utf-8")
    viewer = viewer.replace("../examples/Tidepost/", "../").replace(
        "../skills/afterbloom-paper-diorama/references/images/study-", "study-")
    assets["comparison/index.html"] = viewer.encode()
    assets["comparison/study.mp4"] = (ROOT / "preview/study.mp4").read_bytes()
    for time in ("day", "dusk", "night"):
        filename = f"study-{time}.png"
        assets["comparison/" + filename] = (BASE / "references/images" / filename).read_bytes()
    path = OUTPUT / "Tidepost.zip"
    with zipfile.ZipFile(path, "w") as archive:
        for rel, content in sorted(assets.items()):
            info = zipfile.ZipInfo(prefix + rel, (1980, 1, 1, 0, 0, 0))
            info.create_system = 0
            info.external_attr = 0x20
            archive.writestr(info, content, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    print(path.name, len(assets), "files")
    return path


def build():
    OUTPUT.mkdir(exist_ok=True)
    original = read_source()
    hashes = []
    for locale in LANGS:
        files = localize(original, locale)
        path = OUTPUT / f"{NAME}-{locale}.zip"
        with zipfile.ZipFile(path, "w") as archive:
            for rel, content in sorted(files.items()):
                info = zipfile.ZipInfo(f"{NAME}/{rel}", (1980, 1, 1, 0, 0, 0))
                info.create_system = 0
                info.external_attr = 0x20
                archive.writestr(info, content, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
        with zipfile.ZipFile(path) as archive:
            if archive.testzip() or len(archive.namelist()) != len(files):
                raise ValueError(path.name)
        hashes.append(f"{digest(path.read_bytes())}  {path.name}\n")
        print(path.name, len(files), "files")
    demo = example()
    hashes.append(f"{digest(demo.read_bytes())}  {demo.name}\n")
    # The shared data and master archives are published separately from the four small editions.
    for bundle in ("Terrain-Data", "Terrain-Art"):
        entry = next(line for line in (BASE / "scripts/terrain.py").read_text(encoding="utf-8").splitlines()
                     if line.strip().startswith(f'"{bundle}":'))
        hashes.append(entry.split('"')[3] + "  " + bundle + ".zip\n")
    (OUTPUT / "SHA256SUMS").write_bytes("".join(hashes).encode())


if __name__ == "__main__":
    import paper_kit
    build()
    paper_kit.build(OUTPUT)
