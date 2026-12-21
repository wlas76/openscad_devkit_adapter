// Short two-rail fit coupon. Each print mode follows its full bracket's orientation.
use <base_plate.scad>
use <stack_dovetail.scad>

export_mode = "assembly"; // "lower", "upper", or "assembly"
coupon_length = 28;
coupon_upper_wall_height = 10;
slide_clearance_x = dovetail_clearance_x();
slide_clearance_z = dovetail_clearance_z();

wall_x = base_plate_wall_center_x();
wall_width = base_plate_wall_thickness();
coupon_width = 2*wall_x+wall_width;
roof_thickness = base_plate_roof_thickness();
rear_radius = base_plate_outer_corner_radius();

module lower_coupon() {
    union() {
        translate([0,0,-roof_thickness])
            linear_extrude(height=roof_thickness)
                base_profile_outline(0,coupon_length,coupon_width,rear_radius);
        stack_dovetail_rails(0,coupon_length,wall_x,wall_width,rear_radius);
    }
}

module upper_coupon() {
    difference() {
        base_u_profile(0,coupon_length,0,coupon_upper_wall_height);
        stack_dovetail_grooves(0,coupon_length,wall_x,wall_width,rear_radius,
                              slide_clearance_x,slide_clearance_z);
    }
}

assert(export_mode == "lower" || export_mode == "upper" || export_mode == "assembly",
       "Unsupported coupon export mode");
if (export_mode == "lower")
    translate([0,roof_thickness,coupon_length]) rotate([-90,0,0]) lower_coupon();
if (export_mode == "upper")
    translate([0,coupon_upper_wall_height+roof_thickness,0]) rotate([90,0,0]) upper_coupon();
if (export_mode == "assembly") {
    color("#d89042") lower_coupon();
    color("#3b7ea1") upper_coupon();
}
