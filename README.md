**English** · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh-CN.md)

# Afterbloom Paper Diorama

A Codex skill for building 2:1 isometric pixel scenes in Godot. Draw with a 96-colour palette in Aseprite Lua, then bring the scene to life with moving leaves, water, cast shadows, vehicles and residents.

**[Download the skill · English](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/afterbloom-paper-diorama-en.zip)**　[Watch the ferry crossing](examples/Tidepost/proof/Tidepost.mp4)　[Watch the vehicle and NPC study](preview/study.mp4)

![Tidepost — North Spit](examples/Tidepost/proof/dusk.png)

| [Day](examples/Tidepost/proof/day.png) | [Night](examples/Tidepost/proof/night.png) |
| --- | --- |
| ![Day](examples/Tidepost/proof/day.png) | ![Night](examples/Tidepost/proof/night.png) |

## Use the skill

Unzip one language edition. Place the entire `afterbloom-paper-diorama` folder under `~/.codex/skills/` and start a new session. All four editions use the same skill ID, so install one at a time.

> Use `$afterbloom-paper-diorama` to draw one riverside bakery. Show how a player can find the oven and delivery entrance at town zoom.

To try the demo without Codex, run these commands inside the extracted skill folder. Use Python 3.10+ and Godot 4.8. Press **M** for residents and vehicles, **L** for lighting, **1–5** for eras and **Space** to pause.

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

To rebuild 120 PNGs and 41 editable masters from source, add Aseprite with Lua and Pillow. Use a fresh output directory. The reference build used Aseprite 1.3.18.6-dev and Pillow 12.1.0.

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

[Art direction](skills/afterbloom-paper-diorama/references/taste.md) · [Making assets](skills/afterbloom-paper-diorama/references/making.md) · [Rendering](skills/afterbloom-paper-diorama/references/rendering.md) · [Animation](skills/afterbloom-paper-diorama/references/motion.md) · [Play and review](skills/afterbloom-paper-diorama/references/play.md) · [Reproduction](skills/afterbloom-paper-diorama/references/reproduction.md)

## [2D Terrain Atlas](skills/afterbloom-paper-diorama/references/terrain.md)

Each language ZIP includes the terrain engine. Download the shared runtime pack once, or use the command below from the extracted skill. The editable art pack is optional.

[Shared terrain data · 413 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip) · [Editable terrain art · 239 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Art.zip)

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
```

The camera in the original bank study is fixed. The separate terrain viewer supports all four directions. Left and right arrows change sites. Drag with the left mouse button to pan. Right-click to turn 90°, Alt + right-click to turn back, or drag with the middle button. Scroll for 1–4× zoom. Home recentres, L changes the light, W switches winter and Space pauses. Click to inspect a cell or disturb open water.

## [Tidepost — North Spit](examples/Tidepost/README.md)

[Download Tidepost and the offline comparison](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/Tidepost.zip). After extracting the ZIP, open `comparison/index.html` to compare both scenes at the same scale.

An independent agent used this skill to build the harbour above. It drew the island, lighthouse, piers and paddle ferry, and reused the cottages, trees, walk cycle and rendering tools. The 16-second crossing and return use a fixed camera. The example includes 19 editable masters. Run from the repository root.

```sh
godot --headless --path examples/Tidepost/godot --import
godot --path examples/Tidepost/godot
```

## Build the four language editions

The Python standard library is sufficient. The four skill ZIPs, Tidepost.zip and their SHA-256 checksums appear in `dist/`. The instructions, guides and skill labels are localized. Code, console messages and artwork are shared.

```sh
python3 -B tools/package.py
```
