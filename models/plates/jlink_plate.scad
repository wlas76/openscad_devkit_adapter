// Upper U-bracket for the J-Link PLUS Classic. Dimensions are in millimeters.
// Assembly origin: center of the lower roof at the wall contact plane.
use <base_plate.scad>
use <stack_dovetail.scad>
use <../jlink_reference.scad>
use <../iqinterface_reference.scad>

export_mode = "print";
material_part = "both"; // [both,body,windows]
default_strap_y = 15;
// Replace the schematic diameter with the largest measured cable coupling.
m12_cable_diameter = iqinterface_m12_diameter();
m12_extra_y = 0.50;
m12_extra_z = 0.20;
m12_window_width = 5; // Clear margin along the front arc and straight sides.
rs232_window_gap = 5; // Along Y from the window tip to the near RS-232 edge.
usb_plug_height = 8; // Approximate measured cable end height, independent of the socket marker.
usb_depth_reduction = 5; // Relative to the full M12 slot length.
usb_slot_depth = m12_opening_size()[0]-usb_depth_reduction; // Includes the rounded end.
usb_slot_height = m12_opening_size()[1];
usb_window_width = 5;

function jlink_deck_z() = 60;
function jlink_profile_length() = base_plate_rear_y()-base_plate_front_y();

function m12_opening_size() =
    assert(m12_cable_diameter > 0 && m12_extra_z >= 0 && m12_extra_y > m12_extra_z,
           "M12 access needs a positive diameter and a longer opening along Y")
    m12_cable_diameter * [1+m12_extra_y,1+m12_extra_z];

// The compact coupon uses the unextended outline around the M12 slot.
function m12_window_base_size() = m12_opening_size()+2*m12_window_width*[1,1];

// Move only the rear semicircle to extend the window toward the RS-232 plug.
module m12_profile(border=0,extension_y=0) {
    size = m12_opening_size();
    end_offset = (size[0]-size[1])/2;
    hull() for (y = [-end_offset,end_offset+extension_y])
        translate([0,y]) circle(r=size[1]/2+border,$fn=96);
}

// Cut the plain slot or the larger window seat through both wall faces.
module m12_cutout(border=0,extension_y=0) {
    overrun = 0.02;
    rotate([0,90,0])
        linear_extrude(height=base_plate_wall_thickness()+2*overrun,center=true)
            m12_profile(border,extension_y);
}

module m12_window(extension_y) {
    rotate([0,90,0])
        linear_extrude(height=base_plate_wall_thickness(),center=true,convexity=4)
            difference() {
                m12_profile(m12_window_width,extension_y);
                m12_profile();
            }
}

// Origin at the rear edge. The second circle extends past the wall to open the slot.
module usb_profile(border=0) {
    radius = usb_slot_height/2;
    hull() for (y = [radius-usb_slot_depth,0])
        translate([0,y]) circle(r=radius+border,$fn=96);
}

module usb_cutout() {
    overrun = 0.02;
    rotate([0,90,0])
        linear_extrude(height=base_plate_wall_thickness()+2*overrun,center=true)
            usb_profile(usb_window_width);
}

// Clip only the clear rim to the R2 corner. Keep the two arms open at the rear.
module usb_window() {
    wall = base_plate_wall_thickness();
    height = usb_slot_height+2*usb_window_width;
    depth = usb_slot_depth+usb_window_width;
    // Resolve the small local intersection for translucent OpenCSG previews.
    render(convexity=4) intersection() {
        rotate([0,90,0]) linear_extrude(height=wall,center=true,convexity=4)
            difference() {
                usb_profile(usb_window_width);
                usb_profile();
            }
        translate([base_plate_wall_center_x(),0,0])
            linear_extrude(height=height+2,center=true)
                base_profile_outline(-depth-1,0,2*base_plate_wall_center_x()+wall);
    }
}

// Cut the blank and place the clear material at exactly the same coordinates.
module with_access_windows(part,center=[0,0,0],minimum_wall=1.2,extension_y=0,usb_center=undef) {
    assert(part == "both" || part == "body" || part == "windows",
           "Unsupported material_part");
    assert(m12_window_width >= minimum_wall, "Clear band is too narrow");
    assert(extension_y >= 0, "Window end must leave the full clear band around the M12 slot");
    if (part != "windows")
        color("#3b7ea1") difference() {
            children();
            translate(center) m12_cutout(m12_window_width,extension_y);
            if (!is_undef(usb_center)) translate(usb_center) usb_cutout();
        }
    if (part != "body")
        color([0.60,0.93,1,0.58]) {
            translate(center) m12_window(extension_y);
            if (!is_undef(usb_center)) translate(usb_center) usb_window();
        }
}

