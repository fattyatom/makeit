# Sink Drain

Page record: makeit artifact, part `p-mvmhaob9zbme` (the page is the source
of truth; this file mirrors it).

## What it's for
Cover the tiled window sill behind the sink and the step down from the sill
to the sink deck, so that water landing there all drains into the sink.
In the photo, green is the part that sits on the window sill, red is the
apron down to the sink, sloped toward the drainage point. Diagonals inside
each shape show the fall from the corners to the lowest point.

Design (v11, rebuilt from scratch: 7 pieces on 3 beds). Everything prints
standing on its long back edge, so the surfaces water runs over are
near-vertical walls in the print: smooth, with no stair-steps.
- **Sill cover** (2 pieces, 315 mm): level rib tops 21 mm above the sill,
  grooves falling 3.5° to a nose raised 6 mm. The raised nose lets the
  gutter's back upstand reach 4.7 mm above the sill top. The one join is a
  standing seam: a rib-wide cap on the right piece hooks over a lip on the left.
- **Strip** (3 pieces: wall end, middle with chute, right end): gutter along
  the sill face falling 3.5° (left) and 5.6° (right) to one collector; a
  crest, always 0.8 mm or more below the back upstand so a full gutter
  overflows into the sink; then a slope to a level front lip 20 mm past the
  sink's edge (5 mm beside the tap). Fills the strip solid.
- **Joins in the strip**: the upstream piece laps 8 mm over the next with a
  1.2 mm tongue, costing 1.5 mm of fall (v10: 3.1 mm for a 1 mm lap). Crest
  and front slope are flush across it; the upstand meets in a 60° scarf.
- **Chute**: left edge at 380 mm, 14 mm wide inside, falls 3°, reaches
  102 mm out, tip swung 20 mm left. Its underside stays 3.5 mm above the strip
  to 70 mm out, so it clears the steel even if that is flat past 40 mm.
- **Tap cover** (2 halves, front and back): one roof falling 5° into the
  chute, starting at the strip's crest. Rests on the chute wall and on a
  skirt standing on the steel. The halves lap 6 mm, flush.

Trades: raising the nose costs 0.15° per mm of height; clearing flat steel
under the chute costs about 0.4° on the left gutter.
Build: `projects/sink-drain/release.sh v11` (exports, checks, 3MFs).

## Inputs (in `inputs/`)
| File | What it is |
|---|---|
| `Sink_Drain_v3.stl` | User's reference for the sill piece: 155 x 145.5 x 22 ribbed plate, 9 ribs 10 mm with 10 mm grooves falling ~5° to a rounded nose; 26 x 9 mm recess under the nose |
| `IMG_0412.jpg` | Photo of sink, tap and sill with the part drawn on (green/red) and dimensions in purple; tape measure along the sill |

## Measurements
Hand measurements win over the scan. Note which is which.

| Name | Value (mm) | Source | Notes |
|---|---|---|---|
| sill length covered | 630 | photo annotation | back edge, left wall to the window mullion |
| sill depth | 120 | user (round 2) | window frame to sill front edge |
| spout reach | >= 100 | user (round 2) | spout outlet at least this far out from the sill front edge |
| left apron length | 350 | photo annotation | along the sink edge, left end to the tap (superseded by spout position) |
| spout position | 380 | user (round 4) | left edge of the spout, from the left wall |
| sill-to-deck drop | 30 | photo annotation | sill top down to the worktop strip, right end |
| wall to sink gap | 40 | user (round 2, 3) | sill face to bowl edge, flat steel, no fall |
| bowl rim height | 3 | user (round 3) | above the flat strip |
| corner rise | 10 | user | back corners above the drain point |
| sill face to tap base | 55 | user (round 4) | back of tap body ~60-61 |
| tap base diameter / height | 50 / 6 | user sketch | |
| tap body diameter / height | 43 / 100 | user sketch | |
| tap left edge from left wall | 395 | user (round 5) | tap centre at 420 |
| bowl starts to drop, at the chute | 40 | user (v11), from a list of choices | photo looks flatter; the chute clears flat steel anyway |
| steel round the tap | 3 above the strip | read from the photo | **PLACEHOLDER**: tap cover skirt stands on it |

