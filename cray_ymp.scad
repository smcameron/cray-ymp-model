// ============================================================================
// Cray Y-MP (Model D) Supercomputer - Parametric Raspberry Pi Enclosure
// ============================================================================
// Roughly 1:12 scale (~231 x 208 x 164 mm) inspired by the 1988 Cray Y-MP8:
//   - Iconic Y-shaped plan view: rectangular central mainframe stem joined
//     seamlessly to two 4-column, 90-degree curved peripheral wings (IOS/SSD)
//   - Wrap-around padded bench base with dark inset toe-kick & cushion bevel
//   - Architectural crown cap with shadow-line reveal
//   - Large internal vertical rectangular box cavity (86 x 120 mm, open top)
//     that easily fits any Raspberry Pi 3/4/5 with cooler, HAT, and cables
//   - Separate dark crown roof with a chamfered locating lip, printable
//     upside down without supports (`part = "roof"`)
// ============================================================================

/* [Part & Display] */
// Which part(s) to generate
part = "body"; // [body, roof, base_plate, ios2, ios2_body, ios2_roof, assembly, layout, exploded, cutaway]
// Uniform scale factor for all printed parts (e.g. -D 'scale=0.9'); Pi ghost stays 1:1
scale = 1.0; // [0.5:0.01:2.0]
// Show translucent Raspberry Pi 4/5 reference inside cavity (always on in cutaway)
show_pi_ghost = false;
// Preview color scheme (NASA Ames SN1002 red, NCAR blue, or corporate grey)
color_scheme = "red"; // [red, blue, grey]

/* [Overall Vertical Proportions (mm)] */
total_height = 164;
bench_height = 41;
toe_kick_h = 5;
toe_kick_inset = 2.5;
cushion_h = 6;
crown_h = 10;
crown_reveal_h = 2.5;

/* [Y-Shape Plan-View Dimensions (mm)] */
mf_width = 96;
mf_rear_y = -105;
hub_front_y = 32;
wing_cols = 4;
wing_arc_deg = 90;
wing_start_deg = 250;
r_inner = 30;
r_col = 58;
r_bench = 86;

/* [Internal Raspberry Pi Box Cavity & Access (mm)] */
// Vertical rectangular cavity width (Pi 4/5 is 56 mm wide)
cavity_w = 86;
// Vertical rectangular cavity depth/length (Pi 4/5 is 85 mm long)
cavity_d = 120;
// Rear wall thickness behind the vertical cavity
cavity_rear_wall = 8;
// Depth of the roof's locating lip projecting down into the vertical cavity
roof_lip_h = 8.0;
// Wall thickness of the hollow rectangular roof locating lip
roof_lip_wall = 3.2;
// Lead-in chamfer at the tip of the roof locating lip for easy seating
roof_lip_chamfer = 1.2;
// Orient `part = "roof"` upside down (flat crown on Z = 0) for support-free printing
flip_roof_for_print = true;
// Recessed pocket on the bottom for a removable snap/drop-in base plate
include_base_rabbet = true;
base_plate_t = 3.0;
base_rabbet_lip = 2.5;
fit_clearance = 0.4;

/* [Cable Access & Exterior Details] */
include_cable_slot = true;
cable_slot_w = 36;
cable_slot_h = 20;
include_vents = true;
vent_slot_count = 7;
vent_slot_w = 3.2;
vent_slot_pitch = 7.5;
vent_slot_h = 40;
include_details = true;
include_logo = true;

/* [Second IOS / Detached SSD Companion Unit (mm)] */
// Include freestanding curved 4-column IOS-2 opposite the fork of the Y in assembly
include_ios2_in_assembly = true;
// Y-coordinate of IOS-2 arc center in the assembled floorplan
ios2_center_y = 88;

/* [Hidden] */
$fn = 32;
eps = 0.03;
seam_overlap_deg = 0.2;

// ----------------------------------------------------------------------------
// Derived Plan-View Geometry
// ----------------------------------------------------------------------------
wing_end_deg = wing_start_deg - wing_arc_deg;
col_step_deg = wing_arc_deg / wing_cols;
half_step_deg = col_step_deg / 2;

cx = -mf_width / 2 - r_col * cos(wing_start_deg);
cy = hub_front_y - r_inner * sin(wing_start_deg);

x_bench_join = cx + r_bench * cos(wing_start_deg);
mf_bench_half_w = abs(x_bench_join);
mf_bench_overhang = mf_bench_half_w - mf_width / 2;
mf_bench_rear_y = mf_rear_y - mf_bench_overhang;

// Cavity Y placement
cavity_y0 = mf_rear_y + cavity_rear_wall;
cavity_y1 = cavity_y0 + cavity_d;
cavity_yc = (cavity_y0 + cavity_y1) / 2;

// Vertical Z breakpoints (split roof along centerline of the shadow-line reveal)
z_crown_bot = total_height - crown_h;
z_reveal_bot = z_crown_bot - crown_reveal_h;
z_roof_split = z_reveal_bot + crown_reveal_h / 2;
z_crown_bevel = total_height - 2.5;

assert(scale > 0, "scale must be positive");
// Keep physical printed fit clearance constant regardless of uniform scale factor
fit_clearance_unscaled = fit_clearance / scale;

