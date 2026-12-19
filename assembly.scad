// Layout only. Reference geometry and plate geometry live in separate files.
// Coordinates: vise base underside at Z=0, X along jaws, Y along spindle.
use <models/vise_reference.scad>
use <models/iqinterface_reference.scad>
use <models/jlink_reference.scad>
use <models/din_rail_reference.scad>
use <models/plates/base_plate.scad>
use <models/plates/jlink_plate.scad>

show_vise = true;
show_iqinterface = true; // Schematic ports and unverified rail mounting.
show_jlink = false;
show_base_plate = true; // Preliminary fit prototype.
show_jlink_plate = false; // Empty until designed.
show_din_rail = true; // Schematic metal rail; mounting is not yet designed.

// Reference positions and rotations are layout inputs, not verified placements.
// Match the front edge of the default U-profile top, opposite its rear vise edge.
profile_front_y = -(152.4/2 - 10 - 0.6) + 45;
master_m12_end_distance = 24; // User-measured along the housing length.
master_to_rail_y = 35; // User-measured; the rail lies toward the housing middle.
rail_position = [0, profile_front_y + master_m12_end_distance + master_to_rail_y, 58];
iqinterface_back_to_rail_base = 7.9; // User-measured, rail mounting surface to housing back.
iqinterface_rotation = [0, 0, 180];
iqinterface_size = [125, 70, 40]; // User-measured housing: length, width, height.
iqinterface_position = [rail_position[0], profile_front_y+iqinterface_size[0]/2,
                        rail_position[2] + iqinterface_back_to_rail_base];
jlink_position = [0, 0, 0];
jlink_rotation = [0, 0, 0];

if (show_vise) vise_reference();
if (show_iqinterface)
    translate(iqinterface_position) rotate(iqinterface_rotation)
        iqinterface_reference(iqinterface_size[0], iqinterface_size[1], iqinterface_size[2],
                              master_m12_end_distance=master_m12_end_distance);
if (show_jlink)
    translate(jlink_position) rotate(jlink_rotation) jlink_reference();
if (show_base_plate) color("#d89042", 0.65) base_plate(rail_hole_y=rail_position[1]);
if (show_jlink_plate) jlink_plate();
if (show_din_rail) translate(rail_position) color("#b9bdc1") din_rail_reference();
