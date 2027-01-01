# Afterbloom Paper Kit

**Eight independent skills and one playable town.** Start with any folder. The examples work offline, and you can inspect every workshop without installing an agent.

[Download the complete kit](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip) / [Watch the silent 19-second solution](../../examples/PaperTown/proof/PaperTown.mp4) / [Open the game guide](../../examples/PaperTown/README.md)

![Paper Town in daylight](../../examples/PaperTown/proof/start.png)

## Pick a skill

| Folder and guide | First exercise |
| --- | --- |
| [afterbloom-paper-art](../../skills/afterbloom-paper-art/README.md) | Change a porch without moving the window glow. |
| [afterbloom-paper-terrain](../../skills/afterbloom-paper-terrain/README.md) | Trace a reflection seam along the bank. |
| [afterbloom-paper-wonders](../../skills/afterbloom-paper-wonders/README.md) | Carve two ridges and register seven animated waterfalls in four views. |
| [afterbloom-paper-ui](../../skills/afterbloom-paper-ui/README.md) | Distinguish selection from disabled Undo. |
| [afterbloom-paper-construction](../../skills/afterbloom-paper-construction/README.md) | Link two homes along four new road cells. |
| [afterbloom-paper-music](../../skills/afterbloom-paper-music/README.md) | Plan a 48-second loop and a reversible transition in text. |
| [afterbloom-paper-earth](../../skills/afterbloom-paper-earth/README.md) | Tilt the Atlantic globe, pick land or open the textured GLB. |
| [afterbloom-paper-furniture](../../skills/afterbloom-paper-furniture/README.md) | Study six pieces, then build a new mechanism in four directions. |

## Install one or all eight

1. Extract `Afterbloom-Paper-Kit.zip`. Each folder inside `skills/` is a complete skill. A single-skill ZIP opens directly to one such folder.
2. For Codex, copy the selected folders into `~/.agents/skills/` for personal use or `.agents/skills/` at your project root. A host already configured for `~/.codex/skills/` can use that directory instead. Use one discovery location and retain the folder names. Avoid overwriting custom versions.
3. Check for a path such as `~/.agents/skills/afterbloom-paper-art/SKILL.md`. Do not add another `skills/` level. Keep the `examples/` folder in a writable workspace. Start a new session and try the prompt below.

> Use `$afterbloom-paper-art` to plan a porch for the clay cottage. Mark its anchor and the pixels where the window glow must stop.

For other hosts that read agent skills, follow that host’s folder convention. The guides also work as standalone Markdown. Automatic discovery in third-party clients has not been tested.

## Build a fjord offline

From the kit root, enter `skills/afterbloom-paper-wonders`. Run `python3 -B scripts/workshop.py --recipe recipes/saddle.json --out ../../../Saddle --view` with Python 3.12, Pillow 13, Lua 5.4 and Godot 4.7.2 installed. The ten shared inputs and local shore planes are included. See [Natural Wonders](../../skills/afterbloom-paper-wonders/README.md) for controls, tests and credits.

## Play offline

Open `examples/PaperTown/godot/project.godot` in the standard Godot 4.7.2 desktop editor with Forward+ and press **F5**. Choose Cottage and click two clear lots, then use Road to connect all five homes to the plaza. **G** reveals the network, **Z** undoes an edit and **L** changes the light. Nothing is saved between sessions.

From the kit root you can verify the sample with these commands. The game runs without Python or drawing software.

```sh
cd examples/PaperTown
python3 -B tools/verify.py
godot --headless --path godot --import
godot --headless --path godot --script res://tests/run.gd
```

See [BUILD.md](../../examples/PaperTown/BUILD.md) for the ten-stage art rebuild and native capture steps. The [source map](../../examples/PaperTown/SOURCES.md) identifies the public inputs and selected classic materials. The kit includes a top-level `SHA256SUMS` and individual manifests for the eight skills and demo.

## Two more ways to explore

Open [the Atlantic mesh](../../skills/afterbloom-paper-earth/model/Atlantic.glb) in a glTF viewer or follow [Paper Earth](../../skills/afterbloom-paper-earth/README.md) for the compact Godot viewer. The independently downloadable classic skill connects the same camera to the full Atlantic terrain. Its data pack is only needed for live terrain.

Open [the local furniture gallery](../../skills/afterbloom-paper-furniture/gallery.html) in a browser. The drawing workflow in [Paper Furniture](../../skills/afterbloom-paper-furniture/README.md) uses Aseprite Lua. Try the gallery without installing any editor.

## Boundaries

The workshops have distinct IDs and can coexist with one classic language edition. The Earth and furniture workshops include English instructions and Japanese, Korean and Simplified Chinese quick starts. Paper Town is still a separate fixed-view game. No game saves, soundtrack or private city simulation are included. The music guide contains text only. See [the existing license scopes and attribution](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/docs/verification.md#licenses).