// Derived geometry for freestanding IOS-2 companion cabinet (centered on +Y axis)
ios2_start_deg = 90 + wing_arc_deg / 2;
ios2_end_deg = 90 - wing_arc_deg / 2;
ios2_print_yc = (r_inner * sin(ios2_end_deg) + r_bench) / 2;
ios2_peg_size = 14;

// Color palette
c_main = color_scheme == "red"  ? [0.76, 0.11, 0.14] :
         color_scheme == "blue" ? [0.12, 0.30, 0.62] :
                                  [0.54, 0.56, 0.58];
c_bench = [0.20, 0.20, 0.22];
c_dark  = [0.13, 0.13, 0.15];
c_panel = [0.16, 0.16, 0.18];

// ----------------------------------------------------------------------------
// 2D Math Helpers for Exact Seam-Free Offset Polygons
// ----------------------------------------------------------------------------
// Intersect two lines: dot(P, n1) = d1 and dot(P, n2) = d2
function line_intersect(n1, d1, n2, d2) =
    let(det = n1[0] * n2[1] - n1[1] * n2[0])
    [
        (d1 * n2[1] - n1[1] * d2) / det,
        (n1[0] * d2 - d1 * n2[0]) / det
    ];

function wing_mid_angle(i) = wing_start_deg - (i + 0.5) * col_step_deg;
function wing_normal(ang) = [cos(ang), sin(ang)];

// Outer face distance from origin along unit normal wing_normal(wing_mid_angle(i))
function wing_outer_d(i, r_out, delta) =
    let(n = wing_normal(wing_mid_angle(i)))
    cx * n[0] + cy * n[1] + r_out * cos(half_step_deg) + delta;

// Inner face distance from origin along unit normal wing_normal(wing_mid_angle(i))
// (positive delta moves the inner bay wall into the bay, decreasing r_in)
function wing_inner_d(i, r_in, delta) =
    let(n = wing_normal(wing_mid_angle(i)))
    cx * n[0] + cy * n[1] + r_in * cos(half_step_deg) - delta;

// Strictly convex 6-gon for the rectangular mainframe stem + central front hub.
// All exterior faces shift perpendicularly by `delta` (positive = expand).
function mf_points_2d(half_w, rear_y, r_out, r_in, delta) =
    let(
        n_w0 = wing_normal(wing_mid_angle(0)),
        d_out0 = wing_outer_d(0, r_out, delta),
        d_in0  = wing_inner_d(0, r_in, delta),
        x_side = half_w + delta,
        y_rear = rear_y - delta,
        y_hub  = hub_front_y + delta,
        p_out_l = line_intersect([-1, 0], x_side, n_w0, d_out0),
        p_in_l  = line_intersect([0, 1], y_hub, n_w0, d_in0)
    )
    [
        [-x_side, y_rear],
        [ x_side, y_rear],
        [ x_side, p_out_l[1]],
        [ abs(p_in_l[0]), y_hub],
        [-abs(p_in_l[0]), y_hub],
        p_out_l
    ];

// Strictly convex 4-gon for column wedge `i` of the left wing.
// Wedge i=0 meets the mainframe seam cleanly (with a small eps overlap inside
// the mainframe); wedges i>0 overlap wedge i-1 slightly along the radial seam.
function wing_wedge_points_2d(i, half_w, r_out, r_in, delta) =
    let(
        n_cur = wing_normal(wing_mid_angle(i)),
        d_out_cur = wing_outer_d(i, r_out, delta),
        d_in_cur  = wing_inner_d(i, r_in, delta),
        a0 = wing_start_deg - i * col_step_deg,
        a1 = a0 - col_step_deg,

        // Start edge (toward mainframe / previous wedge): +t_cur overlaps cleanly
        p0_out = (i == 0)
            ? let(
                p_join = line_intersect([-1, 0], half_w + delta, n_cur, d_out_cur),
                t_cur = [-n_cur[1], n_cur[0]] // points toward mainframe along chord
              )
              p_join + t_cur * eps
            : let(
                n_prev = wing_normal(wing_mid_angle(i - 1)),
                d_out_prev = wing_outer_d(i - 1, r_out, delta),
                p_ray = line_intersect(n_prev, d_out_prev, n_cur, d_out_cur),
                t_cur = [-n_cur[1], n_cur[0]]
              )
              p_ray + t_cur * eps,

        p0_in = (i == 0)
            ? let(
                p_join = line_intersect([0, 1], hub_front_y + delta, n_cur, d_in_cur),
                t_cur = [-n_cur[1], n_cur[0]]
              )
              p_join + t_cur * eps
            : let(
                n_prev = wing_normal(wing_mid_angle(i - 1)),
                d_in_prev = wing_inner_d(i - 1, r_in, delta),
                p_ray = line_intersect(n_prev, d_in_prev, n_cur, d_in_cur),
                t_cur = [-n_cur[1], n_cur[0]]
              )
              p_ray + t_cur * eps,

        // End edge (toward next wedge or exposed wing tip)
        p1_out = (i == wing_cols - 1)
            ? let(
                n_tip = [sin(a1), -cos(a1)],
                d_tip = cx * n_tip[0] + cy * n_tip[1] + delta
              )
              line_intersect(n_cur, d_out_cur, n_tip, d_tip)
            : let(
                n_next = wing_normal(wing_mid_angle(i + 1)),
                d_out_next = wing_outer_d(i + 1, r_out, delta)
              )
              line_intersect(n_cur, d_out_cur, n_next, d_out_next),

        p1_in = (i == wing_cols - 1)
            ? let(
                n_tip = [sin(a1), -cos(a1)],
                d_tip = cx * n_tip[0] + cy * n_tip[1] + delta
              )
              line_intersect(n_cur, d_in_cur, n_tip, d_tip)
            : let(
                n_next = wing_normal(wing_mid_angle(i + 1)),
                d_in_next = wing_inner_d(i + 1, r_in, delta)
              )
              line_intersect(n_cur, d_in_cur, n_next, d_in_next)
    )
    [p0_out, p1_out, p1_in, p0_in];

