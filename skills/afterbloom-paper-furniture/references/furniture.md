# Building a working piece

## Start at the right size

[Room scale](images/scale.png) · [Chair and table](images/fireside.png) · [Open drawer](images/drawer.png)

Use 20 modelling units per floor cell. These are interior units. They differ from the exterior map's 32 × 16 diamond. Draw across the object with **s**, toward the person with **f**, upward with **h**. In a quarter turn rotate s,f into u,v before projecting. The image is centred at (112,104) in the starter. Use x = 112 + u − v and y = 104 + (u + v)/2 − h. A visible face wins by height on the same ray. Rotate normals into the camera basis. A pixel's cast follows its height and the upper-left light.

**Derive the clearance first.** Mark the seat, apron bottom, underside, top and path of moving parts in local units. An apron 15 units above the floor can work on a low tea table but collides with a seated person's knees. On a seated workpiece, preserve an empty central volume right through the front apron. A drawer is an open bottom and four walls held by runners. Reserve the face thickness, travel and projecting pull. Keep the back inside the case even at full travel. Check overlaps in local space at keys and midpoints, including parts obscured by the camera.

## Author with the workbench

The starter is a bench with a sliding footrest. Copy it using [workbench.py](../scripts/workbench.py). Read [design.lua](../starter/design.lua), [parts.lua](../starter/parts.lua) and the [rasterizer](../furniture/bed/src/raster.lua). Write a new design in the output folder. Keep the lower-case ID, footprint, layers and a draw function. `t` is already eased from zero to one. All dimensions below are local. Part numbers start at 1 and palette indices at 0.

| Call | How to use it |
| --- | --- |
| `p.frame(legsPart,railPart,halfWidth,halfDepth,under,radius)` | Four joined posts, peg blocks, side and rear rails. Supply a board above them. Set under to top height minus board thickness. The front at positive f stays open. |
| `p.post(part,s,f,height,radius)` | A turned upright with foot, collar and taper. Use 2.4–3.2 radius as a starting point for case furniture. Seat the top in a rail. |
| `p.stock(part,a,b,A,B,lo,hi,tone,top)` | A solid timber from (a,b) to (A,B). Use a tone around 4–6 and a top palette index, or supply brush functions. |
| `p.boards(part,a,b,A,B,z,thickness,inlay)` | Planked top with breadboard ends, seams, knot and rim. Pass a function of (s,f) returning a palette index or nil. |
| `p.crest(part,a,A,f,lo,hi,rise,detail)` | An upright cut profile with two visible sides. Detail gets (s,h,side). Use it for a curved back, rail or framed ornament. Check the rear. |
| `p.tray(part,metal,s,front,z,width,depth,height,travel,t)` | A hollow sliding assembly with recessed border and bail. Centre on s, start at z, extend toward positive f. Leave 3 units engaged. After p.frame, the tray adds two automatic runners, lips and a stop. Without a frame, add the stationary supports yourself. |
| `p.pull(part,s,f,h,half_width)` | Brass hardware with two bosses. Use the moving part's transformed coordinates. A tray already has a pull. |
| `p.stamp(rows,key,cx,cy,pitch)` | Return a local inlay brush. Use equal-length strings, map glyphs to palette numbers and leave dots unmapped. Choose a pitch of 1–2 units. |
| `p.r.flat(a,b,A,B,h,part,brush)` | A horizontal painted face. Return the palette index at (s,f). Also supply its physical support and shadow. |
| `p.r.wall(axis,k,t0,t1,h0,h1,part,brush,sign)` | A vertical face at fixed s or f. The upper and lower limits can be functions. Sign is −1 or +1. |
| `p.r.dot(s,f,h,part,index,ns,nf,nh)` | Place a surface sample with a local normal. Sample an edge densely enough that it stays connected. |

## Finishing pass

**Keep the working side clear.** The back is negative f. Put raised galleries at the back so the user can reach the surface. Place open books, textile or a contrasting insert toward the centre, with tools offset to the user's other side. A paper stack and a vessel should not hide the motif. Use a meaningful shape with a filled contrasting field. A few stripes or coloured dots are easy to miss. If you specify a signature layer, give that layer to the ornament itself. Put the support on another layer.

**Use actual joins.** Start a four-legged case with `p.frame`. Its posts meet the underside, and the sides and rear are closed with rails. Size the top so it extends slightly beyond the corner blocks. For a moving box, allow space between the leg's inner edge and the box front even at maximum extension. Leave the rest of the front open or use a shallow rail. Any custom post must terminate inside another piece of stationary wood. The check cannot evaluate loose joints made entirely with custom raster calls.

A large part of the surface can stay quiet. Spend the remaining space on a framed work area, a small object with a recognisable side silhouette and a signature feature high enough to survive the projection. Test **each** turn. A crest that rises one pixel above the tabletop or an inlay hidden under a prop does not communicate a design. Place the base of an attached back panel at the top surface. Allow a visible band of roughly 12–16 units above it, with shaped edges and returns to the posts. Check that all four angles have either the emblem or an equally deliberate back detail.

Use these optional fittings for a reading surface, shop counter, artist's cart or cabinet. Pick what suits the brief. Local coordinates are relative to the physical supporting surface. A vessel, packet, or tray must sit on something. Choose an original motif, palette and silhouette for each new piece.

