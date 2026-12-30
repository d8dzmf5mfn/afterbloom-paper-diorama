# Terrain and rendering

[Download this skill](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-terrain.zip) / [Get the complete kit](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip)

Follow the stream from the top edge to the cutaway. The grass, riverbed and reflection mask are painted as a single registered landscape, so a bend can cross many diamond-shaped cells.

![Daylight view of the meadow with a continuous curved stream through the island](assets/start.png)

## Start here

Inspect the [layered surface](assets/diorama_canvas.aseprite) in Aseprite or open the PNGs in a viewer that preserves alpha. One 512 × 320 plate covers 14 × 14 cells. Place its origin at (−256,−144) in world pixels. This small example needs no Terrain Atlas download.

| Inspect | Purpose |
| --- | --- |
| [Ground](assets/diorama_ground_day.png) and [normals](assets/diorama_ground_n.png) | Match the grass and cutaway to the same light. |
| [Riverbed](assets/diorama_river_bed.png) and [water mask](assets/diorama_river_mask.png) | Confine the reflection to water along each bend. |
| [Island clip](assets/diorama_island_clip.png) | Keep projected shadows off the paper. |

### Diagnose a bright seam

Overlay the mask on the riverbed with no scaling. Follow both banks at 1×. If the mismatch persists with reflections hidden, inspect the plate origin and exports first. If the mask fits, check the reflected sprite pivot and offscreen viewport transform. After any layout change, regenerate every registered plane from the new curve.

Read the five materials in order of purpose. [Paper](assets/iso_paper_backdrop.gdshader) sits behind the island. [Grade](assets/iso_diorama_grade.gdshader) lights each surface. [Reflection](assets/iso_water_reflection.gdshader) and [shadows](assets/iso_shadow_composite.gdshader) use offscreen images. [Atmosphere](assets/iso_atmosphere_overlay.gdshader) finishes the view.

## Use this skill

Extract [afterbloom-paper-terrain.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-terrain.zip) or find `skills/afterbloom-paper-terrain/` in the kit. Copy the whole `afterbloom-paper-terrain` directory to `~/.agents/skills/` for personal use in Codex or `.agents/skills/` in one project. Start a new session. Check that `afterbloom-paper-terrain/SKILL.md` is directly inside the chosen skills directory.

> Use `$afterbloom-paper-terrain` to diagnose a pale stripe along the supplied stream at 2×.

> Use `$afterbloom-paper-terrain` to plan a new bank bend while keeping the editable lots dry.

Read the [agent workflow](SKILL.md) for the review steps. To run the five passes together, open the integrated demo in Godot 4.7.2 Forward+. Its `godot/scripts/renderer.gd` binds textures and viewports. The separate legacy Terrain Atlas uses Godot 4.8 and its own shared data.

English edition. The examples use Paper Town’s classic 2D study. The full project is optional and ships in [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip) or [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/PaperTown.zip).


## Licenses

The MIT license applies to `agents/openai.yaml` and the five `.gdshader` files in `assets/`.

The `.aseprite` master and PNG files in `assets/` are covered by CC BY 4.0.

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
