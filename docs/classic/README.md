# The classic edition

The original `afterbloom-paper-diorama` skill still contains the bank study, moving foliage, traffic, walkers and the four-direction Terrain Atlas viewer. Use this edition for those scenes or the original localized guides. Paper Town runs separately.

[Watch the bank study](../../preview/study.mp4) / [Watch the Tidepost crossing](../../examples/Tidepost/proof/Tidepost.mp4) / [Return to the five skills](../../README.md)

![The original bank study at daylight](../../skills/afterbloom-paper-diorama/references/images/study-day.png)

## Choose one v1.1.0 download

[English](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/afterbloom-paper-diorama-en.zip) / [日本語](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/afterbloom-paper-diorama-ja.zip) / [한국어](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/afterbloom-paper-diorama-ko.zip) / [简体中文](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/afterbloom-paper-diorama-zh-CN.zip)

All four use the same ID. Extract one into the skills directory your host reads. The original Codex guide uses `~/.codex/skills/afterbloom-paper-diorama/`. Keep one copy and start a new session. The five new skill IDs can coexist with it.

> Use `$afterbloom-paper-diorama` to reproduce the bank study at dusk. Compare the tree and its reflected crown in the same frame.

## Run the bank

Use Python 3.10+ and Godot 4.8, as specified by v1.1.0. Run from the extracted legacy skill directory. Use a fresh output directory each time.

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

**M** toggles traffic and walkers, **L** changes lighting, **1–5** change eras and **Space** pauses. For an art rebuild the reference setup used Aseprite 1.3.18.6-dev with Lua and Pillow 12.1.0.

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

[Art direction](../../skills/afterbloom-paper-diorama/references/taste.md) / [Asset making](../../skills/afterbloom-paper-diorama/references/making.md) / [Rendering](../../skills/afterbloom-paper-diorama/references/rendering.md) / [Motion](../../skills/afterbloom-paper-diorama/references/motion.md) / [Play](../../skills/afterbloom-paper-diorama/references/play.md) / [Reproduction](../../skills/afterbloom-paper-diorama/references/reproduction.md)

## Terrain Atlas

Only this viewer needs [Terrain-Data.zip, 413 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip). [Terrain-Art.zip, 239 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Art.zip) is optional for editing. The two archives are shared by all four languages. Keep them compressed, verify the v1.1.0 hashes and copy them beside the legacy skill folder before going offline.

```sh
python3 -B scripts/terrain.py --out ../atlas --data ../Terrain-Data.zip --site valley18 --lang en --view
```

For masters add `--art ../Terrain-Art.zip` and use a fresh output path. Choose `--lang en`, `ja`, `ko` or `zh-CN`. With network access, `--download` can replace `--data ../Terrain-Data.zip`. Use the arrow keys for sites, right-click to turn, scroll to zoom and **W** for winter. [Explore all views](../../skills/afterbloom-paper-diorama/references/terrain.md).

## Tidepost

[Download the original harbour and offline comparison](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Tidepost.zip). Open `comparison/index.html` inside Tidepost or [run the project](../../examples/Tidepost/README.md) in Godot 4.8. The ferry takes six seconds to cross, pauses for two and returns. The project includes 19 editable masters.

The [v1.1.0 release](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/tag/v1.1.0) is pinned so a future release cannot redirect these links. The reference instructions above describe the classic release’s toolchain. The independent Paper Town verification uses stock Godot 4.7.2.
