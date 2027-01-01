# Build and verify the distribution

Run these commands in a clean copy of the repository with Python 3.10 or later. The two tools use only the standard library. They do not fetch dependencies or publish files. Use an empty `dist/` directory so old builds cannot be mistaken for current ones.

```sh
python3 -B tools/package.py
python3 -B tools/check_packages.py dist --legacy
```

Open `dist/README.md` for a local index. Share a skill as its entire ZIP. The Natural Wonders source folder reads shared dependencies from the checkout. Use its ZIP when installing separately.

## What the builder writes

| Output | Contents |
| --- | --- |
| `afterbloom-paper-{art,terrain,ui,construction,music,wonders,earth,furniture}.zip` | Eight separate ZIPs. Each has one named folder with a landing README, SKILL.md, agent metadata, local references and a checksum file. |
| `PaperTown.zip` | Self-contained example. Unpack and follow [the game guide](../examples/PaperTown/README.md). |
| `Afterbloom-Paper-Kit.zip` | [Kit instructions](kit/README.md), the eight skill folders, one identical copy of the example and a combined manifest. |
| `Paper-Kit.sha256` | SHA-256 values of the ten ZIPs. |
| `afterbloom-paper-diorama-{en,ja,ko,zh-CN}.zip` and `Tidepost.zip` | The five existing local builds. The four translations share a single legacy ID. |
| `SHA256SUMS` | Original seven entries, including the two separately hosted [classic terrain packs](classic/README.md). |

`tools/paper_kit.py` lists the allowed module files. Each Paper Town copy must match the corresponding entry in Paper Town’s source inventory. If a mirror changes, check [its origin](../examples/PaperTown/SOURCES.md) before changing the asset or inventory. The kit’s README rewrites source links to point into its own folders. Every new ZIP uses sorted paths, a fixed timestamp and DEFLATE level 9. Archive bytes may vary between compressor versions. Compare decoded assets and file manifests when changing toolchains.

The [v1.4.0 tracked download checksum file](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/SHA256SUMS) lists the published v1.4.0 archives. Those archives are unchanged. A rebuild from the current source tree includes later license notices and will not match that published list. Save the published file as `Paper-Kit.sha256` to check the tracked downloads. In a source build, `dist/SHA256SUMS` remains the separate legacy list.

## Check without a checkout

Copy just the ten ZIPs, `Paper-Kit.sha256` and [check_packages.py](../tools/check_packages.py) into an empty folder. From that folder run the following command.

```sh
python3 -B check_packages.py .
```

The checker verifies the ZIP hashes, names and CRCs, extracts into temporary directories, checks all internal manifests, resolves local Markdown links and compares the skill and example files against the combined kit. It also checks the skill IDs, required metadata and text-only music contents. With `--legacy`, keep the generated classic ZIPs, `README.md` and `SHA256SUMS` alongside the ten ZIPs. The two external Atlas archives are checked only when supplied. A checksum can detect local changes. It does not authenticate a publisher.

## Earth and furniture

Both folders contain a sorted inventory of their own dependencies. Packaging verifies those hashes and their archive checker compares the standalone files against the combined kit. Follow the [Earth instructions](../skills/afterbloom-paper-earth/README.md) to run the inverse projection checks or regenerate the GLB. [Paper Furniture](../skills/afterbloom-paper-furniture/README.md) explains the independent Aseprite builds. Verify each study on a fresh copy. Master geometry checks and human visual review answer different questions.

## Check Natural Wonders separately

Follow [the workshop](../skills/afterbloom-paper-wonders/README.md) from the standalone folder, complete checkout or kit. Build both recipes in new output folders. The classic control verifies all sixteen decoded image hashes and four anchors. Use `--verify` in the generated projects for native timing and sheet registration. Compare captures on the same driver. These checks do not measure visual quality.

The source index lists ten files reused from the repository. The packager checks their digests and supplies the exact files under `shared/` in both ZIPs. The checker also compares each copy to the index. The twenty-five local shore files can be re-extracted with the optional, verified v1.1.0 Terrain-Data pack. No Atlas download is needed to author the relief.

### Other classic studies

The classic Atlas already contains twenty sites. The following paths under [the pinned Atlas](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/484984f07b6183db41dae9989a263ab598e8f937/skills/afterbloom-paper-diorama/terrain) identify existing techniques for further study. Only the fjord is an independent recipe workshop.

| Study | Painter under `aseprite/atlantic/` | Runtime under `godot/scripts/iso/` |
| --- | --- | --- |
| Fjord | `fjord/build.lua`, `fjord/fjord_sources.lua` | `iso_fjord_view.gd` |
| Iguazú | `iguazu/basin.lua`, `iguazu/curtains.lua` | `iso_iguazu.gd`, `iso_animated_basin.gd` |
| Andean headwaters | `andes/andes.lua`, `andes/rapids.lua` | `iso_andes.gd` |
| Grand Canyon | `grand_canyon/relief.lua`, `grand_canyon/plates.lua` | `iso_grand_canyon.gd`, `iso_canyon_fit.gd` |
| Canadian Shield | `canadian_shield/build.lua`, `canadian_shield/brook_edge.lua` | `iso_canadian_shield.gd` |
| Amazon and Mississippi | `amazon/current.lua`, `mississippi/floodplain.lua` | `iso_amazon.gd`, `iso_mississippi.gd` |
| Saltwind Inlet | `saltwind/littoral.lua`, `saltwind/surf.lua` | `iso_saltwind.gd` |

