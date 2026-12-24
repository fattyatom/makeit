// Sink drain v12: loose pieces that send water from the window sill straight
// into the sink.
//   sill  - ribbed cover on the sill (2 pieces, standing-seam join). Prints
//           standing on its back edge, so the grooves have no stair-steps.
//   strip - one flat slope from under the sill cover's nose to a lip past the
//           sink's edge (3 pieces). Prints with the water side on the bed.
//   stop  - end stoppers that slide onto the strip's two ends. Separate,
//           because nothing may stand proud of a face that lies on the bed.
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
tap_gap = 55;          // user: sill face to the tap base
tap_base_d = 50;       // user sketch
tap_base_h = 6;        // user sketch
tap_body_d = 43;       // user sketch
tap_body_h = 100;      // user sketch
tap_left = 395;        // user: tap's left-most point from the left wall

/* [Design] */
nose = 8;              // sill cover overhang past the sill's face
nose_t = 3;            // its thickness
groove_fall = 3.5;     // sill grooves, toward the sink (deg)
rib_count = 30;        // rib pitches along the sill
rib_h = 4;             // rib height at the back; tops are level
end_wall_h = 4;        // sill end walls above the rib tops
end_wall_t = 2;
lip_x = 60;            // user (v11): front lip this far from the sill face, 20 past the sink's edge
tap_x0 = 45;           // lip cut back to this beside the tap
tap_room = 8;          // cut-back this far either side of the tap base
back_z = -1;           // strip's back edge, just under the sill cover's nose
lip_t = 3.2;           // lip thickness at the front
base_x = 39;           // block that fills the strip ends here
rim_room = 0.5;        // clearance over the sink's edge
joins = [200, 387];    // strip joins; the tap cut-back is all in the last piece
tongue_t = 2;          // join: the left piece laps over the right one
chan_h = 2;            // and a channel under the lap carries leaks to the sink
ledge = 4.1;           // reach of the channel's floor
stop_h = 8;            // user (v12): stoppers this high above the strip
stop_t = 2.4;
flange_w = 7;          // stopper's flange over the strip
flange_t = 1.2;
key = [8, 12, 5];      // dovetail: neck, tail, length
key_u = 22;            // its place down the slope

/* [Print] */
piece = "all";         // "sill" | "strip" | "stop" | "all"
segment = -1;          // -1 = every segment of the piece
bed = 255;             // user
clearance = 0.3;
key_gap = 0.2;
clip = [-1, 1000];     // test slices: keep only this y range
orient = "installed";  // "print": as it goes on the bed

z0 = -riser_drop;
s60 = tan(60);
under = z0 + rim_h + rim_room;       // underside over the sink's edge
tap_y = tap_left + tap_base_d / 2;
tap_x = tap_gap + tap_base_d / 2;
module extrude_y(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0, convexity = 6) children();

// ---------- sill cover ----------
xb = -(sill_depth - clearance);
function groove(x) = nose_t + (nose - x) * tan(groove_fall);
rib_top = groove(xb) + rib_h;
sl0 = clearance;
sl1 = sill_length - clearance;
pitch = (sl1 - sl0) / rib_count;
rib_w = pitch / 2;
seam = (sl0 + sl1) / 2;              // lands on a rib
seam_lip = 2;
cap_t = 2;
drip = 0.8;
assert(rib_count % 2 == 0, "the seam must land on a rib");

module sill_slab(y0, y1, lift = 0) extrude_y(y0, y1) polygon([
    [xb, 0], [nose - 1.2 - drip * s60, 0],
    [nose - 1.2, -drip], [nose, -drip], [nose, groove(nose) + lift], [xb, groove(xb) + lift]]);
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
    if (seg == 0) above_floor(y1 - seam_lip, y1, -1, rib_top - cap_t - clearance);
    else {
        above_floor(y0, seam + rib_w / 2, -1, rib_top);
        above_floor(seam - rib_w / 2, y0 - seam_lip - 2 * clearance, clearance, rib_top);
        translate([xb, seam - rib_w / 2, rib_top - cap_t]) cube([nose - xb, rib_w, cap_t]);
    }
}

// ---------- strip ----------
xg0 = clearance;
front_top = under + lip_t;
fall = atan((back_z - front_top) / (lip_x - xg0));
function face(x) = back_z - (x - xg0) * tan(fall);
notch = [tap_left - tap_room, tap_left + tap_base_d + tap_room];
ys0 = clearance + stop_t + key_gap / 2;      // strip ends, inside the stoppers
ys1 = sill_length - clearance - stop_t - key_gap / 2;
echo(str("strip falls ", fall, " deg, rib tops ", rib_top, " mm"));
assert(joins[1] <= notch[0], "tap cut-back crosses a join");
assert(tap_gap - tap_x0 >= 5, "strip reaches the tap");
assert(face(nose) < -drip - 2, "sill cover's nose touches the strip");

// Face frame: u down the slope from the back edge, y, d = depth below the
// water side. In the print d is up.
module in_face() multmatrix([[cos(fall), 0, -sin(fall), xg0], [0, 1, 0, 0],
    [-sin(fall), 0, -cos(fall), back_z], [0, 0, 0, 1]]) children();
