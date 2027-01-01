# Paper Earth

[English](SKILL.md) / [日本語](guide.ja.md) / [한국어](guide.ko.md) / [简体中文](guide.zh-CN.md)

![Atlantic hemisphere running in the full terrain viewer](proof/Earth.png)

## Three ways to use the model

| Use | What is included |
| --- | --- |
| [Portable GLB](model/Atlantic.glb) | A unit sphere with 36,480 triangles and one embedded 4096 × 2048 texture. Static, unlit, ocean beyond the Atlantic survey. [Reimported mesh](proof/model.png). |
| [Offline Godot study](proof/offline.png) | The original curved projection and globe shader, animated water, an atmosphere, tilt and a land mask. Land uses a fixed terrain plate. Close views have less detail than the full Atlas. |
| Live Terrain Atlas | A second view of the actual 2D terrain. The original orbit code and relief shader are adapted for the terrain host, including tree depth. The full city simulation and transit systems are outside this viewer. |

The model represents the game's stylized Atlantic. Its continent shapes, scale and placement follow the original map. The GLB is a new export of the terrain surface. Its geometry has no mountain displacement, clouds or city animation.

## Run offline

Use Python 3.10 or newer and Godot 4.8 with Forward+. Run in this skill folder, choosing a fresh output directory. Use `--godot` or `GODOT` to provide a custom executable.

```sh
python3 -B scripts/earth.py --out ../orbit --test --view
```

Click dry land to approach it. Drag to tilt the view. **Z** reverses travel, **Esc** returns to orbit, **Home** restores the original tilt, and **Space** freezes cloud and ocean time. Use `--lang en`, `ja`, `ko` or `zh-CN` for the window hints. The [inverse check](app/checks.gd) projects 49,074 samples over three camera poses and checks both valid and rejected destinations.

To reproduce the static model, run `python3 -B scripts/earth.py --out ../export --glb`. Open `../export/Atlantic.glb` with a glTF viewer. [The exporter](app/export.gd) samples the two registered textures through the same radial transform. The longitude seam and unsurveyed side use ocean. It does not wrap a screenshot around a sphere.

## Test the water and a landing

Use `--pin 114,225` with `--view` for a clickable marker at Alder Brook. The marker is tied to its projected tile. Try clicking it after dragging the globe. **W** toggles the compact viewer's surface highlights. **Space** also pauses the clouds. Neither control moves the bank. [See the eight-second return trip](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/preview/Earth.mp4).

```sh
python3 -B scripts/earth.py --out ../water-proof --film
ffmpeg -framerate 24 -i ../water-proof/frames/orbit-%03d.png -an -map_metadata -1 -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart ../water-proof/orbit.mp4
```

[The capture](app/proof.gd) compares a channel and open water against two patches of land while the camera holds still. Land should remain pixel-identical. Crests change only in water, with less movement at a distance. The source mask follows the actual terrain plates. The compact viewer does not simulate nearby trees in the water. Use the full Atlas to check active river mirrors and falls.

## Connect to the full map

In the [classic skill folder](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/main/skills/afterbloom-paper-diorama), run the following. The first command explicitly downloads the verified terrain data if missing. For offline use place the [data ZIP](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip) beside the classic skill folder and omit `--download`.

```sh
python3 -B scripts/terrain.py --out ../atlas --site alder --download --earth
```

Press **Z** on any Atlantic site. Click land to descend or use Esc to return. The 96 × 96 and smaller valley layouts have no hemisphere. The render target tracks one grid throughout. The camera approaches its settled projection in 2.6 seconds and returns in 1.7 seconds. The [matching sources](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/main/skills/afterbloom-paper-diorama/terrain/godot/scripts/iso/hemisphere) contain the camera, inverse mapping and raised silhouettes.

## Data contract

The compact model uses a 3200 × 1728 plate at one quarter the map's source resolution and a 2048 × 1152 coast field. The land mask has 147,456 bytes, indexed by `row * 384 + column`. Zero is water. The atlas centre is (191.5,191.5) in logical space. Screen-space positions are derived from the current viewport and pose. See [the skill](SKILL.md) for extending the viewer.


## Rebuild the compact inputs

In a fresh full Atlas working folder, run `godot --headless --path godot --import` followed by `godot --path godot --script res://bake_earth.gd -- --site=alder --paused "--out=$PWD/compact"`. This writes the terrain, coast, water coverage and pick grid to a new directory. Copy those four files together into a working copy of the compact project. Use a display-capable renderer for the bake. The two study modes use different zoom limits to respect the available source resolution.
