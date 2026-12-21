// Clear slide-in U-bracket for the J-Link PLUS Classic. All dimensions in mm.
// Assembly origin is on the deck at the rear face of the frame.
use <../jlink_reference.scad>
use <base_plate.scad>
use <stack_dovetail.scad>

export_mode = "assembly"; // [assembly,print,coupon,preview]
withdrawal = 18; // Preview only. Pull the debugger toward the fixed jaw (-Y).
frame_length = 50; // Overall length along Y.
case_clearance = 0.4; // Per side and above the crown. The case rests on the deck.
entry_chamfer = 1;
coupon_length = 16;
slide_clearance_x = dovetail_clearance_x();
slide_clearance_z = dovetail_clearance_z();
// Temporary opaque red preview. Original clear tint is [0.60,0.93,1,0.38].
frame_color = [1,0,0,1];

function jlink_frame_wall() = 0.70*base_plate_wall_thickness();
function jlink_frame_foot_width() = 10;
function jlink_frame_rail_x(gap=case_clearance) =
    jlink_classic_size()[1]/2+gap+jlink_frame_foot_width()/2;
// Front of the seated case aligns with the deck front.
function jlink_frame_case_y(deck_length=upper_profile_length()) =
    jlink_classic_size()[0]/2-deck_length;
function jlink_frame_width(gap=case_clearance) =
    jlink_classic_size()[1]+2*(gap+max(jlink_frame_wall(),jlink_frame_foot_width()));
function jlink_frame_height(gap=case_clearance) = jlink_classic_size()[2]+gap+jlink_frame_wall();

// Place the inner rails flush with the rear of the deck.
module jlink_frame_deck_rails(deck_length=upper_profile_length(), rail_length=frame_length,
                             gap=case_clearance) {
    front = -rail_length;
    rise = dovetail_height();
    half_width = jlink_frame_width(gap)/2;
    assert(rail_length > rise && rail_length <= deck_length);
    translate([0,deck_length/2,0])
        intersection() {
            stack_dovetail_rails(front,0,jlink_frame_rail_x(gap),jlink_frame_foot_width(),0);
            // The rails start above the bed when the blue bracket prints front-end down.
            // Raise their tips from the deck at 45 degrees relative to the build plate.
            translate([-half_width,0,0]) rotate([90,0,90])
                linear_extrude(height=2*half_width)
                    polygon([[front,-0.05],[front,0],[front+rise,rise],[0,rise],[0,-0.05]]);
        }
}

// Draw in X/Z and extrude from the USB end toward the open front.
module jlink_frame(gap=case_clearance, lead=entry_chamfer, coupon=false, sample=coupon_length,
                   full_length=frame_length, clearance_x=slide_clearance_x,
                   clearance_z=slide_clearance_z) {
    size = jlink_classic_size();
    wall = jlink_frame_wall();
    half_width = size[1]/2+gap;
    foot_width = jlink_frame_foot_width();
    foot_extension = max(0,foot_width-wall);
    groove_top = dovetail_height()+clearance_z;
    length = coupon ? sample : full_length;
    eps = 0.02;
    assert(gap > 0 && wall > 0, "Allow clearance around the case");
    assert(lead > eps && lead < wall/2 && length > 2*lead,
           "The entry chamfer must leave a straight guide and a solid rim");
    assert(full_length <= upper_profile_length(), "The guide must fit on the J-Link deck");
    assert(!coupon || sample < full_length, "Use a short section for the fit coupon");
    assert(groove_top+foot_extension < size[2]/2,
           "The groove and its foot reinforcement must stay below the crown");

    module bore() {
        // Keep the guide section above the deck seating plane.
        intersection() {
            offset(r=gap,$fn=96) jlink_case_section();
            translate([-half_width,0]) square([2*half_width,size[2]+gap]);
        }
    }

    module section() {
        difference() {
            intersection() {
                offset(r=wall,$fn=96) bore();
                translate([-half_width-wall,0])
                    square([2*(half_width+wall),jlink_frame_height(gap)]);
            }
            bore();
        }
        if (foot_extension > 0)
            for (s=[-1,1]) scale([s,1])
                translate([half_width+wall,0])
                    polygon([[-eps,0],[foot_extension,0],
                             [foot_extension,groove_top],
                             [-eps,groove_top+foot_extension+eps]]);
    }

    color(frame_color)
        difference() {
            rotate([90,0,0])
                difference() {
                    linear_extrude(height=length,convexity=6) section();
                    // Open the mouth by 1 mm per mm of travel (45 degrees to the bed).
                    hull() {
                        translate([0,0,length-lead-eps]) linear_extrude(height=eps) bore();
                        translate([0,0,length]) linear_extrude(height=eps)
                            offset(r=lead,$fn=96) bore();
                    }
                }
            stack_dovetail_grooves(-length,0,jlink_frame_rail_x(gap),foot_width,0,
                                   clearance_x,clearance_z);
        }
}

assert(export_mode == "assembly" || export_mode == "print" ||
       export_mode == "coupon" || export_mode == "preview", "Unsupported export_mode");
if (export_mode == "preview") {
    assert(withdrawal >= 0);
    translate([0,jlink_frame_case_y()-withdrawal,0]) rotate([0,0,180]) jlink_reference();
}
if (export_mode == "assembly" || export_mode == "preview") jlink_frame();
if (export_mode == "print" || export_mode == "coupon")
    rotate([-90,0,0]) jlink_frame(coupon=export_mode == "coupon");
