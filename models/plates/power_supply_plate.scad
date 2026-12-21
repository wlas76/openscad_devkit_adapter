// Initial 24 V power supply bracket. Dimensions are in millimeters.
// Assembly origin: center of the footprint at the wall contact plane.
use <base_plate.scad>
use <stack_dovetail.scad>

export_mode = "print"; // [print,assembly,tie_coupon]
power_supply_height = upper_profile_height();
power_supply_length = upper_profile_length();
tie_strip_bottom_z = upper_strip_bottom_z();
// Preview tint only. Assign one transparent filament to the entire part in the slicer.
// Temporary opaque red preview. Original clear tint is [0.60,0.93,1,0.38].
power_supply_color = [1,0,0,1];

module power_supply_plate(height=power_supply_height, profile_length=power_supply_length,
                          strip_bottom_z=tie_strip_bottom_z,
                          slide_clearance_x=dovetail_clearance_x(),
                          slide_clearance_z=dovetail_clearance_z()) {
    // Solid walls and deck until the supply and its mounting points are measured.
    color(power_supply_color)
        upper_u_profile(height,profile_length,strip_bottom_z=strip_bottom_z,
                        slide_clearance_x=slide_clearance_x,slide_clearance_z=slide_clearance_z);
}

assert(export_mode == "print" || export_mode == "assembly" || export_mode == "tie_coupon",
       "Unsupported power supply export mode");
if (export_mode == "assembly") power_supply_plate();
// Square front face on the bed, with +Y growing along the print axis.
if (export_mode == "print")
    translate([0,0,power_supply_length/2]) rotate([90,0,0]) power_supply_plate();
if (export_mode == "tie_coupon")
    color(power_supply_color) translate([0,upper_strip_thickness(),0]) rotate([90,0,0])
        cable_tie_strip(length=25,thickness=upper_strip_thickness(),slot_count=1,
                        attachment_width=upper_strip_attachment_width());
