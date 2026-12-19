// Two-foot fit coupon, matching the slot inserts of the current base plate.
// Print orientation matches the full base: negative assembly Y points upward.
// Millimeters. This coupon does not validate strength or the other side's alignment.
export_mode = "print"; // "print" or "assembly"
vise_width = 136.7;
vise_length = 152.4;
vise_base_thickness = 10;
slot_width = 12;
slot_length = 59.5;
slot_side_margin = 8;
slot_end_margin = 10;
glue_clearance = 0.6;
insertion_depth = 8;
guide_height = 13;
front_insert_top_clearance = 3;
transition_allowance = 2; // Extend the straight connecting wall above the front foot.
cutout_depth = 45; // Same front wall start as base_plate.scad.
overlap = 0.02;

slot_x = vise_width/2 - slot_side_margin - slot_width/2;
slot_y = vise_length/2 - slot_end_margin - slot_length/2;
foot_width = slot_width - 2*glue_clearance;
foot_length = slot_length - 2*glue_clearance;
coupon_end_y = slot_y + foot_length/2;
coupon_bottom_z = vise_base_thickness - insertion_depth;
coupon_top_z = vise_base_thickness + guide_height - front_insert_top_clearance + transition_allowance;
profile_start_y = -coupon_end_y + cutout_depth;

assert(export_mode == "print" || export_mode == "assembly", "Unsupported export mode");
assert(glue_clearance > 0 && foot_width > 0 && foot_length >= foot_width);
assert(slot_x > foot_width/2 && slot_y > 0);
assert(insertion_depth > 0 && insertion_depth <= vise_base_thickness);
assert(coupon_top_z > vise_base_thickness && coupon_end_y > 0);
assert(transition_allowance > 0 && overlap > 0 && cutout_depth > 0 && profile_start_y < coupon_end_y);
assert(profile_start_y < -slot_y+foot_length/2, "Bridge must overlap the front foot");

module feet_fit_coupon() {
    module foot(height) {
        hull() for (y = [-(foot_length-foot_width)/2, (foot_length-foot_width)/2])
            translate([0,y,0]) cylinder(d=foot_width, h=height, $fn=64);
    }
    union() {
        for (y = [-slot_y, slot_y])
            translate([slot_x,y,coupon_bottom_z])
                foot(y < 0 ? insertion_depth + guide_height - front_insert_top_clearance : insertion_depth + overlap);
        // A straight cut of the side wall; the upper curved transition is omitted.
        translate([slot_x-foot_width/2, profile_start_y, vise_base_thickness])
            cube([foot_width, coupon_end_y-profile_start_y, coupon_top_z-vise_base_thickness]);
    }
}

if (export_mode == "assembly") feet_fit_coupon();
if (export_mode == "print")
    translate([-slot_x, -coupon_bottom_z, coupon_end_y])
        rotate([-90,0,0]) feet_fit_coupon();