## Constraints
- Printer: Bambu Lab A1 (user, v11). Bed 255 x 255 x 255 (user)
- Material: PETG. Filament: 240 °C (245 first layer), bed 75 °C textured PEI (glue on smooth),
  fan 30-40 %, bridges/overhangs 90 %, max 12 mm³/s, dry if opened.
  Process (written per object into the 3MFs): 0.2 mm layers, 3 walls, 5/4 top/bottom, 15 % gyroid (sill
  cover 10 %), no supports, 3 mm brim (5 mm on the tap cover), outer walls 100 mm/s (60 on the tap cover).
- Sloping surfaces must print flat, not stepped (user, v11).
- Splashes from washing up must run back into the sink, never into the gap (user, v11).
- Sits loose (user). Must clear the tap.
- No water past the outer ends; cover the strip and surrounds as much as possible (user).

## Fit log
| Date | Version | Printed | Result / change |
|---|---|---|---|
| 2026-10-24 | v1 concept | not yet | Concept with guessed tap dims; right-plate test slice `print/sink-drain-v1-test-slice.stl` |
| 2026-10-24 | v1 | no | User: gap is 40 mm not 3 mm, spout >= 100 mm out, sill piece may look like Sink_Drain_v3.stl. v1 test slice withdrawn. |
| 2026-10-24 | v2 | not yet | Plate x3 + apron x2 released, test slice `print/sink-drain-v2-test-slice.stl`; gutter waits on tap measurements |
| 2026-10-24 | v3 | not yet | Full-width channels both sides into one spout, spigot joins, end walls, tap from sketch. Test slice `print/sink-drain-v3-test-slice.stl`. v2 files withdrawn. |
| 2026-10-25 | v4 | not yet | Spout narrowed (it ran 2 mm into the tap at 395); added the two-piece plinth round the tap base. v3 files withdrawn. |
| 2026-10-25 | v5 | not yet | Level rib tops (user: things must sit on the sill), V drip groove and teardrop pin holes so the plate has no overhangs. Channels unchanged: their floors print as bridges (36 mm, 10 mm at the spout). Four bed 3MFs + one with every piece (`beds.py`). v4 files withdrawn. |
| 2026-10-25 | v6 | not yet | Simplified (option B): left channels and spigot joins replaced by two forward-falling aprons into the bowl, plate pins dropped, collector closed on the left. Plinth kept in two halves. v5 files withdrawn. |
| 2026-10-26 | v7 | not yet | User saw an overhang on the left bottom piece: apron underside lift and plate drip groove steepened from 45° to 60°; nothing in the plate, aprons or plinth now faces down more than 33° from vertical. `all-beds` 3MF is now a Bambu Studio / Orca project with one plate per bed. v6 files withdrawn. |
| 2026-10-26 | v7 | not yet | PETG settings added to the 3MFs: per-object process overrides, filament settings in the project description. Bed 4 turned 57° so the right piece fits with its brim. |
| 2026-10-26 | v7 | test slice | Plate slice fits the sill. Apron base width right, but tipping water forward over the rim didn't work and left water in the gap. |
| 2026-10-26 | v8 | not yet | Aprons rebuilt: solid on the strip to the rim, gutter along the riser falling 1.5° to the spout, tongue laps at each join and into the collector (now open on the left). Test slice is the spout end: 30 mm of the apron and of the right piece. v7 files withdrawn. |
| 2026-10-26 | v9 | not yet | User: gutter too shallow; match left and right; gutter needn't take the whole width, the rest can slope into the sink over the edge. Common profile (gutter + ridge + 8° front slope overhanging 3 mm); left gutters 3.5°, wall-end piece empties forward through its ridge; right gutter 5.1°; right piece prints flat. Plinth lowered to rest on the spout wall. v8 files withdrawn. |
| 2026-10-26 | v10 | not yet | User: left gutter should be one continuous run to the chute; yellow/orange seam looked wrong. Single left gutter at 2.7° with a 3.1 mm tongue step at the joint; ridge and front slope continuous across it. Collector and spout moved onto the spout-end apron so the left run has one joint; the right piece laps into the collector instead (4.3°). v9 files withdrawn. |
| 2026-12-24 | v11 | not yet | Reworked from scratch. User: raise the sill cover's front 6 mm, angle the chute left, no stepped slopes, splashes overflow into the sink, longer front lip. Printed standing: sill cover in 2 pieces, 3 beds in all, left gutter 3.5°. Simulated only: 165 ml poured in at both far ends left through the chute. v10 files withdrawn. |