// ----------------------------------------------------------------------------
// Convex Frustum Helpers (Extrude a Convex 2D Polygon Between Z0 and Z1)
// ----------------------------------------------------------------------------
module mf_frustum(z0, z1, half_w, rear_y, r_out, r_in, d0, d1) {
    hull() {
        translate([0, 0, z0])
            linear_extrude(height = 0.01)
                polygon(mf_points_2d(half_w, rear_y, r_out, r_in, d0));
        translate([0, 0, z1 - 0.01])
            linear_extrude(height = 0.01)
                polygon(mf_points_2d(half_w, rear_y, r_out, r_in, d1));
    }
}

module wing_wedge_frustum(i, z0, z1, half_w, r_out, r_in, d0, d1) {
    hull() {
        translate([0, 0, z0])
            linear_extrude(height = 0.01)
                polygon(wing_wedge_points_2d(i, half_w, r_out, r_in, d0));
        translate([0, 0, z1 - 0.01])
            linear_extrude(height = 0.01)
                polygon(wing_wedge_points_2d(i, half_w, r_out, r_in, d1));
    }
}

// Extrude a full Y-shaped horizontal tier with independent bottom/top offset.
// Unions strictly convex pieces so the concave front bay is never bridged.
module y_tier_frustum(z0, z1, half_w, rear_y, r_out, r_in, d0, d1) {
    union() {
        mf_frustum(z0, z1, half_w, rear_y, r_out, r_in, d0, d1);
        for (i = [0 : wing_cols - 1]) {
            wing_wedge_frustum(i, z0, z1, half_w, r_out, r_in, d0, d1);
            mirror([1, 0, 0])
                wing_wedge_frustum(i, z0, z1, half_w, r_out, r_in, d0, d1);
        }
    }
}

// ----------------------------------------------------------------------------
// Exterior Body Shell & Separate Roof Cap (Split at Reveal Centerline)
// ----------------------------------------------------------------------------
module cray_ymp_body_shell() {
    z_cushion_bot = bench_height - cushion_h;
    z_cushion_mid1 = z_cushion_bot + 1.5;
    z_cushion_mid2 = bench_height - 2.0;

    // 1. Dark recessed toe-kick plinth + 45-deg transition to bench pedestal
    color(c_dark) {
        y_tier_frustum(
            0, toe_kick_h,
            mf_bench_half_w, mf_bench_rear_y, r_bench, r_inner,
            -toe_kick_inset, -toe_kick_inset
        );
        y_tier_frustum(
            toe_kick_h - 0.05, toe_kick_h + toe_kick_inset,
            mf_bench_half_w, mf_bench_rear_y, r_bench, r_inner,
            -toe_kick_inset, 0
        );
    }

    // 2. Main bench pedestal body (painted accent color)
    color(c_main)
        y_tier_frustum(
            toe_kick_h + toe_kick_inset - 0.05, z_cushion_bot + 0.05,
            mf_bench_half_w, mf_bench_rear_y, r_bench, r_inner,
            0, 0
        );

    // 3. Padded bench cushion top band (charcoal upholstery with 45-deg bevels)
    color(c_bench) {
        y_tier_frustum(
            z_cushion_bot, z_cushion_mid1,
            mf_bench_half_w, mf_bench_rear_y, r_bench, r_inner,
            0, 1.5
        );
        y_tier_frustum(
            z_cushion_mid1 - 0.05, z_cushion_mid2,
            mf_bench_half_w, mf_bench_rear_y, r_bench, r_inner,
            1.5, 1.5
        );
        y_tier_frustum(
            z_cushion_mid2 - 0.05, bench_height,
            mf_bench_half_w, mf_bench_rear_y, r_bench, r_inner,
            1.5, -0.5
        );
    }

    // 4. Upper Y-MP column & mainframe cabinet (painted accent color)
    color(c_main)
        y_tier_frustum(
            bench_height - 0.1, z_reveal_bot + 0.05,
            mf_width / 2, mf_rear_y, r_col, r_inner,
            0, 0
        );

    // 5. Lower half of shadow-line reveal groove (45-deg inward chamfer to flat rim)
    color(c_dark)
        y_tier_frustum(
            z_reveal_bot, z_roof_split,
            mf_width / 2, mf_rear_y, r_col, r_inner,
            0, -1.25
        );
}

