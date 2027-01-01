---
name: afterbloom-paper-earth
description: Use the classic Afterbloom Atlantic Earth model, Godot hemisphere camera and click-to-land mapping. Use for a stylized pixel-art globe, in-game map transitions, camera projection, location pins, or exporting a portable textured Earth GLB.
---

# Paper Earth

Choose the deliverable before working. [Start here](README.md) for the complete commands and controls.

- For a static 3D asset, use [Atlantic.glb](model/Atlantic.glb). It has an embedded unlit colour texture and no other file dependencies. Face the +Z side for the Atlantic. The back is ocean. Do not describe it as a surveyed global Earth.
- For a working orbit, run `python3 -B scripts/earth.py --out ../orbit --test --view` from this skill folder. Click land, watch the camera descend, press Esc, then tilt by dragging. The compact study uses the included north-up terrain and coast plates. Open [the expected offline view](proof/offline.png) and compare the framing, coasts and rim.
- For a full settlement-scale landing, use the classic Terrain Atlas with `--earth`. It needs the separate terrain data pack and renders from the live 384 × 384 grid. See [the live view](proof/Earth.png). The new 3D valley project is independent.

## Water and landing checks

For a new location start with a visible marker using `--view --pin 114,225`. Substitute another dry cell, then tilt and click the marker itself. Space freezes the water clock and W switches highlights. Use `--film` in a fresh folder for the fixed landing and water check. Ocean highlights must disappear at the edge without dragging the coastline. Check the native Atlas separately if the request involves a tree reflection, a waterfall impact or ice.

## Adding a pin or a destination

Use one camera for rendering and input. In [earth.gd](app/earth.gd) convert a logical tile to a plane point with `world(cell)`. Only show a pin on the front when `pose.point(point).z > 0`. Get its screen coordinates from `pose.project(point)` **after** refreshing the pose for the current viewport. Route clicks into `pick(screen_position)`. Reject the sky, ocean, cells outside the map and the hidden side. Two known dry destinations are Alder Brook (114,225) and Willow Vale (307,115). Never hard-code their screen coordinates.

Keep the world scale, north rotation, bend, vertical factor and aim synchronized in [Pose](app/pose.gd) and [the globe shader](app/globe.gdshader). A local quarter turn must settle to the same north-up geography. Keep the sky lattice independent of the land. A changing cloud or glint may never move a coastline.

For a change to camera math, test a tilted pose, a noncentral inland cell, a water cell, an outside click, a reversed transition and the return journey. Inspect native frames. Report separately whether a model was exported, reimported and inspected, and whether the live Atlas or compact viewer was used.
