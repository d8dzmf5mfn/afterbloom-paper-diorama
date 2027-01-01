**English** / [日本語](README.ja.md) / [한국어](README.ko.md) / [简体中文](README.zh-CN.md)

# Afterbloom Paper Diorama

Build a tiny isometric town in Godot. Start with a cottage, trace a river through the grass, then lay a road and watch the windows light up at dusk. Eight independent skills take you from the first pixel to a playable scene.

This takes a lot of my time, so if you like it, please leave a ⭐. I would be thankful for that.

**[Download the kit](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip)**　/　[Watch 19 seconds of play](examples/PaperTown/proof/PaperTown.mp4)　/　[Explore the eight-skill kit](docs/kit/README.md)　/　[Find the original v1.1.0 edition](docs/classic/README.md)

![Paper Town at dusk with five cottages linked to a central plaza beside the stream](examples/PaperTown/proof/dusk.png)

## [Paper Earth](skills/afterbloom-paper-earth/README.md) / [Paper Furniture](skills/afterbloom-paper-furniture/README.md)

Open [the textured Earth model](skills/afterbloom-paper-earth/model/Atlantic.glb), or try the interactive hemisphere with the original map projection. The offline globe covers the game’s Atlantic region. The furniture workshop includes six studies, 24 layered masters and an Aseprite Lua workbench for new designs.

| [Paper Earth](skills/afterbloom-paper-earth/README.md) | [Paper Furniture](skills/afterbloom-paper-furniture/README.md) |
| --- | --- |
| ![Paper Earth](skills/afterbloom-paper-earth/proof/Earth.png) | ![Paper Furniture](skills/afterbloom-paper-furniture/references/images/quilt.gif) |

[Watch the globe-to-river flight](preview/Earth.mp4) · [Blind comparison of the three desks](docs/field-test/README.md) · [Atlantic.glb](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/skills/afterbloom-paper-earth/model/Atlantic.glb)

From the classic skill folder, use `python3 -B scripts/terrain.py --out ../atlas --download --earth` to fly above the live Atlantic. Press Z to switch views. The separate Earth workshop works offline. For animated furniture use `$afterbloom-paper-furniture`.

## Play Paper Town

Open `examples/PaperTown/godot/project.godot` in **Godot 4.7.2** with Forward+ and press **F5**. The textures are included. Play offline without an agent, plugins or extra packs. From the repository or kit root, you can also run these commands.

```sh
godot --headless --path examples/PaperTown/godot --import
godot --path examples/PaperTown/godot
```

Select **Cottage** and place two homes beside the stream. Choose **Road** to link all five homes to the gold plaza with at most ten tiles. Diagonals do not count. **G** reveals the route beneath the roofs, **Z** undoes an edit and **L** changes the light. [See the first four road tiles](examples/PaperTown/proof/route.png) or [open the controls](examples/PaperTown/README.md).

| Daylight before building | Lamplight after the last road |
| --- | --- |
| ![Daylight before building](examples/PaperTown/proof/start.png) | ![Lamplight after the last road](examples/PaperTown/proof/night.png) |

## Shape a fjord in four views

The classic Atlas already includes Fjord Falls. The [Natural Wonders workshop](skills/afterbloom-paper-wonders/README.md) lets you rebuild it from a recipe, compare two skylines and export a height map and waterfall coordinates. Use Python, Pillow, Lua 5.4 and Godot 4.7.2. It runs offline without the full Atlas. For individual installation, unpack the workshop ZIP so the shared sources travel with it.

![Shape a fjord in four views](skills/afterbloom-paper-wonders/saddle.png)

## Choose your workshop

**All eight** — [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip) includes eight independent skill folders and one copy of Paper Town. **Just play** — choose [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/PaperTown.zip). **One topic** — open a guide below or extract its standalone ZIP.

