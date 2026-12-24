# Sink Drain

Page record: makeit artifact, part `p-mvmhaob9zbme` (the page is the source
of truth; this file mirrors it).

## What it's for
Cover the tiled window sill behind the sink and the step down from the sill
to the sink deck, so that water landing there all drains into the sink.
In the photo, green is the part that sits on the window sill, red is the
apron down to the sink, sloped toward the drainage point. Diagonals inside
each shape show the fall from the corners to the lowest point.

Design (v15, 13 pieces on 5 beds, no supports). Every surface that carries
water across the sill and strip prints face down on the bed: no steps, no layer lines (user).
- **Sill plate** (3 pieces, joins at 210 and 420 mm): one smooth 3.5° slope from
  the window to a nose over the strip. Joins lap like the strip's.
- **Rack** (3 pieces): level tops 17 mm above the sill for things to stand on. Ribs stand
  1 mm clear of the plate on small feet; bars flush with the tops join them and water passes
  underneath. The end pieces carry the walls that stop water at both ends.
  Prints upside down on its level top. Lifts off, so the plate wipes clean.
- **Strip** (3 pieces, joins at 200 and 387 mm): one flat 9° slope. Left of the
  tap it is a solid block ending 20 mm past the sink's edge, over the bowl.
  From 387 mm to the right end it runs on as a 2.6 mm plate on ribs, over the flat
  steel ledge the tap stands on, to 128 mm from the sill face, past the ledge's edge. 9° is the most the
  6 mm tap base allows. Prints with the water side flat on the bed (user).
  The front is open underneath so the ledge can dry; the pieces lift off.
- **Tap collar** (2 halves): cone round the tap body that parts the water; the
  front half runs on to the lip and closes the slot. Sits
  in the strip's hole; the slot in front is narrower than the collar, so it
  can't slide out. Loose, no sealant (user): it diverts most of the water; how
  much creeps through the gaps is not known (the 3D view's simulation can't
  measure it). A groove under the flange is there to catch some and lead it to
  the front.
- **End stoppers** (2): walls 8 mm above the strip at both ends (user), sliding
  down a dovetail over the strip's end.

Taking apart (`remove.py` checks it): racks, sill plates left to right, stoppers, left
strip, middle strip, collar halves, all lifted by hand. Then the right strip:
back edge up over the sill, tilted, and away from the tap toward the window. It
needs the tap lever 40 mm clear of the steel. Fit in reverse.
Build: `projects/sink-drain/release.sh v15` (exports, checks, 3MFs).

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
| bowl starts to drop, at the chute | 40 | user (v11), from a list of choices | photo looks flatter. **To confirm on the left side**: the lip reaches 60 |
| steel round the tap | 3 above the strip | read from the photo | **PLACEHOLDER**: strip clears it by 0.5 |
| front edge of the flat ledge the tap stands on | 114 at the tap, ~122 to the right | camera fit to the photo, ±5 or so | **ESTIMATE**, user away (v14): `lip2_x` 128 reaches past it |
| tap lever, lowest point above the steel | roughly 50 | camera fit to the photo, weak | **ESTIMATE**: 40 needed to lift the right strip out |

## Constraints
- Printer: Bambu Lab A1 (user, v11). Bed 255 x 255 x 255 (user)
- Material: PETG. Filament: 240 °C (245 first layer), bed 75 °C textured PEI (glue on smooth),
  fan 30-40 %, bridges/overhangs 90 %, max 12 mm³/s, dry if opened.
  Process (written per object into the 3MFs): 0.2 mm layers, 3 walls, 5/4 top/bottom, 15 % gyroid (sill
  plates 10 %), no supports, 5 mm brim on the tap collar only.
- Sloping surfaces must print flat, not stepped (user, v11).
- Splashes from washing up must run back into the sink, never into the gap (user, v11).
- Sits loose (user). Must clear the tap.
- No water past the outer ends; cover the strip and surrounds as much as possible (user).

- Nothing fixed in place: it must come apart for cleaning underneath. Some water getting past is fine; divert as much as possible (user, v13).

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
| 2026-12-24 | v12 | not yet | User: simplify; water side of the strip on the print bed (no layer lines); stoppers at both ends. Gutter, chute and tap cover removed. Simulated only: water poured at both ends all ran off the front. No prints until the user is back at the printer (about a week). v11 files withdrawn. |
| 2026-12-24 | v13 | not yet | User: no water may get to the tap, it goes mouldy. v12 emptied onto the flat ledge behind and right of the tap; the strip now runs over the ledge, with a two-part collar round the tap. Slope 20.5° -> 9° to clear the tap base. Sill cover's front raised 1.5 mm. v12 files withdrawn. |
| 2026-12-24 | v13 | not yet | User: must stay loose and come apart for cleaning, needn't be watertight. Silicone dropped; collar halves open 0.8 mm wider than the tap (was 0.1). |
| 2026-12-24 | v14 | not yet | User away, asked to work from guesses off the drawing. Camera fitted to the photo: ledge is deeper than guessed, so the strip runs to 128 mm (was 110) and the front collar half closes the slot. v13 files withdrawn. |
| 2026-12-24 | v15 | not yet | User: same treatment for the sill cover. Split into a smooth plate printed face down and a lift-off rack with level tops. User on the 3D direction: "Right direction". v14 files withdrawn. |
