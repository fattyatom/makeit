// Sink drain v11: loose pieces that send every drop from the window sill into
// the sink.
//   sill   - ribbed cover on the sill (2 pieces, standing-seam join)
//   strip  - cover on the 40 mm strip: a gutter along the sill face, a crest,
//            then a slope over the sink's edge. 0 = wall end, 1 = middle with
//            the collector and chute, 2 = right end
//   plinth - roof round the tap base, falling into the chute (2 halves)
//
// Everything prints standing on an edge, so every surface water runs over is
// a near-vertical wall in the print: smooth along the flow, no stair-steps,
// and no overhang flatter than 60 degrees.
//
// Installed frame: x = toward the sink, x=0 at the sill's front face; y =
// along the window from the left wall; z = up, z=0 on the sill top.
use <../../lib/makeit.scad>

/* [Measured] */
sill_length = 630;     // photo annotation: left wall to the window mullion
sill_depth = 120;      // user: window frame to the sill's front edge
riser_drop = 30;       // photo annotation: sill top down to the strip
strip_width = 40;      // user: sill face to the sink's edge; base width confirmed by the v7 test print
rim_h = 3;             // user: sink edge above the strip
spout_y = 380;         // user: left edge of the chute, from the left wall
spout_reach = 100;     // user: at least this far out from the sill face
tap_gap = 55;          // user: sill face to the tap base
tap_base_d = 50;       // user sketch
tap_base_h = 6;        // user sketch
tap_body_d = 43;       // user sketch
tap_body_h = 100;      // user sketch
tap_left = 395;        // user: tap's left-most point from the left wall

/* [Design] */
front_raise = 6;       // user (v11): sill cover's front edge raised this much
nose = 8;              // sill cover overhang past the sill's face
nose_t = 3;            // its thickness
groove_fall = 3.5;     // sill grooves, toward the sink (deg)
rib_count = 30;        // rib pitches along the sill
rib_h = 4;             // rib height at the back; tops are level
end_wall_h = 4;        // sill end walls above the rib tops
end_wall_t = 2;
wall_t = 1.6;
g_high = 3.2;          // gutter floor at both outer ends
upstand_top = 4.7;     // back upstand, level all along
spill = 0.8;           // crest at least this far below the upstand
crest_x = 16.5;        // crest between the gutter and the front slope
crest_h = 3;           // crest above the gutter floor
lip_x = 60;            // user (v11): front lip this far from the sill face, 20 past the sink's edge
front_x = 45;          // same, beside the tap
lip_room = 2;          // the long lip starts this far right of the tap cover
front_t = 3.2;         // thickness there
base_x = 39;           // block that fills the strip ends here
rim_room = 0.5;        // clearance over the sink's edge
lap = 8;               // each join: upstream piece laps this far over the next
lap_t = 1.2;           // tongue thickness
yj1 = 232;             // left join
chute_in = 14;         // chute inside width
chute_fall = 3;        // (deg)
chute_t = 1.6;         // chute floor
chute_wall = 7;        // chute walls above its floor
chute_out = 102;       // chute tip
chute_left = 20;       // user (v11): tip swings this far left
chute_dip = 70;        // chute underside stays above the steel up to here
pl_t = 2.4;            // plinth roof
pl_fall = 5;           // roof fall toward the chute (deg)
pl_back = 18;          // roof back edge, just past the strip's crest: nothing runs under it
pl_front = 4;          // past the tap base, front and right
pl_side = 6;
pl_lap = 6;

/* [Print] */
piece = "all";         // "sill" | "strip" | "plinth" | "all"
segment = -1;          // -1 = every segment of the piece
bed = 255;             // user
clearance = 0.3;
clip = [-1, 1000];     // test slices: keep only this y range
orient = "installed";  // "print": standing on the back edge (front half of the plinth: front edge)

z0 = -riser_drop;
s60 = tan(60);
under = z0 + rim_h + rim_room;       // underside over the sink's edge
step = lap_t + clearance;            // gutter drop at each join
tap_y = tap_left + tap_base_d / 2;
tap_x = tap_gap + tap_base_d / 2;

