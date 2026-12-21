// 24 V power supply bracket. Dimensions are in millimeters.
// Assembly origin: center of the footprint at the wall contact plane.
use <base_plate.scad>
use <stack_dovetail.scad>
use <jlink_frame.scad>
use <jlink_plate.scad>
use <dps150_clamp.scad>
use <../jlink_reference.scad>

export_mode = "print"; // [print,assembly,tie_coupon,insert_coupon]
// Match the clear gap above the iqInterface to the gap above the J-Link frame.
power_supply_height = base_plate_roof_thickness()+jlink_frame_height()+jlink_iqinterface_headroom();
power_supply_length = upper_profile_length();
// Overall slot dimensions along Y and Z. Align both axes with the case crown.
side_slot_length = 72;
side_slot_height = 10;
side_slot_z = jlink_classic_size()[2];
upper_tie_min_gap = 2; // Minimum clearance to the slot and the clamp seating plane.

// A single segment of the narrow tie strip at the front of the deck.
function power_supply_tie_root() = 4;
function power_supply_tie_slot_width() = 5;
function power_supply_tie_overlap() = 0.5;
function power_supply_eye_length() = 18;
function power_supply_eye_slot_length() = 12;
function power_supply_eye_width() = power_supply_tie_root()+power_supply_tie_slot_width()/2+2;
// Midpoint between the right terminal rim (X=-0.5) and knob recess (X=19).
function power_supply_eye_x() = 9.25;

module power_supply_eye_segment() {
    cable_tie_strip(length=power_supply_eye_length(),
        thickness=upper_strip_thickness()+power_supply_tie_overlap(),
        slot_width=power_supply_tie_slot_width(),slot_length=power_supply_eye_slot_length(),
        slot_count=1,end_margin=3,attachment_width=power_supply_tie_root());
}

// Tip the eye 90 degrees: its original straight opening edge sits at Z=0
// and its flat root embeds in the solid deck. The tunnel runs along Y.
module power_supply_eye_on_deck() {
    translate([0,0,-power_supply_tie_root()])
        rotate([0,-90,-90]) power_supply_eye_segment();
}

module power_supply_eye_transform(height,profile_length) {
    translate([power_supply_eye_x()-power_supply_eye_length()/2,
               -profile_length/2,height])
        power_supply_eye_on_deck();
}
// Preview tint only. Assign one transparent filament to the entire part in the slicer.
// Temporary opaque red preview. Original clear tint is [0.60,0.93,1,0.38].
power_supply_color = [1,0,0,1];

function power_supply_frame_gap(height=power_supply_height) =
    height-base_plate_roof_thickness()-jlink_frame_height();

module power_supply_side_slots(length, slot_height, center_z, profile_length,
                               deck_z, strip_top, minimum_web=2) {
    radius = slot_height/2;
    end_offset = length/2-radius;
    assert(slot_height > 0 && length > slot_height && minimum_web > 0,
           "Use a positive slot height shorter than the slot length");
    assert((profile_length-length)/2 >= base_plate_outer_corner_radius()+minimum_web,
           "Keep both slot ends inside the straight wall");
    assert(center_z-radius >= strip_top+minimum_web &&
           center_z+radius <= deck_z-base_plate_inner_transition_radius()-minimum_web,
           "Keep the slots clear of the tie strips and inner deck fillets");
    for (side=[-1,1])
        translate([side*base_plate_wall_center_x(),0,center_z])
            rotate([0,90,0])
                linear_extrude(height=base_plate_wall_thickness()+0.04,center=true)
                    hull() for (y=[-end_offset,end_offset])
                        translate([0,y]) circle(r=radius,$fn=96);
}

module power_supply_plate(height=power_supply_height, profile_length=power_supply_length,
                          slide_clearance_x=dovetail_clearance_x(),
                          slide_clearance_z=dovetail_clearance_z()) {
    strip_bottom = jlink_tie_strip_bottom_z(slide_clearance_z=slide_clearance_z);
    // Center the upper pair between the slot crown and the top of the deck.
    slot_top = side_slot_z+side_slot_height/2;
    upper_gap = (height-slot_top-upper_strip_thickness())/2;
    assert(upper_tie_min_gap > 0 && upper_gap >= upper_tie_min_gap,
           "Leave room above the side slots and below the DPS-150 clamps");
    assert(power_supply_frame_gap(height) > 0,
           "The power supply deck must clear the top of the J-Link frame");
    // Four blind insert bores enter the wall crowns from above.
    assert(dps150_clamp_mount_x()==base_plate_wall_center_x());
    assert(base_plate_wall_thickness()/2-dps150_clamp_insert_d()/2>=1.6,
           "RX-M3x5.7 requires at least 1.6 mm plastic beside the bore");
    assert(profile_length/2-dps150_clamp_mount_y()-dps150_clamp_insert_d()/2
           >=base_plate_outer_corner_radius()+1.6,"Keep bores clear of rear rounding");
    assert(dps150_clamp_insert_depth()>=dps150_clamp_insert_length()+1);
    // The deck stays solid and forms the floor of the horizontal cable-tie tunnel.
    color(power_supply_color) difference() {
        union() {
            upper_u_profile(height,profile_length,include_tie_strips=true,
                            strip_bottom_z=strip_bottom,
                            slide_clearance_x=slide_clearance_x,slide_clearance_z=slide_clearance_z);
            upper_profile_tie_pair(profile_length,slot_top+upper_gap);
            power_supply_eye_transform(height,profile_length);
        }
        power_supply_side_slots(side_slot_length,side_slot_height,side_slot_z,profile_length,
                                height-base_plate_roof_thickness(),strip_bottom+upper_strip_thickness());
        for(side=[-1,1],y=[-dps150_clamp_mount_y(),dps150_clamp_mount_y()])
            translate([side*dps150_clamp_mount_x(),y,height-dps150_clamp_insert_depth()])
                cylinder(d=dps150_clamp_insert_d(),h=dps150_clamp_insert_depth()+0.02,$fn=64);
    }
}

assert(export_mode == "print" || export_mode == "assembly" || export_mode == "tie_coupon" || export_mode == "insert_coupon",
       "Unsupported power supply export mode");
if (export_mode == "assembly") power_supply_plate();
// Square front face on the bed, with +Y growing along the print axis.
if (export_mode == "print")
    translate([0,0,power_supply_length/2]) rotate([90,0,0]) power_supply_plate();
if (export_mode == "tie_coupon")
    color(power_supply_color)
        translate([0,power_supply_eye_width()-power_supply_tie_root(),0])
            rotate([90,0,0]) union() {
                translate([0,0,-base_plate_roof_thickness()])
                    cube([power_supply_eye_length(),
                          upper_strip_thickness()+power_supply_tie_overlap(),base_plate_roof_thickness()]);
                power_supply_eye_on_deck();
            }

// Test the blind bore in the same orientation as the full bracket.
if(export_mode == "insert_coupon")
    translate([0,0,10]) rotate([90,0,0]) difference() {
        translate([-base_plate_wall_thickness()/2,-10,0])
            cube([base_plate_wall_thickness(),20,12]);
        translate([0,0,12-dps150_clamp_insert_depth()])
            cylinder(d=dps150_clamp_insert_d(),h=dps150_clamp_insert_depth()+0.02,$fn=64);
    }
