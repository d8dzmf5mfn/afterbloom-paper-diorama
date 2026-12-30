# Paper Town

Place two cottages, then connect all five homes to the gold plaza with at most ten road tiles. The board is a compact example of a design problem that static art can hide. How do players find a free lot under a tree, see where a road leads and tell whether the next edit worked?

[Download Paper Town](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/PaperTown.zip) / [Watch a 19-second solution](proof/PaperTown.mp4)  /  [See the placement preview](proof/placement.png)  /  [Inspect the street plan](proof/plan.png)  /  [View at night](proof/night.png)

![A new 14 by 14 puzzle with a stream, three cottages and the starting plaza](proof/start.png)

## Quick start

Use the standard desktop build of **Godot 4.7.2** with a Forward+ capable graphics driver. Open `godot/project.godot` and press F5, or run these commands from the folder containing this README.

```sh
godot --headless --path godot --import
godot --path godot
```

From a repository checkout, first run `cd examples/PaperTown`. The project contains its runtime art. It runs offline with no plugins, asset packs, accounts, custom engine, Python or Aseprite required for play. The first import generates local editor files. Keep the original folder intact and experiment on a copy.

## Your first street

Select **Cottage** and hover over the grass on the plaza side of the stream. A mint diamond marks a free 2 × 2 site. Click to place it. A red cross marks a blocked placement and the hint gives the reason. Press **G** to see through trees and roofs.

Select **Road** and pave one square at a time. A continuous chain must share edges with the starter road and touch one side of the cottage. Diagonal contact leaves the gold exclamation mark in place. That mark disappears on connection. Grid mode fades the roofs, traces the connected roads in green and marks linked homes with ticks. See the [first four road edits](proof/route.png) midway through a solution. Reach five links to finish. Aim to use fewer tiles on a second attempt.

| Action | Control |
| --- | --- |
| Select road, cottage or eraser | Click a tool or press 1, 2 or 3 |
| Switch between clay and slate cottages | Clay, Slate or V |
| Move the cursor along the two grid axes and place | Arrow keys and Enter |
| Recover your own piece | Erase, then click its footprint |
| Undo the last edit | Undo or Z, up to 64 edits |
| See connections through roofs | Grid or G |
| Unfold the clock | Click the daylight label or press T |
| Cycle light, freeze or resume scenery | Light or L, Freeze or Space |
| Cancel a restart or return to Road | Esc or right-click |
| Start over | Reset then Confirm, or press R twice |

The starter pieces stay fixed. Trees block building. Small flowers, grasses and reeds yield to placed pieces and return after erasure. The stream and its far bank form a protected strip. Nothing is saved between sessions. Freezing the animation leaves editing active. The demo is silent and the UI is in English.

![Five linked homes in the same session at sunset](proof/dusk.png)

## Follow one edit

[Choose Cottage](proof/tray.png)  /  [Preview the lot](proof/placement.png)  /  [Place the house](proof/placed.png)  /  [Undo](proof/undo.png)  /  [Open the clock](proof/clock.png)

The first placement adds a fourth home. Small corner marks close on the lot as it lands and lift outwards on undo. Undo restores the previous graph, sprites, shadows and lamp count. Try the same edit by moving with the arrow keys and pressing Enter.

## How it works

`scenes/main.tscn` boots `scripts/main.gd`. The scene translates a screen position through the inverse canvas transform and the shared isometric projection. The HUD and keyboard call the same actions.

| Boundary | Contract |
| --- | --- |
| [Board](godot/scripts/board.gd) | Call `check(tool, cell)` for a rejection message or an empty string. Call `place(tool, cell, style)` to commit. A flood fill from the plaza updates `reached` and `linked`. Invalid edits leave both history and budget intact. |
| [Placement overlay](godot/scripts/overlay.gd) | Preview the selected footprint. Opaque sprite pixels fade when they cover the cursor. Grid mode draws the connected component and occupied lots. |
| [HUD](godot/scripts/hud.gd) | Emit an action ID and display state from the host. The open tray groups three construction stamps on vellum. Counters and clock sit directly on the page. The clock opens with a reversible tween. Both use the bitmap alphabets and metrics supplied here. |
| [Ground](aseprite/scripts_iso/build_iso_diorama_canvas.lua) | Generate a synthetic meadow, S-curve channel, bed, normal map and masks as one registered plate. The six starter cells are painted into it. Only new roads use individual stamps. |
| [Renderer](godot/scripts/renderer.gd) | Call `sync(board)` after a successful change. It rebuilds the small sorted sprite set and its matching casts and reflections. `lighting(index)` and `pose(frame)` control light and leaf movement. |

The small board favors clarity over scale. Each edit rebuilds the scene objects. A large world would need incremental updates and culling. The tutorial keeps a fixed camera, one goal and two roof styles. Its independent rules do not describe any other game’s simulation or the current 3D project.

Read the [renderer and model guide](BUILD.md) for the five shaders, asset construction and reproducible commands. See [source mapping](SOURCES.md), [verification](#verification) and the [optional music workflow](MUSIC.md).

## Try these prompts

- “Use the Paper Town folder. Replace the road budget with nine tiles and add a test that finds a valid route before changing the layout.”
- “Draw a new porch in the cottage Lua painter. Update the normal and glow pixels, keep the 40,74 anchor fixed and compare day and night at 2×.”
- “Add a button that shows which isolated road segment would connect to the plaza in one move. Keep the solver out of the renderer.”
- “Replace the puzzle with a free-building model that implements the same board interface. Keep the overlay and the five shader passes.”

## Verification

```sh
python3 -B tools/verify.py
godot --headless --path godot --script res://tests/run.gd
```

Only the first command needs Python. The test loads the configured entry scene, exercises projection and placement, injects native viewport input and finishes a nine-road solution. The reference Linux run used Godot 4.7.2, with 283 headless checks and eleven 1280 × 720 Vulkan software-rendered captures. The [linked board](proof/linked.png) and video show scripted play. The film uses fixed animation steps at 12 fps. It is not a performance measurement.

The portable Lua rebuild reproduced the 28 runtime images, both glyph tables and all 50 layers in 14 editable masters. Native Aseprite, macOS Metal, other engine versions, export presets, mobile and controller play remain untested. See [build and verification details](BUILD.md).

## Scope and reuse

This classic 2D technical demonstration combines the public v1.1.0 renderer with selected classic UI details, seven new plant clusters, a synthetic board and neutral controls. It contains no original game simulation, private levels, audio, save data or user information.

## Licenses

The MIT license applies to the `.py`, `.lua`, `.gd`, `.gdshader`, `.godot` and `.tscn` files in this example. CC BY 4.0 covers the `.aseprite` masters, `.gpl` palette, PNGs, `ui_pixel_font_*.json` glyph metrics and silent `proof/PaperTown.mp4`.

The selected artwork and media are © 2026 Banana / Afterbloom Project, licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). You may share and adapt them, including commercially. Give appropriate credit, retain the supplied notices, link to the license and indicate any changes. Do not imply endorsement.

Example credit for an adaptation

> [Afterbloom Paper Diorama v1.2.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/main) by Banana / Afterbloom Project, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes include a recoloured roof.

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
