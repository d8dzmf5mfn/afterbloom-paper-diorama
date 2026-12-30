# Natural Wonders | Fjord Workshop

Change the height of two opposing ridges and see where seven streams hit the water. This workshop turns the classic Geiranger painter into a small, rebuildable Godot project. Two recipes share one shoreline. The full Atlas is optional.

![Saddle, turn 3 at frame 13, rendered in Godot](saddle.png)

**[Agent guide](SKILL.md)** / **[Classic recipe](recipes/classic.json)** / **[Saddle recipe](recipes/saddle.json)** / **[License and credit](LICENSES.md)**

## First render

Use the standalone ZIP, its identical folder in the kit, or the complete source checkout. The ZIPs carry ten shared files. The checkout reads them in place. If installing a single skill, copy the unpacked ZIP folder into your host’s skills directory. Run these commands from the workshop folder and choose a fresh writable output path.

The tested offline toolchain uses Python 3.12.14 with Pillow 13.0.0, Lua 5.4.7 and stock Godot 4.7.2 desktop with Forward+ on Linux. Use Python 3.10 or newer. If needed, install Pillow first with `python3 -m pip install Pillow==13.0.0` on Python 3.12. Use `--lua lua` if your Lua 5.4 command is named `lua`. No editor plugin or Aseprite installation is required.

```sh
python3 -B scripts/workshop.py --recipe recipes/saddle.json --out ../Saddle
godot --headless --path ../Saddle --import
godot --headless --path ../Saddle -- --verify
godot --path ../Saddle
```

Turn with **← / →**, freeze the spray with **Space**, switch daylight and dusk with **L** and compare the mirror with **M**. The project opens at the last generated angle. For a quick one-view study, append `--turn 3` to the build command and choose a new output folder.

## Sculpt a variant

1. Run `python3 -B scripts/workshop.py --out ../Classic`. The control checks the decoded RGBA of sixteen maps and all four anchors against [the recorded reference](reference.json).
2. Copy `recipes/saddle.json` to `../mine.json`. For a lower, quieter far wall in turn 3, try `north_height` of 0.86 and set the third value in `north_widths` to 8. Leave the opposing wall unchanged so you can see the effect of each edit.
3. Run `python3 -B scripts/workshop.py --recipe ../mine.json --out ../Mine --view`. Compare turns 0 and 3 for the north face, 1 and 2 for the south. Inspect the lip before thickening the spray. Keep the control recipe intact.

| Field | Accepted values | What moves |
| --- | --- | --- |
| `north_height`, `south_height` | 0.84–1.12 | Each measured crest before the joint and shelf pass |
| `fracture_scale` | 0.70–1.25 | Gneiss breaks within a face |
| `pine_bias` | −0.30–0.30 | Threshold for cliff groves |
| `north_widths`, `south_widths` | Seven integers each, 2–10 | Stream thickness and projection of each impact |

## How the pieces meet

The [builder](scripts/workshop.py) checks ten [pinned files](inputs.json) and instruments a temporary copy of the original painter. The [portable Lua adapter](scripts/portable.lua) uses the Paper Town raster library. It exports PNGs. The optional `--aseprite /path/to/aseprite` branch invokes the original layered export and has not been tested here.

| Stage | Data passed to the next step |
| --- | --- |
| Follow the bank | Smooth the two boundaries of a 30-column, 284-cell wet corridor. Measure distance outwards from each edge at 16 samples per tile. Raise the crest, cut joints, add shelves and group pines on the resulting field. |
| Export relief | `art/height.png` is a 480 × 640 unsigned 16-bit field. Pixel (0,0) is local (a,b) = (−239,−319). Divide samples by 256 for elevation in projected pixels. Zero includes empty space. |
| Project each turn N | Quarter-turn (a−b,a+b), halve the second coordinate and subtract elevation. Place the result at (480,310) on a 960 × 600 canvas. `rockN.png`, `rockN_n.png` and `reflectionN.png` share this origin. Mirror the far wall below its own waterline. |
| Trace the falls | `jetsN.csv` lists the along-bank sample, width, lip and impact in origin-relative pixels. Draw the path, foam and reflected streaks together. `fallsN.png` holds 24 horizontal frames at 24 fps. Read the top-left offset from `pinN.json`. Wider spray uses a padded 320² frame in place of the original 256² frame. |
| Light and compose | The [Godot host](example/inlet.gd) groups the bed, masked water, land, cast shadows, rock, falls and shoreline pines. It uses the classic grade, shadow and water shaders. Red-channel distance scales the local water optics. The camera magnifies by an integer 2×. |

To use a new coast, rebuild the bank survey, land, normals, channel mask, river bed, distance field and corresponding view anchors together. This exercise fixes those planes and uses resting tree sprites. It does not generate a world, seasons or a fluid simulation.

## Check your result

The builder checks each bank’s seven widths, downward paths, impacts inside the channel mask, frame registration and 24 distinct phases per angle. The native check steps through two cycles. For captures, run the following from a real display with a 1600 × 900 viewport. Look for a clean waterline, visible rock under the spray, and continuity across the last and first frames.

```sh
mkdir ../stills
godot --path ../Saddle -- --verify --capture="$(cd ../stills && pwd)"
```

**For maintainers.** The [classic Atlas](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/484984f07b6183db41dae9989a263ab598e8f937/skills/afterbloom-paper-diorama/terrain) already contains the original fjord study and 19 other views. To reproduce the small shoreline selection, assemble v1.1.0 Terrain-Data using its `scripts/terrain.py` utility. Verify the archive SHA-256 `63c5bb0ca124b5bf870085c476ddbeb942160dd27ce9fd11e5a4f3b877d8cb0d` and its member manifest. Run `python3 -B scripts/shore.py /path/to/assembled-atlas ../shore-check`. The [extractor](scripts/shore.py) joins registered local plates without scaling and takes one pose from each pine sheet. The separate Terrain-Art pack is unnecessary.
