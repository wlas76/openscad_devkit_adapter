// Shared rail and groove geometry for the slide along the Y axis. Millimeters.
function dovetail_neck_width() = 3.2;
function dovetail_head_width() = 5.2;
function dovetail_height() = 3;
function dovetail_clearance_x() = 0.30; // Horizontal clearance per flank.
function dovetail_clearance_z() = 0.30; // Clearance above the rail head.
// Center each rail in the width available at the rounded rear face.
function dovetail_center_x(wall_x, rear_radius) = wall_x-rear_radius/2;

module dovetail_prism(front_y, rear_y, neck, head, root, cap=0, front_scale=1) {
    h = dovetail_height();
    points = concat(
        [[-neck/2,-root],[neck/2,-root],[neck/2,0],[head/2,h]],
        cap > 0 ? [[head/2,h+cap],[-head/2,h+cap]] : [],
        [[-head/2,h],[-neck/2,0]]
    );
    translate([0,rear_y,0])
        rotate([90,0,0])
            linear_extrude(height=rear_y-front_y,scale=[front_scale,1])
                polygon(points);
}

module stack_dovetail_rails(front_y,rear_y,wall_x,wall_width,rear_radius,lead_in=2) {
    neck = dovetail_neck_width();
    head = dovetail_head_width();
    root = 0.02;
    tip_inset = 0.5; // Each side of the head narrows at the jaw-end entry.
    center_x = dovetail_center_x(wall_x,rear_radius);
    assert(wall_x > wall_width/2 && rear_radius > 0 && wall_width-rear_radius > head);
    assert(lead_in > 0 && rear_y-front_y > lead_in && 2*tip_inset < neck);
    for (x = [-center_x,center_x])
        translate([x,0,0]) {
            dovetail_prism(front_y+lead_in,rear_y,neck,head,root);
            dovetail_prism(front_y,front_y+lead_in,neck,head,root,
                           front_scale=(head-2*tip_inset)/head);
        }
}

// Extend the cutter through both ends so the profile can slide in either direction.
module stack_dovetail_grooves(front_y,rear_y,wall_x,wall_width,rear_radius,
                             clearance_x=dovetail_clearance_x(),
                             clearance_z=dovetail_clearance_z()) {
    neck = dovetail_neck_width()+2*clearance_x;
    head = dovetail_head_width()+2*clearance_x;
    minimum_flank = 1.8;
    overrun = 0.02;
    center_x = dovetail_center_x(wall_x,rear_radius);
    assert(rear_y > front_y && wall_x > wall_width/2 && rear_radius > 0);
    assert(clearance_x > 0 && clearance_z > 0);
    assert(neck < dovetail_head_width(), "Groove opening must capture the rail head");
    assert(head+2*minimum_flank <= wall_width-rear_radius+1e-6,
           "Retain at least 1.8 mm beside both groove flanks at the rounded rear face");
    for (x = [-center_x,center_x])
        translate([x,0,0])
            dovetail_prism(front_y-overrun,rear_y+overrun,neck,head,overrun,cap=clearance_z);
}
