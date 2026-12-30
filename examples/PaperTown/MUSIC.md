# Planning music for a small diorama

This example runs silently. The following is an original production exercise. It uses no recordings, project cues, melodies, stems, private presets or soundtrack metadata.

## Start with the play state

Write one sentence about the player’s activity, another about the feeling, then list the sounds that should stay audible over the music. Keep the brief independent of any one artist or game. For example, give a composer or your chosen music tool this instruction.

> Make a calm instrumental loop for arranging tiny houses on a sunny afternoon. Use soft felt piano, light plucked strings and sparse woodwind breaths. Leave space for quiet UI sounds. Keep the pulse steady, avoid a dramatic ending and deliver an original instrumental with a clean loop point.

Ask for two compatible arrangements. A gentle daylight version might use D major at 80 BPM in 4/4. A quieter evening version could retain the key and tempo, trade the plucks for a soft sustained instrument and leave longer rests. Those values are illustrative. Shared meter, key and phrase length make synchronized changes easier. Audition the result while playing. Reject distracting accents, audible seams and any output with unclear reuse terms.

## Prepare and mix the loop

1. In a DAW, align the first downbeat to the grid. For a 16-bar phrase at 80 BPM in 4/4, the loop spans 48 seconds. Leave pre-roll and an extra decay tail while editing.
2. Render two or three repetitions with effects running. Cut out a complete middle repetition on sample-aligned bar boundaries so the previous tail carries into the start. For a click, adjust the splice or apply a very short crossfade without shortening the musical period.
3. Match perceived loudness across versions. As a starting point, leave 6 dB of peak headroom on each music bus before summing. Test the loudest overlap with UI effects and leave margin on the master output. Check in mono and on small speakers.
4. Keep an uncompressed working copy in your own project. Listen across at least ten wraps in the target player after any encoding step. Check the first launch, resume and final fade as well.

## Switch on context

Let the application report stable contexts such as daylight or evening. Ignore brief changes during preview. On a confirmed change, start the incoming version on the next bar at the matching play position and fade over one or two bars. For unrelated layers, try equal-power gains using cosine for the outgoing bus and sine for the incoming bus as the fade moves from zero to a quarter turn. Closely related material can get louder in the middle. Use a linear fade or lower both buses if needed.

On a second change, continue from the current gains. Keep mute and volume above both buses so a transition never defeats the listener’s preference. Test rapid toggles, long idle periods and silence. Keep your permissions and production notes separately, and distribute only work you can authorize.
