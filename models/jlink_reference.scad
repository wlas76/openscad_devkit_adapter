// J-Link PLUS Classic layout reference dimensioned from the supplied STEP.
// Origin: center of underside; length along Y; USB-B at the negative Y end.
function jlink_classic_size() = [102.5,53,27.5];
function jlink_crown_radius() = 102.071428571432;
function jlink_shoulder_radius() = 2;

// Maximum sliding envelope in X/Z, shared by the case and its sleeve.
// The recessed seam and the rounded ends are inside this section.
module jlink_case_section(width=jlink_classic_size()[1], height=jlink_classic_size()[2],
                          roof_radius=jlink_crown_radius(), edge=jlink_shoulder_radius()) {
    half_span = width/2-edge;
    radius = roof_radius-edge;
    axis_z = height-roof_radius;
    segments = 64;
    assert(edge > 0 && half_span > 0 && radius > half_span);
    assert(axis_z+sqrt(radius*radius-half_span*half_span) > edge);
    intersection() {
        translate([-width/2,0]) square([width,height]);
        offset(r=edge, $fn=64)
            polygon(concat(
                [[-half_span,-edge],[half_span,-edge]],
                [for (i = [0:segments])
                    let(x = half_span*(1-2*i/segments))
                    [x,axis_z+sqrt(radius*radius-x*x)]]
            ));
    }
}

module jlink_reference(length=jlink_classic_size()[0], width=jlink_classic_size()[1],
                       height=jlink_classic_size()[2], corner_radius=1,
                       show_cable_clearance=false, cable_reach=[35,45],
                       crown_sample_x=undef, crown_drop=undef, profile_edge_radius=jlink_shoulder_radius(),
                       crown_radius=jlink_crown_radius(), crown_end_radius=1,
                       seam_base=9.5, seam_height=1, seam_inset=0.5) {
    // The STEP connector mouths share the top of the case seam.
    usb_port = [12.2,12.2];
    usb_depth = 10;
    usb_rim = 11.8;
    usb_opening = 9.6;
    usb_key_chamfer = 1.3;
    target_port = [30.5,7];
    target_depth = 7;
    target_pin_width = 0.75;
    target_pin_pitch = 2.5;
    target_pin_setback = 1;
    port_base = seam_base+seam_height;
    eps = 0.02;
    sample_x = is_undef(crown_sample_x) ? 20*width/53 : crown_sample_x;
    assert(is_undef(crown_drop) ||
           (sample_x > 0 && sample_x < width/2 && crown_drop > 0 && crown_drop < sample_x),
           "Use a positive crown drop at an inboard sample point");
    // Retain a measured-drop override for calibration against the physical unit.
    roof_radius = is_undef(crown_drop) ? crown_radius :
        (sample_x*sample_x+crown_drop*crown_drop)/(2*crown_drop);
    roof_axis_z = height-roof_radius;
    core_half_width = width/2-profile_edge_radius;
    core_radius = roof_radius-profile_edge_radius;
    port_half_width = max(usb_port[0],target_port[0])/2;
    usb_rim_base = port_base+(usb_port[1]-usb_rim)/2;
    usb_opening_base = (usb_rim-usb_opening)/2;

    assert(corner_radius > seam_inset && seam_inset > 0 && seam_base > 0 && seam_height > 0,
           "The seam must fit within the case corners");
    assert(width > 2*(corner_radius+port_half_width) &&
           length > usb_depth+target_depth+2*corner_radius,
           "Housing dimensions must accommodate the connector recesses");
    assert(profile_edge_radius > 0 && core_half_width > port_half_width &&
           core_radius > core_half_width,
           "The shoulder and crown must span the housing width");
    assert(crown_end_radius > 0 && crown_end_radius < min(roof_radius,length/2) &&
           roof_axis_z+sqrt(core_radius*core_radius-port_half_width*port_half_width)-crown_end_radius
               > port_base+max(usb_port[1],target_port[1]),
           "The crown and end rounding must clear the connector openings");
    assert(len(cable_reach) == 2 && min(cable_reach) > 0,
           "Both cable clearance lengths must be positive");

    module footprint(inset=0) {
        offset(r=corner_radius-inset, $fn=64)
            square([width-2*corner_radius,length-2*corner_radius], center=true);
    }

    // Round the crown at each end with a toroidal transition about the crown axis.
    module crown_end_limit() {
        translate([0,0,roof_axis_z]) rotate([90,0,0])
            rotate_extrude($fn=360)
                polygon(concat(
                    [[0,-length/2]],
                    [for (a = [0:7.5:90])
                        [roof_radius-crown_end_radius*(1-sin(a)),
                         -length/2+crown_end_radius*(1-cos(a))]],
                    [for (a = [90:-7.5:0])
                        [roof_radius-crown_end_radius*(1-sin(a)),
                         length/2-crown_end_radius*(1-cos(a))]],
                    [[0,length/2]]
                ));
    }

    color("#363b40") difference() {
        intersection() {
            linear_extrude(height=height) footprint();
            rotate([90,0,0]) linear_extrude(height=length, center=true)
                jlink_case_section(width,height,roof_radius,profile_edge_radius);
            crown_end_limit();
        }
        translate([0,0,seam_base]) linear_extrude(height=seam_height)
            difference() {
                square([width+2*eps,length+2*eps], center=true);
                footprint(seam_inset);
            }
        translate([-usb_port[0]/2,-length/2-eps,port_base])
            cube([usb_port[0],usb_depth+eps,usb_port[1]]);
        translate([-target_port[0]/2,length/2-target_depth,port_base])
            cube([target_port[0],target_depth+eps,target_port[1]]);
    }
    color("#a4a9ae")
        translate([0,-length/2,usb_rim_base])
            difference() {
                translate([-usb_rim/2,0,0]) cube([usb_rim,usb_depth+eps,usb_rim]);
                translate([0,usb_depth+2*eps,usb_opening_base]) rotate([90,0,0])
                    linear_extrude(height=usb_depth+3*eps)
                        polygon([
                            [-usb_opening/2,0], [usb_opening/2,0],
                            [usb_opening/2,usb_opening-usb_key_chamfer],
                            [usb_opening/2-usb_key_chamfer,usb_opening],
                            [-usb_opening/2+usb_key_chamfer,usb_opening],
                            [-usb_opening/2,usb_opening-usb_key_chamfer]
                        ]);
            }
    color("#dedbd2")
        translate([-2.5,-length/2,port_base+5.3]) cube([5,usb_depth+eps,2]);
    color("#bd994c")
        for (column = [0:9], z = [1.7,4.55])
            translate([-11.5+column*target_pin_pitch,length/2-target_depth-eps,port_base+z])
                cube([target_pin_width,target_depth-target_pin_setback+eps,target_pin_width]);
    // Cable envelopes are estimates for planning plug and bend clearance.
    if (show_cable_clearance) {
        color("#7ec8f4",0.30)
            translate([-9,-length/2-cable_reach[0],port_base+usb_port[1]/2-8])
                cube([18,cable_reach[0],16]);
        color("#f1c979",0.30)
            translate([-18,length/2,port_base+target_port[1]/2-7])
                cube([36,cable_reach[1],14]);
    }
}

jlink_reference();
