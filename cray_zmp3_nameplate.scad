// ============================================================================
// CRAY Z-MP3 - Parametric 3D-Printable Display Platform Nameplate
// ============================================================================
// Designed to mount on the front edge of a display platform for the Cray Y-MP
// enclosure (`cray_ymp.scad`).
//
// Features:
//   - Custom built-in Microgramma / Eurostile Bold Extended style squircle
//     typeface ("cray_eurostile") with authentic wide, vertically-squashed
//     Cray Research proportions—no external font file installation required
//   - Classic Cray badge styling: dark beveled backing plate with matching
//     raised border and lettering at identical Z height
//   - Prints flat face-up without supports; ideal for a single-extruder
//     2-color filament swap at Z = base_thickness * scale (default 2.4 mm)
// ============================================================================

/* [Text & Typography] */
// Text to display on the nameplate
label_text = "CRAY Z-MP3";
// Use custom Cray squircle typeface or an installed system font
font_mode = "cray_eurostile"; // [cray_eurostile, system]
// System font used when font_mode = "system" (or for unsupported symbols)
system_font = "Liberation Sans:style=Bold";
// Vertical squash factor when using font_mode = "system"
system_y_squash = 0.65; // [0.45:0.05:1.0]
// Rendered cap height of the lettering (mm)
text_height = 7.2; // [4.0:0.2:16.0]
// Additional horizontal width multiplier for cray_eurostile (1.0 = authentic wide Cray ratio)
char_stretch = 1.0; // [0.75:0.05:1.5]
// Base spacing between characters (in cap-height units)
letter_spacing = 0.18; // [0.05:0.01:0.40]
// Horizontal stroke thickness (in cap-height units)
stroke_h = 0.20; // [0.14:0.01:0.26]
// Vertical stroke thickness (in cap-height units)
stroke_v = 0.25; // [0.18:0.01:0.32]

/* [Plate Dimensions (mm)] */
// Overall nameplate width (mm)
plate_width = 120.0; // [60:1:220]
// Overall nameplate height (mm)
plate_height = 22.0; // [12:0.5:50]
// Backing plate thickness (filament swap height when scale = 1.0)
base_thickness = 2.4; // [1.2:0.2:6.0]
// Raised height of the border and lettering above the backing plate (mm)
relief_height = 1.0; // [0.4:0.2:3.0]
// Outer corner radius of the backing plate (mm)
corner_radius = 2.2; // [0.0:0.2:8.0]
// 45-degree top chamfer around outer perimeter of the backing plate (mm)
edge_bevel = 0.6; // [0.0:0.1:1.5]
// Uniform scale factor for all printed parts
scale = 1.0; // [0.5:0.01:2.0]

/* [Border & Mounting] */
// Include raised perimeter border around the lettering
include_border = true;
// Inset from outer plate edge to outer edge of the raised border (mm)
border_inset = 1.6; // [0.8:0.1:4.0]
// Line width of the raised perimeter border (mm)
border_width = 1.2; // [0.8:0.1:3.0]
// Optional countersunk-free through-holes for screws/rivets (off for VHB tape)
mounting_holes = false;
// Mounting hole diameter (mm)
hole_diameter = 3.0; // [2.0:0.2:5.0]
// Distance from left/right plate edge to mounting hole center (mm)
hole_inset_x = 6.0; // [3.0:0.5:15.0]

/* [Display & Export] */
// Export combined plate ("full"), or separate parts for multi-material/AMS
part = "full"; // [full, base_only, relief_only]
// Preview color scheme
color_scheme = "classic_black"; // [classic_black, red, blue, silver]

/* [Hidden] */
$fn = 48;
eps = 0.05;

assert(scale > 0, "scale must be positive");
assert(plate_width > 2 * corner_radius && plate_height > 2 * corner_radius,
       "corner_radius is too large for plate dimensions");
assert(edge_bevel < base_thickness,
       "edge_bevel must be smaller than base_thickness");
assert(!include_border || border_inset > edge_bevel,
       "border_inset should exceed edge_bevel so border sits on flat top face");

// Preview color palette
c_base = color_scheme == "red"   ? [0.68, 0.10, 0.13] :
         color_scheme == "blue"  ? [0.10, 0.26, 0.56] :
         color_scheme == "silver"? [0.72, 0.74, 0.76] :
                                   [0.12, 0.12, 0.14];
c_relief = color_scheme == "silver" ? [0.14, 0.14, 0.16] : [0.84, 0.86, 0.88];

