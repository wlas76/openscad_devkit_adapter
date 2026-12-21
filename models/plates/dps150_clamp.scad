// Removable side clamp for the scan-derived FNIRSI DPS-150.
// Coordinates: housing centered in X/Y; deck surface at Z=0.
use <base_plate.scad>
use <../dps150_reference.scad>

export_mode = "print"; // [print,right,left,pair,assembly,section_coupon]
side_clearance = 0.35;
vertical_clearance = 0.35;

function dps150_clamp_mount_x() = base_plate_wall_center_x();
function dps150_clamp_mount_y() = 42;
function dps150_clamp_insert_d() = 4.0; // ruthex RX-M3x5.7
function dps150_clamp_insert_depth() = 7.0;
function dps150_clamp_insert_length() = 5.7;
function dps150_clamp_screw_d() = 3.4;
// Keep the screw-bearing floor at its original 4 mm; raise the surrounding pad.
function dps150_clamp_foot_h() = 4;
function dps150_clamp_screw_head_h() = 3;
function dps150_clamp_head_recess() = 0.5;
function dps150_clamp_foot_top() = dps150_clamp_foot_h()+dps150_clamp_screw_head_h()+dps150_clamp_head_recess();
function dps150_clamp_outer_x() = base_plate_wall_center_x()+base_plate_wall_thickness()/2;
function dps150_clamp_lip_x() = 45;
function dps150_clamp_top() = dps150_body_height()+3.8;
function dps150_clamp_outer_radius() = base_plate_inner_transition_radius();
function dps150_clamp_length() = upper_profile_length();
function dps150_clamp_screw_access_d() = 6.5;
function dps150_clamp_power_slot_length() = 38;
function dps150_clamp_power_slot_height() = 18;
function dps150_clamp_power_slot_y() = dps150_power_button_y()-dps150_depth()/2;
function dps150_clamp_power_slot_z() = 12;

// Horizontal capsule through the right side only. Leave a 3 mm lower web
// and the complete upper retaining shoulder.
module dps150_clamp_power_slot() {
    l=dps150_clamp_power_slot_length();
    h=dps150_clamp_power_slot_height();
    y=dps150_clamp_power_slot_y();
    z=dps150_clamp_power_slot_z();
    assert(z-h/2>=3 && z+h/2<=21);
    assert(abs(y)+l/2<dps150_clamp_mount_y()-dps150_clamp_screw_access_d()/2);
    translate([dps150_clamp_lip_x()-1,y,z]) rotate([90,0,90])
        linear_extrude(height=dps150_clamp_outer_x()-dps150_clamp_lip_x()+2)
            hull() for(u=[-(l-h)/2,(l-h)/2])
                translate([u,0]) circle(d=h,$fn=96);
}

function dps150_clamp_foot_inner_x() = dps150_clamp_mount_x()-base_plate_wall_thickness()/2;
// The foot follows an offset of the same rounded-rectangle case footprint.
function dps150_clamp_corner_start_y() = dps150_depth()/2-dps150_corner_radius();

// The curved upper contact follows the measured case sections; a small fit
// allowance is intentional, so tightening the screw cannot crush the case.
module dps150_clamp_section(gap_x=side_clearance,gap_z=vertical_clearance) {
    inner = dps150_width()/2+gap_x;
    outer = dps150_clamp_outer_x();
    contour = dps150_upper_sections();
    r = dps150_clamp_outer_radius();
    top = dps150_clamp_top();
    assert(r>0 && r<top && r<outer-dps150_clamp_lip_x());
    assert(gap_x>=0 && gap_z>=0 && outer-inner >= 4);
    assert(dps150_clamp_lip_x() > dps150_display_width()/2+1,
           "Lip must stay outside the display sweep");
    polygon(concat(
        [[outer,0],[inner,0]],
        [for (p=contour) [inner-p[1],p[0]+gap_z]],
        [[dps150_clamp_lip_x(),dps150_body_height()+gap_z],
         [dps150_clamp_lip_x(),top]],
        // R5 tangent arc on the marked outer upper shoulder.
        [for (a=[90:-3:0]) [outer-r+r*cos(a),top-r+r*sin(a)]]
    ));
}

