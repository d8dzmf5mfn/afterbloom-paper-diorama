# Can a smaller model build a piece from the workshop?

The brief was the same throughout the comparison.

> Design one original cottage writing desk with a working drawer, a clear space for the sitter's knees, and a distinctive maker's detail. Show all four rotations and reversible motion before integration.

![Left to right, first Luna desk, final Luna desk and Astra reference. Each drawer is open.](desks.png)

| Left | Centre | Right |
| --- | --- | --- |
| [GPT-5.6 Luna, original instructions](first.gif) | [GPT-5.6 Luna, revised workshop](final.gif) | [GPT-6.3 Astra, original instructions](reference.gif) |

[Compare the same three pieces in all four directions](angles.png). The stills use the original pixels at a common integer scale, with the same paper colour, cast opacity and floor alignment. Each moving proof retains its own timing and display size.

## What the test changed

The two initial artists had separate folders, no shared dialogue, the same source examples and a short furniture guide. The artists could see the furniture examples. They could not see each other's designs. The new exercises used fresh agents and revised copies of the workshop. This tests the whole working method, including the reusable code. It cannot isolate the effect of prompt wording alone.

The first Luna result looked like a low table. The top sat at 25 units and the mechanism occupied the middle. The stronger reference separated the writing area from the drawer, gave the back an identifiable crest and used the open drawer to reveal stationery.

Three intermediate Luna attempts exposed further issues. A working animation can still cross a post, a post can stop short of its rail, and a drawer can have no support. The revisions added a common projection, joined frames, automatic runners, a tray with real sides, optional knee clearance and layer visibility checks. The instructions also ask for a clear work surface, an object showing its purpose, and a detail that remains legible after rotation.

The last Luna run used the packaged starter unchanged apart from [its own design](design.lua). A 40-unit surface, an offset sliding box, turned legs, an inlaid writing surface and an ink vessel made the purpose clearer. The four masters contain 17 poses each. The drawer is visible from two directions and covered by the case from the other two. The 32-frame review returns through the same poses. The reference still gives the carving and open drawer more character. This is one brief and a visual judgement, with no general claim of equal performance.

## Reproduce the final desk

From the repository root, use a new folder. Python 3.10+, Pillow and Aseprite with Lua are required.

```sh
python3 -B skills/afterbloom-paper-furniture/scripts/workbench.py --out ../desk
cp docs/field-test/design.lua ../desk/design.lua
aseprite -b --script "$PWD/../desk/build.lua"
python3 -B skills/afterbloom-paper-furniture/scripts/check_piece.py ../desk
```

The example stays outside the test skill. For an independent repeat, provide a new brief, only the standalone ZIP, and the same time and tools for both artists. Compare silhouette, clearance, direction changes, authoring layers and registration at equal pixel pitch.

## Earth and water

A separate GPT-5.6 Luna trial selected an inland cell at (278,199). It projected the tile in two camera poses and recovered that same cell after tilt. A click in space returned no destination. The compact viewer now includes a visible pin option. [Replay the independent Earth tools](../../skills/afterbloom-paper-earth/README.md).

On the live Atlas, the flight test uses three water targets, four land targets, all four orientations, interrupted travel, a landing and return. Geographic stability is checked at sea level. Raised surfaces have parallax and are tested independently by inverse projection and picking. Run this after importing an assembled Atlas.

```sh
godot --headless --path godot --script res://flight_check.gd -- --site=alder --earth --paused
```

The 82 checks passed on Godot 4.8. The offline globe had 49,074 inverse samples and three moving-water comparisons. In the [native flight](../../preview/Earth.mp4), the sampled channel and offshore water changed while the sampled forest and meadow remained fixed during the stationary close-up. The video is a fixed-step capture, not a live frame-rate measurement.
