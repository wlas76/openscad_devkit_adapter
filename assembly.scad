// Layout only. Reference geometry and plate geometry live in separate files.
// Coordinates: vise base underside at Z=0, X along jaws, Y along spindle.
use <models/vise_reference.scad>
use <models/iqinterface_reference.scad>
use <models/jlink_reference.scad>
use <models/plates/base_plate.scad>
use <models/plates/jlink_plate.scad>

show_vise = true;
show_iqinterface = false; // Requires measured dimensions below.
show_jlink = false;
show_base_plate = false; // Empty until designed.
show_jlink_plate = false; // Empty until designed.

// Reference positions and rotations are layout inputs, not verified placements.
iqinterface_position = [0, 0, 0];
iqinterface_rotation = [0, 0, 0];
iqinterface_size = [0, 0, 0]; // Replace with measured length, width, height.
jlink_position = [0, 0, 0];
jlink_rotation = [0, 0, 0];

if (show_vise) vise_reference();
if (show_iqinterface)
    translate(iqinterface_position) rotate(iqinterface_rotation)
        iqinterface_reference(iqinterface_size[0], iqinterface_size[1], iqinterface_size[2]);
if (show_jlink)
    translate(jlink_position) rotate(jlink_rotation) jlink_reference();
if (show_base_plate) base_plate();
if (show_jlink_plate) jlink_plate();
