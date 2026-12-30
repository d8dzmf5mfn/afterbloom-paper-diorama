# Construction workflow

[Download this skill](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-construction.zip) / [Get the complete kit](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip)

Why can a cottage touch a road and still be disconnected? Only shared edges lead back to the plaza. This tiny board gives you a way to reproduce the difference and test that Undo restores the previous network.

![Grid view revealing the connected branch under the roofs, with two green ticks](assets/route.png)

## Start here

Read the [board](assets/board.gd) and [projection helper](assets/iso_grid_math.gd) in a text editor. These scripts are independent of the town renderer. Use stock Godot 4.7.2 to exercise them in a project. Avoid registering the same `IsoGridMath` class twice.

### Trace a short route

Use zero-based logical cells. In the integrated demo press **G** to reveal the network and **Z** to undo.

| From a fresh board | Expected result |
| --- | --- |
| Try a house at (3,4) | Water blocks the footprint. History remains empty. |
| Place a road at (10,8) | It touches the starter corner diagonally. It spends one road but stays outside the connected set. |
| Undo, then place homes at (5,8) and (12,6) | Five homes stand, one is linked and ten roads remain. |
| Lay roads at (10,7), (10,6), (10,5), (10,4) | Two homes link to the plaza. Six roads remain, as in the still. |

The limit and the initial cells belong to a teaching puzzle. Replace those values when adapting the interface for your project.

## Use this skill

Extract [afterbloom-paper-construction.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/afterbloom-paper-construction.zip) or find `skills/afterbloom-paper-construction/` in the kit. Copy the whole `afterbloom-paper-construction` directory to `~/.agents/skills/` for personal use in Codex or `.agents/skills/` in one project. Start a new session. Check that `afterbloom-paper-construction/SKILL.md` is directly inside the chosen skills directory.

> Use `$afterbloom-paper-construction` to explain the diagonal road case and write a regression check.

> Use `$afterbloom-paper-construction` to trace a 2 × 2 erasure from its far corner and verify Undo.

Read the [agent workflow](SKILL.md) for the review steps. The complete replay lives in `godot/tests/run.gd` in the full project. Run `godot --headless --path godot --script res://tests/run.gd` there after the first import.

English edition. The examples use Paper Town’s classic 2D study. The full project is optional and ships in [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/Afterbloom-Paper-Kit.zip) or [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.2.0/PaperTown.zip).


## Licenses

The MIT license applies to `agents/openai.yaml` and the two `.gd` files in `assets/`.

The reference image `assets/route.png` is covered by CC BY 4.0.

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