// Hollow rectangular locating lip on the underside of the roof cap
module roof_locating_lip() {
    lip_w = cavity_w - 2 * fit_clearance_unscaled;
    lip_d = cavity_d - 2 * fit_clearance_unscaled;
    lip_inner_w = lip_w - 2 * roof_lip_wall;
    lip_inner_d = lip_d - 2 * roof_lip_wall;
    z_lip_bot = z_roof_split - roof_lip_h;
    chamfer = min(roof_lip_chamfer, roof_lip_h - 1.0);

    difference() {
        union() {
            // Straight upper section of lip (overlaps 0.5 mm into crown underside)
            translate([0, cavity_yc, z_lip_bot + chamfer + (z_roof_split + 0.5 - (z_lip_bot + chamfer)) / 2])
                cube([lip_w, lip_d, z_roof_split + 0.5 - (z_lip_bot + chamfer)], center = true);

            // Lead-in chamfer at bottom tip of lip
            hull() {
                translate([0, cavity_yc, z_lip_bot + 0.05])
                    cube([lip_w - 2 * chamfer, lip_d - 2 * chamfer, 0.1], center = true);
                translate([0, cavity_yc, z_lip_bot + chamfer - 0.05])
                    cube([lip_w, lip_d, 0.1], center = true);
            }
        }

        // Hollow interior cutout so lip does not steal headroom inside the ring
        translate([0, cavity_yc, (z_lip_bot + z_roof_split) / 2])
            cube([lip_inner_w, lip_inner_d, roof_lip_h + 2.0], center = true);
    }
}

// Roof cap in its seated orientation (crown top at Z = total_height)
module cray_ymp_roof_seated() {
    color(c_dark) {
        union() {
            // Upper half of shadow-line reveal groove
            y_tier_frustum(
                z_roof_split, z_crown_bot + 0.05,
                mf_width / 2, mf_rear_y, r_col, r_inner,
                -1.25, 0
            );
            // Dark beveled architectural crown cap
            y_tier_frustum(
                z_crown_bot, z_crown_bevel,
                mf_width / 2, mf_rear_y, r_col, r_inner,
                0, 0
            );
            y_tier_frustum(
                z_crown_bevel - 0.05, total_height,
                mf_width / 2, mf_rear_y, r_col, r_inner,
                0, -2.5
            );
            // Locating lip projecting downward into the vertical cavity
            roof_locating_lip();
        }
    }
}

module cray_ymp_roof() {
    if (flip_roof_for_print) {
        translate([0, 0, total_height])
            rotate([180, 0, 0])
                cray_ymp_roof_seated();
    } else {
        cray_ymp_roof_seated();
    }
}

// ----------------------------------------------------------------------------
// Subtractive Exterior Details (Zero-Overhang Grooves, Tapered Indents, Vents)
// ----------------------------------------------------------------------------
// Rectangular vertical-surface indent whose top edge gradually blends back to
// the exterior wall (Y = 0) at ~63 deg from horizontal so it prints without supports.
// Local frame: X in [-w/2, +w/2], Y = 0 is wall (+Y outside, -Y into wall), Z in [0, h].
module tapered_indent_cutout(w, h, depth, top_ramp_h = undef) {
    ramp = is_undef(top_ramp_h) ? depth * 2.0 : top_ramp_h;
    out_pad = 2.0;
    z_out_top = h + out_pad * (ramp / depth);

    rotate([90, 0, 90])
        linear_extrude(height = w, center = true)
            polygon([
                [ out_pad, 0],
                [-depth,   0],
                [-depth,   h - ramp],
                [ 0,       h],
                [ out_pad, z_out_top]
            ]);
}

module exterior_detail_cutouts() {
    z_col_bot = bench_height;
    z_col_top = total_height - crown_h - crown_reveal_h;
    z_groove_top = z_roof_split + 0.5; // Run cleanly out through the 45-deg reveal chamfer
    z_groove_h = z_groove_top - z_col_bot;
    z_groove_mid = z_col_bot + z_groove_h / 2;
    z_door_bot = bench_height + 9;
    z_door_top = z_col_top - 11;
    z_door_h = z_door_top - z_door_bot;

    // A. Wing column vertical divider grooves + cushion seams (mirrored L/R)
    for (sx = [-1, 1]) {
        scale([sx, 1, 1]) {
            for (k = [0 : wing_cols - 1]) {
                ang = wing_start_deg - k * col_step_deg;
                // Outer column divider groove at r_col
                translate([cx, cy, z_groove_mid])
                    rotate([0, 0, ang])
                        translate([r_col, 0, 0])
                            cube([2.4, 1.2, z_groove_h], center = true);
                // Inner bay column divider groove at r_inner
                translate([cx, cy, z_groove_mid])
                    rotate([0, 0, ang])
                        translate([r_inner, 0, 0])
                            cube([2.4, 1.2, z_groove_h], center = true);
                // Upholstered cushion segment seam across outer bench
                if (k > 0) {
                    translate([cx, cy, bench_height - 0.2])
                        rotate([0, 0, ang])
                            translate([(r_col + r_bench) / 2, 0, 0])
                                cube([r_bench - r_col + 5, 1.0, 2.2], center = true);
                }
            }
            // Inner bay recessed panel frames on each of the 4 curved wing columns
            for (i = [0 : wing_cols - 1]) {
                amid = wing_mid_angle(i);
                r_face = r_inner * cos(half_step_deg);
                translate([cx, cy, z_door_bot])
                    rotate([0, 0, amid])
                        translate([r_face, 0, 0])
                            rotate([0, 0, 90])
                                tapered_indent_cutout(7.5, z_door_h, 1.2, 2.4);
            }
        }
    }

