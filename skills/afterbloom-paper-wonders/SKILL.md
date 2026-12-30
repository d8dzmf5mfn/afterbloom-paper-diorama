---
name: afterbloom-paper-wonders
description: Author a four-view isometric fjord, tune cliff heights, gneiss joints, pines and seven waterfalls per bank, export a 16-bit relief and stream coordinates, or check animated spray and reflection registration in Godot. Use for natural wonder studies on the included shoreline.
---

# Shape a natural wonder

Read [the workshop](README.md) and [scope and credit](LICENSES.md). Work in a fresh writable folder outside this skill. Start with the packaged skill or a full source checkout. The local source index is [inputs.json](inputs.json). Do not fetch the Atlas to run an exercise.

1. Decide which bank carries the focal stream. Use turns 0 and 3 for north, 1 and 2 for south. Describe the skyline and direction of light before changing details.
2. Run the [classic recipe](recipes/classic.json) as a control. Keep it intact. Copy [Saddle](recipes/saddle.json) to the workspace for edits. Change one silhouette variable at a time, then adjust the seven widths on each bank. Keep the bank survey, projection and palette registered.
3. Generate a quick single turn with the command in the workshop. Inspect the relief, lip and strike coordinates and the spray at frame 13. Regenerate all four turns in a second fresh output folder. Keep the resulting recipe alongside the maps.
4. Run the Godot headless check. With a display, compare paused views with and without reflections and at dusk. Look for water climbing rock, tree bases in water, clipped spray and a visible jump across frames 23 and 0. Record checks actually run and separate visual observations from data tests.
5. Return a reproducible command, the changed fields, assets and credit. Identify the fixed shore and any untested driver or exporter. For a different shoreline explain which planes must be recomposed. Never stretch a baked bank to force a fit.
