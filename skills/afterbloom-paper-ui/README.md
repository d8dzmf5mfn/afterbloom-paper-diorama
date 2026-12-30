# UI and interaction

[Download this skill](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-ui.zip) / [Get the complete kit](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip)

Can you tell which tool is selected, whether Undo is available and what your next click will do? This tray answers all three while keeping the buildings visible.

![Clay cottage tool selected on the bottom tray with Undo faded and counters on bare paper](assets/tray.png)

## Start here

Open the still at 1280 × 720. Compare the [three miniature tool stamps](assets/ui_tools.png) with their [layered master](assets/ui_tools.aseprite). Inspect the [bitmap alphabet](assets/ui_pixel_font_reg.png) and [glyph metrics](assets/ui_pixel_font_reg.json). A PNG viewer and text editor are sufficient for the audit.

### Walk through one action

| State | What a player should see |
| --- | --- |
| Choose Cottage | The stamp stays readable. A short rule grows under the label and the hint describes a 2 × 2 lot. |
| Hover the river | The cursor marks a rejection. The message gives a reason. The road count stays unchanged. |
| Place, then Undo | Corner ticks settle on placement and lift away on removal. Undo fades when the history is empty. |

The top row needs no panel. The open tray uses 512 × 110 pixels of vellum. Its regular letters use integer positions, a native 1× face and 478 pixels for the hint. The larger counters use the demo’s separate bold face.

Compare the [clock state](assets/iso_hud_shelf_state.gd) with the [motion helper](assets/iso_tray_motion.gd). One stores the target and the other animates the current position. Open and close quickly to check that the clock reverses without jumping.

## Use this skill

Extract [afterbloom-paper-ui.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-ui.zip) or find `skills/afterbloom-paper-ui/` in the kit. Copy the whole `afterbloom-paper-ui` directory to `~/.agents/skills/` for personal use in Codex or `.agents/skills/` in one project. Start a new session. Check that `afterbloom-paper-ui/SKILL.md` is directly inside the chosen skills directory.

> Use `$afterbloom-paper-ui` to audit the initial tray for tool selection and disabled Undo.

> Use `$afterbloom-paper-ui` to fit a shorter blocked-site hint into the 478-pixel line.

Read the [agent workflow](SKILL.md) for the review steps. In the full demo, inspect `godot/scripts/hud.gd`, then follow actions into `godot/scripts/main.gd`. The standalone clock helpers require a Godot 4 host for playback.

English edition. The examples use Paper Town’s classic 2D study. The full project is optional and ships in [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip) or [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/PaperTown.zip).


## Licenses

The MIT license applies to `agents/openai.yaml` and the two `.gd` files in `assets/`.

The `.aseprite` master, PNG files and `ui_pixel_font_reg.json` metrics in `assets/` are covered by CC BY 4.0.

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
