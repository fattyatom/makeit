"""Can the pieces be taken apart for cleaning? (python projects/sink-drain/remove.py)
Straight pulls are checked as solids. The right strip has to be tilted out round
the tap, so its way out is searched in side view: shift x, lift z, tilt."""
import heapq
from pathlib import Path

import numpy as np
import shapely
import trimesh
from shapely import affinity
from shapely.geometry import box
from shapely.ops import unary_union

OUT = Path(__file__).parent / "out"
KEYS = ["rack-0", "rack-1", "rack-2", "sill-0", "sill-1", "sill-2", "stop-0", "stop-1", "strip-0", "strip-1", "collar-0", "collar-1", "strip-2"]
ms = {k: trimesh.load(OUT / f"i-{k}.stl") for k in KEYS}
bad = 0


def hits(m, others):
    return sum(trimesh.boolean.intersection([m, o], engine="manifold").volume for o in others)


body = trimesh.creation.cylinder(radius=21.5, segment=[[80, 420, -27], [80, 420, 73]], sections=96)
base = trimesh.creation.cylinder(radius=25, segment=[[80, 420, -27], [80, 420, -21]], sections=96)
f = np.radians(9)
normal, up = np.array([np.sin(f), 0, np.cos(f)]), np.array([0, 0, 1.0])
# In this order; collar halves go up, then apart.
pulls = {**{k: [up * 40] for k in ("rack-0", "rack-1", "rack-2", "sill-0", "sill-1", "sill-2")},
         "stop-0": [normal * 40], "stop-1": [normal * 40],
         "strip-0": [up * 40], "strip-1": [up * 40],
         "collar-1": [up * 6, np.array([50.0, 0, 0])], "collar-0": [up * 20, np.array([-50.0, 0, 0])]}
left = dict(ms)
for k in ["rack-0", "rack-1", "rack-2", "sill-0", "sill-1", "sill-2", "stop-0", "stop-1", "strip-0", "strip-1", "collar-1", "collar-0"]:
    m = left.pop(k).copy()
    worst = 0
    for leg in pulls[k]:
        for _ in range(20):
            m.apply_translation(leg / 20)
            worst = max(worst, hits(m, [*left.values(), body, base]))
    bad += worst > 0.5
    print(f"{k:9} comes off: {'yes' if worst <= 0.5 else f'NO, {worst:.1f} mm3 in the way'}")


def side(y):
    s = ms["strip-2"].section(plane_origin=[0, y, 0], plane_normal=[0, 1, 0])
    return unary_union([shapely.Polygon(d[:, [0, 2]]).buffer(0) for d in s.discrete])


room = unary_union([box(-120, -60, 0, 0), box(-1, -60, 40, -30), box(40, -60, 122, -27),
                     box(-140, 0, -120, 200)])
# Side views: at a rib, beside the tap (its base only), and through its centre.
half = np.sqrt(25**2 - 22.3**2)
views = [(side(541.5), room), (side(420 + 22.6), unary_union([room, box(80 - half, -27, 80 + half, -21)])),
         (side(420), unary_union([room, box(55, -27, 105, -21), box(58.5, -27, 101.5, 73)]))]


def way_out(lever):
    """Search with the tap's lever `lever` mm above the steel, right of the tap."""
    vs = [(p, o) for p, o in
          [*views, (side(460), unary_union([room, box(58, -27 + lever, 160, 90)]))]]
    for _, o in vs:
        shapely.prepare(o)
    seen, heap = {(0, 0, 0)}, [(0, 0, 0, 0)]

    def free(s):
        for p, o in vs:
            q = affinity.translate(affinity.rotate(p, s[2], origin=(39, -28)), s[0], s[1])
            if o.intersects(q) and o.intersection(q).area > 0.6:
                return False
        return True

    while heap:
        _, x, z, a = heapq.heappop(heap)
        if x <= -76:
            return True
        for d in ((-2, 0, 0), (2, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 2), (0, 0, -2)):
            s = (x + d[0], z + d[1], a + d[2])
            if s in seen or not (-84 <= s[0] <= 20 and -10 <= s[1] <= 80 and -40 <= s[2] <= 10):
                continue
            seen.add(s)
            if free(s):
                heapq.heappush(heap, (s[0] + 0.3 * abs(s[1]), *s))
    return False


if __name__ == "__main__":
    from multiprocessing import Pool
    hs = [100, 60, 50, 45, 40, 35, 30, 25]
    with Pool(4) as pool:
        for h, ok in zip(hs, pool.map(way_out, hs, chunksize=1)):
            print(f"right strip, lever at least {h} mm above the steel: {'comes out' if ok else 'STUCK'}")
            bad += h == 100 and not ok
    raise SystemExit(1 if bad else 0)
