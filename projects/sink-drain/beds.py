"""Pack the release pieces onto 255 mm beds and write one 3MF per bed, plus a
Bambu Studio / Orca project 3MF with one plate per bed
(projects/sink-drain/release.sh runs it after exporting every piece)."""
import math
import sys
import zipfile
from pathlib import Path

import trimesh

BED, GAP = 255.0, 12.0
# Bambu Studio lays plates out in a grid, ceil(sqrt(n)) columns, each plate
# (bed width x 1.2) from the last; its beds are 256 mm.
PLATE_STRIDE = 256 * 1.2
OUT = Path(__file__).parent / "out"
PRINT = Path(__file__).parent / "print"
VERSION = sys.argv[1] if len(sys.argv) > 1 else "v15"

# Each bed: pieces placed left to right; a [list] is a column stacked front to back.
# Plates and strip lie on their water side, the racks on their rib tops.
BEDS = [
    ["rack-0", "sill-0"],
    ["rack-1", "sill-1"],
    ["rack-2", "sill-2"],
    ["strip-2", ["collar-0", "collar-1"]],
    ["strip-0", "strip-1", ["stop-0@90", "stop-1@90"]],
]
# Small pieces put in a free corner: bed index -> [(key, x, y of its corner)].
EXTRA = {}
# PETG process settings, written per object (Bambu Studio / Orca read these
# as object overrides). Every piece: 0.2 mm layers, 3 walls, 15 % gyroid,
# no supports (nothing needs them).
COMMON = {"layer_height": "0.2", "wall_loops": "3", "top_shell_layers": "5", "bottom_shell_layers": "4",
          "sparse_infill_density": "15%", "sparse_infill_pattern": "gyroid", "enable_support": "0",
          "seam_position": "aligned"}
SETTINGS = {
    "sill": {"brim_type": "no_brim", "sparse_infill_density": "10%"},
    "rack": {"brim_type": "no_brim"},
    # 62 mm wide and flat on the bed.
    "strip": {"brim_type": "no_brim"},
    "tap": {"brim_type": "outer_only", "brim_width": "5"},
    "stopper": {"brim_type": "no_brim"},
}
# Filament settings live in the filament preset, not per object, so they go
# in the project description.
DESCRIPTION = ("PETG. Nozzle 240 C (245 C first layer), bed 75 C on textured PEI (use glue stick on smooth PEI), "
               "part fan 30-40 %, overhang/bridge fan 90 %, max volumetric speed 12 mm3/s, "
               "dry the filament (65 C, 4-6 h) if it has been open. Per-object process settings are set in this file: "
               "0.2 mm layers, 3 walls, 5 top / 4 bottom layers, 15 % gyroid (sill 10 %), no supports. Keep the pieces as placed: the water sides of the plates and strip are on the bed.")

NAMES = {"sill-0": "sill-plate-left", "sill-1": "sill-plate-middle", "sill-2": "sill-plate-right",
         "rack-0": "rack-left", "rack-1": "rack-middle", "rack-2": "rack-right", "strip-0": "strip-left", "strip-1": "strip-middle",
         "strip-2": "strip-right", "collar-0": "tap-collar-back", "collar-1": "tap-collar-front", "stop-0": "stopper-left", "stop-1": "stopper-right",
         "ts-end": "test-strip-end", "ts-join-left": "test-strip-join-a", "ts-join-right": "test-strip-join-b",
         "ts-stop": "test-stopper-left", "ts-tap": "test-strip-tap"}


def load(key):
    """key, optionally with @degrees to turn the piece about z."""
    key, _, turn = key.partition("@")
    m = trimesh.load(OUT / f"p-{key}.stl")
    if turn:
        m.apply_transform(trimesh.transformations.rotation_matrix(math.radians(float(turn)), [0, 0, 1]))
    m.apply_translation(-m.bounds[0])
    return m


def rack_and_plate(rack, plate):
    """A rack with its plate beside it. The rack's end wall sticks out past the
    ribs, so the plate slides 3 mm along to pass it."""
    a, b = (trimesh.load(OUT / f"p-{k}.stl") for k in (rack, plate))
    b.apply_translation([1.0 - b.bounds[0][0], {"0": -3, "2": 3}.get(rack[-1], 0), 0])
    assert trimesh.boolean.intersection([a, b], engine="manifold").volume < 1e-6
    return [(rack, a), (plate, b)]


def layout(bed):
    if bed[0] in ("rack-0", "rack-1", "rack-2"):
        return centre(rack_and_plate(*bed), 2.5)
    placed, x = [], 0.0
    for col in bed:
        col = col if isinstance(col, list) else [col]
        meshes = [(k.partition("@")[0], load(k)) for k in col]
        w = max(m.extents[0] for _, m in meshes)
        y = 0.0
        for k, m in meshes:
            m.apply_translation([x, y, 0])
            placed.append((k, m))
            y += m.extents[1] + GAP
        x += w + GAP
    return centre(placed, 4.5)


