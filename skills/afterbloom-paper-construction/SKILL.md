---
name: afterbloom-paper-construction
description: "Implement or test isometric building placement, footprint rejection, road connectivity, erasure and undo in a generic Godot 2D board. Use for board logic, projection and edit integrity."
---

# Construction workflow

Read the [board](assets/board.gd) and the [projection helper](assets/iso_grid_math.gd) only as needed. Use the [small route](README.md) as a repeatable fixture. Separate the user’s own rules from the demonstration budget.

1. Convert the pointer through the inverse canvas transform before world-to-grid projection. Round-trip the centre of each lot and exercise borders. Keep logical coordinates independent from sprite height.
2. Validate every cell of the footprint against bounds, occupancy, water, trees and protected pieces. Use the same validation for hover and placement. Return a short reason on rejection. Change history only on a successful edit.
3. Store an undo snapshot and the full affected rectangle. Recover a house origin when the eraser hits any covered cell. Rebuild connectivity from a fixed source along the four cardinal edges. Count each house once.
4. Let the host refresh visible sprites, ghosts, masks, lamps and feedback from the committed state. Mark connected and disconnected cells with distinct shapes. Supply a way to see roads through foreground buildings.
5. Test a blocked edit, a diagonal road, the four-step branch, a broken link and undo. Report the before and after counts, source of any mismatched state and what was actually exercised. Keep any economy or progression outside this placement example.