    // B. Mainframe side vertical bay grooves (3 equal bays per side)
    for (sx = [-1, 1]) {
        for (y_pos = [-68, -31]) {
            translate([sx * mf_width / 2, y_pos, z_groove_mid])
                cube([2.4, 1.2, z_groove_h], center = true);
        }
    }

    // C. Central front hub recessed door frame (inside the concave V-bay)
    translate([0, hub_front_y, z_door_bot])
        tapered_indent_cutout(52, z_door_h, 1.8, 3.6);

    // D. Rear mainframe recessed bezel & vertical ventilation slots
    translate([0, mf_rear_y, z_door_bot])
        rotate([0, 0, 180])
            tapered_indent_cutout(68, z_door_h, 2.0, 4.0);

    if (include_vents) {
        // Vertical 45-deg peaked slots opening through rear wall into upper cavity
        z_v0 = 94;
        z_v1 = z_v0 + vent_slot_h;
        hw = vent_slot_w / 2;
        for (i = [0 : vent_slot_count - 1]) {
            vx = (i - (vent_slot_count - 1) / 2) * vent_slot_pitch;
            translate([vx, mf_rear_y + cavity_rear_wall / 2, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = cavity_rear_wall + 6, center = true)
                        polygon([
                            [ 0,  z_v0],
                            [ hw, z_v0 + hw],
                            [ hw, z_v1 - hw],
                            [ 0,  z_v1],
                            [-hw, z_v1 - hw],
                            [-hw, z_v0 + hw]
                        ]);
        }
    }
}

// Raised front Cray Y-MP nameplate on the inner bay upper fascia
module front_logo_emboss() {
    z_logo = total_height - crown_h - crown_reveal_h - 5.5;
    color(c_dark)
        translate([0, hub_front_y - 0.15, z_logo])
            rotate([90, 0, 180])
                linear_extrude(height = 0.75)
                    text("CRAY Y-MP", size = 5.0,
                         font = "Liberation Sans:style=Bold",
                         halign = "center", valign = "center");
}

// ----------------------------------------------------------------------------
// Internal Raspberry Pi Box Cavity, Base Rabbet & Cable Slot
// ----------------------------------------------------------------------------
module cavity_cutout() {
    // Purely vertical rectangular box running straight out the open top of the body
    translate([-cavity_w / 2, cavity_y0, -1])
        cube([cavity_w, cavity_d, z_roof_split + 3]);

    // Bottom rabbet pocket with self-supporting 45-deg transition into cavity
    if (include_base_rabbet) {
        rab_w = cavity_w + 2 * base_rabbet_lip;
        rab_d = cavity_d + 2 * base_rabbet_lip;
        z_rab_vert = max(0.5, base_plate_t - fit_clearance_unscaled);
        z_rab_top = z_rab_vert + base_rabbet_lip;

        translate([0, cavity_yc, -0.5])
            linear_extrude(height = z_rab_vert + 0.55)
                offset(r = 2.0)
                    square([rab_w - 4.0, rab_d - 4.0], center = true);

        hull() {
            translate([0, cavity_yc, z_rab_vert - 0.05])
                linear_extrude(height = 0.1)
                    offset(r = 2.0)
                        square([rab_w - 4.0, rab_d - 4.0], center = true);
            translate([0, cavity_yc, z_rab_top - 0.05])
                linear_extrude(height = 0.1)
                    square([cavity_w, cavity_d], center = true);
        }
    }

    // Rear cable pass-through notch with steep 45-deg peaked top (4 mm bridge)
    if (include_cable_slot) {
        peak_h = min(cable_slot_h - 4, cable_slot_w / 2 - 2);
        y_len = cavity_y0 - mf_bench_rear_y + 8;
        y_mid = (mf_bench_rear_y + cavity_y0) / 2;
        translate([0, y_mid, 0])
            rotate([90, 0, 0])
                linear_extrude(height = y_len, center = true)
                    polygon([
                        [-cable_slot_w / 2, -1],
                        [ cable_slot_w / 2, -1],
                        [ cable_slot_w / 2, max(1, cable_slot_h - peak_h)],
                        [ cable_slot_w / 2 - peak_h, cable_slot_h],
                        [-cable_slot_w / 2 + peak_h, cable_slot_h],
                        [-cable_slot_w / 2, max(1, cable_slot_h - peak_h)]
                    ]);
    }
}

// ----------------------------------------------------------------------------
// Removable Bottom Base Plate
// ----------------------------------------------------------------------------
module base_plate() {
    plate_w = cavity_w + 2 * base_rabbet_lip - 2 * fit_clearance_unscaled;
    plate_d = cavity_d + 2 * base_rabbet_lip - 2 * fit_clearance_unscaled;