def centre(placed, edge):
    """Centre the group on the bed and check it fits, `edge` mm from the sides."""
    lo = min(m.bounds[0][0] for _, m in placed), min(m.bounds[0][1] for _, m in placed)
    hi = max(m.bounds[1][0] for _, m in placed), max(m.bounds[1][1] for _, m in placed)
    assert max(hi[0] - lo[0], hi[1] - lo[1]) <= BED - 2 * edge, f"bed overflows: {hi[0] - lo[0]:.1f} x {hi[1] - lo[1]:.1f}"
    shift = [(BED - (hi[0] - lo[0])) / 2 - lo[0], (BED - (hi[1] - lo[1])) / 2 - lo[1], 0]
    for _, m in placed:
        m.apply_translation(shift)
    return placed, (hi[0] - lo[0], hi[1] - lo[1])


def _mesh_xml(m):
    v = "".join(f'<vertex x="{a:.4f}" y="{b:.4f}" z="{c:.4f}"/>' for a, b, c in m.vertices)
    t = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in m.faces)
    return f"<mesh><vertices>{v}</vertices><triangles>{t}</triangles></mesh>"


def write_project(path, plates):
    """plates: [[(name, mesh in bed coordinates), ...], ...] -> one 3MF with
    a plate per entry, in Bambu Studio's project layout."""
    cols = math.ceil(math.sqrt(len(plates)))
    objects, items, settings, plate_cfg = [], [], [], []
    oid = 0
    for i, plate in enumerate(plates):
        ox, oy = (i % cols) * PLATE_STRIDE, -(i // cols) * PLATE_STRIDE
        inst = []
        for name, m in plate:
            oid += 1
            objects.append(f'<object id="{oid}" type="model" name="{name}">{_mesh_xml(m)}</object>')
            items.append(f'<item objectid="{oid}" transform="1 0 0 0 1 0 0 0 1 {ox:.3f} {oy:.3f} 0" printable="1"/>')
            kind = next(k for k in SETTINGS if f"-{k}" in name)
            opts = "".join(f'<metadata key="{k}" value="{v}"/>' for k, v in {**COMMON, **SETTINGS[kind]}.items())
            settings.append(f'<object id="{oid}"><metadata key="name" value="{name}"/>'
                            f'<metadata key="extruder" value="1"/>{opts}'
                            f'<part id="1" subtype="normal_part"><metadata key="name" value="{name}"/></part></object>')
            inst.append(f'<model_instance><metadata key="object_id" value="{oid}"/>'
                        f'<metadata key="instance_id" value="0"/><metadata key="identify_id" value="{100 + oid}"/></model_instance>')
        plate_cfg.append(f'<plate><metadata key="plater_id" value="{i + 1}"/><metadata key="plater_name" value="bed {i + 1}"/>'
                         f'<metadata key="locked" value="false"/>{"".join(inst)}</plate>')
    model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
             'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021">'
             '<metadata name="Application">BambuStudio-01.10.02.76</metadata>'
             '<metadata name="BambuStudio:3mfVersion">1</metadata>'
             f'<metadata name="Title">Sink drain {VERSION}</metadata>'
             f'<metadata name="Description">{DESCRIPTION}</metadata>'
             f'<resources>{"".join(objects)}</resources><build>{"".join(items)}</build></model>')
    config = f'<?xml version="1.0" encoding="UTF-8"?>\n<config>{"".join(settings)}{"".join(plate_cfg)}</config>'
    types = ('<?xml version="1.0" encoding="UTF-8"?>\n<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
             '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
             '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
             '<Default Extension="config" ContentType="text/xml"/></Types>')
    rels = ('<?xml version="1.0" encoding="UTF-8"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
            '</Relationships>')
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)
        z.writestr("Metadata/model_settings.config", config)


plates = []
for i, bed in enumerate(BEDS, 1):
    placed, size = layout(bed)
    for key, x, y in EXTRA.get(i - 1, []):
        m = load(key)
        m.apply_translation([x, y, 0])
        assert m.bounds[1][:2].max() < BED - 4, f"{key} is off the bed"
        for _, other in placed:
            assert trimesh.boolean.intersection([m, other], engine="manifold").volume < 1e-6, f"{key} overlaps"
        placed.append((key, m))
    named = [(f"sink-drain-{VERSION}-{NAMES[k]}", m) for k, m in placed]
    plates.append(named)
    path = PRINT / f"sink-drain-{VERSION}-bed-{i}.3mf"
    write_project(path, [named])
    print(f"bed {i}: {', '.join(NAMES[k] for k, _ in placed)}  ({size[0]:.0f} x {size[1]:.0f} mm) -> {path.name}")
write_project(PRINT / f"sink-drain-{VERSION}-all-beds.3mf", plates)

# Test pieces: the strip's left end with its stopper, both sides of a join,
# and the part round the tap with its collar.
placed, size = layout([["ts-end", "ts-stop", "collar-1"], ["ts-join-left", "ts-join-right"], ["ts-tap@90", "collar-0"]])
write_project(PRINT / f"sink-drain-{VERSION}-test-slice.3mf", [[(f"sink-drain-{VERSION}-{NAMES[k]}", m) for k, m in placed]])
print(f"test slice ({size[0]:.0f} x {size[1]:.0f} mm) -> sink-drain-{VERSION}-test-slice.3mf")
print(f"all, one plate per bed -> sink-drain-{VERSION}-all-beds.3mf")
