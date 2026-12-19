// Simplified vise reference for adapter layout, not a printable part.
// Millimeters. User-provided measurements are marked below; unmeasured
// dimensions are rough placeholders and must not be used for final fit.
// Coordinates: X along jaws, Y along spindle, Z vertical. Base underside Z=0.

jaw_width = 79.4;                // User-measured physical jaw width.
base_width = 136.7;              // User-measured across spindle.
base_length = 152.4;             // User-measured along spindle.
base_thickness = 10;             // User-measured base plate thickness.
guide_width = 81.2;              // User-measured.
guide_height = 13;               // User-measured height above base plate.
fixed_jaw_depth = 19;            // User-measured, along Y.
moving_jaw_depth = 22.4;         // User-measured, along Y.
jaw_height = 18.6;               // User-measured above guide (assumed).
jaw_opening = 35;                // Example position, not measured.
slot_width = 12;                 // User-measured overall width.
slot_length = 59.5;              // User-measured overall length.
slot_outer_margin = 8;           // User-measured lateral edge distance.
slot_end_margin = 10;            // User-measured front and back edge distance.
spindle_diameter = 12;           // Approximate, smooth representation.
spindle_support_width = 24;      // Approximate.
spindle_support_length = 16;     // Approximate.
spindle_support_height = 25;      // Approximate above guide.
handle_diameter = 7;             // Approximate.
handle_length = 55;              // Approximate.

$fn = 48;
eps = 0.02;
fixed_outer_y = -base_length/2; // Fixed jaw flush with plate end.
fixed_inner_y = fixed_outer_y + fixed_jaw_depth;
moving_inner_y = fixed_inner_y + jaw_opening;
moving_outer_y = moving_inner_y + moving_jaw_depth;
support_y = base_length/2 - spindle_support_length;
spindle_z = base_thickness + guide_height + spindle_support_height/2;
slot_x = base_width/2 - slot_outer_margin - slot_width/2;
slot_y = base_length/2 - slot_end_margin - slot_length/2;

assert(jaw_width > 0 && fixed_jaw_depth > 0 && moving_jaw_depth > 0 && jaw_height > 0);
assert(base_width > guide_width && guide_width >= jaw_width);
assert(base_length > 0 && base_thickness > 0 && guide_height > 0);
assert(jaw_opening >= 0);
assert(moving_outer_y < support_y, "Jaw position overlaps spindle support");
assert(slot_width > 0 && slot_length >= slot_width);
assert(slot_outer_margin >= 0 && slot_end_margin >= 0);
assert(2*slot_end_margin + 2*slot_length <= base_length);
assert(slot_x - slot_width/2 > guide_width/2, "Slots intersect the guide");
assert(spindle_diameter > 0 && handle_diameter > 0 && handle_length > 0);
assert(spindle_support_width > spindle_diameter && spindle_support_width <= guide_width);

module slot_2d() {
    hull() for (y = [-(slot_length-slot_width)/2, (slot_length-slot_width)/2])
        translate([0,y]) circle(d=slot_width);
}

module vise_base() {
    difference() {
        translate([-base_width/2,-base_length/2,0]) cube([base_width,base_length,base_thickness]);
        for (x = [-slot_x,slot_x], y = [-slot_y,slot_y])
            translate([x,y,-eps]) linear_extrude(base_thickness+2*eps) slot_2d();
    }
}

module guide_and_support() {
    translate([-guide_width/2,-base_length/2,base_thickness])
        cube([guide_width,base_length,guide_height]);
    translate([-spindle_support_width/2,support_y,base_thickness+guide_height])
        cube([spindle_support_width,spindle_support_length,spindle_support_height]);
}

module jaw(y, depth) {
    translate([-jaw_width/2,y,base_thickness+guide_height])
        cube([jaw_width,depth,jaw_height]);
}

module spindle_and_handle() {
    // The true thread, spindle support and handle geometry are not measured.
    spindle_end_y = base_length/2 + 20;
    translate([0,moving_outer_y,spindle_z]) rotate([-90,0,0])
        cylinder(d=spindle_diameter,h=spindle_end_y-moving_outer_y);
    translate([-handle_length/2,spindle_end_y,spindle_z]) rotate([0,90,0])
        cylinder(d=handle_diameter,h=handle_length);
}

module vise_reference() {
    color("#3d6061") vise_base();
    color("#49676a") guide_and_support();
    color("#96928a") {
        jaw(fixed_outer_y, fixed_jaw_depth);
        jaw(moving_inner_y, moving_jaw_depth);
    }
    color("#b5b5b5") spindle_and_handle();
}

vise_reference();
