# Building and inspecting Paper Town

## Environment

Run commands in the example root. Use fresh output names outside the example. The project and all art sources are here.

| Purpose | Reference setup | What you need |
| --- | --- | --- |
| Play and test | Godot 4.7.2 stable official, build `ed1daf0bf`, Linux x86-64 | Standard Godot desktop, Forward+, driver support for graphical play. No external scripts or downloads at runtime. |
| Verify files | CPython 3.12.14 | Python standard library |
| Portable art rebuild | Lua 5.4.7, CPython 3.12.14, Pillow 13.0.0 | `lua5.4` on PATH, or `--lua` with an absolute executable path |
| Native art alternative | Upstream v1.1.0 lists Aseprite 1.3.18.6-dev | Your own Aseprite build with Lua and the same Python/Pillow setup for comparison. This path has not been executed here. |
| Capture and encode | Vulkan 1.4.305, Mesa llvmpipe with LLVM 19.1.7, FFmpeg 7.1.5 with libx264 | A display or virtual X display for Godot. FFmpeg only for the silent MP4. |

The [project file](godot/project.godot) requests 4.7 Forward+, a fixed 1280 × 720 viewport, preserved aspect ratio, nearest canvas sampling, lossless import, no mipmaps and no alpha-border fixing. The camera zooms by 2. The custom renderer lives entirely in this project. No engine source changes, native extensions, editor plugins, imported caches or export templates are needed to open or run it. This is a source project. A packaged game export would need its own raw PNG and JSON inclusion check because the texture loader reads PNG buffers.

## Make a cottage

1. Inspect [the painter](aseprite/scripts_iso/build_iso_atlantic_cottages.lua). The two functions `shore` and `terrace` create separate models on a 32 × 32 local lot. Their walls, roof planes, window trim and planting are drawn in local coordinates and projected into one 80 × 80 sprite each. The [building toolkit](aseprite/scripts_iso/iso_bldg_lib.lua) supplies projection and normal helpers. The [palette](aseprite/palettes/afterbloom_iso_paper.gpl) supplies the 96 named color slots.
2. Follow the [finishing stage](aseprite/scripts_iso/finish_iso_buildings.lua) into `architecture/streets.lua`, `retrofit.lua`, `planes.lua`, `fittings.lua` and `high_street.lua`. The depth test chooses the visible local sample. A painted pixel updates day color, surface normal and lamp mask together. The three hidden Source layers retain the pre-finish images. Edit the builder for reproducible changes. A fresh generation replaces manual edits in its output directory.
3. Keep `day`, `normal` and `emit` registered. Check that normals follow visible surfaces and lit windows remain inside the house. Place the 2 × 2 footprint using the bottom anchor at (40,74). Daylight shows roof shape, dusk shows color separation and night reveals misplaced lamp pixels.
4. To swap a roof style, replace the three corresponding runtime sheets together on a working copy. For a new style add a key to the board’s allowlist and the HUD selection, then bind matching albedo, `_n` and `_emit` files. Keep the same canvas size and anchor or update both the ghost and the renderer. Exercise placement at the far edge before accepting a change.

The fourteen editable masters are in [the masters folder](aseprite/iso). The [terrain painter](aseprite/scripts_iso/build_iso_terrain.lua) builds a 256 × 128 sheet in 32 × 32 cells with 32 × 16 top faces. The [broadleaf entry point](aseprite/scripts_iso/build_iso_leaf_crowns.lua) draws oak, blush and willow. The [conifer painter](aseprite/scripts_iso/build_iso_grove.lua) adds spire and slope. `woodland/paint.lua` registers 64-pixel slots and `iso_leaf_tips.lua` builds five pose rows. Trunk and branch slots stay fixed. The renderer samples leaf slots at four ticks per second with per-tree phase offsets. The tree builder also emits intermediate snow caps. No cap maps are required for this board.

## Paint the meadow and fit the UI

The [canvas builder](aseprite/scripts_iso/build_iso_diorama_canvas.lua) draws the entire 14 × 14 board in a 512 × 320 image around pixel (256,144). A Catmull-Rom spline supplies bank distance and variable channel width. The terrain viewer’s meadow sampling and color thresholds give long patches of sun, damp margins and finer blade clusters. The bank builder supplies individual tufts, daisies, petals, riverbed, bank drop and the 22-pixel cutaway. Edit the spline, starter paving and fixed shade pools together with the board coordinates. Regenerate all five layers together. The native test rejects a river mask that enters the editable strip. This example uses one fixed spring surface. There are no seasonal maps, seed data or terrain rotations.

The [meadow detail builder](aseprite/scripts_iso/build_iso_meadow.lua) draws seven new groups of reeds, grass and flowers as rows of palette codes. Each 32 × 32 slot has a foot at (16,26), albedo, contact shade and normal pixels. The renderer groups the slots along banks and verges and omits a stamp when a placed piece covers its cell. Adjust the local offsets in the renderer to move one sprig without moving the shoreline.