    color(c_panel)
        difference() {
            translate([0, cavity_yc, 0])
                linear_extrude(height = base_plate_t)
                    offset(r = 2.0)
                        square([plate_w - 4.0, plate_d - 4.0], center = true);

            // Rear cable notch aligned with rear cable slot
            if (include_cable_slot) {
                notch_w = max(18, cable_slot_w - 14);
                translate([0, cavity_y0 - base_rabbet_lip + 4, base_plate_t / 2])
                    cube([notch_w, 12, base_plate_t + 2], center = true);
            }

            // Bottom intake ventilation slots
            if (include_vents) {
                for (row = [-4 : 4]) {
                    translate([0, cavity_yc + 6 + row * 10, base_plate_t / 2])
                        cube([cavity_w - 22, 3.5, base_plate_t + 2], center = true);
                }
            }
        }
}

// ----------------------------------------------------------------------------
// Reference Raspberry Pi 4 / 5 Ghost (for Fit Visualization Only)
// ----------------------------------------------------------------------------
module raspberry_pi_ghost() {
    pi_l = 85;
    pi_w = 56;
    pi_t = 1.6;
    z0 = base_plate_t * scale + 3;

    translate([0, (cavity_yc + 4) * scale, z0]) {
        // PCB
        %color([0.15, 0.58, 0.25, 0.65])
            translate([-pi_w / 2, -pi_l / 2, 0])
                cube([pi_w, pi_l, pi_t]);

        // Ethernet + dual USB-A stacks facing rear (-Y) cable slot
        %color([0.75, 0.78, 0.80, 0.75]) {
            translate([-pi_w / 2 + 2.5,  -pi_l / 2 - 2, pi_t]) cube([16, 21, 13.5]);
            translate([-pi_w / 2 + 21.5, -pi_l / 2 - 2, pi_t]) cube([14, 17, 15.5]);
            translate([-pi_w / 2 + 39.0, -pi_l / 2 - 2, pi_t]) cube([14, 17, 15.5]);
            // Side USB-C & dual micro-HDMI (+X edge)
            translate([pi_w / 2 - 7, -pi_l / 2 + 8,  pi_t]) cube([9, 9, 4]);
            translate([pi_w / 2 - 7, -pi_l / 2 + 22, pi_t]) cube([9, 7, 4]);
            translate([pi_w / 2 - 7, -pi_l / 2 + 35, pi_t]) cube([9, 7, 4]);
            // Heatsink / active cooler envelope on top
            translate([-20, -10, pi_t]) cube([40, 40, 14]);
        }
    }
}

// ----------------------------------------------------------------------------
// Freestanding Second IOS (IOS-2 / Detached SSD) 4-Column Curved Cabinet
// ----------------------------------------------------------------------------
function ios2_mid_angle(i) = ios2_start_deg - (i + 0.5) * col_step_deg;

function ios2_outer_d(i, r_out, delta) =
    r_out * cos(half_step_deg) + delta;

function ios2_inner_d(i, r_in, delta) =
    r_in * cos(half_step_deg) - delta;

// Strictly convex 4-gon for column wedge `i` of IOS-2 (local arc center at [0, 0])
function ios2_wedge_points_2d(i, r_out, r_in, delta) =
    let(
        n_cur = wing_normal(ios2_mid_angle(i)),
        d_out_cur = ios2_outer_d(i, r_out, delta),
        d_in_cur  = ios2_inner_d(i, r_in, delta),
        t_cur = [-n_cur[1], n_cur[0]],

        p0_out = (i == 0)
            ? let(n_start = [-sin(ios2_start_deg), cos(ios2_start_deg)])
              line_intersect(n_cur, d_out_cur, n_start, delta)
            : let(
                n_prev = wing_normal(ios2_mid_angle(i - 1)),
                d_out_prev = ios2_outer_d(i - 1, r_out, delta)
              )
              line_intersect(n_prev, d_out_prev, n_cur, d_out_cur) + t_cur * eps,

        p0_in = (i == 0)
            ? let(n_start = [-sin(ios2_start_deg), cos(ios2_start_deg)])
              line_intersect(n_cur, d_in_cur, n_start, delta)
            : let(
                n_prev = wing_normal(ios2_mid_angle(i - 1)),
                d_in_prev = ios2_inner_d(i - 1, r_in, delta)
              )
              line_intersect(n_prev, d_in_prev, n_cur, d_in_cur) + t_cur * eps,

        p1_out = (i == wing_cols - 1)
            ? let(n_end = [sin(ios2_end_deg), -cos(ios2_end_deg)])
              line_intersect(n_cur, d_out_cur, n_end, delta)
            : let(
                n_next = wing_normal(ios2_mid_angle(i + 1)),
                d_out_next = ios2_outer_d(i + 1, r_out, delta)
              )
              line_intersect(n_cur, d_out_cur, n_next, d_out_next),

        p1_in = (i == wing_cols - 1)
            ? let(n_end = [sin(ios2_end_deg), -cos(ios2_end_deg)])
              line_intersect(n_cur, d_in_cur, n_end, delta)
            : let(
                n_next = wing_normal(ios2_mid_angle(i + 1)),
                d_in_next = ios2_inner_d(i + 1, r_in, delta)
              )
              line_intersect(n_cur, d_in_cur, n_next, d_in_next)
    )
    [p0_out, p1_out, p1_in, p0_in];

module ios2_wedge_frustum(i, z0, z1, r_out, r_in, d0, d1) {
    hull() {
        translate([0, 0, z0])
            linear_extrude(height = 0.01)
                polygon(ios2_wedge_points_2d(i, r_out, r_in, d0));
        translate([0, 0, z1 - 0.01])
            linear_extrude(height = 0.01)
                polygon(ios2_wedge_points_2d(i, r_out, r_in, d1));
    }
}

module ios2_tier_frustum(z0, z1, r_out, r_in, d0, d1) {
    union() {
        for (i = [0 : wing_cols - 1]) {
            ios2_wedge_frustum(i, z0, z1, r_out, r_in, d0, d1);
        }
    }
}

module ios2_body_shell() {
    z_cushion_bot = bench_height - cushion_h;
    z_cushion_mid1 = z_cushion_bot + 1.5;
    z_cushion_mid2 = bench_height - 2.0;

