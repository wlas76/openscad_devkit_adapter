// Schematic bounding box only, not a printable part or a verified case model.
// Supply measured overall dimensions in millimeters before calling this module.
module iqinterface_reference(length, width, height) {
    assert(!is_undef(length) && !is_undef(width) && !is_undef(height),
        "Measure and provide all iqInterface dimensions");
    assert(length > 0 && width > 0 && height > 0,
        "iqInterface dimensions must be positive");
    color("#6387a0", 0.6) cube([length, width, height]);
}
