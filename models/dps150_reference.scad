// FNIRSI DPS-150 reference reconstructed from the user's open and closed STL scans.
// Dimensions in mm; X = width, Y = rearwards, Z = up.
// Origin: midpoint of the FRONT housing edge (excluding banana terminals), on the deck.
// Scan-derived envelope, not a manufacturer's tolerance drawing. See README.
display_angle = 63.4; // [0:0.1:90]
show_display_sweep = false;

function dps150_width() = 107.0;
function dps150_depth() = 71.0;
function dps150_body_height() = 25.0;
function dps150_corner_radius() = 8.0;
function dps150_display_width() = 83.5;
function dps150_display_length() = 50.5;
function dps150_display_thickness() = 5.0;
function dps150_hinge_y() = 17.0;
function dps150_hinge_z() = 23.5;
function dps150_max_angle() = 90;
// Approximate power button position from the supplied right-side photograph.
function dps150_power_button_y() = 40;
function dps150_power_button_z() = 11.5;


// Measured section trend: [height, lateral setback] relative to the straight wall.
// Lower bevel intentionally omitted, as requested. Rounded upper bevel is piecewise fit.
function dps150_upper_sections() =
    [[20.5,0], [21.0,0.15], [21.5,0.35], [22.0,0.85],
     [22.5,1.4], [23.0,2.1], [23.5,3.0], [24.0,4.2],
     [24.5,5.6], [25.0,6.6]];

module dps150_rounded_rect(w,d,r) {
    assert(w>2*r && d>2*r && r>0);
    hull() for(x=[-1,1],y=[-1,1])
        translate([x*(w/2-r),y*(d/2-r)]) circle(r=r,$fn=64);
}

module dps150_section(z,inset) {
    translate([0,dps150_depth()/2,z])
        linear_extrude(height=0.01)
            dps150_rounded_rect(dps150_width()-2*inset,
                dps150_depth()-2*inset,max(1.0,dps150_corner_radius()-inset));
}

module dps150_case_envelope() {
    sections = concat([[0,0]],dps150_upper_sections());
    for(i=[0:len(sections)-2]) hull() {
        dps150_section(sections[i][0],sections[i][1]);
        dps150_section(sections[i+1][0]-(i==len(sections)-2?0.01:0),sections[i+1][1]);
    }
}

// Approximate folded-display recess; scanned screen and pivot fitted independently.
// Rear cutoff opens at the top, like the original housing.
module dps150_display_recess() {
    translate([0,dps150_hinge_y()+(dps150_display_length()-2.5)/2,
               dps150_hinge_z()-dps150_display_thickness()/2-0.8])
        linear_extrude(height=10)
            dps150_rounded_rect(dps150_display_width()+2,
                dps150_display_length()+4.5,2);
}

module dps150_body() {
    // Separate the gray body from the dark upper trim for the layout preview.
    color("#85898b") intersection() {
        dps150_case_envelope();
        translate([-60,-1,0]) cube([120,80,20.5]);
    }
    color("#25282b") difference() {
        intersection() {
            dps150_case_envelope();
            translate([-60,-1,20.5]) cube([120,80,10]);
        }
        dps150_display_recess();
    }
}

module dps150_display_shape(clearance=0) {
    // Local pivot at Y=0, Z=0; panel extends towards +Y when closed.
    translate([0,dps150_display_length()/2,-dps150_display_thickness()/2-clearance])
        linear_extrude(height=dps150_display_thickness()+2*clearance)
            dps150_rounded_rect(dps150_display_width()+2*clearance,
                dps150_display_length()+2*clearance,2.0+clearance);
}

module dps150_display_at(angle,clearance=0) {
    translate([0,dps150_hinge_y(),dps150_hinge_z()])
        rotate([angle,0,0]) dps150_display_shape(clearance);
}

module dps150_display(angle) {
    color("#181a1d") dps150_display_at(angle);
    // LCD active area is a visual approximation from the user's photos.
    translate([0,dps150_hinge_y(),dps150_hinge_z()])
        rotate([angle,0,0])
            color("#343c45") translate([0,dps150_display_length()/2,
                dps150_display_thickness()/2])
                linear_extrude(height=0.05)
                    dps150_rounded_rect(72,40,1.0);
}

// Conservative movement volume using adjacent poses; available for future clamp design.
module dps150_display_sweep(clearance=0.5,step=5) {
    assert(clearance>=0 && step>0 && step<=90);
    // Compensate for the maximum chord sagitta between the sampled angles.
    padded = clearance+(dps150_display_length()+dps150_display_thickness())*(1-cos(step/2));
    for(a=[0:step:dps150_max_angle()-0.001])
        hull() {
            dps150_display_at(a,padded);
            dps150_display_at(min(a+step,dps150_max_angle()),padded);
        }
}

// Connector protrusion and small visual details are schematic: the scans have holes
// around reflective metal terminals. Do not use them to size mating connectors.
module dps150_front_details() {
    for(i=[0:1]) {
        x = [-31,-7][i];
        color(i==0?"#a83130":"#285486")
            translate([x,0.05,10.5]) rotate([90,0,0])
                cylinder(d=13,h=0.9,$fn=64);
        color("#bb915a") translate([x,-0.65,10.5]) rotate([90,0,0])
            difference() {
                cylinder(d=10,h=7,$fn=64);
                translate([0,0,-0.1]) cylinder(d=4,h=7.2,$fn=48);
            }
    }
    color("#202124") translate([32,-0.15,10.5]) rotate([90,0,0])
        linear_extrude(height=0.5) dps150_rounded_rect(26,12,2);
    color("#3c3d40") translate([32,-0.75,10.5]) rotate([90,0,0])
        linear_extrude(height=0.5) dps150_rounded_rect(17,9,1.8);
    for(x=[-29,-14,0,14,29])
        color("#505254") translate([x,7,24.95])
            linear_extrude(height=0.5) dps150_rounded_rect(7,4,0.8);
}

// Visual marker only; the precise switch position was not resolved in the scan.
module dps150_power_button() {
    translate([dps150_width()/2-0.02,dps150_power_button_y(),dps150_power_button_z()])
        rotate([90,0,90]) {
            color("#777b7e") linear_extrude(height=0.15)
                dps150_rounded_rect(15,10.5,2.4);
            color("#202124") translate([0,0,0.15]) linear_extrude(height=0.18)
                dps150_rounded_rect(12.5,8,2);
        }
}

module dps150_reference(angle=display_angle,show_sweep=show_display_sweep) {
    assert(angle>=0 && angle<=dps150_max_angle(),"Display angle outside 0-90 degrees");
    dps150_body();
    dps150_display(angle);
    dps150_front_details();
    dps150_power_button();
    if(show_sweep) %color([0.1,0.6,1,0.25]) dps150_display_sweep();
}

dps150_reference();
