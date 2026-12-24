"""Check the release pieces in the installed frame: closed solids, no clashes,
no downward print face flatter than 57 degrees (python projects/sink-drain/check.py)."""
import sys
from itertools import combinations
from pathlib import Path

import numpy as np
import trimesh

OUT = Path(__file__).parent / "out"
KEYS = ["sill-0", "sill-1", "sill-2", "rack-0", "rack-1", "rack-2", "strip-0", "strip-1", "strip-2", "collar-0", "collar-1", "stop-0", "stop-1"]
bad = 0
ms = {k: trimesh.load(OUT / f"i-{k}.stl") for k in KEYS}
for k, m in ms.items():
    p = trimesh.load(OUT / f"p-{k}.stl")          # as it goes on the bed
    z = p.triangles[:, :, 2]
    bed = z.max(axis=1) < p.bounds[0, 2] + 0.01
    over = (p.face_normals[:, 2] < -np.cos(np.radians(57))) & ~bed
    # A level ledge up to 2 mm wide prints clean: only the channel in the joins.
    ledges = sum(a for a, t in zip(p.area_faces[over], p.triangles[over]) if np.ptp(t[:, 1]) <= 2.0)
    area = p.area_faces[over].sum() - ledges
    parts = len(p.split(only_watertight=False))
    ok = p.is_watertight and parts == 1 and area < 0.05
    bad += not ok
    print(f"{k:8} {np.round(p.extents, 1)} {p.volume / 1000:6.0f} cm3 closed={p.is_watertight} parts={parts} "
          f"bed={p.area_faces[bed].sum():.0f} mm2 overhang={area:.2f} mm2, ledges under 2 mm={ledges:.0f} mm2")
for a, b in combinations(KEYS, 2):
    v = trimesh.boolean.intersection([ms[a], ms[b]], engine="manifold").volume
    if v > 0.5:
        bad += 1
        print(f"CLASH {a} / {b}: {v:.1f} mm3")

# The kitchen: sill, strip, sink edge (steel 3 mm up, taken as flat to
# x=70 at the bowl and x=122 from the tap to the right), tap.
def box(lo, hi):
    return trimesh.creation.box(bounds=[lo, hi])


tap = trimesh.creation.cylinder(radius=25, segment=[[80, 420, -27], [80, 420, -21]], sections=96)
room = {"sill": box([-120, 0, -30], [0, 630, 0]), "strip": box([0, 0, -33], [40, 630, -30]),
        "steel": box([40, 0, -33], [70, 630, -27]), "ledge": box([40, 380, -33], [122, 630, -27]), "tap base": tap,
        "tap body": trimesh.creation.cylinder(radius=21.5, segment=[[80, 420, -27], [80, 420, 73]], sections=96)}
for k, m in ms.items():
    for r, b in room.items():
        v = trimesh.boolean.intersection([m, b], engine="manifold").volume
        if v > 0.5:
            bad += 1
            print(f"CLASH {k} / {r}: {v:.1f} mm3")


def drain(keys, outlet_x, sources):
    """Flood the top surface of `keys` from its legal outlets (x >= outlet_x)
    and report the deepest pool, then follow drops from `sources`."""
    import heapq
    h = 0.5
    xs = np.arange(-119.5, 130, h) if outlet_x < 20 else np.arange(0.55, 130, h)
    ys = np.arange(0.55, 629.6, h)
    tris = np.concatenate([ms[k].triangles for k in keys])
    z = np.full((len(xs), len(ys)), -np.inf)
    for t in tris:                                # z-buffer from above
        (x0, y0), (x1, y1) = t[:, :2].min(0), t[:, :2].max(0)
        i = np.arange(*np.searchsorted(xs, [x0, x1 + 1e-9]))
        j = np.arange(*np.searchsorted(ys, [y0, y1 + 1e-9]))
        d = (t[1, 0] - t[0, 0]) * (t[2, 1] - t[0, 1]) - (t[2, 0] - t[0, 0]) * (t[1, 1] - t[0, 1])
        if not len(i) or not len(j) or abs(d) < 1e-9:
            continue
        X, Y = np.meshgrid(xs[i] - t[0, 0], ys[j] - t[0, 1], indexing="ij")
        u = (X * (t[2, 1] - t[0, 1]) - Y * (t[2, 0] - t[0, 0])) / d
        v = (Y * (t[1, 0] - t[0, 0]) - X * (t[1, 1] - t[0, 1])) / d
        zz = np.where((u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6),
                      t[0, 2] + u * (t[1, 2] - t[0, 2]) + v * (t[2, 2] - t[0, 2]), -np.inf)
        ix = np.ix_(i, j)
        z[ix] = np.maximum(z[ix], zz)
    solid = np.isfinite(z)
    fill, nxt, seen = z.copy(), {}, np.zeros(z.shape, bool)
    heap = []
    for i, j in zip(*np.nonzero(solid)):          # a cell on the open sink side
        if xs[i] >= outlet_x and not solid[i + 1:, j].any():     # not the hole round the tap
            heapq.heappush(heap, (z[i, j], i, j))
            seen[i, j] = True
    while heap:
        f, i, j = heapq.heappop(heap)
        for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
            if 0 <= a < len(xs) and 0 <= b < len(ys) and solid[a, b] and not seen[a, b]:
                seen[a, b] = True
                fill[a, b] = max(f, z[a, b])
                nxt[a, b] = (i, j)
                heapq.heappush(heap, (fill[a, b], a, b))
    pool = np.where(solid & seen, fill - np.where(solid, z, 0), 0)
    k = np.unravel_index(pool.argmax(), pool.shape)
    out = [f"water on {'+'.join(keys)}: undrained cells {int((solid & ~seen).sum())}, "
          f"pool cells >0.2 mm {int((pool > 0.2).sum())}, deepest {pool.max():.2f} mm at x={xs[k[0]]:.1f} y={ys[k[1]]:.1f}"]
    for x, y in sources:
        c = (int(round((x - xs[0]) / h)), int(round((y - ys[0]) / h)))
        while c in nxt:
            c = nxt[c]
        out.append(f"   drop at x={x} y={y} leaves at x={xs[c[0]]:.1f} y={ys[c[1]]:.1f}")
    return "\n".join(out)


if __name__ == "__main__":
    from multiprocessing import Pool
    strips = ["strip-0", "strip-1", "strip-2", "collar-0", "collar-1", "stop-0", "stop-1"]
    jobs = [(["sill-0", "sill-1", "sill-2"], 7, [(-110, 20), (-110, 209), (-110, 312), (-110, 610)]),
            (strips, 44, [(5, 14), (5, 100), (5, 199), (5, 386), (5, 389), (30, 400), (30, 420), (30, 440), (52, 421), (60, 455), (112, 420), (5, 500), (5, 615)])]
    with Pool(2) as pool:
        for text in pool.starmap(drain, jobs):
            print(text)
    sys.exit(1 if bad else 0)
