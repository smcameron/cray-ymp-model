# Cray Y-MP Supercomputer OpenSCAD Model (Raspberry Pi Enclosure)

A parametric, 3D-printable OpenSCAD model of the iconic **Cray Y-MP (Model D)** supercomputer (~1:12 scale, `231.2 × 207.7 × 164.0 mm`) featuring a generous internal rectangular box cavity large enough to hold a Raspberry Pi (3/4/5) with heatsink/active cooler, HAT, and cables—rather than a tight custom form-fitting case.

## Features

- **Iconic Y-Shaped Cray Y-MP Architecture**:
  - Rectangular central mainframe stem seamlessly joined to two 4-column, 90° curved peripheral wings (IOS and SSD cabinets).
  - Wrap-around padded bench base with dark inset toe-kick and beveled cushion band.
  - Architectural top crown cap with shadow-line reveal.
  - Vertical column/panel grooves, inner concave bay door frames, rear recessed service frame with vertical 45°-peaked ventilation slots, and raised `CRAY Y-MP` nameplate.
  - All vertical-surface rectangular indents taper gradually back to the outer wall along their top edge (~63° from horizontal) so every detail prints cleanly without supports.
- **Spacious Vertical Rectangular Box Cavity**:
  - Purely vertical interior walls (`86 × 120 mm` open-top rectangular box, `149.75 mm` tall above the base plate up to the roof seam), easily accommodating a Raspberry Pi 3/4/5 (`56 × 85 × ~20–30 mm`) with ample room for cooler, HAT, and cables.
- **Separate Printable Roof Cap with Locating Lip**:
  - The dark beveled crown cap (`part = "roof"`) splits along the centerline of the shadow-line reveal groove (`Z = 152.75 mm`) so the seam is hidden when assembled.
  - Oriented **upside down** by default (`flip_roof_for_print = true`) for support-free printing, with a hollow chamfered rectangular locating lip (`8 mm` deep, `3.2 mm` wall, `0.4 mm` clearance per side) that drops into the top of the cavity to hold the roof in place.
- **Freestanding Second IOS (`IOS-2` / Detached SSD) Companion Cabinet**:
  - Matches the 4-column, 90° curved arc, bench base, shadow-line reveal, and beveled crown of the main unit's wings, positioned across from the open fork of the "Y" in `"assembly"` (`include_ios2_in_assembly = true`).
  - Printable either as a single upright piece (`part = "ios2"`) or split into two-color body + upside-down-printable roof (`part = "ios2_body"` and `part = "ios2_roof"` with chamfered alignment pegs).
- **Removable Base Plate & Cable Access**:
  - Self-supporting 45° bottom rabbet (`include_base_rabbet = true`) and matching ventilated `base_plate` part.
  - Steep 45°-peaked rear cable pass-through notch (`36 × 20 mm`) for power, Ethernet, and display cables.

## Key Customizer Parameters (`cray_ymp.scad`)

| Parameter | Default | Description |
|---|---|---|
| `part` | `"body"` | `"body"`, `"roof"`, `"base_plate"`, `"ios2"`, `"ios2_body"`, `"ios2_roof"`, `"assembly"`, `"layout"`, `"exploded"`, or `"cutaway"` |
| `include_ios2_in_assembly` | `true` | Places the freestanding IOS-2 cabinet opposite the Y-fork in `"assembly"` |
| `scale` | `1.0` | Uniform scale factor for all printed parts (keeps `0.4 mm` fit clearance fixed) |
| `show_pi_ghost` | `false` | Shows a translucent reference Raspberry Pi 4/5 inside the cavity |
| `color_scheme` | `"red"` | Preview colors: `"red"` (NASA Ames SN1002), `"blue"` (NCAR), or `"grey"` |
| `cavity_w` / `cavity_d` | `86` / `120` | Vertical internal box width & depth (mm) |
| `roof_lip_h` / `roof_lip_wall` | `8.0` / `3.2` | Depth and wall thickness of the roof's locating lip (mm) |
| `roof_lip_chamfer` | `1.2` | Lead-in chamfer at the tip of the roof locating lip (mm) |
| `flip_roof_for_print` | `true` | Flips `part = "roof"` upside down (`Z = 0` on crown top) for support-free printing |
| `include_cable_slot` | `true` | Cuts a rear bottom cable pass-through notch |
| `include_vents` | `true` | Adds 7 vertical 45°-peaked rear vents (`vent_slot_count`) and bottom plate vents |
| `include_details` | `true` | Enables column grooves, inner bay door frames, and rear bezel |
| `include_logo` | `true` | Enables raised `CRAY Y-MP` front hub lettering |

## Exporting STLs from the Command Line