// ---------- generic solids ----------
// Skin closed profiles (equal point counts, clockwise seen from the first
// station looking along the sweep). stations = [[p0, p1, ...], ...] in 3D.
module skin(st) {
    n = len(st[0]);
    m = len(st);
    polyhedron(points = [for (s = st) each s], faces = concat(
        [[for (i = [0 : n - 1]) i]],
        [[for (i = [n - 1 : -1 : 0]) (m - 1) * n + i]],
        [for (k = [0 : m - 2], i = [0 : n - 1]) let(a = k * n + i, b = k * n + (i + 1) % n) each
            [[a, a + n, b + n], [a, b + n, b]]]), convexity = 8);
}
function rev(v) = [for (i = [len(v) - 1 : -1 : 0]) v[i]];
// Profiles below are listed counter-clockwise in (x, z); sweep along +y.
module sweep_y(ys, prof) skin([for (y = ys) let(p = prof(y)) [for (q = rev(p)) [q[0], y, q[1]]]]);
// Stations every few mm, so a twisted slope prints as one smooth surface.
function fine(a, b, d = 4) = let(n = ceil((b - a) / d)) [for (i = [0 : n]) a + (b - a) * i / n];
module extrude_y(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0, convexity = 6) children();

// ---------- sill cover ----------
xb = -(sill_depth - clearance);
function groove(x) = front_raise + nose_t + (nose - x) * tan(groove_fall);
rib_top = groove(xb) + rib_h;
sl0 = clearance;
sl1 = sill_length - clearance;
pitch = (sl1 - sl0) / rib_count;
rib_w = pitch / 2;
seam = (sl0 + sl1) / 2;              // lands on a rib
lip_t = 2;
cap_t = 2;
drip = 0.8;
assert(rib_count % 2 == 0, "the seam must land on a rib");

module sill_slab(y0, y1, lift = 0) extrude_y(y0, y1) polygon([
    [xb, 0], [-2, 0], [-2, front_raise], [nose - 1.2 - drip * s60, front_raise],
    [nose - 1.2, front_raise - drip], [nose, front_raise - drip], [nose, groove(nose) + lift], [xb, groove(xb) + lift]]);
// Everything above the groove floor + dz, up to z.
module above_floor(y0, y1, dz, z) extrude_y(y0, y1)
    polygon([[xb, groove(xb) + dz], [nose, groove(nose) + dz], [nose, z], [xb, z]]);

module sill(seg) {
    y0 = seg == 0 ? sl0 : seam + clearance / 2;
    y1 = seg == 0 ? seam - clearance / 2 : sl1;
    sill_slab(y0, y1);
    for (k = [1 : rib_count - 1]) if (k != rib_count / 2 && (k < rib_count / 2) == (seg == 0))
        translate([xb, sl0 + k * pitch - rib_w / 2, 1]) cube([-xb, rib_w, rib_top - 1]);
    ye = seg == 0 ? sl0 : sl1 - end_wall_t;
    above_floor(ye, ye + end_wall_t, -1, rib_top + end_wall_h);
    // Standing seam: segment 0 has a lip, segment 1 a cap that hooks over it.
    if (seg == 0) above_floor(y1 - lip_t, y1, -1, rib_top - cap_t - clearance);
    else {
        above_floor(y0, seam + rib_w / 2, -1, rib_top);
        above_floor(seam - rib_w / 2, y0 - lip_t - 2 * clearance, clearance, rib_top);
        translate([xb, seam - rib_w / 2, rib_top - cap_t]) cube([nose - xb, rib_w, cap_t]);
    }
}

// ---------- strip ----------
xg0 = clearance;
x_in = xg0 + wall_t;
front_top = under + front_t;
cy0 = spout_y + wall_t;              // chute inside, at the sill end
cy1 = cy0 + chute_in;
tc = tan(chute_fall);
fc = under + chute_t + (chute_dip - x_in) * tc;   // collector floor
function chute_floor(x) = fc - (x - x_in) * tc;
kc = chute_left / (chute_out - crest_x);
function shift(x) = max(0, x - crest_x) * kc;
yl0 = clearance;
yr1 = sill_length - clearance;
yj2 = cy1 + wall_t + lap + 1.5;      // right join
// Upstream gutter floors; the middle piece runs `step` below them.
gl = (g_high - fc - step) / (cy0 - yl0);
gr = (g_high - fc - step - 0.2) / (yr1 - cy1);
function g_up(y) = y <= cy0 ? g_high - (y - yl0) * gl : y >= cy1 ? g_high - (yr1 - y) * gr
                 : fc + step + 0.2 * (y - cy0) / (cy1 - cy0);
// The crest stays below the upstand, so a full or blocked gutter overflows
// into the sink and never back into the gap.
function crest(y) = min(g_up(y) + crest_h, upstand_top - spill);
echo(str("left gutter ", atan(gl), " deg, right ", atan(gr), " deg, rib tops ", rib_top, " mm"));
assert(crest_h + step < (crest_x - x_in) / s60, "gutter too narrow for its 60 degree side");
assert(atan((crest(yj1) - front_top) / (front_x - crest_x)) < 31, "left tongue underside flatter than 59 degrees");
assert(tap_gap - front_x >= 5, "strip reaches the tap");
assert(cy1 + wall_t - shift(tap_gap) < tap_left - 3, "chute hits the tap base");
assert(chute_out >= spout_reach && chute_dip > strip_width);