// Continuous right-hand clamp, matching the complete U-bracket length and
// shared front-square / rear-R2 outer envelope. The head pockets offer
// top access to recessed M3 x 10 screw heads on the original 4 mm bearing floors.
module dps150_clamp(gap_x=side_clearance,gap_z=vertical_clearance,power_access=true) {
    inner = dps150_width()/2+gap_x;
    outer = dps150_clamp_outer_x();
    foot_inner = dps150_clamp_foot_inner_x();
    corner_start_y = dps150_clamp_corner_start_y();
    half_length = dps150_clamp_length()/2;
    foot_h = dps150_clamp_foot_h();
    foot_top = dps150_clamp_foot_top();
    assert(dps150_clamp_mount_y()-dps150_depth()/2-gap_x >= 5,
           "Mounting screws must remain clear of the end stops");
    assert(half_length-dps150_clamp_mount_y() > dps150_clamp_screw_access_d()/2,
           "Screw access must remain within the full-length clamp");
    difference() {
        intersection() {
            union() {
                translate([0,half_length,0])
                    rotate([90,0,0]) linear_extrude(height=2*half_length)
                        dps150_clamp_section(gap_x,gap_z);
                for(side=[-1,1]) scale([1,side,1])
                    translate([foot_inner,corner_start_y,0])
                        cube([outer-foot_inner,half_length-corner_start_y,foot_top]);
            }
            // Use the very same plan contour as the U-bracket deck.
            translate([0,0,-0.01]) linear_extrude(height=dps150_clamp_top()+0.02)
                base_profile_outline(-half_length,half_length,2*outer);
        }
        // Concave R8.35 relief at all four lower corner stops, tangent to the side rail.
        translate([0,0,-0.02]) linear_extrude(height=foot_top+0.04)
            dps150_rounded_rect(dps150_width()+2*gap_x,
                dps150_depth()+2*gap_x,dps150_corner_radius()+gap_x);
        if(power_access) dps150_clamp_power_slot();
        for(y=[-dps150_clamp_mount_y(),dps150_clamp_mount_y()]) {
            translate([dps150_clamp_mount_x(),y,-0.01])
                cylinder(d=dps150_clamp_screw_d(),h=foot_h+0.02,$fn=64);
            // Counterbore from above, leaving the original foot thickness.
            translate([dps150_clamp_mount_x(),y,foot_h])
                cylinder(d=dps150_clamp_screw_access_d(),h=dps150_clamp_top()-foot_h+0.02,$fn=64);
        }
    }
}

module dps150_clamps(gap_x=side_clearance,gap_z=vertical_clearance) {
    for(side=[-1,1]) scale([side,1,1])
        color("#69747c") dps150_clamp(gap_x,gap_z,power_access=side==1);
}

// Hardware is schematic, for assembly preview only. M3 x 10 socket screws.
module dps150_clamp_hardware() {
    for(side=[-1,1],y=[-dps150_clamp_mount_y(),dps150_clamp_mount_y()]) {
        x = side*dps150_clamp_mount_x();
        color("#b69351") translate([x,y,-dps150_clamp_insert_length()])
            difference() {
                cylinder(d=dps150_clamp_insert_d(),h=dps150_clamp_insert_length(),$fn=48);
                translate([0,0,-0.01]) cylinder(d=2.5,h=dps150_clamp_insert_length()+0.02,$fn=32);
            }
        color("#878b90") translate([x,y,dps150_clamp_foot_h()-10])
            cylinder(d=3,h=10,$fn=48);
        color("#878b90") translate([x,y,dps150_clamp_foot_h()])
            difference() {
                cylinder(d=5.5,h=dps150_clamp_screw_head_h(),$fn=48);
                translate([0,0,1.4]) cylinder(d=2.9,h=1.7,$fn=6);
            }
    }
}

// Print on the flat OUTER side, with the hooked side pointing up.
// The left part is the true mirrored geometry without the power opening.
module dps150_clamp_print(right=true) {
    if(right)
        translate([0,0,dps150_clamp_outer_x()]) rotate([0,90,0])
            dps150_clamp(power_access=true);
    else
        translate([dps150_clamp_top(),0,dps150_clamp_outer_x()]) rotate([0,-90,0])
            mirror([1,0,0]) dps150_clamp(power_access=false);
}
assert(export_mode=="print" || export_mode=="right" || export_mode=="left" ||
       export_mode=="pair" || export_mode=="assembly" ||
       export_mode=="section_coupon","Unsupported clamp export mode");
if(export_mode=="print" || export_mode=="right") dps150_clamp_print(true);
if(export_mode=="left") dps150_clamp_print(false);
if(export_mode=="pair") for(i=[0,1])
    translate([i*(dps150_clamp_top()+5),0,0]) dps150_clamp_print(i==0);
if(export_mode=="assembly") dps150_clamps();
if(export_mode=="section_coupon")
    translate([0,0,dps150_clamp_outer_x()]) rotate([0,90,0])
        rotate([90,0,0]) linear_extrude(height=10,center=true) dps150_clamp_section();
