// Preliminary one-piece U-shaped base, dimensions in millimeters.
// Assembly coordinates match vise_reference.scad. This is a fit prototype.
// Override export_mode with OpenSCAD -D: "print", "assembly", or "coupon".
export_mode = "print";
default_glue_clearance = 0.6;
default_reference_highest_z = 48;
default_top_clearance = 2;
default_top_thickness = 8;

module base_plate(
    vise_width = 136.7, vise_length = 152.4, vise_base_thickness = 10,
    slot_width = 12, slot_length = 59.5, slot_side_margin = 8,
    slot_end_margin = 10, glue_clearance = default_glue_clearance, insertion_depth = 8,
    guide_width = 81.2, guide_height = 13, front_insert_top_clearance = 3,
    reference_highest_z = default_reference_highest_z,
    top_clearance = default_top_clearance, top_thickness = default_top_thickness,
    cutout_depth = 45
) {
    // Slot locations and reference heights must be verified on the real vise.
    slot_x = vise_width/2 - slot_side_margin - slot_width/2;
    slot_y = vise_length/2 - slot_end_margin - slot_length/2;
    insert_width = slot_width - 2*glue_clearance;
    insert_length = slot_length - 2*glue_clearance;
    side_length = 2*slot_y + insert_length;
    profile_start_y = -side_length/2 + cutout_depth;
    profile_end_y = vise_length/2;
    profile_length = profile_end_y - profile_start_y;
    overall_width = 2*slot_x + insert_width;
    top_bottom_z = reference_highest_z + top_clearance;
    side_height = top_bottom_z - vise_base_thickness;
    overlap = 0.02;
    assert(vise_width > 0 && vise_length > 0 && vise_base_thickness > 0);
    assert(slot_width > 0 && slot_length >= slot_width);
    assert(slot_side_margin >= 0 && slot_end_margin >= 0 && glue_clearance > 0);
    assert(insert_width > 0 && insert_length >= insert_width);
    assert(2*slot_end_margin + 2*slot_length <= vise_length);
    assert(slot_x - insert_width/2 > guide_width/2, "Sides intersect the guide");
    assert(insertion_depth > 0 && insertion_depth <= vise_base_thickness);
    assert(guide_height > 0 && front_insert_top_clearance >= 0 && front_insert_top_clearance < guide_height,
        "Front inserts must end above the base and below the guide top");
    assert(vise_base_thickness + guide_height - front_insert_top_clearance < top_bottom_z,
        "Front inserts must remain below the top plate");
    assert(top_clearance > 0 && top_thickness > 0 && side_height > 0);
    assert(cutout_depth > 0 && cutout_depth < side_length,
        "Cutout depth must be within the top plate");
    assert(profile_length > 0, "Profile must have a positive length");

    module insert(height) {
        hull() for (y = [-(insert_length-insert_width)/2, (insert_length-insert_width)/2])
            translate([0, y, 0]) cylinder(d=insert_width, h=height, $fn=64);
    }
    union() {
        // The entire top stops at the back edge of the front opening.
        translate([-overall_width/2, profile_start_y, top_bottom_z])
            cube([overall_width, profile_length, top_thickness]);
        for (x = [-slot_x, slot_x]) {
            // In front of the opening the wall stops at the metal base surface.
            translate([x-insert_width/2, profile_start_y, vise_base_thickness])
                cube([insert_width, profile_length, side_height + overlap]);
            for (y = [-slot_y, slot_y])
                translate([x, y, vise_base_thickness-insertion_depth])
                    insert(y < 0 ? insertion_depth + guide_height - front_insert_top_clearance : insertion_depth + overlap);
        }
    }
}

// One insert and a small support pad, in the same orientation as the full print.
module slot_coupon(slot_width=12, slot_length=59.5, glue_clearance=default_glue_clearance,
                   insertion_depth=8, pad_thickness=3) {
    w = slot_width - 2*glue_clearance;
    l = slot_length - 2*glue_clearance;
    assert(glue_clearance > 0 && w > 0 && l >= w && insertion_depth > 0 && pad_thickness > 0);
    union() {
        translate([-w/2, -l/2, 0]) cube([w, l, pad_thickness]);
        translate([0, 0, pad_thickness-0.02])
            hull() for (y = [-(l-w)/2, (l-w)/2])
                translate([0, y, 0]) cylinder(d=w, h=insertion_depth+0.02, $fn=64);
    }
}

assert(export_mode == "print" || export_mode == "assembly" || export_mode == "coupon",
       "Unsupported export_mode");
if (export_mode == "assembly") base_plate();
if (export_mode == "print")
    translate([0, 0, default_reference_highest_z + default_top_clearance + default_top_thickness])
        rotate([180, 0, 0]) base_plate();
if (export_mode == "coupon") slot_coupon();
