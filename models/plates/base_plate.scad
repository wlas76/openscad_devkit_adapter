// Preliminary one-piece U-shaped base, dimensions in millimeters.
// Assembly coordinates match vise_reference.scad. This is a fit prototype.
// Override export_mode with OpenSCAD -D: "print", "print_top", "assembly", "coupon", "insert_coupon", or "tie_coupon".
export_mode = "print";
default_glue_clearance = 0.6;
default_reference_highest_z = 48;
default_top_clearance = 2;
default_top_thickness = 8;
default_rail_hole_y = 38.4; // Assembly Y of rail center, for the current layout.
default_rail_hole_spacing = 25;
default_rail_insert_bore = 5.6; // Ruthex RX-M4x8.1 starting dimension.
default_tie_slot_width = 7; // Width of the full oval before taking its outer half.

// Local X is strip width, local Y runs along the strip; -Y is the print direction.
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

module base_plate(
    vise_width = 136.7, vise_length = 152.4, vise_base_thickness = 10,
    slot_width = 12, slot_length = 59.5, slot_side_margin = 8,
    slot_end_margin = 10, glue_clearance = default_glue_clearance, insertion_depth = 8,
    guide_width = 81.2, guide_height = 13, jaw_height = 18.6, front_insert_top_clearance = 3,
    reference_highest_z = default_reference_highest_z,
    top_clearance = default_top_clearance, top_thickness = default_top_thickness,
    cutout_depth = 45, outer_corner_radius = 2, upper_edge_radius = 5,
    inner_transition_radius = 5, front_transition_radius = 10,
    rail_hole_y = default_rail_hole_y,
    rail_hole_spacing = default_rail_hole_spacing, rail_insert_bore = default_rail_insert_bore,
    tie_strip_thickness = 8, tie_slot_width = default_tie_slot_width, tie_slot_length = 12,
    tie_slot_count = 6, tie_end_margin = 4, tie_wall = 2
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
    front_insert_top_z = vise_base_thickness + guide_height - front_insert_top_clearance;
    tie_strip_top_z = vise_base_thickness + guide_height + jaw_height;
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
    assert(outer_corner_radius > 0 && 2*outer_corner_radius < min(overall_width, profile_length));
    assert(2*outer_corner_radius < insert_width, "Corner rounding is too large for the side wall");
    assert(upper_edge_radius > 0 && upper_edge_radius <= min(top_thickness, insert_width));
    assert(inner_transition_radius > 0 && inner_transition_radius < side_height);
    assert(front_transition_radius > 0 && front_insert_top_z + front_transition_radius < top_bottom_z,
        "Front transition must remain below the roof");
    assert(profile_start_y-front_transition_radius >= front_insert_straight_start_y &&
           profile_start_y <= front_insert_straight_end_y,
        "Front transition must connect to the straight part of the slot insert");
    assert(slot_x - insert_width/2 - inner_transition_radius > guide_width/2,
        "Inner transition would intersect the schematic vise guide");
    assert(rail_insert_bore > 0 && rail_hole_spacing > rail_insert_bore);
    assert(rail_hole_spacing/2 + rail_insert_bore/2 < overall_width/2 - upper_edge_radius,
        "Rail holes must remain within the flat roof");
    assert(rail_hole_y - rail_insert_bore/2 > profile_start_y + outer_corner_radius &&
           rail_hole_y + rail_insert_bore/2 < profile_end_y - outer_corner_radius,
        "Rail holes must remain inside the roof");
    assert(tie_strip_thickness > 0 && tie_strip_thickness < insert_width && tie_wall > 0);
    assert(jaw_height > 0 && tie_strip_top_z <= top_bottom_z &&
           tie_strip_top_z-tie_strip_thickness > vise_base_thickness,
        "Cable-tie strips must attach to the side walls");

    module insert(height) {
        hull() for (y = [-(insert_length-insert_width)/2, (insert_length-insert_width)/2])
            translate([0, y, 0]) cylinder(d=insert_width, h=height, $fn=64);
    }
    module rounded_profile() {
        difference() {
            union() {
                // R2 rear outer plan corners; front vertical corners stay square.
                intersection() {
                    union() {
                        translate([-overall_width/2, profile_start_y, top_bottom_z])
                            cube([overall_width, profile_length, top_thickness]);
                        for (x = [-slot_x, slot_x])
                            translate([x-insert_width/2, profile_start_y, vise_base_thickness])
                                cube([insert_width, profile_length, side_height + overlap]);
                    }
                    translate([0, (profile_start_y+profile_end_y)/2, vise_base_thickness-overlap])
                        linear_extrude(height=side_height+top_thickness+2*overlap)
                            union() {
                                offset(r=outer_corner_radius, $fn=48)
                                    square([overall_width-2*outer_corner_radius,
                                            profile_length-2*outer_corner_radius], center=true);
                                // Restore the two front corners without altering the rear corners.
                                translate([-overall_width/2, -profile_length/2])
                                    square([overall_width, outer_corner_radius]);
                            }
                }
                // Concave R5 transitions between each inside wall and the roof.
                for (s = [-1, 1])
                    translate([s*(slot_x-insert_width/2-inner_transition_radius),
                               profile_end_y, top_bottom_z-inner_transition_radius])
                        rotate([90,0,0]) linear_extrude(height=profile_length)
                            scale([s,1]) difference() {
                                square([inner_transition_radius,inner_transition_radius]);
                                circle(r=inner_transition_radius, $fn=64);
                            }
            }
            // Convex R5 rounding of the two longitudinal outside roof edges.
            for (s = [-1, 1])
                translate([s*(overall_width/2-upper_edge_radius), profile_end_y+overlap,
                           top_bottom_z+top_thickness-upper_edge_radius])
                    rotate([90,0,0]) linear_extrude(height=profile_length+2*overlap)
                        scale([s,1]) difference() {
                            square([upper_edge_radius+overlap,upper_edge_radius+overlap]);
                            circle(r=upper_edge_radius, $fn=64);
                        }
        }
    }
    difference() {
        union() {
            rounded_profile();
            // Side strips overlap the walls and project outward near the jaw tops.
            for (s = [-1,1])
                scale([s,1,1])
                    translate([overall_width/2-upper_edge_radius, profile_start_y,
                               tie_strip_top_z-tie_strip_thickness])
                        cable_tie_strip(profile_length, tie_strip_thickness, tie_slot_width,
                                        tie_slot_length, tie_slot_count, tie_end_margin, tie_wall,
                                        attachment_width=upper_edge_radius);
            // Keep the measured slot inserts separate from the edge-rounding operation.
            for (x = [-slot_x, slot_x], y = [-slot_y, slot_y])
                translate([x, y, vise_base_thickness-insertion_depth])
                    insert(y < 0 ? insertion_depth + guide_height - front_insert_top_clearance : insertion_depth + overlap);
            // Concave transition from the exposed front insert top to the wall.
            // This starts at the base surface or above; slot mating geometry is unchanged.
            for (x = [-slot_x, slot_x])
                translate([x-insert_width/2, profile_start_y-front_transition_radius, front_insert_top_z])
                    rotate([90,0,90]) linear_extrude(height=insert_width)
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
            hull() for (y = [-(l-w)/2, (l-w)/2])
                translate([0, y, 0]) cylinder(d=w, h=insertion_depth+0.02, $fn=64);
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
    translate([0,0,152.4/2]) rotate([-90,0,0]) base_plate();
if (export_mode == "print_top")
    translate([0, 0, default_reference_highest_z + default_top_clearance + default_top_thickness])
        rotate([180, 0, 0]) base_plate();
if (export_mode == "coupon")
    translate([0,0,(59.5-2*default_glue_clearance)/2]) rotate([-90,0,0]) slot_coupon();
if (export_mode == "insert_coupon")
    translate([0,0,8]) rotate([-90,0,0]) rail_insert_coupon();
if (export_mode == "tie_coupon") translate([0,0,25]) rotate([-90,0,0])
    cable_tie_strip(length=25, slot_count=1);