| Call | Physical purpose |
| --- | --- |
| `p.inset(part,a,b,A,B,z,nil,detail)` | Recessed leather or enamel area. Use the support height z and optionally a local stamp brush. |
| `p.folio(part,s,f,z,width,depth,color)` | Bound pages with ink and a seal. The last argument sets a palette index for the binding. Allow at least 14 × 10 units. |
| `p.vessel(part,s,f,z,radius,height,tools)` | A hollow glazed vessel. Use radius 3–5 and height 6–9. Optional tool list such as `{{12,-4,1,35},{15,2,0,38}}` gives length, lean in s and f, and colour. |
| `p.crest(part,a,A,f,z,z+12,5,detail)` | A profiled back, using a local emblem brush centred well above z. The callback receives both face signs. |

**Seated work.** Add `knee={36,29}` to the model table and use `p.frame` before `p.tray`. This checks a continuous front opening at least 36 units wide up to h=29, measured between the obstacles on the user's left and right. The opening may be offset. The available inner width is twice (frame half width − 1.1 × post radius). Budget the knee bay, drawer width and 4.2 units for its runners before deciding the frame size. The check is only as complete as the model's declared solids.

**Layer numbers and colours differ.** A pull's second argument in `p.tray` is the metal layer number. For example use 4 for a drawer and 5 for its metal when both layer names exist. Keep hardware separate. The check rejects a swept tray that enters a post, top, crest or rail. It uses conservative rectangular envelopes. Check extra custom shapes and the handle path yourself. For the tray centre s, half width w, front f, travel d and depth l, reserve [s−w,s+w] × [f−l,f+d]. Keep 2.1 extra units free on each side of the box for the automatic runners. Leave room for the handle in front. Leave at least 3 units of runner engagement. Observe the inside and rim of the opened tray. Compare the clearance in the closed pose as carefully as at full extension.

Use `visible={[6]=16}` in the model to require at least sixteen visible pixels of layer 6 at every view and key. Assign a dedicated layer to the feature, not the entire top. For a directional object, use a visual check on the intended side instead. Verify all four masters and submitted proofs were generated by the final source.

## Give the piece a visual hierarchy

- Pick **one story**. A reading stand might have a scalloped book stop, folded pages and a worn ribbon. A potting bench might have a recessed soil tray and one green shoot. Keep the functional object large enough to recognise without a label. Props should stay on their supports as the mechanism moves.
- Use a shaped skyline, distinct feet, a visible connection to the apron and a small shadow line under the top. Draw the end grain on a different axis from long boards. Break up long seams with a few grouped changes. Reserve dark espresso for contacts and recesses. Leave room between the busy accents.
- Choose one saturated family for a functional insert. Try 60, 24, 83 and 94 for blue-green, 39–42 for terracotta, 37, 38 and 4 for linen, 33–35 and 65 for brass. Keep grain, emblem and wear fixed to material coordinates. At 1×, a motif needs a filled light shape and a connected dark edge. A row of pinpoints will disappear.
- Show the action. Draw the stationary cavity first. Move the inner floor, cheeks, face, handle, contents and their casts together. An empty dark notch or a solid extruded slab does not show the interior. A rear view may hide the first few frames. Never force the hardware to face the viewer.
- The starter's default 224 × 168 cell leaves a margin for travel. Use its shared 2:1 projection and actual hidden cast. Do not flatten a room screenshot, stretch a sprite, mirror the lighting, or substitute a painted oval. If the silhouette has specks, repair the generating surface. Do not silence the attachment check.

## Learn from the studies

| Reference | Registration and action |
| --- | --- |
| [Fireside armchair](../furniture/chair/src/chair.lua) | Fixed 128 × 120, (64,84). Compare the crest, upholstery and pegs across the four turns. |
| [Fireside tea table](../furniture/table/src/tea_table.lua) | 144 × 112, (72,72), 3 × 2 cells. Nine individual poses, 15 units of travel. Keep a cell free in front. The original coarse version is the scale reference. |
| [Orchard cup](images/cup.gif) | 96 × 96, (48,75), 8 × 5 atlas, 40 frames in 3.2 s. One master for tabletop and detail. Use four table display pixels per cup display pixel. Steam has authored alpha. Never redraw a miniature substitute. |
| [Morning Star bed](images/quilt.gif) | 224 × 168, (112,104), 5 × 3 cells. 25 poses, 40 ms travel steps. Keep the pattern attached through the curl. Check [cloth clearance](../furniture/bed/qa/clearance.lua). |
| [Daybreak window](images/hinges.gif) | 224 × 176, (112,122) at sill. Release latch 0–5, swing right 5–28 then left 9–32. Keep 40 units clear outside. [Check swept volumes](../furniture/window/qa/clearance.lua). |
| [Horizon console](images/console.gif) | 224 × 176, (112,124), 6 × 2 cells. Raise 0–31, light 32–35, play 36–59. Rear shows the linkage. [Lift geometry](../furniture/console/src/lift.lua) keeps arm length fixed. |

The chair, original table, bed and window are the reference set. The cup and console are additional studies. The four views represent physical sides. Keep the same time index through a turn or reversal. Odd turns swap width and depth. The master layer for the cast stays hidden.

## Last inspection

Open `native.png` and `open.png` together. Cover the front and identify the piece from the back. Replay `motion.gif` with no labels. Check the contact at both ends, the first moving frame and the most occluded angle. The [checker](../scripts/check_piece.py) covers exported assets. It cannot establish that a person fits, the carved feature reads or the animation feels right. Record those separately.
