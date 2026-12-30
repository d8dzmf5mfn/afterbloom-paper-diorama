# Art and models

[Download this skill](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-art.zip) / [Get the complete kit](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip)

Where is the front door at town scale? Use the clay cottage to study how one dark opening, a warm roof and a few window pixels turn a small diamond into a readable building.

![The lit front of the clay cottage beside the central plaza at dusk](assets/dusk.png)

## Start here

Open the [layered cottage](assets/bldg_cottage_algarve.aseprite) in Aseprite, or inspect the three 80 × 80 sheets below in any PNG viewer. Keep the [96-colour palette](assets/afterbloom_iso_paper.gpl) beside your drawing. No engine is needed for this exercise.

| Visible surface | Surface normals | Lit windows |
| --- | --- | --- |
| ![Day colour](assets/bldg_cottage_algarve.png) | ![Surface normals](assets/bldg_cottage_algarve_n.png) | ![Emission mask](assets/bldg_cottage_algarve_emit.png) |

### Try a porch

1. On a copy, trace the 2 × 2 site and fix the bottom anchor at (40,74). Sketch a shallow awning above the door. Leave the silhouette clear of the neighbour’s lot.
2. Update the matching normals for the new roof plane. Keep the glow inside the visible window panes. Export all three sheets at the original size with transparent margins intact.
3. Compare the doorway at 1× and 2×. In the integrated demo, press **L** twice to inspect night lighting. A floating glow usually means one export shifted or an occluded pixel survived.

The master is editable. Changes made by hand will need to be carried into the Lua painter if you want the next scripted rebuild to keep them.

## Use this skill

Extract [afterbloom-paper-art.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-art.zip) or find `skills/afterbloom-paper-art/` in the kit. Copy the whole `afterbloom-paper-art` directory to `~/.agents/skills/` for personal use in Codex or `.agents/skills/` in one project. Start a new session. Check that `afterbloom-paper-art/SKILL.md` is directly inside the chosen skills directory.

> Use `$afterbloom-paper-art` to plan a riverside bakery whose door and oven read at 2×.

> Use `$afterbloom-paper-art` to inspect why a window glows through the roof at night.

Read the [agent workflow](SKILL.md) for the review steps. For procedural changes in the full demo, start with `aseprite/scripts_iso/build_iso_atlantic_cottages.lua` and the finishing stage described in `BUILD.md`.

English edition. The examples use Paper Town’s classic 2D study. The full project is optional and ships in [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip) or [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/PaperTown.zip).


## Licenses

The MIT license applies to `agents/openai.yaml`.

The `.aseprite` master, `.gpl` palette and all PNG files in `assets/` are covered by CC BY 4.0.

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
