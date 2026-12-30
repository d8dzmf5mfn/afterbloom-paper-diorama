---
name: afterbloom-paper-terrain
description: "Build or debug a 2:1 pixel landscape, continuous grass and river bank, cutaway, masks, reflections, sprite shadows or five-pass Godot 2D renderer. Use for surface alignment and daylight comparisons."
---

# Terrain and rendering

Open the [plate index and material list](README.md). Establish camera orientation, zoom, time, season and raster dimensions. For the reference use a fixed spring view, 1280 × 720 and 2× nearest sampling. Record a baseline before moving the shoreline.

1. Compose a continuous field of broad meadow values. Vary moisture by distance to the bank. Reserve small blade and flower groups for transitions and leave clear ground around paths.
2. Regenerate day colour, normals, bed, channel mask and island clip from the same map. Use the [registered canvas](assets/diorama_canvas.aseprite) for scale. A different seed or orientation needs its own composed surfaces, including seasonal variants when present.
3. Compare mask edges and projection first. Then inspect reflected sprites at their feet, shadow silhouettes and lamp falloff. Bind visible, mirror and cast sprites to the same animation frame. Preserve the world-to-view transform across all passes.
4. For a seam, disable one effect at a time and compare the same pixels. For noise, inspect the full image at 25% and in grayscale before touching highlights. Never draw over a final screenshot to hide a registration issue.
5. Return the registered inputs, the pass responsible, a small proposed fix and evidence at the same zoom. Identify changes to the host bindings separately from shader code. Mark unrendered states as unverified.
