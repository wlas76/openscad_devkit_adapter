// Preliminary one-piece U-shaped base, dimensions in millimeters.
// Assembly coordinates match vise_reference.scad. This is a fit prototype.
// Override export_mode with OpenSCAD -D: "print", "print_top", "assembly", "coupon", "insert_coupon", or "tie_coupon".
use <stack_dovetail.scad>

export_mode = "print";
default_glue_clearance = vise_foot_glue_clearance();
default_profile_slot_inset = 0.6; // Keeps the front edge at the original Y position.
default_reference_highest_z = 48;
default_top_clearance = 2;
default_top_thickness = base_plate_roof_thickness();
default_outer_corner_radius = base_plate_outer_corner_radius();
default_inner_transition_radius = base_plate_inner_transition_radius();
default_rail_hole_y = 38.4; // Assembly Y of rail center, for the current layout.
default_rail_hole_spacing = 25;
default_rail_insert_bore = 5.6; // Ruthex RX-M4x8.1 starting dimension.
default_tie_slot_width = 7; // Width of the full oval before taking its outer half.

function vise_foot_glue_clearance() = 0.2; // Nominal clearance per side and end.

function base_plate_wall_center_x(vise_width=136.7, slot_side_margin=8, slot_width=12) =
    vise_width/2-slot_side_margin-slot_width/2;

function base_plate_wall_thickness(slot_width=12, glue_clearance=default_glue_clearance) =
    slot_width-2*glue_clearance;

function base_plate_roof_thickness() = 8;
function base_plate_outer_corner_radius() = 2;
function base_plate_inner_transition_radius() = 5;

function base_plate_front_y(vise_length=152.4, slot_end_margin=10,
                            profile_slot_inset=default_profile_slot_inset, cutout_depth=45) =
    -(vise_length/2-slot_end_margin-profile_slot_inset)+cutout_depth;

function base_plate_rear_y(vise_length=152.4) = vise_length/2;

module vise_slot_foot(width, length, height) {
    hull() for (y = [-(length-width)/2, (length-width)/2])
        translate([0,y,0]) cylinder(d=width, h=height, $fn=64);
}

function base_plate_stack_position(front_y=base_plate_front_y(), rear_y=base_plate_rear_y(),
                                   roof_z=default_reference_highest_z+default_top_clearance+default_top_thickness) =
    [0,(front_y+rear_y)/2,roof_z];

// Shared footprint keeps the rear corner radii aligned at the bracket joint.
module base_profile_outline(front_y,rear_y,width,radius=base_plate_outer_corner_radius()) {
    length = rear_y-front_y;
    assert(radius > 0 && 2*radius < min(width,length));
    translate([0,(front_y+rear_y)/2])
        union() {
            offset(r=radius,$fn=48)
                square([width-2*radius,length-2*radius],center=true);
            translate([-width/2,-length/2])
                square([width,radius]);
        }
}

// Shared shell for all brackets. Negative Y faces the fixed jaw.
module base_u_profile(
    front_y, rear_y, bottom_z, side_height,
    wall_center_x=base_plate_wall_center_x(), side_width=base_plate_wall_thickness(),
    top_thickness=default_top_thickness, outer_corner_radius=default_outer_corner_radius,
    inner_transition_radius=default_inner_transition_radius
) {
    overlap = 0.02;
    profile_length = rear_y-front_y;
    overall_width = 2*wall_center_x+side_width;
    roof_bottom = bottom_z+side_height;
    assert(top_thickness > 0 && side_width > 0 && wall_center_x > side_width/2);
    assert(outer_corner_radius > 0 && 2*outer_corner_radius < min(side_width,profile_length),
           "Rear corner rounding must fit within the walls and the profile length");
    assert(inner_transition_radius > 0 && inner_transition_radius < side_height &&
           inner_transition_radius < wall_center_x-side_width/2,
           "The inner rounds must fit beneath the roof");

    union() {
        // Round the rear plan corners and keep the front corners square.
        intersection() {
            union() {
                translate([-overall_width/2,front_y,roof_bottom])
                    cube([overall_width,profile_length,top_thickness]);
                for (x = [-wall_center_x,wall_center_x])
                    translate([x-side_width/2,front_y,bottom_z])
                        cube([side_width,profile_length,side_height+overlap]);
            }
            translate([0,0,bottom_z-overlap])
                linear_extrude(height=side_height+top_thickness+2*overlap)
                    base_profile_outline(front_y,rear_y,overall_width,outer_corner_radius);
        }
        // Concave transitions beneath the roof.
        for (s = [-1,1])
            translate([s*(wall_center_x-side_width/2-inner_transition_radius),
                       rear_y,roof_bottom-inner_transition_radius])
                rotate([90,0,0]) linear_extrude(height=profile_length)
                    scale([s,1]) difference() {
                        square([inner_transition_radius,inner_transition_radius]);
                        circle(r=inner_transition_radius,$fn=64);
                    }
    }
}

