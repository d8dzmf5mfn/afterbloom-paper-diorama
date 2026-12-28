**English** · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh-CN.md)

# Tidepost — North Spit

![Tidepost at dusk](proof/dusk.png)

[Watch the crossing](proof/Tidepost.mp4) · [Day](proof/day.png) · [Night](proof/night.png)

A double-ended packet ferry crosses a tidal inlet. Watch the green door below the lantern. The keeper takes the dogleg path to meet the eastern landing, waits while the paddle stops and walks back to the light.

## Open the scene

Use Godot 4.8 with Forward+ and a 1280 × 720 window. The texture files are included. Run from this folder.

```sh
godot --headless --path godot --import
godot --path godot
```

**Space** pauses water, wind, light and traffic. **L** cycles dusk, night and day. **R** returns to the first moment. The crossing takes six seconds in each direction, with two seconds at each stop. Wind and water continue through the turn.

## Reproduce the proof

```sh
godot --headless --path godot --script res://checks.gd
godot --path godot -- --proof
godot --path godot -- --proof --sequence
ffmpeg -framerate 24 -i proof/frame_%03d.png -an -map_metadata -1 -c:v libx264 -crf 12 -pix_fmt yuv420p -movflags +faststart proof/replay.mp4
```

The first command samples the whole timetable including its return to zero. Expect 4,389 checks and zero failures. The still command writes seven native viewport captures under `proof/`. Day, dusk and night share the same 3.15 second instant. West, approach, east and home use 0, 4.75, 6.5 and 10.25 seconds. The sequence command also writes 384 PNGs for a 16 second silent clip. Append `--from=154` to that command to resume at frame 154, substituting the desired frame number. Capture rate describes the output file. Real-time performance was not measured.

## Edit the drawings

The 19 Aseprite masters are in `aseprite/iso/`. The matching Lua builders are in `aseprite/scripts_iso/`. Each pass uses the supplied 96-color palette. Normal, distance and mask channels use numeric data. Rebuilding replaces the masters and their exported PNGs. Preserve any hand edits elsewhere first.

```sh
python3 -B rebuild.py
python3 -B check_art.py
```

The builder expects an executable named `aseprite` on the command path or the `ASEPRITE` environment variable. The pixel checker needs Pillow 12.1 or later. This study was built with Aseprite 1.3.18.6-dev, Godot 4.8 stable and FFmpeg 8.1.2. A separate fresh rebuild reproduced the 61 runtime textures. The supplied skill's original checker passed all 60 PNGs in `godot/assets/iso`. The custom checker covers the remaining numeric distance map, new art registration, palette, paddle poses and passage clearance.

| New drawing | Builder | Registration and detail |
| --- | --- | --- |
| North Spit light | `build_light.lua` | 80 × 140, pivot (40,120), two-cell square lot. Granite, daymark, joinery, gallery, rail and pennant layers. |
| Packet ferry | `build_packet.lua` | Eight 80 × 56 poses, pivot (40,43). Paddle phase tracks distance so the crank reverses on return. |
| Piers | `build_pier.lua` | 96 × 84, pivot (18,30). Separate front rail and deck keep walkers behind the posts. |
| Inlet | `build_spit.lua` | 15 × 15 diamonds on a 512 × 320 plate centered at (256,144). Shoreline, paths, granite, flora, underwater shelf and cliff section. |

The terrain, tower, ferry, cargo piers, route, signals and site layout are new. The palette, source libraries, three New England cottages, ten tree variants, resident walk sheet and five canvas shaders come from the supplied paper-diorama study. The scene controller adapts the study's three rendering passes. The pier uses individual waterline strips and the grade shader adds two lantern pulses. The rest of the reflections use the study's compressed sprite projection. This single fixed view has no audio, navigation system or gameplay economy.