    // 1. Dark recessed toe-kick plinth + 45-deg ramp
    color(c_dark) {
        ios2_tier_frustum(0, toe_kick_h, r_bench, r_inner, -toe_kick_inset, -toe_kick_inset);
        ios2_tier_frustum(toe_kick_h - 0.05, toe_kick_h + toe_kick_inset, r_bench, r_inner, -toe_kick_inset, 0);
    }

    // 2. Main bench pedestal
    color(c_main)
        ios2_tier_frustum(toe_kick_h + toe_kick_inset - 0.05, z_cushion_bot + 0.05, r_bench, r_inner, 0, 0);

    // 3. Padded bench cushion top band
    color(c_bench) {
        ios2_tier_frustum(z_cushion_bot, z_cushion_mid1, r_bench, r_inner, 0, 1.5);
        ios2_tier_frustum(z_cushion_mid1 - 0.05, z_cushion_mid2, r_bench, r_inner, 1.5, 1.5);
        ios2_tier_frustum(z_cushion_mid2 - 0.05, bench_height, r_bench, r_inner, 1.5, -0.5);
    }

    // 4. Upper 4-column curved cabinet
    color(c_main)
        ios2_tier_frustum(bench_height - 0.1, z_reveal_bot + 0.05, r_col, r_inner, 0, 0);

    // 5. Lower half of shadow-line reveal groove
    color(c_dark)
        ios2_tier_frustum(z_reveal_bot, z_roof_split, r_col, r_inner, 0, -1.25);
}

module ios2_crown_cap() {
    color(c_dark) {
        ios2_tier_frustum(z_roof_split, z_crown_bot + 0.05, r_col, r_inner, -1.25, 0);
        ios2_tier_frustum(z_crown_bot, z_crown_bevel, r_col, r_inner, 0, 0);
        ios2_tier_frustum(z_crown_bevel - 0.05, total_height, r_col, r_inner, 0, -2.5);
    }
}

module ios2_detail_cutouts(is_split = false) {
    z_col_bot = bench_height;
    z_col_top = total_height - crown_h - crown_reveal_h;
    z_groove_top = is_split ? z_roof_split + 0.5 : z_roof_split;
    z_groove_h = z_groove_top - z_col_bot;
    z_groove_mid = z_col_bot + z_groove_h / 2;
    z_door_bot = bench_height + 9;
    z_door_top = z_col_top - 11;
    z_door_h = z_door_top - z_door_bot;

    // 3 inter-column divider grooves (outer, inner) + bench cushion seams
    for (k = [1 : wing_cols - 1]) {
        ang = ios2_start_deg - k * col_step_deg;
        rotate([0, 0, ang]) {
            translate([r_col, 0, z_groove_mid])
                cube([2.4, 1.2, z_groove_h], center = true);
            translate([r_inner, 0, z_groove_mid])
                cube([2.4, 1.2, z_groove_h], center = true);
            translate([(r_col + r_bench) / 2, 0, bench_height - 0.2])
                cube([r_bench - r_col + 5, 1.0, 2.2], center = true);
        }
    }

    // 4 inner concave bay recessed door panels (tapered top blend)
    r_face = r_inner * cos(half_step_deg);
    for (i = [0 : wing_cols - 1]) {
        amid = ios2_mid_angle(i);
        translate([0, 0, z_door_bot])
            rotate([0, 0, amid])
                translate([r_face, 0, 0])
                    rotate([0, 0, 90])
                        tapered_indent_cutout(7.5, z_door_h, 1.2, 2.4);
    }

    // 2 exposed end-cap recessed panels on radial faces (135 deg and 45 deg)
    r_end_mid = (r_inner + r_col) / 2;
    rotate([0, 0, ios2_start_deg])
        translate([r_end_mid, 0, z_door_bot])
            rotate([0, 0, 0])
                tapered_indent_cutout(16, z_door_h, 1.2, 2.4);

    rotate([0, 0, ios2_end_deg])
        translate([r_end_mid, 0, z_door_bot])
            rotate([0, 0, 180])
                tapered_indent_cutout(16, z_door_h, 1.2, 2.4);
}

// Recessed alignment sockets for two-piece IOS-2 printing
module ios2_locating_sockets() {
    r_peg = (r_inner + r_col) / 2;
    for (i = [1, 2]) {
        rotate([0, 0, ios2_mid_angle(i)])
            translate([r_peg, 0, z_roof_split - roof_lip_h / 2])
                cube([ios2_peg_size, ios2_peg_size, roof_lip_h + 2.0], center = true);
    }
}

// Chamfered locating pegs on underside of IOS-2 roof cap
module ios2_locating_pegs() {
    r_peg = (r_inner + r_col) / 2;
    peg_w = ios2_peg_size - 2 * fit_clearance_unscaled;
    z_peg_bot = z_roof_split - roof_lip_h;
    chamfer = min(roof_lip_chamfer, roof_lip_h - 1.0);
    h_straight = z_roof_split + 0.5 - (z_peg_bot + chamfer);