module jlink_plate(height=jlink_deck_z(), profile_length=jlink_profile_length(),
                   strap_x=31, strap_y=default_strap_y, strap_slot=[3,6],
                   device_width=jlink_classic_size()[1], minimum_wall=1.2,
                   slide_clearance_x=dovetail_clearance_x(), slide_clearance_z=dovetail_clearance_z(),
                   master_y=iqinterface_master_y(), device_y=iqinterface_device_y(),
                   port_z=iqinterface_rail_gap()+iqinterface_m12_z(), part=material_part,
                   rs232_front_y=iqinterface_rs232_front_y(),
                   usb_y=iqinterface_usb_y(), usb_z=iqinterface_rail_gap()+iqinterface_usb_z()) {
    roof_thickness = base_plate_roof_thickness();
    side_height = height-roof_thickness;
    wall_inner_x = base_plate_wall_center_x()-base_plate_wall_thickness()/2;
    window = m12_window_base_size();
    window_end_y = rs232_front_y-rs232_window_gap;
    extension_y = window_end_y-(master_y+window[0]/2);
    eps = 0.02;
    assert(side_height > 0 && minimum_wall > 0);
    assert(rs232_window_gap >= 0, "RS-232 window gap must be nonnegative");
    assert(port_z-window[1]/2 >= dovetail_height()+slide_clearance_z+minimum_wall &&
           port_z+window[1]/2 <= side_height-base_plate_inner_transition_radius()-minimum_wall,
           "M12 window must clear the dovetail grooves and roof fillets");
    rear_limit = profile_length-base_plate_outer_corner_radius()-minimum_wall;
    assert(master_y-window[0]/2 >= minimum_wall && window_end_y <= rear_limit,
           "Master window must stay inside the straight side wall");
    assert(device_y-m12_opening_size()[0]/2 >= minimum_wall &&
           device_y+m12_opening_size()[0]/2 <= rear_limit,
           "Device slot must stay inside the straight side wall");
    usb_radius = usb_slot_height/2;
    usb_outer_radius = usb_radius+usb_window_width;
    assert(usb_plug_height > 0 && usb_plug_height < usb_slot_height,
           "USB-B cable end needs vertical clearance in the shared slot height");
    assert(usb_depth_reduction >= 0 && usb_slot_height > iqinterface_usb_size()[1] && usb_slot_depth > usb_radius &&
           usb_window_width >= minimum_wall, "Check USB slot height, depth and clear border");
    assert(usb_y-iqinterface_usb_size()[0]/2 >= profile_length-usb_slot_depth+usb_radius,
           "USB marker must clear the rounded end of the slot");
    assert(profile_length-usb_slot_depth-usb_window_width >= device_y+m12_opening_size()[0]/2+minimum_wall,
           "Leave solid wall between the USB window and the Device slot");
    assert(usb_z-usb_outer_radius >= dovetail_height()+slide_clearance_z+minimum_wall &&
           usb_z+usb_outer_radius <= side_height-base_plate_inner_transition_radius()-minimum_wall,
           "USB window must clear the dovetail groove and roof fillet");
    assert(device_width > 0 && strap_slot[0] > 0 && strap_slot[1] >= strap_slot[0] &&
           strap_x-strap_slot[0]/2 >= device_width/2+minimum_wall &&
           strap_x+strap_slot[0]/2 <= wall_inner_x-minimum_wall &&
           2*strap_y >= strap_slot[1]+minimum_wall &&
           strap_y+strap_slot[1]/2+minimum_wall < profile_length/2,
           "Strap slots must clear the housing, side walls and roof ends");

    // The Device slot stays opaque. Only the USB notch gets a clear rim on this side.
    master_center = [base_plate_wall_center_x(),master_y-profile_length/2,port_z];
    device_center = [-base_plate_wall_center_x(),device_y-profile_length/2,port_z];
    usb_center = [-base_plate_wall_center_x(),profile_length/2,usb_z];
    with_access_windows(part,master_center,minimum_wall,extension_y,usb_center)
        difference() {
            base_u_profile(-profile_length/2,profile_length/2,0,side_height);
            translate(device_center) m12_cutout();
            stack_dovetail_grooves(-profile_length/2,profile_length/2,
                                  base_plate_wall_center_x(),base_plate_wall_thickness(),
                                  base_plate_outer_corner_radius(),slide_clearance_x,slide_clearance_z);
            for (x = [-strap_x,strap_x], y = [-strap_y,strap_y])
                translate([x,y,side_height-eps])
                    linear_extrude(height=roof_thickness+2*eps)
                        hull() for (end = [-1,1])
                            translate([0,end*(strap_slot[1]-strap_slot[0])/2])
                                circle(d=strap_slot[0],$fn=32);
        }
}

assert(export_mode == "print" || export_mode == "assembly" ||
       export_mode == "strap_coupon" || export_mode == "m12_coupon" ||
       export_mode == "usb_coupon", "Unsupported export_mode");
if (export_mode == "assembly") jlink_plate();
// The square front face goes on the build plate and positive assembly Y grows upward.
if (export_mode == "print")
    translate([0,0,jlink_profile_length()/2]) rotate([90,0,0]) jlink_plate();
if (export_mode == "m12_coupon") {
    rim = 4;
    size = m12_window_base_size() + [2*rim,2*rim];
    translate([0,0,size[0]/2]) rotate([90,0,0])
        with_access_windows(material_part)
            cube([base_plate_wall_thickness(),size[0],size[1]],center=true);
}
if (export_mode == "usb_coupon") {
    // Crop the rear wall in place so both materials keep their shared print origin.
    rim = 4;
    depth = usb_slot_depth+usb_window_width+rim;
    height = usb_slot_height+2*(usb_window_width+rim);
    rear = jlink_profile_length()/2;
    center_z = iqinterface_rail_gap()+iqinterface_usb_z();
    translate([base_plate_wall_center_x(),center_z,depth-rear]) rotate([90,0,0])
        intersection() {
            jlink_plate();
            translate([-base_plate_wall_center_x(),rear-depth/2+0.5,center_z])
                cube([base_plate_wall_thickness()+1,depth+1,height],center=true);
        }
}
if (export_mode == "strap_coupon")
    translate([0,jlink_deck_z(),6-default_strap_y]) rotate([90,0,0])
        intersection() {
            jlink_plate(part="body");
            translate([-36,default_strap_y-6,jlink_deck_z()-base_plate_roof_thickness()])
                cube([72,12,base_plate_roof_thickness()]);
        }
