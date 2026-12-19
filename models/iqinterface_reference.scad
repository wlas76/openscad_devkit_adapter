// Schematic iqInterface for layout, not a printable part or a fit reference.
// Housing dimensions supplied by the user; connector positions and sizes are approximate.
// Origin: center of underside; local Y runs along the long dimension.
module iqinterface_reference(length=125, width=70, height=40, show_ethernet=false,
                             device_m12_end_distance=24, master_m12_end_distance=24) {
    assert(length > 80 && width > 30 && height > 20,
        "Housing dimensions are too small for the schematic connector layout");
    assert(device_m12_end_distance > 7.5 && device_m12_end_distance < length-7.5,
        "Device M12 center must stay inside the housing end");
    assert(master_m12_end_distance > 7.5 && master_m12_end_distance < length-7.5,
        "Master M12 center must stay inside the housing end");
    port_z = height/2;

    module m12_connector(side=1, female=false) {
        // M12x1 identifies the port; the surrounding housing is approximate.
        // Distances from the nearest short edge are user-measured; heights are provisional.
        port_y = length/2-(side > 0 ? device_m12_end_distance : master_m12_end_distance);
        translate([side*width/2, port_y, port_z])
            rotate([0, side*90, 0]) color("#b2b4b6")
                difference() {
                    cylinder(d=15, h=5, $fn=48);
                    if (female) translate([0,0,2]) cylinder(d=8, h=3.1, $fn=32);
                }
    }
    module side_marker(side, y, marker_length, marker_height, marker_color) {
        color(marker_color)
            translate([side < 0 ? -width/2-1 : width/2, y-marker_length/2,
                       port_z-marker_height/2])
                cube([1, marker_length, marker_height]);
    }

    color("#303538") translate([-width/2,-length/2,0]) cube([width,length,height]);
    // Master socket and device plug lie on opposite long sides.
    m12_connector(side=-1, female=true);
    m12_connector(side=1, female=false);
    // Approximate port markers: power/I/O and SUB-D on the master side;
    // USB-B on the device side. Ethernet is optional because it is not visible
    // in the supplied device photos. No cable or plug envelopes are modeled.
    side_marker(-1, length*0.03, 30, 8, "#d88231");
    side_marker(-1, -length*0.32, 25, 12, "#b0b2b2");
    if (show_ethernet) side_marker(1, -length*0.04, 15, 13, "#161b1f");
    side_marker(1, -length*0.30, 12, 12, "#a4a6a6");
    color("#303538")
        translate([width/2+0.9, -length*0.30-4, port_z-4]) cube([0.2,8,8]);
}

iqinterface_reference();