    for (i = [1, 2]) {
        rotate([0, 0, ios2_mid_angle(i)])
            translate([r_peg, 0, 0]) {
                translate([0, 0, z_peg_bot + chamfer + h_straight / 2])
                    cube([peg_w, peg_w, h_straight], center = true);
                hull() {
                    translate([0, 0, z_peg_bot + 0.05])
                        cube([peg_w - 2 * chamfer, peg_w - 2 * chamfer, 0.1], center = true);
                    translate([0, 0, z_peg_bot + chamfer - 0.05])
                        cube([peg_w, peg_w, 0.1], center = true);
                }
            }
    }
}

module cray_ymp_ios2_single() {
    difference() {
        union() {
            ios2_body_shell();
            ios2_crown_cap();
        }
        if (include_details) {
            ios2_detail_cutouts(false);
        }
    }
}

module cray_ymp_ios2_body() {
    difference() {
        ios2_body_shell();
        ios2_locating_sockets();
        if (include_details) {
            ios2_detail_cutouts(true);
        }
    }
}

module cray_ymp_ios2_roof_seated() {
    color(c_dark) {
        union() {
            ios2_crown_cap();
            ios2_locating_pegs();
        }
    }
}

module cray_ymp_ios2_roof() {
    if (flip_roof_for_print) {
        translate([0, 0, total_height])
            rotate([180, 0, 0])
                cray_ymp_ios2_roof_seated();
    } else {
        cray_ymp_ios2_roof_seated();
    }
}

// ----------------------------------------------------------------------------
// Complete Body Assembly
// ----------------------------------------------------------------------------
module cray_ymp_body() {
    difference() {
        union() {
            cray_ymp_body_shell();
            if (include_logo) {
                front_logo_emboss();
            }
        }
        cavity_cutout();
        if (include_details) {
            exterior_detail_cutouts();
        }
    }
}

// ----------------------------------------------------------------------------
// Top-Level Dispatch
// ----------------------------------------------------------------------------
if (part == "body") {
    scale([scale, scale, scale]) cray_ymp_body();
    if (show_pi_ghost) raspberry_pi_ghost();
} else if (part == "roof") {
    scale([scale, scale, scale]) cray_ymp_roof();
} else if (part == "base_plate") {
    scale([scale, scale, scale]) base_plate();
} else if (part == "ios2") {
    scale([scale, scale, scale])
        translate([0, -ios2_print_yc, 0])
            cray_ymp_ios2_single();
} else if (part == "ios2_body") {
    scale([scale, scale, scale])
        translate([0, -ios2_print_yc, 0])
            cray_ymp_ios2_body();
} else if (part == "ios2_roof") {
    scale([scale, scale, scale])
        translate([0, flip_roof_for_print ? ios2_print_yc : -ios2_print_yc, 0])
            cray_ymp_ios2_roof();
} else if (part == "assembly") {
    scale([scale, scale, scale]) {
        cray_ymp_body();
        cray_ymp_roof_seated();
        base_plate();
        if (include_ios2_in_assembly) {
            translate([0, ios2_center_y, 0])
                cray_ymp_ios2_single();
        }
    }
    if (show_pi_ghost) raspberry_pi_ghost();
} else if (part == "layout") {
    scale([scale, scale, scale]) {
        // Main body at origin
        cray_ymp_body();
        // Base plate to the left
        translate([-175, -cavity_yc, 0])
            base_plate();
        // Upside-down main roof to the right
        translate([215, 0, 0])
            cray_ymp_roof();
        // IOS-2 body above main body
        translate([0, 145 - ios2_print_yc, 0])
            cray_ymp_ios2_body();
        // Upside-down IOS-2 roof above main roof
        translate([215, 145 + (flip_roof_for_print ? ios2_print_yc : -ios2_print_yc), 0])
            cray_ymp_ios2_roof();
    }
} else if (part == "exploded") {
    explode_z = 35;
    scale([scale, scale, scale]) {
        translate([0, 0, -explode_z])
            base_plate();
        cray_ymp_body();
        translate([0, 0, explode_z])
            cray_ymp_roof_seated();
        if (include_ios2_in_assembly) {
            translate([0, ios2_center_y, 0])
                cray_ymp_ios2_body();
            translate([0, ios2_center_y, explode_z])
                cray_ymp_ios2_roof_seated();
        }
    }
    if (show_pi_ghost) raspberry_pi_ghost();
} else if (part == "cutaway") {
    difference() {
        scale([scale, scale, scale]) {
            cray_ymp_body();
            cray_ymp_roof_seated();
        }
        translate([0, -250 * scale, -5])
            cube([250 * scale, 500 * scale, (total_height + 20) * scale]);
    }
    scale([scale, scale, scale]) base_plate();
    raspberry_pi_ghost();
}
