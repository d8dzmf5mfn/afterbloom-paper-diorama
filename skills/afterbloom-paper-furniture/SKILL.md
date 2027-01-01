---
name: afterbloom-paper-furniture
description: Make or critique one animated piece of isometric pixel furniture or a cottage fitting. Use for chairs, drawers, cabinets, small props, bedding, windows and screens, including four views, mechanism clearance, editable Aseprite Lua masters and registered exports.
---

# Paper Furniture

For new furniture, use the supplied workbench. It already solves projection, visibility, curved posts, wood grain, hardware, layers, normals, cast plates, timing and synchronized review. Start with [the scale lineup](references/images/scale.png) and [the drawer open from four sides](references/images/drawer.png). Look at those images before drawing. Read [the part recipes](references/furniture.md).

## One piece, one action

1. Decide what someone does here. Give the silhouette a recognisable purpose at 1×, one signature feature and one everyday trace of use. A bare rectangle with a token pattern will read as a generic table. A working surface needs a purpose-specific fitting, a usable area and an object or tool that explains the activity. Carry the design through the back.
2. Establish the human fit in numbers. Compare the 22-unit tea table with the chair seat near 24. A seated work surface typically needs 38–42 units in this scale. Leave at least 29 high and about 36 wide clear in the middle for knees. Put deep drawers beside that opening. For a seated piece add `knee={36,29}` to the model so the exporter checks the clear width and height. Size the frame for that opening plus the drawer width, its 4.2 units of runners and both legs. For four-legged casework start with `p.frame` and seat it at the real underside of the board. A raised gallery goes at the back (negative f). Leave a clear route from the front (positive f). Different uses need their own measurements.
3. From this skill directory run the first command below. Edit **design.lua** in the new folder. Replace the sample's proportions, silhouette, parts and action. Keep the exporter. Select 12–24 intervals for mechanical travel. For the signature, give a dedicated layer and set `model.visible={[layerNumber]=16}` for details intended to read in every view. A hidden ornament does not count. Check a closed pose, a halfway pose and the fully extended pose from the front and rear. Use the second and third commands after editing.
4. Use the [finishing pass](references/furniture.md) before declaring the piece ready. Show both an object that explains the activity and a second contrasting material that makes the work area readable. Keep the maker’s mark away from the objects. A flat tile standing in for a specialised tool will not read. Inspect the actual PNGs at native pitch and enlarged. Ask whether the purpose is obvious with captions hidden, shadows touch the feet, the pull stays on the drawer and a second angle reveals credible joinery. Check every change to the same object across views. Fix the weakest read and regenerate. Do not use test counts as a visual score.
5. Show one piece with all four angles, reversible motion and scale evidence before integration or expansion. State what came from the kit and what you drew. Preserve the approved rough pitch. Keep a rejected high-density study out of the active design.

```sh
python3 -B scripts/workbench.py --out ../piece
aseprite -b --script "$PWD/../piece/build.lua"
python3 -B scripts/check_piece.py ../piece
```

The two top views in the proof are 0° and 90°, the lower two 180° and 270°. Use [the viewer and rebuild notes](README.md) for the six studies. Keep source files, masters, sprites and the review loop together. Work on copies outside the skill.