// ----------------------------------------------------------------------------
// 2D Rounded Rectangle Helper (Safe Radius Clamping)
// ----------------------------------------------------------------------------
module rrect(x0, y0, x1, y1, r) {
    rw = x1 - x0;
    rh = y1 - y0;
    if (rw > 0 && rh > 0) {
        rr = min(r, rw / 2 - 0.001, rh / 2 - 0.001);
        if (rr <= 0.001) {
            translate([x0, y0])
                square([rw, rh]);
        } else {
            translate([x0 + rr, y0 + rr])
                offset(r = rr)
                    square([rw - 2 * rr, rh - 2 * rr]);
        }
    }
}

module centered_rrect(w, h, r) {
    rrect(-w / 2, -h / 2, w / 2, h / 2, r);
}

// ----------------------------------------------------------------------------
// Custom Cray Research / Eurostile Bold Extended 2D Glyph Engine
// ----------------------------------------------------------------------------
// All glyphs are defined in normalized cap-height coordinates:
//   Y in [0, 1], X in [0, w] where w = base_w * char_stretch.
// Wide proportions (~1.4:1) with thick vertical stems, slimmer horizontal
// bars, and squircle outer/inner corners reproduce the iconic Cray badge look.

function cray_char_base_w(ch) =
    ch == " " ? 0.55 :
    ch == "-" ? 0.66 :
    ch == "1" ? 0.82 :
    ch == "M" ? 1.62 :
    ch == "A" ? 1.46 :
    ch == "R" ? 1.40 :
    ch == "Y" ? 1.40 :
    ch == "X" ? 1.40 :
    ch == "C" ? 1.38 :
    ch == "P" ? 1.38 :
    ch == "3" ? 1.38 :
    ch == "Z" ? 1.36 :
    ch == "0" ? 1.38 :
    ch == "2" ? 1.38 :
    ch == "4" ? 1.40 :
    ch == "8" ? 1.38 :
                1.10;

function cray_char_w(ch) = cray_char_base_w(ch) * char_stretch;

// Optical pair kerning (in cap-height units)
function cray_kerning(c1, c2) =
    (c1 == "R" && c2 == "A") ? -0.06 :
    (c1 == "A" && c2 == "Y") ? -0.14 :
    (c1 == "Y" && c2 == "A") ? -0.14 :
    (c1 == "Y" && c2 == "-") ? -0.03 :
    (c1 == "Z" && c2 == "-") ? -0.03 :
    (c1 == "-" && c2 == "M") ? -0.03 :
    (c1 == "P" && c2 == "3") ? -0.02 :
                                0.00;

function cray_advance(str, i) =
    cray_char_w(str[i]) + (
        (i + 1 < len(str))
            ? (letter_spacing + cray_kerning(str[i], str[i + 1]))
            : 0.0
    );

function cray_char_x(str, idx, i = 0, acc = 0.0) =
    (i >= idx) ? acc : cray_char_x(str, idx, i + 1, acc + cray_advance(str, i));

function cray_string_width(str) =
    len(str) == 0 ? 0.0 : cray_char_x(str, len(str));

module cray_glyph_unit(ch) {
    w = cray_char_w(ch);
    sh = stroke_h;
    sv = stroke_v;
    ro = 0.28;
    ri = 0.08;

