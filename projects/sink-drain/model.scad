// Sink drain v13: loose pieces that send water from the window sill straight
// into the sink.
//   sill  - ribbed cover on the sill (2 pieces, standing-seam join). Prints
//           standing on its back edge, so the grooves have no stair-steps.
//   strip - one flat slope from under the sill cover's nose to a lip past the
//           sink's edge, and right over the steel ledge past the tap (3 pieces). Prints with the water side on the bed.
//   collar - two halves round the tap body, sitting in the strip's hole; the
//           front one also closes the slot. It prints standing on its front edge.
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
front_raise = 1.5;     // sill cover's front edge raised, to clear the strip under its nose
nose = 8;              // sill cover overhang past the sill's face
nose_t = 3;            // its thickness
groove_fall = 3.5;     // sill grooves, toward the sink (deg)
rib_count = 30;        // rib pitches along the sill
rib_h = 4;             // rib height at the back; tops are level
end_wall_h = 4;        // sill end walls above the rib tops
end_wall_t = 2;
lip_x = 60;            // user (v11): front lip this far from the sill face, 20 past the sink's edge
lip2_x = 128;          // same from the tap to the right end: past the ledge the tap stands on, whose edge the photo puts at 114-122 (camera fit, not measured)
foot_x = 100;          // feet under the strip start here, on the ledge
fall = 9;              // the strip's slope (deg); as steep as the tap base (6 high) allows
back_z = -1;           // strip's back edge, just under the sill cover's nose
plate_t = 2.6;         // strip's thickness over the ledge
ribs = [389, 452, 540, 621];   // under it, each with a foot on the steel
rib_t = 3;
base_x = 39;           // block that fills the strip ends here
rim_room = 0.5;        // clearance over the sink's edge
joins = [200, 387];    // strip joins; the ledge and the tap are all in the last piece
tongue_t = 2;          // join: the left piece laps over the right one
chan_h = 2;            // and a channel under the lap carries leaks to the sink
ledge = 4.1;           // reach of the channel's floor
stop_h = 8;            // user (v12): stoppers this high above the strip
stop_t = 2.4;
flange_w = 7;          // stopper's flange over the strip
flange_t = 1.2;
key = [8, 12, 5];      // dovetail: neck, tail, length
key_u = 22;            // its place down the slope
tap_play = 0.6;        // collar to tap body, all round
col_t = 1.8;           // collar wall in the strip's hole
col_r = 29;            // collar's flange over the strip; covers the hole
col_h = 8.5;           // collar height above the strip
col_lap = 28.5;        // front half laps this far either side over the strip
col_seam = 3;          // halves meet this far downhill of the tap's centre
throat = 44.5;         // slot the tap body passes when the strip slides in; narrower than the collar

/* [Print] */
piece = "all";         // "sill" | "strip" | "collar" | "stop" | "all"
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
function groove(x) = front_raise + nose_t + (nose - x) * tan(groove_fall);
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
    if (seg == 0) above_floor(y1 - seam_lip, y1, -1, rib_top - cap_t - clearance);
    else {
        above_floor(y0, seam + rib_w / 2, -1, rib_top);
        above_floor(seam - rib_w / 2, y0 - seam_lip - 2 * clearance, clearance, rib_top);
        translate([xb, seam - rib_w / 2, rib_top - cap_t]) cube([nose - xb, rib_w, cap_t]);
    }
}