// Local X is strip width. Print along -Y on the base and +Y on the upper bracket.
module cable_tie_strip(length, thickness=8, slot_width=default_tie_slot_width,
                       slot_length=12, slot_count=6, end_margin=4, wall=2,
                       attachment_width=5, inner_margin=0, end_radius=2) {
    strip_width = inner_margin + slot_width/2 + wall;
    assert(length > 0 && thickness > 0 && slot_width > 0 && wall > 0 && attachment_width > 0 && inner_margin >= 0);
    assert(slot_length >= slot_width, "Slot length must be at least its width");
    assert(slot_count >= 1 && slot_count == floor(slot_count));
    assert(end_margin >= 0 && length >= 2*end_margin + slot_length);
    assert(end_radius > 0 && end_radius <= strip_width && 2*end_radius < length && end_margin >= end_radius,
        "Strip end rounding must fit outside the openings");
    slot_pitch = slot_count == 1 ? 0 : (length-2*end_margin-slot_length)/(slot_count-1);
    assert(slot_count == 1 || slot_pitch >= slot_length + wall,
        "Cable-tie slots need material between them");
    difference() {
        linear_extrude(height=thickness)
            difference() {
                square([attachment_width+strip_width,length]);
                // Round only the two corners at the free outside edge.
                for (s = [-1,1])
                    translate([attachment_width+strip_width-end_radius,
                               s < 0 ? end_radius : length-end_radius])
                        scale([1,s]) difference() {
                            square([end_radius,end_radius]);
                            circle(r=end_radius, $fn=48);
                        }
            }
        for (i = [0:slot_count-1])
            translate([attachment_width+inner_margin,
                       slot_count == 1 ? length/2 : end_margin+slot_length/2+i*slot_pitch, -0.02])
                linear_extrude(height=thickness+0.04)
                    intersection() {
                        // Keep the outside half of the 7 x 12 mm oval.
                        hull() for (y = [-(slot_length-slot_width)/2, (slot_length-slot_width)/2])
                            translate([0,y]) circle(d=slot_width, $fn=48);
                        translate([0,-slot_length/2]) square([slot_width/2,slot_length]);
                    }
    }
}

// Upper brackets share the same blank before device-specific openings are cut.
function upper_profile_height() = 60;
function upper_profile_length() = base_plate_rear_y()-base_plate_front_y();
function upper_strip_bottom_z() = 4.6;
function upper_strip_thickness() = 8;
function upper_strip_attachment_width() = 5;

module upper_profile_tie_pair(profile_length, bottom_z, thickness=upper_strip_thickness(),
                              attachment_width=upper_strip_attachment_width()) {
    wall_width = base_plate_wall_thickness();
    assert(attachment_width > base_plate_outer_corner_radius() && attachment_width <= wall_width,
           "Strip roots must overlap the rounded rear wall without entering the housing");
    for (s = [-1,1])
        scale([s,1,1])
            translate([base_plate_wall_center_x()+wall_width/2-attachment_width,-profile_length/2,bottom_z])
                cable_tie_strip(profile_length,thickness=thickness,attachment_width=attachment_width);
}

module upper_u_profile(height=upper_profile_height(), profile_length=upper_profile_length(),
                       strip_bottom_z=upper_strip_bottom_z(), strip_thickness=upper_strip_thickness(),
                       attachment_width=upper_strip_attachment_width(), include_tie_strips=true,
                       slide_clearance_x=dovetail_clearance_x(), slide_clearance_z=dovetail_clearance_z(),
                       minimum_wall=1.2) {
    wall_x = base_plate_wall_center_x();
    wall_width = base_plate_wall_thickness();
    rear_radius = base_plate_outer_corner_radius();
    side_height = height-base_plate_roof_thickness();
    front = -profile_length/2;
    rear = profile_length/2;
    groove_top = dovetail_height()+slide_clearance_z;
    assert(minimum_wall > 0 && side_height >= groove_top+minimum_wall,
           "Upper walls must extend above the dovetail grooves");
    if (include_tie_strips) {
        assert(strip_thickness > 0 && strip_bottom_z >= groove_top+minimum_wall &&
               strip_bottom_z+strip_thickness <= side_height,
               "Cable-tie strips must fit between the groove caps and deck");
    }
    difference() {
        union() {
            base_u_profile(front,rear,0,side_height);
            if (include_tie_strips)
                upper_profile_tie_pair(profile_length,strip_bottom_z,strip_thickness,attachment_width);
        }
        stack_dovetail_grooves(front,rear,wall_x,wall_width,rear_radius,
                               slide_clearance_x,slide_clearance_z);
    }
}