    if (ch == " ") {
        // Space advances cursor without geometry
    } else if (ch == "-") {
        translate([0, 0.5 - sh / 2])
            square([w, sh]);
    } else if (ch == "C") {
        difference() {
            rrect(0, 0, w, 1, ro);
            rrect(sv, sh, w - sv, 1 - sh, ri);
            translate([w - sv - 0.05, 0.34])
                square([sv + 0.15, 0.32]);
        }
    } else if (ch == "0") {
        difference() {
            rrect(0, 0, w, 1, ro);
            rrect(sv, sh, w - sv, 1 - sh, ri);
        }
    } else if (ch == "P") {
        sh_m = min(sh, 0.19);
        y_mid = 0.34;
        square([sv, 1]);
        intersection() {
            translate([0, y_mid])
                square([w, 1 - y_mid]);
            difference() {
                rrect(-0.2, y_mid, w, 1.0, 0.23);
                rrect(-0.3, y_mid + sh_m, w - sv, 1.0 - sh, 0.06);
            }
        }
    } else if (ch == "R") {
        sh_m = min(sh * 0.90, 0.18);
        y_mid = 0.36;
        // Left vertical stem
        square([sv, 1]);
        // Upper squircle bowl
        intersection() {
            translate([0, y_mid])
                square([w, 1 - y_mid]);
            difference() {
                rrect(-0.2, y_mid, w, 1.0, 0.23);
                rrect(-0.3, y_mid + sh_m, w - sv, 1.0 - sh, 0.06);
            }
        }
        // Lower curved-shoulder Eurostile leg
        intersection() {
            square([w, y_mid + sh_m]);
            difference() {
                rrect(-0.2, -0.3, w, y_mid + sh_m, 0.22);
                rrect(-0.3, -0.4, w - sv, y_mid, 0.06);
            }
        }
    } else if (ch == "A") {
        top_w = min(w * 0.40, sv * 1.48);
        sv_leg = sv * 1.12;
        y_bar_bot = 0.22;
        y_bar_top = y_bar_bot + sh * 0.95;
        slope = w / 2 - top_w / 2;
        y_apex = (w / 2 - sv_leg) / slope;
        y_top = min(y_apex - 0.005, 1 - sh * 0.92);

        x_in_l_0 = sv_leg;
        x_in_r_0 = w - sv_leg;
        x_in_l_bot = sv_leg + y_bar_bot * slope;
        x_in_r_bot = w - x_in_l_bot;
        x_in_l_top = sv_leg + y_bar_top * slope;
        x_in_r_top = w - x_in_l_top;
        x_in_l_hi  = sv_leg + y_top * slope;
        x_in_r_hi  = w - x_in_l_hi;

        difference() {
            polygon([
                [0, 0],
                [w, 0],
                [w / 2 + top_w / 2, 1],
                [w / 2 - top_w / 2, 1]
            ]);
            // Lower trapezoid cutout under crossbar
            polygon([
                [x_in_l_0, -0.02],
                [x_in_r_0, -0.02],
                [x_in_r_bot, y_bar_bot],
                [x_in_l_bot, y_bar_bot]
            ]);
            // Upper counter above crossbar
            polygon([
                [x_in_l_top, y_bar_top],
                [x_in_r_top, y_bar_top],
                [x_in_r_hi, y_top],
                [x_in_l_hi, y_top]
            ]);
        }
    } else if (ch == "Y") {
        sv_arm = sv * 1.24;
        y_join = 0.36;
        y_crotch = 0.56;
        // Center vertical stem (reaches up to y_crotch so arms meet solidly)
        translate([w / 2 - sv / 2, 0])
            square([sv, y_crotch]);
        // Left arm
        polygon([
            [0, 1],
            [sv_arm, 1],
            [w / 2 + 0.01, y_crotch],
            [w / 2 - sv / 2, y_join]
        ]);
        // Right arm
        polygon([
            [w - sv_arm, 1],
            [w, 1],
            [w / 2 + sv / 2, y_join],
            [w / 2 - 0.01, y_crotch]
        ]);
    } else if (ch == "Z") {
        d_w = sv * 1.65;
        // Top & bottom horizontal bars
        translate([0, 1 - sh])
            square([w, sh]);
        square([w, sh]);
        // Parallel diagonal stroke
        intersection() {
            square([w, 1]);
            polygon([
                [0, sh - 0.02],
                [d_w, sh - 0.02],
                [w, 1 - sh + 0.02],
                [w - d_w, 1 - sh + 0.02]
            ]);
        }
    } else if (ch == "M") {
        v_bot_hw = sv * 0.52;
        v_apex_y = 0.26;
        // Outer vertical stems
        square([sv, 1]);
        translate([w - sv, 0])
            square([sv, 1]);
        // Symmetric central V
        intersection() {
            square([w, 1]);
            union() {
                polygon([
                    [sv - 0.05, 1],
                    [sv + sv * 0.86, 1],
                    [w / 2 + 0.01, v_apex_y],
                    [w / 2 - v_bot_hw, 0],
                    [w / 2 - v_bot_hw - 0.01, 0]
                ]);
                polygon([
                    [w - sv - sv * 0.86, 1],
                    [w - sv + 0.05, 1],
                    [w / 2 + v_bot_hw + 0.01, 0],
                    [w / 2 + v_bot_hw, 0],
                    [w / 2 - 0.01, v_apex_y]
                ]);
                // Flat bottom apex join
                translate([w / 2 - v_bot_hw, 0])
                    square([2 * v_bot_hw, v_apex_y + 0.02]);
            }
        }
    } else if (ch == "3") {
        sh_m = min(sh * 0.90, 0.18);
        y_mid_bot = 0.5 - sh_m / 2;
        y_mid_top = 0.5 + sh_m / 2;
        w_top = w - 0.03;
        w_bot = w;
        ro_3 = 0.23;
        ri_3 = 0.06;

        difference() {
            union() {
                // Upper loop (square left side, squircle right side)
                intersection() {
                    translate([0, y_mid_bot])
                        square([w_top, 1.0 - y_mid_bot]);
                    difference() {
                        rrect(-0.25, y_mid_bot, w_top, 1.0, ro_3);
                        rrect(-0.30, y_mid_top, w_top - sv, 1.0 - sh, ri_3);
                    }
                }
                // Lower loop (square left side, squircle right side)
                intersection() {
                    square([w_bot, y_mid_top]);
                    difference() {
                        rrect(-0.25, 0.0, w_bot, y_mid_top, ro_3);
                        rrect(-0.30, sh, w_bot - sv, y_mid_bot, ri_3);
                    }
                }
            }
            // Open the left side, keeping crisp flat top/bottom bars at X = 0
            // and slightly recessed middle bar starting at X = 0.24
            translate([-0.05, sh])
                square([0.29, 1.0 - 2 * sh]);
        }
    } else if (ch == "1") {
        // Stem + top horizontal flag
        translate([w - sv, 0])
            square([sv, 1]);
        translate([0, 1 - sh])
            square([w, sh]);
    } else if (ch == "2") {
        sh_m = min(sh * 0.90, 0.18);
        y_mid_bot = 0.42;
        y_mid_top = y_mid_bot + sh_m;
        difference() {
            union() {
                // Top arch
                intersection() {
                    translate([0, y_mid_bot])
                        square([w, 1.0 - y_mid_bot]);
                    difference() {
                        rrect(-0.25, y_mid_bot, w, 1.0, 0.23);
                        rrect(-0.30, y_mid_top, w - sv, 1.0 - sh, 0.06);
                    }
                }
                // Left lower leg + bottom bar
                intersection() {
                    square([w, y_mid_top]);
                    difference() {
                        rrect(0, -0.3, w + 0.25, y_mid_top, 0.22);
                        rrect(sv, sh, w + 0.30, y_mid_bot, 0.06);
                    }
                }
                square([w, sh]);
            }
            // Open top-left and bottom-right
            translate([-0.05, y_mid_top])
                square([0.28, 1.0 - sh - y_mid_top]);
            translate([w - 0.25, sh])
                square([0.30, y_mid_bot - sh]);
        }
    } else if (ch == "4") {
        y_bar = 0.28;
        x_stem = w - sv - 0.14;
        // Right vertical stem
        translate([x_stem, 0])
            square([sv, 1]);
        // Horizontal bar
        translate([0, y_bar])
            square([w, sh]);
        // Slanted left arm
        polygon([
            [0, y_bar],
            [sv * 1.12, y_bar],
            [x_stem + sv * 0.35, 1],
            [x_stem - sv * 0.77, 1]
        ]);
    } else if (ch == "8") {
        sh_m = min(sh * 0.90, 0.18);
        y_mid_bot = 0.5 - sh_m / 2;
        y_mid_top = 0.5 + sh_m / 2;
        w_top = w - 0.03;
        difference() {
            rrect((w - w_top) / 2, y_mid_bot, (w + w_top) / 2, 1.0, 0.23);
            rrect((w - w_top) / 2 + sv, y_mid_top, (w + w_top) / 2 - sv, 1.0 - sh, 0.06);
        }
        difference() {
            rrect(0, 0, w, y_mid_top, 0.23);
            rrect(sv, sh, w - sv, y_mid_bot, 0.06);
        }
    } else if (ch == "X") {
        d_w = sv * 1.45;
        intersection() {
            square([w, 1]);
            union() {
                polygon([[0, 0], [d_w, 0], [w, 1], [w - d_w, 1]]);
                polygon([[w - d_w, 0], [w, 0], [d_w, 1], [0, 1]]);
            }
        }
    } else {
        // Fallback to vertically-squashed system font for unsupported symbols
        translate([w / 2, 0])
            scale([1.0 / system_y_squash, 1.0])
                text(ch, size = 1.0, font = system_font,
                     halign = "center", valign = "bottom");
    }
}

