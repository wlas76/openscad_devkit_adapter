// Schematic metal DIN rail reference for layout, not a printable part.
// Approximate square bends; nominal TH 35/7.5 dimensions in millimeters.
// Rail axis is X. The center of the underside is at [0,0,0].
module din_rail_reference(length=52, width=35, height=7.5, thickness=1,
                          web_width=27, slot_length=15, slot_width=6.2,
                          slot_spacing=25) {
    assert(length > 0 && width > web_width && web_width > 2*thickness);
    assert(height > 2*thickness && thickness > 0);
    assert(slot_width > 0 && slot_length >= slot_width);
    assert(slot_spacing >= slot_length && slot_spacing + slot_length <= length);
    assert(slot_width < web_width - 2*thickness);

    difference() {
        // A simplified folded sheet; bend radii and manufacturing tolerances omitted.
        translate([-length/2, 0, 0]) rotate([90, 0, 90]) linear_extrude(height=length)
            polygon(points=[[-web_width/2,0], [web_width/2,0],
                [web_width/2,height-thickness], [width/2,height-thickness],
                [width/2,height], [web_width/2-thickness,height],
                [web_width/2-thickness,thickness], [-web_width/2+thickness,thickness],
                [-web_width/2+thickness,height], [-width/2,height],
                [-width/2,height-thickness], [-web_width/2,height-thickness]]);
        // Nominal Phoenix Contact perforation; phase relative to the cut ends is unknown.
        for (x = [-slot_spacing/2, slot_spacing/2])
            translate([x,0,-0.1]) linear_extrude(height=thickness+0.2)
                hull() for (dx = [-(slot_length-slot_width)/2, (slot_length-slot_width)/2])
                    translate([dx,0]) circle(d=slot_width, $fn=48);
    }
}

din_rail_reference();