module on_bed() multmatrix([[cos(fall), 0, -sin(fall), 0], [0, -1, 0, 0],
    [-sin(fall), 0, -cos(fall), 0], [0, 0, 0, 1]]) translate([-xg0, 0, -back_z]) children();
module in_face_yd() in_face() rotate([90, 0, 90]) translate([0, 0, -20]) linear_extrude(120) children();

module section(f, groove = true) polygon(concat([[xg0, z0], [base_x, z0], [base_x, under]],
    groove ? [[f - 3.5, under], [f - 3.5, under + 1], [f - 3.5 + s60, under]] : [],
    [[f, under], [f, face(f)], [xg0, back_z]]));
module strip_run() {
    extrude_y(ys0, notch[0]) section(lip_x);
    extrude_y(notch[0] - 0.01, notch[1] + 0.01) section(tap_x0);
    extrude_y(notch[1], ys1) section(lip_x);
}
// Joins, in (y, d). The left piece laps over the right one; the channel
// between them follows the slope and opens under the lip, over the sink.
g = clearance / 2;
module left_of(j) polygon([[-9, -9], [j - g, -9], [j - g, 0], [j - g - tongue_t / s60, tongue_t],
    [j - ledge - clearance, tongue_t], [j - ledge - clearance, 80], [-9, 80]]);
module right_of(j) let(d = tongue_t + chan_h) polygon([[j + g, -9], [j + g, 0], [j + g - d / s60, d],
    [j - ledge, d], [j - ledge, 80], [999, 80], [999, -9]]);
module dovetail(e) polygon([[-key[0] / 2 - e, -0.1], [key[0] / 2 + e, -0.1],
    [key[1] / 2 + e, key[2] + e], [-key[1] / 2 - e, key[2] + e]]);   // (u, inward)

module strip(seg) difference() {
    intersection() {
        strip_run();
        if (seg > 0) in_face_yd() right_of(joins[seg - 1]);
        if (seg < 2) in_face_yd() left_of(joins[seg]);
    }
    if (seg == 0) in_face() translate([key_u, ys0, -1]) linear_extrude(60) dovetail(key_gap);
    if (seg == 2) in_face() translate([key_u, ys1, -1]) linear_extrude(60) mirror([0, 1]) dovetail(key_gap);
}

// ---------- end stoppers ----------
module stop_left() {
    ya = clearance;
    // Plate: closes the strip's end; its wall starts clear of the sill cover's nose.
    extrude_y(ya, ya + stop_t) polygon([[xg0, z0], [base_x, z0], [base_x, under], [lip_x, under],
        [lip_x, face(lip_x) + stop_h], [nose + 0.6, face(nose + 0.6) + stop_h], [nose + 0.6, -drip - 0.4], [xg0, back_z]]);
    intersection() {
        in_face() translate([0, ya, -flange_t]) cube([100, stop_t + flange_w, flange_t - 0.05]);
        translate([3, 0, -50]) cube([lip_x - 3, 20, 100]);
    }
    in_face() translate([key_u, ya + stop_t, -0.5]) linear_extrude(13) dovetail(0);
}
module stop(seg) if (seg == 0) stop_left(); else translate([0, sill_length, 0]) mirror([0, 1, 0]) stop_left();

// ---------- previews and placing ----------
module context() {
    color("Gainsboro") translate([-sill_depth, 0, z0]) cube([sill_depth, sill_length, riser_drop]);
    color("BurlyWood") translate([0, 0, z0 - 3]) cube([strip_width, sill_length, 3]);
    color("LightSteelBlue") translate([strip_width, 0, z0 - 3]) cube([4, 390, 3 + rim_h]);
    color("LightSteelBlue") translate([strip_width, 390, z0 - 3]) cube([90, sill_length - 390, 3 + rim_h]);
    color("Silver") translate([tap_x, tap_y, z0 + rim_h]) {
        cylinder(d = tap_base_d, h = tap_base_h, $fn = 72);
        cylinder(d = tap_body_d, h = tap_body_h, $fn = 72);
    }
}
module body(p, s) keep_y(clip[0], clip[1]) {
    if (p == "sill") sill(s);
    else if (p == "strip") strip(s);
    else stop(s);
}
module print_piece(p, s) {
    if (p == "sill") translate([0, 0, -xb]) rotate([0, -90, 0]) body(p, s);
    else if (p == "strip") on_bed() body(p, s);
    else if (s == 0) translate([0, 0, -clearance]) rotate([90, 0, 0]) body(p, s);
    else translate([0, 0, sill_length - clearance]) rotate([-90, 0, 0]) body(p, s);
}

todo = [for (p = piece == "all" ? ["sill", "strip", "stop"] : [piece])
    for (s = segment >= 0 ? [segment] : [0 : p == "strip" ? 2 : 1]) [p, s]];
colors = [["CornflowerBlue", "SteelBlue"], ["Gold", "Orange", "Gold"], ["MediumSeaGreen", "SeaGreen"]];
if (orient == "print")
    for (i = [0 : len(todo) - 1]) translate([i * 80, 0, 0]) print_piece(todo[i][0], todo[i][1]);
else {
    %context();
    for (t = todo) color(colors[t[0] == "sill" ? 0 : t[0] == "strip" ? 1 : 2][t[1]]) body(t[0], t[1]);
}