## Check the game separately

Open the extracted `PaperTown/` folder or the kit’s `examples/PaperTown/`. Run the following commands there with the official Godot 4.7.2 desktop build.

```sh
python3 -B tools/verify.py
godot --headless --path godot --import
godot --headless --path godot --script res://tests/run.gd
godot --path godot
```

Try **G**, **Z** and **L**. Inspect the door, street, bank and construction hint at 1280 × 720. [BUILD.md](../examples/PaperTown/BUILD.md) covers the optional Lua 5.4.7, Python 3.12.14, Pillow 13.0.0 and FFmpeg 7.1.5 workflows. None is needed to play in the editor.

## Limits

The reference Linux build used stock Godot 4.7.2 Forward+ with software Vulkan. Its 283 headless checks, 305 still-capture checks and 739 replay checks include overlapping assertions. The film uses a fixed 12 fps timeline. These results do not measure live frame rate or certify the visuals on other drivers. Native Aseprite, hardware GPUs, exported binaries, host discovery in different agent clients and non-English game UI remain unverified. The classic examples retain their separate Godot 4.8 instructions.

The new archives include English instructions and selected 2D technical samples. No music recordings, private gameplay, production world, account or remote server is required.


## Licenses

The sixth skill, [Natural Wonders](../skills/afterbloom-paper-wonders/LICENSES.md), has its own scope for the workshop software, selected classic files and local artwork. Its notice travels with each generated project. The table below covers the original five skills, the packaging tools and Paper Town, including identical files in v1.3.0, and the listed Earth and furniture files.

The following paths identify the software and visual material covered by this release. Each scope also applies to the identical files in the corresponding v1.2.0 ZIPs. The five skill folders are `skills/afterbloom-paper-art/`, `skills/afterbloom-paper-terrain/`, `skills/afterbloom-paper-ui/`, `skills/afterbloom-paper-construction/` and `skills/afterbloom-paper-music/`.

| License | Files covered |
| --- | --- |
| MIT | `tools/package.py`, `tools/paper_kit.py` and `tools/check_packages.py`. Under `examples/PaperTown/`, all `.py`, `.lua`, `.gd`, `.gdshader`, `.godot` and `.tscn` files. In the five skill folders, `agents/openai.yaml` and the `.gd` and `.gdshader` files in `assets/`. In `skills/afterbloom-paper-earth/`, `agents/openai.yaml`, `scripts/earth.py`, `app/project.template` and the `.gd`, `.gdshader` and `.tscn` files in `app/`. In `skills/afterbloom-paper-furniture/`, `agents/openai.yaml`, `gallery.html` and the `.py` and `.lua` files. |
| CC BY 4.0 | Under `examples/PaperTown/` and the five skill folders, the selected `.aseprite` masters, `.png` images and maps, `.gpl` palettes, `ui_pixel_font_*.json` glyph metrics and `proof/PaperTown.mp4`. Under `skills/afterbloom-paper-furniture/`, the selected `.aseprite` masters, `.png` images, `.gif` animations, `.gpl` palettes and sprite `*.json` manifests. |

The Earth compact inputs `app/plate.png`, `app/coast.png`, `app/water.png` and `app/land.bin` are baked from the classic Terrain Atlas. `model/Atlantic.glb` samples those plates. The proof images `proof/Earth.png`, `proof/offline.png` and `proof/model.png`, and `preview/Earth.mp4`, depict that same Atlas terrain. The live Atlas uses the separately hosted [v1.1.0 Terrain-Data](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip) pack. `--download` can fetch that pack at build time. This repository does not state a license for Terrain-Data or Terrain-Art. Those packs, the Earth files listed in this paragraph, and any data downloaded at build time are excluded from the MIT and CC BY 4.0 grants and keep their original terms.

The selected artwork and media are © 2026 Banana / Afterbloom Project, licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). You may share and adapt them, including commercially. Give appropriate credit, retain the supplied notices, link to the license and indicate any changes. Do not imply endorsement.

Example credit for an adaptation

> [Afterbloom Paper Diorama v1.2.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/main) by Banana / Afterbloom Project, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes include a recoloured roof.

Describe your actual changes or omit the last sentence for an unchanged copy.

These grants cover only the specified release files. They grant no trademark rights and do not cover the private game, other prototypes, soundtrack, third-party work or unrelated files. Existing release archives retain their own terms. This release does not relicense the legacy skill, bank, Tidepost or shared Terrain Atlas packs as a whole. The Earth files baked from or capturing that Atlas remain outside these grants. The text-only music guide includes no music rights.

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