module cray_text_2d(str) {
    total_w = cray_string_width(str);
    if (len(str) > 0) {
        scale([text_height, text_height])
            translate([-total_w / 2, -0.5])
                for (i = [0 : len(str) - 1]) {
                    translate([cray_char_x(str, i), 0])
                        cray_glyph_unit(str[i]);
                }
    }
}

module nameplate_text_2d() {
    if (font_mode == "cray_eurostile") {
        cray_text_2d(label_text);
    } else {
        scale([1.0, system_y_squash])
            text(label_text,
                 size = text_height / system_y_squash,
                 font = system_font,
                 halign = "center",
                 valign = "center");
    }
}

// ----------------------------------------------------------------------------
// 3D Backing Plate, Border & Raised Relief
// ----------------------------------------------------------------------------
module nameplate_base() {
    z_straight = base_thickness - edge_bevel;
    if (edge_bevel > 0) {
        union() {
            linear_extrude(height = z_straight + 0.01)
                centered_rrect(plate_width, plate_height, corner_radius);
            hull() {
                translate([0, 0, z_straight - 0.005])
                    linear_extrude(height = 0.01)
                        centered_rrect(plate_width, plate_height, corner_radius);
                translate([0, 0, base_thickness - 0.01])
                    linear_extrude(height = 0.01)
                        centered_rrect(plate_width - 2 * edge_bevel,
                                       plate_height - 2 * edge_bevel,
                                       max(0.2, corner_radius - edge_bevel));
            }
        }
    } else {
        linear_extrude(height = base_thickness)
            centered_rrect(plate_width, plate_height, corner_radius);
    }
}