module base_plate(
    vise_width = 136.7, vise_length = 152.4, vise_base_thickness = 10,
    slot_width = 12, slot_length = 59.5, slot_side_margin = 8,
    slot_end_margin = 10, glue_clearance = default_glue_clearance, insertion_depth = 8,
    guide_width = 81.2, guide_height = 13, jaw_height = 18.6, front_insert_top_clearance = 3,
    reference_highest_z = default_reference_highest_z,
    top_clearance = default_top_clearance, top_thickness = default_top_thickness,
    cutout_depth = 45, outer_corner_radius = default_outer_corner_radius,
    inner_transition_radius = default_inner_transition_radius, front_transition_radius = 10,
    rail_hole_y = default_rail_hole_y,
    rail_hole_spacing = default_rail_hole_spacing, rail_insert_bore = default_rail_insert_bore,
    tie_strip_thickness = 8, tie_slot_width = default_tie_slot_width, tie_slot_length = 12,
    tie_slot_count = 6, tie_end_margin = 4, tie_wall = 2
) {
    // Slot locations and reference heights must be verified on the real vise.
    slot_x = base_plate_wall_center_x(vise_width, slot_side_margin, slot_width);
    slot_y = vise_length/2 - slot_end_margin - slot_length/2;
    insert_width = base_plate_wall_thickness(slot_width, glue_clearance);
    insert_length = slot_length - 2*glue_clearance;
    side_width = insert_width; // Align the walls and front transitions with the feet.
    side_length = vise_length - 2*(slot_end_margin + default_profile_slot_inset);
    profile_start_y = base_plate_front_y(vise_length, slot_end_margin, cutout_depth=cutout_depth);
    profile_end_y = base_plate_rear_y(vise_length);
    profile_length = profile_end_y - profile_start_y;
    overall_width = 2*slot_x + side_width;
    top_bottom_z = reference_highest_z + top_clearance;
    side_height = top_bottom_z - vise_base_thickness;
    front_insert_top_z = vise_base_thickness + guide_height - front_insert_top_clearance;
    tie_strip_top_z = vise_base_thickness + guide_height + jaw_height;
    tie_strip_attachment_width = 5;
    rail_hole_edge_margin = 5;
    front_insert_straight_start_y = -slot_y - (insert_length-insert_width)/2;
    front_insert_straight_end_y = -slot_y + (insert_length-insert_width)/2;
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
    assert(front_transition_radius > 0 && front_insert_top_z + front_transition_radius < top_bottom_z,
        "Front transition must remain below the roof");
    assert(profile_start_y-front_transition_radius >= front_insert_straight_start_y &&
           profile_start_y <= front_insert_straight_end_y,
        "Front transition must connect to the straight part of the slot insert");
    assert(slot_x - side_width/2 - inner_transition_radius > guide_width/2,
        "Inner transition would intersect the schematic vise guide");
    assert(rail_insert_bore > 0 && rail_hole_spacing > rail_insert_bore);
    assert(rail_hole_spacing/2 + rail_insert_bore/2 < overall_width/2 - rail_hole_edge_margin,
        "Rail holes must retain their margin to the roof edge");
    assert(rail_hole_y - rail_insert_bore/2 > profile_start_y + outer_corner_radius &&
           rail_hole_y + rail_insert_bore/2 < profile_end_y - outer_corner_radius,
        "Rail holes must remain inside the roof");
    assert(tie_strip_thickness > 0 && tie_strip_thickness < side_width && tie_wall > 0);
    assert(jaw_height > 0 && tie_strip_top_z <= top_bottom_z &&
           tie_strip_top_z-tie_strip_thickness > vise_base_thickness,
        "Cable-tie strips must attach to the side walls");

    difference() {
        union() {
            base_u_profile(profile_start_y, profile_end_y, vise_base_thickness, side_height,
                           slot_x, side_width, top_thickness, outer_corner_radius,
                           inner_transition_radius);
            translate([0,0,top_bottom_z+top_thickness])
                stack_dovetail_rails(profile_start_y,profile_end_y,slot_x,side_width,outer_corner_radius);
            // Side strips overlap the walls and project outward near the jaw tops.
            for (s = [-1,1])
                scale([s,1,1])
                    translate([overall_width/2-tie_strip_attachment_width, profile_start_y,
                               tie_strip_top_z-tie_strip_thickness])
                        cable_tie_strip(profile_length, tie_strip_thickness, tie_slot_width,
                                        tie_slot_length, tie_slot_count, tie_end_margin, tie_wall,
                                        attachment_width=tie_strip_attachment_width);
            // Keep the measured slot inserts separate from the edge-rounding operation.
            for (x = [-slot_x, slot_x], y = [-slot_y, slot_y])
                translate([x, y, vise_base_thickness-insertion_depth])
                    vise_slot_foot(insert_width, insert_length,
                        y < 0 ? front_insert_top_z-vise_base_thickness+insertion_depth : insertion_depth+overlap);
            // Concave transition from the exposed front insert top to the wall.
            // This starts at the base surface or above; slot mating geometry is unchanged.
            for (x = [-slot_x, slot_x])
                translate([x-side_width/2, profile_start_y-front_transition_radius, front_insert_top_z])
                    rotate([90,0,90]) linear_extrude(height=side_width)
                        difference() {
                            square([front_transition_radius, front_transition_radius]);
                            translate([0,front_transition_radius]) circle(r=front_transition_radius, $fn=64);
                        }
        }
        for (x = [-rail_hole_spacing/2, rail_hole_spacing/2])
            translate([x, rail_hole_y, top_bottom_z-overlap])
                cylinder(d=rail_insert_bore, h=top_thickness+2*overlap, $fn=64);
    }
}