The [tool painter](aseprite/scripts_iso/build_iso_tools.lua) packs the road, house and shovel into three 32 × 32 cells. The [vellum painter](aseprite/scripts_iso/build_iso_vellum.lua) supplies a day and night frame plus small clock and cue icons. The [font painter](aseprite/scripts_iso/build_iso_ui_fonts.lua) writes 95 printable ASCII glyphs for each of two faces with separate JSON bearings and advances. The [type helper](godot/scripts/iso/ui/pixel_type.gd) reads those values directly and draws the classic bold face at 2× for the counters and time, and a new fine face at 1× for the body text. The open tray measures 512 × 110. Hints have a budget of 478 screen pixels. Keep the viewport at native size or an integer multiple when checking strokes. A different alphabet needs a new atlas, metrics and layout checks. The transparent Godot buttons own input. The painted control owns appearance.

Selection draws a short rule over 160 ms. On a successful edit, the board stores the affected rectangle. The overlay draws its corners for 245 ms, reversing direction when the piece is lifted. The next edit replaces the cue immediately. Grid mode traces the shared edges in the connected component and fades sprites so the path is visible through the roofs.

## Rebuild outside the project

```sh
python3 -m venv ../paper-env
. ../paper-env/bin/activate
python3 -m pip install Pillow==13.0.0
python3 -B tools/rebuild.py ../paper-art
python3 -B tools/check_masters.py ../paper-art
```

The portable runner executes the ten Lua stages in a fresh tree containing only the scripts and palette as inputs. [raster.lua](tools/raster.lua) implements just their single-frame RGB, binary-alpha drawing calls. It stores colors as packed RGBA, writes temporary planes and delegates file encoding to [rebuild.py](tools/rebuild.py). The Python writer emits native single-frame layered Aseprite files and PNGs. It preserves layer pixels and order. Editor preferences, embedded palette metadata and compression can differ. This adapter is intentionally limited to these painters.

The optional native path runs the same stages as Aseprite batch scripts.

```sh
python3 -B tools/rebuild.py ../native-art --aseprite aseprite
python3 -B tools/check_masters.py ../native-art
```

Both rebuilds compare decoded RGBA against the 28 runtime sheets and compare the two JSON tables byte for byte. A failed comparison after an intentional edit leaves the generated art available for inspection. [check_masters.py](tools/check_masters.py) independently reads the 14 master files, layer order and 50 layer images. PNG file hashes can vary with compression. Run the checks on a pristine copy before editing.

## What the five passes do

1. [Paper](godot/shaders/iso/iso_paper_backdrop.gdshader) fills a separate canvas behind the board. Day, sunset and starlight use the same scene.
2. [Surface grading](godot/shaders/iso/iso_diorama_grade.gdshader) reads ground, building and foliage pixels. The ground, cottage, plant and tree materials bind registered normal sheets. The two cottages also bind glow maps. Each house supplies one lamp, with five lamps at most.
3. [Water](godot/shaders/iso/iso_water_reflection.gdshader) samples the mirror SubViewport through the continuous channel mask. The world uses one 512 × 320 surface starting at (−256,−144). The mirror compresses a vertically flipped copy of each model at its foot. This is the public bank study’s fixed-view approximation.
4. [Shadows](godot/shaders/iso/iso_shadow_composite.gdshader) merge projected sprite silhouettes from a second SubViewport. The island mask keeps the result on the board. Two separately drawn diamonds shade the paper below the cutaway. Directional casts switch to the nearest lamp at night.
5. [Atmosphere](godot/shaders/iso/iso_atmosphere_overlay.gdshader) adds daylight and lamp effects. Placement guides and a separate HUD stay above the graded world.

The five materials cooperate on shared surfaces. The renderer shares geometry, source frames and lighting across visible, mirror and cast sprites. The two offscreen surfaces refresh after edits, light changes and leaf poses. `Grid.footprint_sort_y` and `Grid.cell_sort_y` give all visible models a common painter order. The terrain and road layers remain underneath them. Advanced shader inputs for ice, weather, waves and trails stay disabled.

## Replay and inspect

```sh
godot --headless --path godot --import
godot --headless --path godot --quit-after 4
godot --headless --path godot --script res://tests/run.gd
godot --path godot --audio-driver Dummy --script res://tests/run.gd -- --shots "$PWD/../paper-shots"
godot --path godot --audio-driver Dummy --script res://tests/run.gd -- --frames "$PWD/../paper-frames"
ffmpeg -framerate 12 -i ../paper-frames/frame%04d.png -an -c:v libx264 -pix_fmt yuv420p -crf 15 -movflags +faststart ../PaperTown.mp4
```

On a Linux host with Xvfb and software Vulkan, prefix the two graphical commands with `xvfb-run -a -s "-screen 0 1366x768x24"`. Headless import checks resources and GDScript. Only graphical runs exercise the GPU shader path. The replay sends mouse and keyboard events through the root viewport and captures after the frame is drawn. It exercises a valid ghost, two placements, tray undo and replacement, nine road edits, grid mode, both alternate lights, erase and restart. The reference runs recorded 283 checks without graphics, 305 with eleven shots, and 739 with 228 video frames. Each capture adds two checks for dimensions and PNG write success. Visual inspection is still needed for occlusion, legibility, clipping and shading. Pixel identity across graphics drivers and fonts is not guaranteed.

For a rendering failure, check the driver and Godot version first. For missing art, run `python3 -B tools/verify.py` and reimport a clean copy. For a poor fit, verify that the viewport is letterboxed and the mouse is transformed back into world space before grid picking.
