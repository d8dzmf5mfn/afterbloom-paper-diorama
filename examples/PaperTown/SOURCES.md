# Source map

The public base is [Afterbloom Paper Diorama v1.1.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/tree/76d4cc2202bcf93095ad04520e3208ce28a26012). Skill paths below start at `skills/afterbloom-paper-diorama/`. A manifest match verifies the named individual file. Archive-wide verification of the two shared packs is outside this exercise.

The projection and all five shaders match that release. The public bank builder supplies the continuous island. The public Terrain Atlas supplies the meadow sampling and palette thresholds from `terrain/aseprite/scripts_iso/build_iso_valley_slabs.lua`. The stream path, layout, tree groups, paving and shade coordinates were composed for this board. No terrain seed, saved world or pre-rendered plate from the atlas is needed. The public portable cottage finish takes precedence where the older sources differ.

The classic subset from the December 25, 2026 2D checkpoint covers the bold ASCII alphabet and atlas writer, three miniature tools, a day and night vellum sheet with cues, clock and tween helpers and two contact-shadow polygons. The seven plant clusters and the lighter ASCII face were drawn for this example. See the [license and credit guide](README.md#licenses).

[SHA256SUMS](SHA256SUMS) covers every file except itself. The classic filenames below record provenance. All runtime and generation inputs are included.

| Package file | Input | Treatment |
| --- | --- | --- |
| `BUILD.md` | This example | Build, data flow and testing |
| `MUSIC.md` | This example | Generic production guide only |
| `README.md` | This example | Controls, tutorial and links |
| `SHA256SUMS` | This example | File allowlist, self excluded |
| `SOURCES.md` | This example | Map of inputs |
| `aseprite/iso/bldg_cottage_algarve.aseprite` | This example | Portable rebuild of Algarve from public model |
| `aseprite/iso/bldg_cottage_new_england.aseprite` | examples/Tidepost/aseprite/iso/bldg_cottage_new_england.aseprite | Exact bytes |
| `aseprite/iso/diorama_canvas.aseprite` | This example | Generated for the new board by build_iso_diorama_canvas.lua |
| `aseprite/iso/grove/blush.aseprite` | Skill terrain/Terrain-Art.sha256 entry for the package path | Exact bytes |
| `aseprite/iso/grove/oak.aseprite` | Skill terrain/Terrain-Art.sha256 entry for the package path | Exact bytes |
| `aseprite/iso/grove/slope.aseprite` | This example | Rebuilt from build_iso_grove.lua |
| `aseprite/iso/grove/spire.aseprite` | This example | Rebuilt from build_iso_grove.lua |
| `aseprite/iso/grove/willow.aseprite` | Skill terrain/Terrain-Art.sha256 entry for the package path | Exact bytes |
| `aseprite/iso/meadow.aseprite` | This example | Seven new plant clusters with contact shadows and normals, built from build_iso_meadow.lua |
| `aseprite/iso/terrain_tiles.aseprite` | Skill terrain/Terrain-Art.sha256 entry for the package path | Exact bytes |
| `aseprite/iso/ui_pixel_font_bold.aseprite` | Classic build_iso_ui_fonts.lua | Selected master rebuilt via build_iso_ui_fonts.lua |
| `aseprite/iso/ui_pixel_font_reg.aseprite` | Classic build_iso_ui_fonts.lua | New 1x body contours. Adapted classic atlas and metrics writer. |
| `aseprite/iso/ui_tools.aseprite` | Classic build_iso_ui.lua | Selected master rebuilt via build_iso_tools.lua |
| `aseprite/iso/ui_vellum_plate.aseprite` | Classic build_iso_ui_step15f.lua | Selected master rebuilt via build_iso_vellum.lua |
| `aseprite/palettes/afterbloom_iso_paper.gpl` | Skill assets/aseprite/palettes/afterbloom_iso_paper.gpl | Exact bytes |
| `aseprite/scripts_iso/architecture/fittings.lua` | Skill assets/aseprite/scripts_iso/architecture/fittings.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/high_street.lua` | Skill assets/aseprite/scripts_iso/architecture/high_street.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/hip.lua` | Skill assets/aseprite/scripts_iso/architecture/hip.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/planes.lua` | Skill assets/aseprite/scripts_iso/architecture/planes.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/retrofit.lua` | Skill assets/aseprite/scripts_iso/architecture/retrofit.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/roof.lua` | Skill assets/aseprite/scripts_iso/architecture/roof.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/streets.lua` | Skill assets/aseprite/scripts_iso/architecture/streets.lua | Exact bytes |
| `aseprite/scripts_iso/architecture/terrace_plants.lua` | Skill assets/aseprite/scripts_iso/architecture/terrace_plants.lua | Exact bytes |
| `aseprite/scripts_iso/build_iso_atlantic_cottages.lua` | Skill assets/aseprite/scripts_iso/build_iso_atlantic_cottages.lua | Omit unused balcony prop sheet |
| `aseprite/scripts_iso/build_iso_diorama_canvas.lua` | Skill assets/aseprite/scripts_iso/build_iso_diorama_canvas.lua and the terrain painter above | Synthetic curves, planting, starter paving and shade. Meadow sampling from the public terrain painter. |
| `aseprite/scripts_iso/build_iso_grove.lua` | Skill assets/aseprite/scripts_iso/build_iso_grove.lua | Spire and slope only |
| `aseprite/scripts_iso/build_iso_leaf_crowns.lua` | Skill assets/aseprite/scripts_iso/build_iso_leaf_crowns.lua | Only oak, blush, willow |
| `aseprite/scripts_iso/build_iso_meadow.lua` | This example | Seven new plant clusters with contact shadows and normals, built from build_iso_meadow.lua |
| `aseprite/scripts_iso/build_iso_terrain.lua` | Skill terrain/aseprite/scripts_iso/build_iso_terrain.lua | Exact bytes |
| `aseprite/scripts_iso/build_iso_tools.lua` | Classic build_iso_ui.lua | Tool stamps 0, 1 and 7 only. Lines 5–10, 305–451 and 701–756. |
| `aseprite/scripts_iso/build_iso_ui_fonts.lua` | Classic build_iso_ui_fonts.lua | Classic bold glyphs and writer, new hand-drawn 1x regular face. |
| `aseprite/scripts_iso/build_iso_vellum.lua` | Classic build_iso_ui_step15f.lua | Sheet and six cues only. Lines 3, 6–15, 17–18 and 20–304. |
| `aseprite/scripts_iso/finish_iso_buildings.lua` | Skill assets/aseprite/scripts_iso/finish_iso_buildings.lua | Run only the cottage finish, no bridge branch |
| `aseprite/scripts_iso/iso_bldg_lib.lua` | Skill assets/aseprite/scripts_iso/iso_bldg_lib.lua | Exact bytes |
| `aseprite/scripts_iso/iso_leaf_tips.lua` | Skill assets/aseprite/scripts_iso/iso_leaf_tips.lua | Exact bytes |
| `aseprite/scripts_iso/iso_lib.lua` | Skill assets/aseprite/scripts_iso/iso_lib.lua | Exact bytes |
| `aseprite/scripts_iso/iso_oak_leaves.lua` | Skill assets/aseprite/scripts_iso/iso_oak_leaves.lua | Exact bytes |
| `aseprite/scripts_iso/woodland/backwater.lua` | Skill assets/aseprite/scripts_iso/woodland/backwater.lua | Only selected tree functions |
| `aseprite/scripts_iso/woodland/branches.lua` | Skill assets/aseprite/scripts_iso/woodland/branches.lua | Only selected tree functions |
| `aseprite/scripts_iso/woodland/details.lua` | Skill assets/aseprite/scripts_iso/woodland/details.lua | Only selected tree functions |
| `aseprite/scripts_iso/woodland/mountain.lua` | Skill assets/aseprite/scripts_iso/woodland/mountain.lua | Spire and slope only |
| `aseprite/scripts_iso/woodland/needles.lua` | Skill assets/aseprite/scripts_iso/woodland/needles.lua | Spire and slope only |
| `aseprite/scripts_iso/woodland/orchard.lua` | Skill assets/aseprite/scripts_iso/woodland/orchard.lua | Only selected tree functions |
| `aseprite/scripts_iso/woodland/paint.lua` | Skill assets/aseprite/scripts_iso/woodland/paint.lua | Exact bytes |
| `aseprite/scripts_iso/woodland/upland.lua` | Skill assets/aseprite/scripts_iso/woodland/upland.lua | Spire and slope only |
| `godot/assets/iso/buildings/bldg_cottage_algarve.png` | Skill assets/godot/assets/iso/buildings/bldg_cottage_algarve.png | Exact bytes |
| `godot/assets/iso/buildings/bldg_cottage_algarve_emit.png` | Skill assets/godot/assets/iso/buildings/bldg_cottage_algarve_emit.png | Exact bytes |
| `godot/assets/iso/buildings/bldg_cottage_algarve_n.png` | Skill assets/godot/assets/iso/buildings/bldg_cottage_algarve_n.png | Exact bytes |
| `godot/assets/iso/buildings/bldg_cottage_new_england.png` | Skill assets/godot/assets/iso/buildings/bldg_cottage_new_england.png | Exact bytes |
| `godot/assets/iso/buildings/bldg_cottage_new_england_emit.png` | Skill assets/godot/assets/iso/buildings/bldg_cottage_new_england_emit.png | Exact bytes |
| `godot/assets/iso/buildings/bldg_cottage_new_england_n.png` | Skill assets/godot/assets/iso/buildings/bldg_cottage_new_england_n.png | Exact bytes |
| `godot/assets/iso/sprites/meadow.png` | This example | Seven new plant clusters with contact shadows and normals, built from build_iso_meadow.lua |
| `godot/assets/iso/sprites/meadow_n.png` | This example | Seven new plant clusters with contact shadows and normals, built from build_iso_meadow.lua |
| `godot/assets/iso/tiles/diorama_ground_day.png` | This example | Generated for the new board by build_iso_diorama_canvas.lua |
| `godot/assets/iso/tiles/diorama_ground_n.png` | This example | Generated for the new board by build_iso_diorama_canvas.lua |
| `godot/assets/iso/tiles/diorama_island_clip.png` | This example | Generated for the new board by build_iso_diorama_canvas.lua |
| `godot/assets/iso/tiles/diorama_river_bed.png` | This example | Generated for the new board by build_iso_diorama_canvas.lua |
| `godot/assets/iso/tiles/diorama_river_mask.png` | This example | Generated for the new board by build_iso_diorama_canvas.lua |
| `godot/assets/iso/tiles/terrain_tiles.png` | Skill terrain/Terrain-Data.sha256 entry for the package path | Exact bytes |
| `godot/assets/iso/ui/ui_pixel_font_bold.json` | Classic ui_pixel_font_bold.json | Rebuilt from build_iso_ui_fonts.lua. Byte match. |
| `godot/assets/iso/ui/ui_pixel_font_bold.png` | Classic ui_pixel_font_bold.png | Rebuilt from build_iso_ui_fonts.lua. RGBA match. |
| `godot/assets/iso/ui/ui_pixel_font_reg.json` | Classic build_iso_ui_fonts.lua | New 1x body contours. Adapted classic atlas and metrics writer. |
| `godot/assets/iso/ui/ui_pixel_font_reg.png` | Classic build_iso_ui_fonts.lua | New 1x body contours. Adapted classic atlas and metrics writer. |
| `godot/assets/iso/ui/ui_tools.png` | Classic ui_stamps.png | Rebuilt from build_iso_tools.lua. 32px cells at [(0, 0), (32, 0), (224, 0)] match RGBA. |
| `godot/assets/iso/ui/ui_vellum_plate.png` | Classic ui_vellum_plate.png | Rebuilt from build_iso_vellum.lua. RGBA match. |
| `godot/assets/iso/weather_maps/trees/grove/blush.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/blush.png | Exact bytes |
| `godot/assets/iso/weather_maps/trees/grove/blush_n.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/blush_n.png | Exact bytes |
| `godot/assets/iso/weather_maps/trees/grove/oak.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/oak.png | Exact bytes |
| `godot/assets/iso/weather_maps/trees/grove/oak_n.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/oak_n.png | Exact bytes |
| `godot/assets/iso/weather_maps/trees/grove/slope.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/slope.png | Rebuilt RGBA equals the public bank sheet |
| `godot/assets/iso/weather_maps/trees/grove/slope_n.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/slope_n.png | Rebuilt RGBA equals the public bank sheet |
| `godot/assets/iso/weather_maps/trees/grove/spire.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/spire.png | Rebuilt RGBA equals the public bank sheet |
| `godot/assets/iso/weather_maps/trees/grove/spire_n.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/spire_n.png | Rebuilt RGBA equals the public bank sheet |
| `godot/assets/iso/weather_maps/trees/grove/willow.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/willow.png | Exact bytes |
| `godot/assets/iso/weather_maps/trees/grove/willow_n.png` | Skill assets/godot/assets/iso/weather_maps/trees/grove/willow_n.png | Exact bytes |
| `godot/project.godot` | This example | Standalone stock engine project |
| `godot/scenes/main.tscn` | This example | Entry point |
| `godot/scripts/board.gd` | This example | Synthetic puzzle, graph and undo |
| `godot/scripts/hud.gd` | Classic iso_hud_vellum_painter.gd | Borderless counters and clock. Open tray draws from plate alpha, ink, dividers and selected-tool colors. No private HUD behavior. |
| `godot/scripts/iso/iso_grid_math.gd` | Skill assets/godot/scripts/iso/iso_grid_math.gd | Exact bytes |
| `godot/scripts/iso/ui/iso_hud_shelf_state.gd` | Classic iso_hud_shelf_state.gd | Lines 20 and 98–107, clock state only |
| `godot/scripts/iso/ui/iso_tray_motion.gd` | Classic iso_tray_motion.gd | Lines 1–32, reversible tween only |
| `godot/scripts/iso/ui/iso_vellum_draw.gd` | Classic iso_vellum_draw.gd | Lines 2–15 and 18 onward. Omit unrelated portrait constants. |
| `godot/scripts/iso/ui/pixel_type.gd` | This example | ASCII sheet painting and glyph metrics |
| `godot/scripts/main.gd` | This example | Host and input routing |
| `godot/scripts/overlay.gd` | This example | Preview ghost, badge and plan overlays |
| `godot/scripts/renderer.gd` | Skill assets/godot/bank.gd and Classic iso_city_world.gd | Keep public layer registration. Add board-driven updates, road stamps and the two contact-shadow polygons. Only _draw_slab_shadow, lines 6680–6692, adapted to one board |
| `godot/shaders/iso/iso_atmosphere_overlay.gdshader` | Skill assets/godot/shaders/iso/iso_atmosphere_overlay.gdshader | Exact bytes |
| `godot/shaders/iso/iso_diorama_grade.gdshader` | Skill assets/godot/shaders/iso/iso_diorama_grade.gdshader | Exact bytes |
| `godot/shaders/iso/iso_paper_backdrop.gdshader` | Skill assets/godot/shaders/iso/iso_paper_backdrop.gdshader | Exact bytes |
| `godot/shaders/iso/iso_shadow_composite.gdshader` | Skill assets/godot/shaders/iso/iso_shadow_composite.gdshader | Exact bytes |
| `godot/shaders/iso/iso_water_reflection.gdshader` | Skill assets/godot/shaders/iso/iso_water_reflection.gdshader | Exact bytes |
| `godot/tests/run.gd` | This example | Native replay and assertions |
| `proof/PaperTown.mp4` | This example | Native replay, silent video |
| `proof/clock.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/dusk.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/linked.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/night.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/placed.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/placement.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/plan.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/route.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/start.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/tray.png` | This example | Native Godot viewport output, synthetic puzzle |
| `proof/undo.png` | This example | Native Godot viewport output, synthetic puzzle |
| `tools/check_masters.py` | This example | Independent ASE readback |
| `tools/raster.lua` | This example | Limited portable paint adapter |
| `tools/rebuild.py` | This example | Ten-stage rebuild, ASE encoding and comparisons |
| `tools/verify.py` | This example | Integrity and reference checks |