function top_pts(y, g, f, dz = 0) = let(c = crest(y) - dz)
    [[f, front_top - dz], [crest_x, c], [crest_x - (c - g) * s60, g]];
function foot() = [[xg0, z0], [base_x, z0], [base_x, under]];
// Full profile with gutter floor `drop` below the upstream line.
function prof(drop, f) = function(y) let(g = g_up(y) - drop) concat(foot(),
    [[f - 3.5, under], [f - 3.5, under + 1], [f - 3.5 + s60, under], [f, under]],
    top_pts(y, g, f), [[x_in, g], [x_in, upstand_top], [xg0, upstand_top]]);
// Under a tongue: everything `step` lower and no upstand.
function low(f) = function(y) let(g = g_up(y) - step) concat(foot(), [[f, under]], top_pts(y, g, f, step), [[xg0, g]]);
function tongue_prof(f) = function(y) let(g = g_up(y), t = top_pts(y, g, f)) concat(
    [[xg0, g - lap_t], [t[2][0], g - lap_t], [crest_x, t[1][1] - lap_t], [f, front_top - lap_t]],
    t, [[x_in, g], [x_in, upstand_top], [xg0, upstand_top]]);
endw = function(y) let(g = g_up(y), r = 1.5) concat(foot(), [[lip_x, under], [lip_x, front_top + r]],
    [[crest_x, crest(y) + r], [crest_x - (crest(y) - g) * s60, g + r], [xg0, g + r]]);

// Wedge beyond a 60 degree scarf through the upstand: the join's gap runs
// back upstream from the gutter to the sill face. dir = flow direction.
module scarf(y, dir) extrude_z(z0 - 1, upstand_top + 1)
    polygon([[xg0 - 1, y - dir * (wall_t + 1) / s60], [x_in, y], [x_in, y + dir * 20], [xg0 - 1, y + dir * 20]]);
module extrude_z(a, b) translate([0, 0, a]) linear_extrude(b - a) children();

module tongue(y, dir) difference() {
    yt = y + dir * lap;
    sweep_y(dir > 0 ? fine(y - 0.01, yt) : fine(yt, y + 0.01), tongue_prof(dir > 0 ? lip_x : front_x));
    scarf(yt, dir);
}

// Middle piece's main run, upstand starting at the scarf after a tongue.
module mid_run() {
    a = yj1 + clearance;
    b = yj2 - clearance;
    ya = yj1 + lap + clearance;
    yb = yj2 - lap - clearance;
    sweep_y(fine(a, ya + 0.01), low(lip_x));
    sweep_y(fine(yb - 0.01, b), low(front_x));
    sweep_y(fine(ya, cy0), prof(step, lip_x));
    sweep_y(fine(cy0 - 0.01, yb), prof(step, front_x));
    // Upstand carried back to the scarf faces.
    for (e = [[ya, 1], [yb, -1]]) intersection() {
        scarf(e[0], e[1]);
        translate([xg0, e[0] - 2, fc]) cube([wall_t, 4, upstand_top - fc]);
    }
}

function chute_top(x) = min(chute_floor(x) + chute_wall, fc + step + crest_h + (x - crest_x) / s60);
function chute_ring(x, bot) = let(d = shift(x), f = chute_floor(x), t = chute_top(x)) [for (p = [
    [cy0 - wall_t, bot], [cy1 + wall_t, bot], [cy1 + wall_t, t], [cy1, t], [cy1, f], [cy0, f], [cy0, t], [cy0 - wall_t, t]])
    [x, p[0] - d, p[1]]];
module chute() {
    xk = crest_x + (chute_wall - step - crest_h + 1) * s60;
    skin([for (x = [crest_x, xk, base_x]) chute_ring(x, z0)]);
    skin([for (x = [base_x - 0.01, chute_dip, chute_out]) chute_ring(x, min(under, chute_floor(x) - chute_t))]);
}
module chute_inside() {
    skin([for (x = [crest_x - 0.01, chute_out + 1]) [for (p = [[cy0, 0], [cy1, 0], [cy1, 40], [cy0, 40]])
        [x, p[0] - shift(x), chute_floor(x) + p[1]]]]);
    skin([for (x = [x_in, crest_x]) [for (p = [[cy0, 0], [cy1, 0], [cy1, 40], [cy0, 40]])
        [x, p[0], chute_floor(x) + p[1]]]]);
}

