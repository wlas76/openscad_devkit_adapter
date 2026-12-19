// Schematic J-Link PLUS Classic envelope, not a printable part.
// Overall dimensions exclude cables; the case shape and connectors are unknown.
module jlink_reference(length = 100, width = 53, height = 27) {
    assert(length > 0 && width > 0 && height > 0, "J-Link dimensions must be positive");
    color("#303030", 0.6) cube([length, width, height]);
}

jlink_reference();
