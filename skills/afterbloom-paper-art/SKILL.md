---
name: afterbloom-paper-art
description: "Author or review a classic 2D isometric pixel building, model, Aseprite layer stack, normal sheet or glow map. Use for silhouette, palette, pivot and lighting registration in a 2:1 view."
---

# Art and models

Start with the [cottage and its registered sheets](README.md). Identify the requested footprint, native pixel pitch, facing, anchor and one feature a player should recognise. Use a fresh working copy.

1. Block the roof and two wall planes before decorating. Align eaves to the projected grid. For this study one 32 × 16 top face projects adjacent cells along (16,8) or (−16,8).
2. Use the supplied [palette](assets/afterbloom_iso_paper.gpl) to give the lit face, cool face and contact shadow distinct values. Keep highlights around the front door. Check the silhouette over grass before adding small objects.
3. Preserve the [master](assets/bldg_cottage_algarve.aseprite) source layers. Keep the day, normal and emission sheets on one canvas. A visible foreground pixel must hide the matching pixels behind it in every applicable map.
4. For a scripted build, change the painter and finish pass in a copy of the full project. Run its rebuild and independent master comparison in fresh directories. Explain any differences from baseline. Never overwrite the input masters as a side effect of testing.
5. Supply the footprint, anchor, three registered outputs or an explicit design plan, plus matched daylight and night evidence when available. Separate checks on image dimensions from observations made in the running scene.