module strip(seg) {
    if (seg == 0) {
        sweep_y(fine(yl0, yj1), prof(0, lip_x));
        sweep_y([yl0, yl0 + wall_t], endw);
        tongue(yj1, 1);
    } else if (seg == 1) {
        difference() { mid_run(); chute_inside(); }
        chute();
    } else {
        sweep_y(fine(yj2, py1 + lip_room + 0.01), prof(0, front_x));
        sweep_y(fine(py1 + lip_room, yr1), prof(0, lip_x));
        sweep_y([yr1 - wall_t, yr1], endw);
        tongue(yj2, -1);
    }
}

// ---------- plinth ----------
// Roof plane parallel to the chute's right wall top, which it rests on; the
// right skirt stands on the steel (rim_h above the strip).
steel = z0 + rim_h;
ky = tan(pl_fall);
kx = -tc + ky * kc;
px1 = tap_gap + tap_base_d + pl_front;
py1 = tap_left + tap_base_d + pl_side;
function pl_left(x) = cy1 - 1.5 - shift(x);
function pl_low(x, y) = chute_floor(pl_back) + chute_wall + (x - pl_back) * kx + (y - (cy1 - shift(pl_back))) * ky;
module roof(xa, xe, a = 0, b = pl_t) skin([for (x = [xa, xe]) [
    [x, pl_left(x), pl_low(x, pl_left(x)) + a], [x, py1, pl_low(x, py1) + a],
    [x, py1, pl_low(x, py1) + b], [x, pl_left(x), pl_low(x, pl_left(x)) + b]]]);
module skirt(xa, xe, ya) skin([for (x = [xa, xe]) [
    [x, ya, steel], [x, py1, steel], [x, py1, pl_low(x, py1) + 0.5], [x, ya, pl_low(x, ya) + 0.5]]]);
module plinth(half) difference() {
    if (half == 0) {
        roof(pl_back, tap_x);
        roof(tap_x - 0.01, tap_x + pl_lap, (pl_t + 0.2) / 2);
        difference() {
            skirt(front_x + 1, tap_x, py1 - wall_t);
            // The skirt grows out of the roof at 60 degrees in the print.
            extrude_y(py1 - 5, py1 + 1) polygon([[front_x, steel - 1],
                [front_x + 1 + (pl_low(front_x + 1, py1) - steel + 1) * s60, steel - 1], [front_x + 1, pl_low(front_x + 1, py1)], [front_x, pl_low(front_x + 1, py1)]]);
        }
    } else {
        roof(tap_x + pl_lap + clearance, px1);
        roof(tap_x + clearance, tap_x + pl_lap + clearance + 0.01, 0, (pl_t - 0.2) / 2);
        skirt(tap_x + clearance, px1, py1 - wall_t);
        skirt(px1 - wall_t, px1, tap_left);
    }
    translate([tap_x, tap_y, z0]) cylinder(d = tap_body_d + 1.4, h = 80, $fn = 96);
}

// ---------- previews and placing ----------
module context() {
    color("Gainsboro") translate([-sill_depth, 0, z0]) cube([sill_depth, sill_length, riser_drop]);
    color("BurlyWood") translate([0, 0, z0 - 3]) cube([strip_width, sill_length, 3]);
    color("LightSteelBlue") translate([strip_width, 0, z0 - 3]) cube([4, spout_y + 10, 3 + rim_h]);
    color("LightSteelBlue") translate([strip_width, spout_y + 10, z0 - 3]) cube([90, sill_length - spout_y - 10, 3 + rim_h]);
    color("Silver") translate([tap_x, tap_y, steel]) {
        cylinder(d = tap_base_d, h = tap_base_h, $fn = 72);
        cylinder(d = tap_body_d, h = tap_body_h, $fn = 72);
    }
}
module body(p, s) keep_y(clip[0], clip[1]) {
    if (p == "sill") sill(s);
    else if (p == "strip") strip(s);
    else plinth(s);
}
module print_piece(p, s) {
    if (p == "plinth" && s == 1) translate([0, 0, px1]) rotate([0, 90, 0]) body(p, s);
    else translate([0, 0, p == "sill" ? -xb : p == "strip" ? -xg0 : -pl_back]) rotate([0, -90, 0]) body(p, s);
}

todo = [for (p = piece == "all" ? ["sill", "strip", "plinth"] : [piece])
    for (s = segment >= 0 ? [segment] : [0 : p == "strip" ? 2 : 1]) [p, s]];
colors = [["CornflowerBlue", "SteelBlue"], ["Gold", "Orange", "Gold"], ["MediumSeaGreen", "SeaGreen"]];
if (orient == "print")
    for (i = [0 : len(todo) - 1]) translate([i * 60, 0, 0]) print_piece(todo[i][0], todo[i][1]);
else {
    %context();
    for (t = todo) color(colors[t[0] == "sill" ? 0 : t[0] == "strip" ? 1 : 2][t[1]]) body(t[0], t[1]);
}