// One insert and a small support pad; the export below matches the full print orientation.
module slot_coupon(slot_width=12, slot_length=59.5, glue_clearance=default_glue_clearance,
                   insertion_depth=8, pad_thickness=3) {
    w = slot_width - 2*glue_clearance;
    l = slot_length - 2*glue_clearance;
    assert(glue_clearance > 0 && w > 0 && l >= w && insertion_depth > 0 && pad_thickness > 0);
    union() {
        translate([-w/2, -l/2, 0]) cube([w, l, pad_thickness]);
        translate([0, 0, pad_thickness-0.02])
            vise_slot_foot(w, l, insertion_depth+0.02);
    }
}

// Coupon for two through bores; the export below matches the full print orientation.
module rail_insert_coupon(spacing=default_rail_hole_spacing, bore=default_rail_insert_bore,
                          thickness=default_top_thickness, margin=8) {
    assert(bore > 0 && spacing > bore && thickness > 0 && margin > bore/2);
    difference() {
        translate([-spacing/2-margin, -margin, 0]) cube([spacing+2*margin, 2*margin, thickness]);
        for (x = [-spacing/2, spacing/2])
            translate([x,0,-0.02]) cylinder(d=bore, h=thickness+0.04, $fn=64);
    }
}

assert(export_mode == "print" || export_mode == "print_top" || export_mode == "assembly" ||
       export_mode == "coupon" || export_mode == "insert_coupon" || export_mode == "tie_coupon",
       "Unsupported export_mode");
if (export_mode == "assembly") base_plate();
// Negative assembly Y becomes positive print Z, as in the marked print direction.
if (export_mode == "print")
    translate([0,0,base_plate_rear_y()]) rotate([-90,0,0]) base_plate();
if (export_mode == "print_top")
    translate([0, 0, default_reference_highest_z + default_top_clearance +
               default_top_thickness + dovetail_height()])
        rotate([180, 0, 0]) base_plate();
if (export_mode == "coupon")
    translate([0,0,(59.5-2*default_glue_clearance)/2]) rotate([-90,0,0]) slot_coupon();
if (export_mode == "insert_coupon")
    translate([0,0,8]) rotate([-90,0,0]) rail_insert_coupon();
if (export_mode == "tie_coupon") translate([0,0,25]) rotate([-90,0,0])
    cable_tie_strip(length=25, slot_count=1);