module nameplate_border_2d() {
    bw_out = plate_width - 2 * border_inset;
    bh_out = plate_height - 2 * border_inset;
    br_out = max(0.4, corner_radius - border_inset);
    bw_in  = bw_out - 2 * border_width;
    bh_in  = bh_out - 2 * border_width;
    br_in  = max(0.2, br_out - border_width);

    difference() {
        centered_rrect(bw_out, bh_out, br_out);
        centered_rrect(bw_in, bh_in, br_in);
    }
}

module nameplate_relief_2d() {
    union() {
        if (include_border) {
            nameplate_border_2d();
        }
        nameplate_text_2d();
    }
}

module nameplate_mounting_holes() {
    if (mounting_holes) {
        for (sx = [-1, 1]) {
            translate([sx * (plate_width / 2 - hole_inset_x), 0, -1])
                cylinder(d = hole_diameter, h = base_thickness + relief_height + 2);
        }
    }
}

module nameplate_base_part() {
    color(c_base)
        difference() {
            nameplate_base();
            nameplate_mounting_holes();
        }
}

module nameplate_relief_part(overlap_base = true) {
    z0 = overlap_base ? (base_thickness - eps) : base_thickness;
    h  = overlap_base ? (relief_height + eps) : relief_height;
    color(c_relief)
        difference() {
            translate([0, 0, z0])
                linear_extrude(height = h)
                    nameplate_relief_2d();
            nameplate_mounting_holes();
        }
}

// ----------------------------------------------------------------------------
// Diagnostics
// ----------------------------------------------------------------------------
computed_text_w = (font_mode == "cray_eurostile")
    ? cray_string_width(label_text) * text_height
    : undef;
inner_border_w = plate_width - 2 * (include_border ? (border_inset + border_width) : edge_bevel);

echo(str("Nameplate dimensions (scaled): ",
         plate_width * scale, " x ", plate_height * scale, " x ",
         (base_thickness + relief_height) * scale, " mm"));
echo(str("2-color filament swap Z height: ", base_thickness * scale, " mm"));
if (!is_undef(computed_text_w)) {
    echo(str("Text width (unscaled): ", computed_text_w, " mm (inner available: ",
             inner_border_w, " mm)"));
    if (computed_text_w > inner_border_w - 2.0) {
        echo("WARNING: Text width approaches or exceeds inner border width; consider increasing plate_width or reducing text_height.");
    }
}

// ----------------------------------------------------------------------------
// Top-Level Dispatch
// ----------------------------------------------------------------------------
if (part == "full") {
    scale([scale, scale, scale]) {
        nameplate_base_part();
        nameplate_relief_part(overlap_base = true);
    }
} else if (part == "base_only") {
    scale([scale, scale, scale])
        nameplate_base_part();
} else if (part == "relief_only") {
    scale([scale, scale, scale])
        nameplate_relief_part(overlap_base = false);
}