// ---------- strip ----------
xg0 = clearance;
function face(x) = back_z - (x - xg0) * tan(fall);
function below(x) = face(x) - plate_t / cos(fall);
col_ri = tap_body_d / 2 + tap_play;
col_ro = col_ri + col_t;
hole_r = col_ro + 0.25;
ys0 = clearance + stop_t + key_gap / 2;      // strip ends, inside the stoppers
ys1 = sill_length - clearance - stop_t - key_gap / 2;
echo(str("strip falls ", fall, " deg, rib tops ", rib_top, " mm"));
assert(joins[1] <= tap_left - 5, "the tap cuts into the join");
assert(below(tap_gap + tap_base_d) >= z0 + rim_h + tap_base_h + 0.4, "strip touches the tap base");
assert(lip2_x >= tap_gap + tap_base_d + 5, "lip must reach past the tap base");
assert(throat > tap_body_d + 1 && throat < 2 * sqrt(pow(col_ro, 2) - pow(col_seam, 2)), "throat must pass the tap but hold the collar");
assert(face(nose) < front_raise - drip - 2.4, "sill cover's nose too close to the strip");

// Face frame: u down the slope from the back edge, y, d = depth below the
// water side. In the print d is up.
module in_face() multmatrix([[cos(fall), 0, -sin(fall), xg0], [0, 1, 0, 0],
    [-sin(fall), 0, -cos(fall), back_z], [0, 0, 0, 1]]) children();
module on_bed() multmatrix([[cos(fall), 0, -sin(fall), 0], [0, -1, 0, 0],
    [-sin(fall), 0, -cos(fall), 0], [0, 0, 0, 1]]) translate([-xg0, 0, -back_z]) children();
module in_face_yd() in_face() rotate([90, 0, 90]) translate([0, 0, -20]) linear_extrude(160) children();

// Left of the tap: a solid block, over the sink's edge into the bowl.
module sec_bowl() polygon([[xg0, z0], [base_x, z0], [base_x, under],
    [lip_x - 3.5, under], [lip_x - 3.5, under + 1], [lip_x - 3.5 + s60, under],
    [lip_x, under], [lip_x, face(lip_x)], [xg0, back_z]]);
// From the tap to the right: the same slope as a plate over the ledge, open
// at the front so the steel under it can dry.
module sec_ledge() let(g = lip2_x - 3.5) polygon([[xg0, z0], [base_x, z0], [base_x, below(base_x)],
    [g, below(g)], [g, below(g) + 1], [g + s60, below(g + s60)],
    [lip2_x, below(lip2_x)], [lip2_x, face(lip2_x)], [xg0, back_z]]);
module rib(y) extrude_y(y, y + rib_t) let(e = foot_x + 6) polygon([[base_x - 1, under + 3], [e - 6, under + 3], [e - 6, under],
    [e, under], [e, below(e) + 0.5], [base_x - 1, below(base_x - 1) + 0.5]]);
