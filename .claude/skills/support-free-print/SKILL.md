---
name: support-free-print
description: Design rules and ready patterns for FDM parts that print with no supports: choosing the bed face, bridges vs cantilevers, 45° gussets, holes, windows and slots. Use when modelling any part for printing, especially when the user asks for "no supports", "print upside down", or a mount, holder, bracket or enclosure.
---

# support-free-print: shape the part so the slicer has nothing to hold up

Work in the **print** frame (what `orient = "print"` produces), not the
installed one. After each build, look at `out/model-bed.png`: it shows the
exported part as it sits on the bed. For a part that hangs under something,
the standard `iso` view looks down through the ghost desk or shelf, and
`bed` is the clearest view of its underside.

## Pick the bed face first

- The biggest flat face that everything else grows from: a mounting plate,
  a back, a base.
- A part that hangs from something (under a desk, under a shelf) prints
  **upside down**: the mounting plate goes on the bed. `rotate([180,0,0])`
  in the `orient == "print"` branch; with z=0 at the mounting face and the
  part at z<0, it lands at z=0..h.
- Holes for screws go through that plate. Countersinks then open upward
  (`cs_screw_hole`, mirrored for installed previews) and need nothing.

## What prints and what doesn't

| Feature (in the print frame) | OK? | Notes |
|---|---|---|
| Anything that is a straight extrusion up from the bed: walls, ribs, fingers, bumps whose axis is vertical | ✅ | Prefer this form for every detail you can |
| Slopes ≥ 45° from horizontal | ✅ | `gusset45` for braces; chamfer instead of fillet underneath |
| **Bridge**: a flat roof held at **both** ends (a floor between two walls, the top of a window) | ✅ | PETG ≤ ~60 mm, best ≤ 30 mm. Span the short direction. Ask for `thick_bridges=1` |
| **Cantilever**: a flat roof held at one end (a lip, a tongue, a shelf) | ❌ | Turn it into a 45° chamfer, or make it a bridge, or rotate the part |
| A notch or cutout **in** a bridged roof | ❌ | It turns the lines through it into cantilevers. Move the opening into a wall |
| A window in a vertical wall | ✅ | Its top is a short bridge, or the roof itself |
| A slot that separates a feature from the bed plate around it | ✅ | Gap ≥ 0.6 mm; the feature must still start at z=0 |
| A feature that starts above the bed with nothing under it | ❌ | Extend it down to the bed and cut a clearance slot around it |

## Patterns that worked

- **Sleeve / holder printed upside down** (`projects/earbud-holder`): plate
  with ears on the bed, U of side walls + back wall straight up, floor as
  the last 2 mm bridging wall to wall. Make the held object stand so the
  floor span is its short side (22 mm, not 58 mm).
- **Ear braces**: `gusset45(ear - 1, 3)` under each ear, between the screw
  holes, so a screwdriver still reaches the heads.
- **Openings for cables or fingers**: cut them in a wall, from the roof
  down (the roof bridges over the opening), never into the roof.

- **Shallow slopes that carry water** (`projects/sink-drain`): printed lying
  down, a 3° floor becomes 0.2 mm steps about 4 mm long that hold water. Stand
  a long part on its back edge instead: gutters, grooves and falls become
  near-vertical walls, smooth along the flow. A 315 mm part then also fits a
  255 mm bed on the diagonal, and thin lap tongues start on the bed, so a
  join costs 1.5 mm of fall instead of 3. Ramp anything that starts above
  the bed at 60°, and add a brim (tall parts sway on a moving bed).
- **A single flat water face** can go face down on the bed instead: no layer
  lines at all. Nothing may stand proud of that face, so make end walls
  separate pieces that slide on (dovetail plus a flange over the gap).
- **A draining slope with a level top** (dish rack, sill cover): make it two
  layers. The slope prints face down; a rack of ribs prints upside down on its
  level tops, joined by thin bars flush with them.
- **Water round a post** (tap, pipe): run the slope past it, with a slot
  narrower than the hole, and a collar in two halves. Print the collar upside
  down: a cone 60° or steeper needs no supports. Loose fits leak a
  little under the flange. Check that slotted pieces can still be lifted out
  (`projects/sink-drain/remove.py`).
- **Gutters**: keep the sink-side crest below the back upstand everywhere,
  so an overflow goes the right way. Check it at the high end too.

## Before you hand it over

1. `model-bed.png`: no face hangs in the air apart from bridges you meant.
2. Every bridge: held at both ends, under ~60 mm in PETG (~80 mm PLA).
3. Thin walls ≥ 1.2 mm, plates ≥ 2 mm (`CLAUDE.md`). Springs may go to
   1.6 mm.
4. Export with `python -m makeit bambu out/model.stl print/<slug>-vN.3mf
   --name <slug>-vN --set enable_support=0 --set thick_bridges=1
   --set wall_loops=4`. Tell the user Bambu Studio may ignore
   per-object settings in a file it didn't write, and list them in your reply.
