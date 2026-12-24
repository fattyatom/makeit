"""Check the release pieces in the installed frame: closed solids, no clashes,
and no downward print face flatter than 57 degrees (python projects/sink-drain/check.py)."""
import sys
from itertools import combinations
from pathlib import Path

import numpy as np
import trimesh

OUT = Path(__file__).parent / "out"
KEYS = ["sill-0", "sill-1", "strip-0", "strip-1", "strip-2", "plinth-0", "plinth-1"]
bad = 0
ms = {k: trimesh.load(OUT / f"i-{k}.stl") for k in KEYS}
for k, m in ms.items():
    up = -1 if k == "plinth-1" else 1          # print direction along x
    down = -m.face_normals[:, 0] * up
    x = m.triangles[:, :, 0] * up
    bed = x.max(axis=1) < x.min() + 0.01
    over = (down > np.cos(np.radians(57))) & ~bed
    area = m.area_faces[over].sum()
    parts = len(m.split(only_watertight=False))
    ok = m.is_watertight and parts == 1 and area < 0.05
    bad += not ok
    print(f"{k:9} {np.round(m.extents, 1)} {m.volume / 1000:6.0f} cm3 closed={m.is_watertight} parts={parts} "
          f"bed={m.area_faces[bed].sum():.0f} mm2 overhang={area:.2f} mm2")
    for c, a in zip(m.triangles_center[over], m.area_faces[over]):
        if a > 0.05:
            print("   overhang at", np.round(c, 1), round(a, 2))
for a, b in combinations(KEYS, 2):
    v = trimesh.boolean.intersection([ms[a], ms[b]], engine="manifold").volume
    if v > 0.5:
        bad += 1
        print(f"CLASH {a} / {b}: {v:.1f} mm3")

# The kitchen: sill, strip, sink edge (steel 3 mm up, taken as flat for 30 mm
# past the edge at the chute in case the bowl drops later than 40 mm), tap.
def box(lo, hi):
    return trimesh.creation.box(bounds=[lo, hi])


tap = trimesh.creation.cylinder(radius=25, segment=[[80, 420, -27], [80, 420, -21]], sections=96)
room = {"sill": box([-120, 0, -30], [0, 630, 0]), "strip": box([0, 0, -33], [40, 630, -30]),
        "steel": box([40, 0, -33], [70, 630, -27]), "tap base": tap,
        "tap body": trimesh.creation.cylinder(radius=21.5, segment=[[80, 420, -27], [80, 420, 73]], sections=96)}
for k, m in ms.items():
    for r, b in room.items():
        v = trimesh.boolean.intersection([m, b], engine="manifold").volume
        if v > 0.5:
            bad += 1
            print(f"CLASH {k} / {r}: {v:.1f} mm3")


def overflow():
    """Along the whole run the crest must be lower than the back upstand."""
    worst = 99.0
    for k in ("strip-0", "strip-1", "strip-2"):
        lo, hi = ms[k].bounds[:, 1]
        for y in np.arange(lo + 2.1, hi - 2, 4):
            v = trimesh.intersections.mesh_plane(ms[k], [0, 1, 0], [0, y, 0]).reshape(-1, 3)
            back = v[v[:, 0] < 2][:, 2].max()
            if back < 4 or 380 < y < 397:       # under a tongue, or the chute mouth
                continue
            worst = min(worst, back - v[(v[:, 0] > 12) & (v[:, 0] < 20)][:, 2].max())
    print(f"overflow: crest at least {worst:.2f} mm below the back upstand")
    return worst < 0.5


def drain(keys, outlet_x, sources):
    """Flood the top surface of `keys` from its legal outlets (x >= outlet_x)
    and report the deepest pool, then follow drops from `sources`."""
    import heapq
    h = 0.5
    xs = np.arange(-119.5, 102, h) if outlet_x < 20 else np.arange(0.55, 102, h)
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
        if xs[i] >= outlet_x and (i + 1 == len(xs) or not solid[i + 1, j]):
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
    bad += overflow()
    strips = ["strip-0", "strip-1", "strip-2"]
    jobs = [(["sill-0", "sill-1"], 7, [(-110, 20), (-110, 312)]),
            (strips, 44, [(5, 3), (5, 200), (5, 238), (5, 410), (5, 500), (5, 626), (30, 100), (30, 236)]),
            (strips + ["plinth-0", "plinth-1"], 44, [(20, 440), (50, 448), (95, 445)])]
    with Pool(3) as pool:
        for text in pool.starmap(drain, jobs):
            print(text)
    sys.exit(1 if bad else 0)