```bash
openscad -D 'part="body"' -o cray_ymp_body.stl cray_ymp.scad
openscad -D 'part="roof"' -o cray_ymp_roof.stl cray_ymp.scad
openscad -D 'part="base_plate"' -o cray_ymp_base_plate.stl cray_ymp.scad
openscad -D 'part="ios2"' -o cray_ymp_ios2.stl cray_ymp.scad
```

For a two-color IOS-2 (accent body + dark crown cap), export `ios2_body` and `ios2_roof` instead of `ios2`:

```bash
openscad -D 'part="ios2_body"' -o cray_ymp_ios2_body.stl cray_ymp.scad
openscad -D 'part="ios2_roof"' -o cray_ymp_ios2_roof.stl cray_ymp.scad
```

To scale the entire enclosure uniformly (for example, `scale=0.9` shrinks the footprint to `~208.1 × 187.0 × 147.6 mm` to fit a `220 × 220 mm` bed while leaving a `77.4 × 108.0 mm` vertical cavity and preserving the `0.4 mm` fit clearance):

```bash
openscad -D 'part="body"' -D 'scale=0.9' -o cray_ymp_body.stl cray_ymp.scad
openscad -D 'part="roof"' -D 'scale=0.9' -o cray_ymp_roof.stl cray_ymp.scad
openscad -D 'part="base_plate"' -D 'scale=0.9' -o cray_ymp_base_plate.stl cray_ymp.scad
```

To preview a cross-section or inspect all parts together, open `cray_ymp.scad` in OpenSCAD and set `part` to `"assembly"`, `"layout"` (all print-oriented parts side by side on `Z = 0`), `"exploded"`, or `"cutaway"` (with `show_pi_ghost = true` to show the reference Raspberry Pi).

## Makefile Targets

```bash
make                    # Build all STL files at scale=1.0
make SCALE=0.9          # Build all STL files scaled to 0.9
make view-assembly      # Open assembled Y-MP + IOS-2 + Pi ghost in OpenSCAD
make view-layout        # Open all print-ready parts side by side on Z = 0
make view-exploded      # Open exploded assembly view in OpenSCAD
make view-cutaway       # Open cutaway view in OpenSCAD
make nameplate          # Build cray_zmp3_nameplate.stl
make view-nameplate     # Open CRAY Z-MP3 nameplate in OpenSCAD
make clean              # Remove generated STL files
```

## CRAY Z-MP3 Display Platform Nameplate (`cray_zmp3_nameplate.scad`)

A standalone parametric badge (`120.0 × 22.0 × 3.4 mm` by default) designed to mount on the front edge of a display platform for the Cray Y-MP model:

- **Custom Cray / Eurostile Bold Extended Typeface**: Built-in `cray_eurostile` squircle glyph engine with wide, vertically-squashed proportions (no external fonts required), plus an optional `font_mode = "system"` fallback.
- **Classic Badge Styling**: Dark beveled backing plate (`base_thickness = 2.4 mm`, `edge_bevel = 0.6 mm`) with a matching thin raised border and `"CRAY Z-MP3"` lettering (`relief_height = 1.0 mm`).
- **Easy 2-Color Printing**: Prints flat face-up without supports; schedule a single-extruder filament swap (e.g., black base to silver/white lettering and border) at `Z = 2.4 mm` (or export `part = "base_only"` and `part = "relief_only"` for multi-material printers).
- **Key Parameters**: `label_text`, `plate_width`, `plate_height`, `text_height`, `char_stretch`, `include_border`, `mounting_holes`, `scale`.
- **Build & Preview**: `make nameplate` / `make view-nameplate`, or directly via OpenSCAD:

```bash
openscad -o cray_zmp3_nameplate.stl cray_zmp3_nameplate.scad
```

## 3D Printing Notes

- Fits on a `235 × 235 mm` or `256 × 256 mm` print bed (footprint is `231.2 × 207.7 mm`, total assembled height `164.0 mm`; reduce `r_bench` slightly if printing on a `220 × 220 mm` bed).
- All three parts print **without supports**:
  - `body` prints upright (`Z = 0..152.75 mm`); all exterior bevels (toe-kick ramp, bench cushion overhang, lower reveal chamfer, 45° base-plate rabbet ramp, steep cable arch, vertical 45°-peaked vents, and blended top edges on all wall indents) are self-supporting and interior walls are straight vertical.
  - `roof` prints **upside down** (`flip_roof_for_print = true`, `19.25 mm` tall) with the flat crown top on the build plate and the locating lip pointing up—ideal for printing in black/charcoal filament for an authentic two-tone Cray Y-MP look.
  - `base_plate` prints flat (`3.0 mm` tall).
- Recommended settings: `0.2 mm` layer height, `3` perimeters, `15%` infill.

## LICENSE

Since this is 100% vibe coded by Gemini 4 Neon/Hydrogen, it is ineligible for copyright and is
therefore in the public domain.  See LICENSE.