module strip_run() {
    extrude_y(ys0, joins[1]) sec_bowl();
    difference() {
        union() {
            extrude_y(joins[1] - 0.01, ys1) sec_ledge();
            for (y = ribs) rib(y);
        }
        translate([tap_x, tap_y, z0]) {
            cylinder(r = hole_r, h = 60, $fn = 128);
            translate([0, -throat / 2, 0]) cube([60, throat, 60]);
            cylinder(r = tap_base_d / 2 + 0.5, h = rim_h + tap_base_h + 0.4, $fn = 96);
        }
    }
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

// ---------- tap collar ----------
// A cone on the slope sheds water round the tap; a short wall below it sits
// in the strip's hole. The front half can't slide out through the throat.
module on_slope() translate([tap_x, tap_y, face(tap_x)]) rotate([0, fall, 0]) children();
// The front half runs on to the lip as a low hip and plugs the slot.
module cone() {
    cylinder(r = col_r, h = 1, $fn = 128);
    translate([0, 0, 0.99]) cylinder(r1 = col_r, r2 = col_ro + 1, h = col_h - 2, $fn = 128);
    translate([0, 0, col_h - 1.02]) cylinder(r = col_ro + 1, h = 1.02, $fn = 128);
}
module collar(seg) difference() {
    union() {
        on_slope() if (seg == 0) cone(); else hull() {
            cone();
            translate([lip2_x - tap_x, -col_lap, 0]) cube([6, 2 * col_lap, 1]);
        }
        intersection() {
            translate([tap_x, tap_y, z0]) {
                cylinder(r = col_ro, h = 60, $fn = 128);
                if (seg == 1) translate([0, 0.25 - throat / 2, 0]) cube([80, throat - 0.5, 60]);
            }
            on_slope() translate([-50, -50, -plate_t + 0.2]) cube([150, 100, plate_t]);
        }
    }
    translate([lip2_x, 0, -100]) cube([100, sill_length, 200]);
    // Groove under the flange: catches water that creeps in and leads it to the front.
    on_slope() translate([0, 0, -0.01]) difference() {
        cylinder(r = col_r - 1.2, h = 0.7, $fn = 128);
        translate([0, 0, -1]) cylinder(r = col_r - 3.4, h = 3, $fn = 128);
        if (seg == 1) translate([0, -50, -1]) cube([100, 100, 3]);
    }
    if (seg == 1) on_slope() for (m = [0, 1]) mirror([0, m, 0])
        translate([-0.01, col_r - 3.4, -0.01]) cube([100, 2.2, 0.7]);
    translate([tap_x, tap_y, z0]) cylinder(r = col_ri, h = 80, $fn = 128);
    translate([tap_x + col_seam + (seg == 0 ? -clearance / 2 : clearance / 2 - 100), tap_y - 50, z0]) cube([100, 100, 80]);
}

// ---------- end stoppers ----------
module stop_left(lip) {
    ya = clearance;
    // Plate: closes the strip's end; its wall starts clear of the sill cover's nose.
    extrude_y(ya, ya + stop_t) polygon([[xg0, z0], [base_x, z0], [base_x, under], [lip, under],
        [lip, face(lip) + stop_h], [nose + 0.6, face(nose + 0.6) + stop_h], [nose + 0.6, front_raise - drip - 0.4], [xg0, back_z]]);
    intersection() {
        in_face() translate([0, ya, -flange_t]) cube([140, stop_t + flange_w, flange_t - 0.05]);
        translate([3, 0, -50]) cube([lip - 3, 20, 100]);
    }
    in_face() translate([key_u, ya + stop_t, -0.5]) linear_extrude(13) dovetail(0);
}
module stop(seg) if (seg == 0) stop_left(lip_x); else translate([0, sill_length, 0]) mirror([0, 1, 0]) stop_left(lip2_x);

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
    else if (p == "collar") collar(s);
    else stop(s);
}
module print_piece(p, s) {
    if (p == "sill") translate([0, 0, -xb]) rotate([0, -90, 0]) body(p, s);
    else if (p == "strip") on_bed() body(p, s);
    else if (p == "collar" && s == 1) translate([0, 0, lip2_x]) rotate([0, 90, 0]) body(p, s);
    else if (p == "collar") translate([0, 0, col_h]) rotate([180, 0, 0]) rotate([0, -fall, 0])
        translate([-tap_x, -tap_y, -face(tap_x)]) body(p, s);
    else if (s == 0) translate([0, 0, -clearance]) rotate([90, 0, 0]) body(p, s);
    else translate([0, 0, sill_length - clearance]) rotate([-90, 0, 0]) body(p, s);
}

todo = [for (p = piece == "all" ? ["sill", "strip", "collar", "stop"] : [piece])
    for (s = segment >= 0 ? [segment] : [0 : p == "strip" ? 2 : 1]) [p, s]];
function col(p, s) = p == "sill" ? ["CornflowerBlue", "SteelBlue"][s] : p == "strip" ? ["Gold", "Orange", "Gold"][s]
    : p == "collar" ? ["Tomato", "Salmon"][s] : ["MediumSeaGreen", "SeaGreen"][s];
if (orient == "print")
    for (i = [0 : len(todo) - 1]) translate([i * 80, 0, 0]) print_piece(todo[i][0], todo[i][1]);
else {
    %context();
    for (t = todo) color(col(t[0], t[1])) body(t[0], t[1]);
}
