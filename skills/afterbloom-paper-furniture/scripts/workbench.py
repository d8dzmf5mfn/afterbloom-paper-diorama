"""Copy a furniture study or open a new, independent Aseprite Lua workbench."""
from pathlib import Path
from argparse import ArgumentParser
import os
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
PIECES = {"chair":"chair", "table":"tea_table", "cup":"cup", "bed":"bed",
          "window":"window", "console":"console"}


def run(tool, directory, script):
    p = subprocess.run([tool, "-b", "--script", str(directory / script)],
                       cwd=directory, text=True, stdout=subprocess.PIPE,
                       stderr=subprocess.STDOUT)
    print(p.stdout, end="")
    if p.returncode or ".lua:" in p.stdout or "stack traceback" in p.stdout:
        raise SystemExit("Aseprite did not finish cleanly")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--piece", choices=["new", *PIECES], default="new")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--build", action="store_true")
    parser.add_argument("--aseprite", default=os.environ.get("ASEPRITE","aseprite"))
    args = parser.parse_args()
    dest = args.out.expanduser().resolve()
    if dest.exists() or dest.is_relative_to(ROOT):
        parser.error("Choose a new output directory outside this skill")
    if args.piece == "new":
        shutil.copytree(ROOT / "starter", dest)
        source = ROOT / "furniture"
        shutil.copyfile(source/"table/src/afterbloom_iso_paper.gpl", dest/"afterbloom_iso_paper.gpl")
        shutil.copyfile(source/"bed/src/raster.lua", dest/"raster.lua")
        if args.build:
            run(args.aseprite, dest, "build.lua")
    else:
        piece = args.piece
        shutil.copytree(ROOT / "furniture" / piece, dest)
        if args.build:
            run(args.aseprite, dest, "src/" + PIECES[piece] + ".lua")
            for script in ("qa/master_check.lua", "qa/clearance.lua"):
                if (dest / script).is_file():
                    run(args.aseprite, dest, script)
    print(f"Working copy ready: {dest.name}")


if __name__ == "__main__":
    main()