| Guide | What you can try offline | Individual ZIP |
| --- | --- | --- |
| [Paper Earth](skills/afterbloom-paper-earth/README.md) | Explore the globe offline or export a textured GLB. | [afterbloom-paper-earth.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-earth.zip) |
| [Paper Furniture](skills/afterbloom-paper-furniture/README.md) | Design a new piece and animate it from four angles. | [afterbloom-paper-furniture.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-furniture.zip) |
| [Art and models](skills/afterbloom-paper-art/README.md) | Edit a layered cottage and align its colour, normal and glow maps. | [afterbloom-paper-art.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-art.zip) |
| [Terrain and rendering](skills/afterbloom-paper-terrain/README.md) | Inspect a continuous bank, five registered surfaces and five shaders. | [afterbloom-paper-terrain.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-terrain.zip) |
| [Natural Wonders](skills/afterbloom-paper-wonders/README.md) | Lower one ridge, widen a stream and watch its reflection move. | [afterbloom-paper-wonders.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-wonders.zip) |
| [UI and interaction](skills/afterbloom-paper-ui/README.md) | Read the bitmap tray, inspect glyph spacing and reverse a clock animation. | [afterbloom-paper-ui.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-ui.zip) |
| [Construction workflow](skills/afterbloom-paper-construction/README.md) | Test a blocked site, diagnose a missing link and restore a road. | [afterbloom-paper-construction.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-construction.zip) |
| [Music production](skills/afterbloom-paper-music/README.md) | Write an original loop brief and plan a crossfade. Text only. | [afterbloom-paper-music.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-music.zip) |

[Verify the ten ZIPs](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/SHA256SUMS) / [v1.4.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/CHANGELOG.md)

## Install in Codex

Copy the folders you want from `skills/` into `~/.agents/skills/` for yourself or `.agents/skills/` in a project. A single ZIP contains the skill folder directly. Keep `SKILL.md` immediately inside its named folder. If your host already reads `~/.codex/skills/`, use that location once. Start a new session.

> Use `$afterbloom-paper-art` to sketch a bakery for a 2 × 2 lot. Keep the front door readable at 2× and show which windows should glow at night.

The two new workshops include four-language quick starts. The detailed code guides and Paper Town UI use English.

## How one click reaches the screen

The tray selects a tool. The host turns the pointer into a grid cell. The board checks the complete footprint and updates the connected streets. The renderer refreshes models, shadows, lamps and reflections. Trace one edit from [preview](examples/PaperTown/proof/placement.png) to [placement](examples/PaperTown/proof/placed.png) and [undo](examples/PaperTown/proof/undo.png).

[Rebuild the art](examples/PaperTown/BUILD.md) / [Trace every source](examples/PaperTown/SOURCES.md) / [What changed](CHANGELOG.md)

## Build and check the downloads

Use Python 3.10+ from the repository root. Packaging and archive checks use only the standard library.

```sh
python3 -B tools/package.py
python3 -B tools/check_packages.py dist --legacy
```

Paper Town’s Linux reference run reproduced 14 editable masters and 28 runtime sheets, passed 283 headless checks and matched 11 native frames on the same software Vulkan driver. Hardware performance and native Aseprite remain unverified. [Test instructions and limits](docs/verification.md)

## Already using v1.1.0?

Keep your existing `afterbloom-paper-diorama` installation. The four legacy languages share one ID. Use one edition at a time. The original bank, Terrain Atlas and Tidepost target Godot 4.8. Only the Atlas needs the separate Terrain-Data archive. Terrain-Art is optional.

[Classic English ZIP](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.4.0/afterbloom-paper-diorama-en.zip) / [Terrain Atlas](skills/afterbloom-paper-diorama/references/terrain.md) / [Tidepost](examples/Tidepost/README.md) / [Vehicles and walkers](preview/study.mp4)

The bank artwork, Atlas techniques, cottage models and shader programs come from the classic workflow. Paper Town adds a small construction puzzle with original rules. It includes no production simulation, private maps, soundtrack or newer prototype. [MIT for the listed code](docs/verification.md#licenses) and [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) for the selected art and media. Credit Banana / Afterbloom Project and describe changes.
