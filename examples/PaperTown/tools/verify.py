"""Check the packaged byte inventory and local references without launching Godot."""
from hashlib import sha256
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]


def verify():
    inventory = set()
    for line in (ROOT/"SHA256SUMS").read_text(encoding="utf-8").splitlines():
        expected, name = line.split("  ", 1)
        path = ROOT/name
        if path.is_symlink() or not path.resolve().is_relative_to(ROOT) or name in inventory:
            raise ValueError(f"Unsafe or duplicate entry {name}")
        if sha256(path.read_bytes()).hexdigest() != expected:
            raise ValueError(f"Contents changed in {name}")
        inventory.add(name)
    for name in inventory:
        path = ROOT/name
        if path.suffix in (".gd", ".godot", ".tscn"):
            for ref in re.findall(r'"res://([^"]+\.(?:gd|png|tscn|gdshader))"', path.read_text(encoding="utf-8")):
                if "godot/"+ref not in inventory:
                    raise ValueError(f"Missing resource {ref}")
        if path.suffix == ".md":
            for link in re.findall(r'\]\(([^)]+)\)', path.read_text(encoding="utf-8")):
                if link != "SHA256SUMS" and not link.startswith(("https://", "#")) and link.split("#")[0] not in inventory and not any(
                        p.startswith(link.rstrip("/")+"/") for p in inventory):
                    raise ValueError(f"Missing document link {link}")
    print(f"PASS  {len(inventory)} listed files and literal resource links")


if __name__ == "__main__":
    verify()
