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


## Licenses

The MIT license applies to `agents/openai.yaml`, `gallery.html` and the `.py` and `.lua` files.

The `.aseprite` masters, `.gpl` palettes, PNG and GIF files, and sprite `*.json` manifests are covered by CC BY 4.0.

The selected artwork and media are © 2026 Banana / Afterbloom Project, licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). You may share and adapt them, including commercially. Give appropriate credit, retain the supplied notices, link to the license and indicate any changes. Do not imply endorsement.

Example credit for an adaptation

> [Afterbloom Paper Diorama v1.4.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/main) by Banana / Afterbloom Project, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes include a recoloured quilt.

Describe your actual changes or omit the last sentence for an unchanged copy.

These grants cover only the specified release files. They grant no trademark rights and do not cover the private game, other prototypes, soundtrack, third-party work or unrelated files. Existing release archives retain their own terms. [Full scope and attribution](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/docs/verification.md#licenses).

<details>
<summary>Full MIT notice for the software listed above</summary>

```text
MIT License

Copyright (c) 2026 Banana / Afterbloom Project

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

</details>
