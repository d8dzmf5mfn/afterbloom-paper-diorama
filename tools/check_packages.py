"""Verify a distribution directory in isolated temporary folders. Python 3.10+."""
import argparse
import json
from hashlib import sha256
from pathlib import Path, PurePosixPath
import re
import tempfile
from zipfile import ZipFile

SKILLS = ["afterbloom-paper-" + part for part in ("art", "terrain", "ui", "construction", "music", "wonders", "earth", "furniture")]
KIT = "Afterbloom-Paper-Kit"
LEGACY = "afterbloom-paper-diorama"
LANGS = ("en", "ja", "ko", "zh-CN")
EXTERNAL = {"Terrain-Data.zip", "Terrain-Art.zip"}
LINK = re.compile(r"\]\(([^)]+)\)")


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def path_ok(name):
    p = PurePosixPath(name)
    return (bool(p.parts) and not p.is_absolute() and p.as_posix() == name
            and not any(part.startswith(".") for part in p.parts)
            and "\\" not in name and ":" not in name)


def sha(file):
    return sha256(file.read_bytes()).hexdigest()


def hashes(path):
    entries = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        value, name = line.split("  ", 1)
        require(re.fullmatch("[a-f0-9]{64}", value) and path_ok(name) and name not in entries,
                f"Invalid checksum entry {line}")
        entries[name] = value
    return entries


def check_links(root, documents):
    count = 0
    for file in documents:
        for link in LINK.findall(file.read_text(encoding="utf-8")):
            if link.startswith(("https://", "#")):
                continue
            dest = (file.parent / link.split("#")[0]).resolve()
            require(dest.is_relative_to(root.resolve()) and dest.exists(), f"Unresolved {file} -> {link}")
            count += 1
    return count


def inventory(root):
    return {p.relative_to(root).as_posix(): sha(p) for p in root.rglob("*") if p.is_file()}


def manifest(root):
    items = inventory(root)
    require(items.pop("SHA256SUMS", None) and items == hashes(root / "SHA256SUMS"),
            f"Missing, changed or extra file under {root}")


def unpack(path, parent, folder):
    target = parent / path.stem
    target.mkdir()
    with ZipFile(path) as archive:
        names = set()
        for entry in archive.infolist():
            n = entry.filename
            require(path_ok(n) and n.startswith(folder + "/") and n.casefold() not in names
                    and entry.external_attr >> 28 != 10 and not entry.is_dir(), f"Unsafe ZIP entry {n}")
            names.add(n.casefold())
        require(archive.testzip() is None, f"CRC failure in {path.name}")
        archive.extractall(target)
    return target / folder


def skill(root):
    name = root.name
    manifest(root)
    require((root / "README.md").is_file(), f"No landing page in {name}")
    skill_md = (root / "SKILL.md").read_text(encoding="utf-8")
    require(skill_md.startswith(f"---\nname: {name}\ndescription: ") and "\n---\n" in skill_md,
            f"Invalid frontmatter in {name}")
    ui = (root / "agents/openai.yaml").read_text(encoding="utf-8")
    require("$" + name + " " in ui and "short_description:" in ui, f"Invalid metadata for {name}")
    if name.endswith("-wonders"):
        shared = json.loads((root / "inputs.json").read_text())
        require(len(shared) == 10 and all(path_ok(n) for n in shared), "Invalid source index")
        require(inventory(root / "shared") == {n: v[1] for n, v in shared.items()},
                "Missing, changed or extra offline source")
    if name.endswith("-music"):
        require(all(p.suffix in {".md", ".yaml"} or p.name == "SHA256SUMS"
                    for p in root.rglob("*") if p.is_file()), "Music guide must contain text only")
    return check_links(root, root.rglob("*.md"))


def check(dist, legacy=False):
    current = hashes(dist / "Paper-Kit.sha256")
    require(set(current) == {n + ".zip" for n in SKILLS + [KIT, "PaperTown"]}, "Unexpected package set")
    for n, wanted in current.items():
        require(sha(dist / n) == wanted, f"Archive digest mismatch for {n}")
    with tempfile.TemporaryDirectory() as temp:
        base = Path(temp)
        # A standalone skill can never borrow a neighbouring file to pass a link check.
        separate = {}
        for name in SKILLS:
            folder = unpack(dist / (name + ".zip"), base, name)
            count = skill(folder)
            separate[name] = inventory(folder)
            print(f"PASS {name}  {len(separate[name])} files  {count} local links")
        town = unpack(dist / "PaperTown.zip", base, "PaperTown")
        manifest(town)
        check_links(town, town.rglob("*.md"))
        kit = unpack(dist / (KIT + ".zip"), base, KIT)
        manifest(kit)
        require({p.name for p in (kit / "skills").iterdir()} == set(SKILLS), "Wrong skills in kit")
        for name in SKILLS:
            sub = kit / "skills" / name
            skill(sub)
            require(inventory(sub) == separate[name], f"{name} has drifted in the kit")
        require(inventory(town) == inventory(kit / "examples/PaperTown"), "Different demo in kit")
        expected = {"README.md", "SHA256SUMS"}
        expected.update("examples/PaperTown/" + f for f in inventory(town))
        for name, files in separate.items():
            expected.update("skills/" + name + "/" + f for f in files)
        require(set(inventory(kit)) == expected, "Unexpected kit files")
        count = check_links(kit, kit.rglob("*.md"))
        print(f"PASS {KIT}  {len(expected)} files  {count} local links  eight skills and PaperTown identical")
        if legacy:
            old = hashes(dist / "SHA256SUMS")
            editions = {f"{LEGACY}-{lang}.zip" for lang in LANGS}
            require(set(old) == editions | {"Tidepost.zip"} | EXTERNAL, "Unexpected legacy list")
            for n in sorted(old):
                if n in EXTERNAL and not (dist / n).exists():
                    print(f"EXTERNAL {n} absent, skipped")
                    continue
                require(sha(dist / n) == old[n], f"Digest mismatch for {n}")
                if n in editions:
                    folder = unpack(dist / n, base, LEGACY)
                    manifest(folder)
                    check_links(folder, folder.rglob("*.md"))
                elif n == "Tidepost.zip":
                    folder = unpack(dist / n, base, "Tidepost")
                    check_links(folder, folder.rglob("*.md"))
                print(f"PASS {n}")
            check_links(dist, [dist / "README.md"])
            print("PASS local download index")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("dist", type=Path, help="Folder holding ten ZIPs and Paper-Kit.sha256")
    parser.add_argument("--legacy", action="store_true", help="Also verify the original editions and local index")
    args = parser.parse_args()
    check(args.dist.resolve(), args.legacy)
