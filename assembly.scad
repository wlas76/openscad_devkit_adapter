// Layout only. Reference geometry and plate geometry live in separate files.
// Coordinates: vise base underside at Z=0, X along jaws, Y along spindle.
use <models/vise_reference.scad>
use <models/iqinterface_reference.scad>
use <models/jlink_reference.scad>
use <models/din_rail_reference.scad>
use <models/dps150_reference.scad>
use <models/plates/base_plate.scad>
use <models/plates/jlink_plate.scad>
use <models/plates/jlink_frame.scad>
use <models/plates/power_supply_plate.scad>
use <models/plates/dps150_clamp.scad>

show_vise = true;
show_iqinterface = true; // Schematic ports and unverified rail mounting.
show_jlink = true;
show_jlink_frame = true;
jlink_withdrawal = 0; // Pull only the debugger toward the fixed jaw.
jlink_frame_slide = 0; // Withdraw only the frame from its inner rails.
show_base_plate = true; // Preliminary fit prototype.
show_jlink_plate = true;
show_power_supply_plate = true;
show_dps150 = true;
show_dps150_clamps = true;
show_dps150_clamp_hardware = true;
display_angle = 63.4; // [0:0.1:90]
show_dps150_display_sweep = false; // Conservative clearance envelope for future clamps.
show_din_rail = true; // Schematic metal rail; mounting is not yet designed.
show_jlink_cable_clearance = false; // Approximate plug and cable exit envelopes.
stack_lift = 0; // Raise both upper brackets and the J-Link together.
stack_slide = 0; // Pull the upper stack toward the jaws to show the slide.
power_supply_slide = 0; // Withdraw only the top bracket toward the jaws.

// Reference positions and rotations are layout inputs, not verified placements.
// Match the front edge of the default U-profile top, opposite its rear vise edge.
profile_front_y = base_plate_front_y();
stack_position = base_plate_stack_position(front_y=profile_front_y);
master_m12_end_distance = iqinterface_master_y();
master_to_rail_y = 35; // User-measured; the rail lies toward the housing middle.
rail_position = [0, profile_front_y + master_m12_end_distance + master_to_rail_y, stack_position[2]];
iqinterface_back_to_rail_base = iqinterface_rail_gap();
iqinterface_rotation = [0, 0, 180];
iqinterface_size = iqinterface_housing_size();
iqinterface_position = [rail_position[0], profile_front_y+iqinterface_size[0]/2,
                        rail_position[2] + iqinterface_back_to_rail_base];
jlink_plate_position = stack_position + [0,-stack_slide,stack_lift];
jlink_deck_position = jlink_plate_position + [0,0,jlink_deck_z()];
power_supply_position = jlink_deck_position + [0,-power_supply_slide,0];
// Center the DPS-150 housing on the deck in X and Y, excluding the banana terminals.
dps150_position = power_supply_position + [0,-dps150_depth()/2,
    base_plate_roof_thickness()+jlink_frame_height()+jlink_iqinterface_headroom()];
// Seat the frame flush with the rear of the blue deck.
jlink_frame_position = jlink_deck_position + [0,jlink_profile_length()/2,0];
jlink_position = jlink_frame_position + [0,jlink_frame_case_y(jlink_profile_length())-jlink_withdrawal,0];
jlink_rotation = [0, 0, 180];

assert(stack_lift >= 0, "Stack lift must be nonnegative");
assert(stack_slide >= 0, "Stack slide must be nonnegative");
assert(power_supply_slide >= 0, "Power supply slide must be nonnegative");
assert(jlink_withdrawal >= 0, "Debugger withdrawal must be nonnegative");
assert(jlink_frame_slide >= 0, "Debugger frame slide must be nonnegative");
assert(jlink_frame_width()/2 < base_plate_wall_center_x()-base_plate_wall_thickness()/2
       -base_plate_inner_transition_radius(), "Keep the debugger frame clear of the upper wall fillets");

if (show_vise) vise_reference();
if (show_iqinterface)
    translate(iqinterface_position) rotate(iqinterface_rotation)
        iqinterface_reference(iqinterface_size[0], iqinterface_size[1], iqinterface_size[2],
                              master_m12_end_distance=master_m12_end_distance);
if (show_jlink)
    translate(jlink_position) rotate(jlink_rotation)
        jlink_reference(show_cable_clearance=show_jlink_cable_clearance);
if (show_jlink_frame)
    translate(jlink_frame_position + [0,-jlink_frame_slide,0]) jlink_frame();
if (show_base_plate)
    color("#d89042") base_plate(rail_hole_y=rail_position[1]);
if (show_jlink_plate)
    translate(jlink_plate_position)
        jlink_plate(master_y=master_m12_end_distance,
                    rs232_front_y=iqinterface_rs232_front_y(iqinterface_size[0]),
                    usb_y=iqinterface_usb_y(iqinterface_size[0]),
                    usb_z=iqinterface_back_to_rail_base+iqinterface_usb_z(iqinterface_size[2]),
                    port_z=iqinterface_back_to_rail_base+iqinterface_m12_z(iqinterface_size[2]));
if (show_power_supply_plate)
    translate(power_supply_position) power_supply_plate();
if (show_dps150)
    translate(dps150_position) dps150_reference(angle=display_angle,show_sweep=show_dps150_display_sweep);
if (show_power_supply_plate && show_dps150_clamps)
    translate(dps150_position+[0,dps150_depth()/2,0]) {
        dps150_clamps();
        if (show_dps150_clamp_hardware) dps150_clamp_hardware();
    }
if (show_din_rail) translate(rail_position) color("#b9bdc1") din_rail_reference();
