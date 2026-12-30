---
name: afterbloom-paper-ui
description: "Design or audit a small bitmap construction tray, contextual hints, toolbar feedback, keyboard affordances and reversible motion in a 2D isometric scene. Use for visual interaction design and state clarity."
---

# UI and interaction

Use the [tray study](README.md) to identify the player’s pending action and the reason it may fail. Describe what the player should notice first at native scale.

1. Separate model state, selected tool, hover, disabled state and animation position. Keep hit rectangles stable while ink animates. Mouse and keyboard should call the same command.
2. Start with bare stamps and thin marks over the paper. Use a quiet background behind an open control group if the world interferes. Reserve a warm accent and a shape change for selection. Give disabled tools a distinct value and block their input.
3. Sum advances from the [metrics](assets/ui_pixel_font_reg.json) for every hint. Use the glyph bearings when painting. Check descenders, digits, long error strings and missing characters. The supplied body face covers printable ASCII only.
4. On repeat input, reverse the [clock transition](assets/iso_tray_motion.gd) from the displayed amount. Keep the overlay responsive while the world is frozen. Avoid accepting an edit through the tray.
5. Show the same crop during selection, valid hover, rejected hover, placement and undo. Record the viewport size, input method and capture method. Distinguish simulated animation timing from measured input latency.
