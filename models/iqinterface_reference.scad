// Schematic iqInterface for layout, not a printable part or a fit reference.
// The housing and M12 end distances were measured. Port heights and sizes are provisional.
// Origin: center of underside; local Y runs along the long dimension.
function iqinterface_housing_size() = [125,70,40];
function iqinterface_rail_gap() = 7.9; // Rail mounting plane to housing underside.
function iqinterface_master_y() = 24; // From the front edge after assembly rotation.
function iqinterface_device_y() = 24;
function iqinterface_m12_z(height=iqinterface_housing_size()[2]) = height/2;
function iqinterface_m12_diameter() = 15;
// Schematic USB-B center from the assembled front edge and housing underside.
function iqinterface_usb_y(length=iqinterface_housing_size()[0]) = 0.8*length;
function iqinterface_usb_z(height=iqinterface_housing_size()[2]) = height/2;
function iqinterface_usb_size() = [12,12]; // Marker span along Y and Z.
// Schematic RS-232 marker. Distances run from the assembled front edge along +Y.
function iqinterface_rs232_span_y() = 25;
function iqinterface_rs232_front_y(length=iqinterface_housing_size()[0]) =
    length*(0.5+0.32)-iqinterface_rs232_span_y()/2;

module iqinterface_reference(length=iqinterface_housing_size()[0], width=iqinterface_housing_size()[1],
                             height=iqinterface_housing_size()[2], show_ethernet=false,
                             device_m12_end_distance=iqinterface_device_y(),
                             master_m12_end_distance=iqinterface_master_y()) {
    assert(length > 80 && width > 30 && height > 20,
        "Housing dimensions are too small for the schematic connector layout");
    radius = iqinterface_m12_diameter()/2;
    assert(device_m12_end_distance > radius && device_m12_end_distance < length-radius,
        "Device M12 center must stay inside the housing end");
    assert(master_m12_end_distance > radius && master_m12_end_distance < length-radius,
        "Master M12 center must stay inside the housing end");
    port_z = height/2;

    module m12_connector(side=1, female=false) {
        // M12x1 identifies the port; the surrounding housing is approximate.
        // Distances from the nearest short edge are user-measured; heights are provisional.
        port_y = length/2-(side > 0 ? device_m12_end_distance : master_m12_end_distance);
        translate([side*width/2, port_y, iqinterface_m12_z(height)])
            rotate([0, side*90, 0]) color("#b2b4b6")
                difference() {
                    cylinder(r=radius, h=5, $fn=48);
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
    rs232_y = length/2-iqinterface_rs232_front_y(length)-iqinterface_rs232_span_y()/2;
    side_marker(-1, rs232_y, iqinterface_rs232_span_y(), 12, "#b0b2b2");
    if (show_ethernet) side_marker(1, -length*0.04, 15, 13, "#161b1f");
    usb_y = length/2-iqinterface_usb_y(length);
    usb_size = iqinterface_usb_size();
    translate([0,0,iqinterface_usb_z(height)-port_z])
        side_marker(1, usb_y, usb_size[0], usb_size[1], "#a4a6a6");
    color("#303538")
        translate([width/2+0.9, usb_y-4, iqinterface_usb_z(height)-4]) cube([0.2,8,8]);
}

iqinterface_reference();
