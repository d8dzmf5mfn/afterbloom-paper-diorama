---
name: afterbloom-paper-diorama
description: Reproduce, extend or critique the classic Afterbloom 2D isometric paper diorama when the brief calls for the old 96-colour Aseprite style, its car and NPC animations, its Godot renderer or the included study. Exclude current 3D, Blender and general game development work. Includes four-direction terrain and the live Atlantic Earth camera.
---

# Afterbloom Paper Diorama

From the classic skill folder, use `python3 -B scripts/terrain.py --out ../atlas --download --earth` to fly above the live Atlantic. Press Z to switch views. The separate Earth workshop works offline. For animated furniture use `$afterbloom-paper-furniture`.

Open the original Atlantic terrain, mountain ranges, valleys, canyons, waterfalls and river basins with the [2D terrain guide](references/terrain.md).

Use this edition for the legacy look. Keep it separate from the new 3D direction. Work on a copy. For a comparison, make changes only in the requested branch of the comparison.

![The runnable study at dusk](references/images/study-dusk.png)

## Reproduce the example

From this folder, run the first line for a package check with Python 3.10 or newer. The second line creates a clean project, imports it and opens the study with Godot. Use a fresh output name for each run.

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

To regenerate all art, see [Reproduce and verify](references/reproduction.md) for the single command, versions, expected results, file layout and troubleshooting. The sample works without a game checkout, plugin, login or network. The prebuilt textures allow playback without Aseprite. The scene is a teaching example with one camera, six homes, a bridge and a grove. Press **M** for animated vehicles and residents. Read [the motion guide](references/motion.md) for walk cycles, wheeled transport and the hovercar.

## Apply the style

1. Read [the strict visual guide](references/taste.md) and open the closest comparison at its actual pixel pitch. Identify what the player should recognise first and what must stay quiet. A town view should let the eye follow a road to a door and a river under a bridge.
2. For a sprite, use [the making process](references/making.md). Give one subject an original profile, a footprint, a pivot, a palette ramp and one sign of use. Keep the Lua source, editable Aseprite layers and companion maps together.
3. For runtime work, use [the rendering pipeline](references/rendering.md). Keep the native pixel grid, projected silhouettes and shared timing. For controls, weather, UI, performance and integration, see [play and review](references/play.md).
4. Show **one** representative proof before expanding a new silhouette, era, biome, material, UI direction or animation family. Include a matched comparison when replacing existing art. Wait for approval before producing the family. Keep prior approval scoped to the work it covered. Replaying these bundled examples requires no new art decision.
5. Report what was reused, what changed and what remains unverified. Separate source checks, automated scene checks, native stills, live motion and measured performance. A green check cannot approve a drawing. Keep private paths, accounts, saves, logs and personal details out of shared packages.

## Starting prompts

- “Use $afterbloom-paper-diorama to reproduce the dusk study from source and compare it with the supplied frame.”
- “Use $afterbloom-paper-diorama for one Era II riverside bakery. Show how to recognise the oven and delivery side at town scale.”
- “Use $afterbloom-paper-diorama to find why a tree drifts in the mirror during a gust.”
