# Paper Furniture

[English](SKILL.md) / [日本語](guide.ja.md) / [한국어](guide.ko.md) / [简体中文](guide.zh-CN.md)

![Fireside chair, table and bed at the same scale](references/images/scale.png)

Open [the offline gallery](gallery.html) from an extracted copy to inspect the six studies. The [workshop](references/furniture.md) explains the shared scale, registration, movement, projection and part library. This package contains 24 editable directional masters, their generators and the matching runtime art. It has no dependency on a city save or a game checkout.

## Make a new piece

Use Python 3.10+, Pillow and Aseprite with Lua. The reference build uses Aseprite 1.3.18.6-dev. Set `ASEPRITE` to the application binary if it is outside PATH. Run from this folder.

```sh
python3 -B scripts/workbench.py --out ../bench --build
python3 -B scripts/check_piece.py ../bench
```

Open `../bench/motion.gif` and compare `native.png` with `open.png`. In the new folder edit `design.lua`, then run `aseprite -b --script "$PWD/build.lua"` there to regenerate. The starter emits a new four-view set, a hidden cast layer, registered colour, normal and cast sheets, a timing manifest and synchronized PNG and GIF proofs. The example studies have their own original atlas layouts.

## Study an existing mechanism

```sh
python3 -B scripts/workbench.py --piece window --out ../window --build
```

Choose `chair`, `table`, `cup`, `bed`, `window` or `console`. Omit `--build` to copy the ready-made study without running Aseprite. The command refuses an existing output folder. The original study's source and available master and clearance checks run on the copy. Keep hand edits separately before rerunning builders. The starter checker applies to new workbench pieces only.
