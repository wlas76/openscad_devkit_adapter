# Devkit vise adapter

A parametric OpenSCAD project for a 3D-printable, modular mounting system that holds firmware development equipment in a bench vise. The system is intended to keep an IO-Link interface, a debugger and a 24 V power supply together while preserving access to their connectors.

## Project concept

The first component will be a base plate that can be held in the vise and provides a mount for the IQ² Development iqInterface, the largest device in the planned setup. Separate adapters will hold the remaining modules. The adapters are intended to plug into one another in a stack; the geometry, locking method, order and number of stacked modules have yet to be determined.

The planned equipment is:

| Equipment | Planned mounting | Status |
| --- | --- | --- |
| IQ² Development iqInterface IO-Link Master/Device | Integrated into the vise-mounted base plate | Device and mounting dimensions need measurement |
| SEGGER J-Link PLUS Classic | Separate stackable adapter | Overall manufacturer dimensions available; detailed fit needs measurement |
| 24 V power supply | Separate stackable adapter | Model, dimensions and mounting details not yet specified |

## Initial device research

### IQ² Development iqInterface

The iqInterface supports IO-Link Master and Device operation. Its manufacturer lists an aluminium housing with a net weight of approximately 305 g. The device has separate M12 Master and Device connections, a power and I/O connector, and USB, Ethernet and SUB-D interfaces. The manufacturer also describes wall and DIN rail mounting options. The mount must leave the required connectors, plugs and cable bends accessible.

The available manufacturer datasheet shows the device and its connections, but does not provide a dimensioned housing drawing or mounting-hole dimensions. No manufacturer housing CAD model was found during the initial search. Measure the actual device and mounting features before defining the base plate. The iqInterface is a different product from the smaller iqLink.

Sources: [manufacturer product page](https://iq2-development.de/en/products/hardware/iqinterface), [iqInterface datasheet, version 1.2](https://iq2-development.de/media/pages/produkte/hardware/iqinterface/25f910cc0f-1677590750/datenblatt-iqinterface-deutsch-version-v1.2-stand-03-2020-1.pdf), and [connection overview](https://iqinterface.readthedocs.io/en/stable/iqconnection.html).

### SEGGER J-Link PLUS Classic

The selected debugger is the J-Link PLUS **Classic**. SEGGER specifies overall dimensions of **100 × 53 × 27 mm**, excluding cables, and a weight of 70 g. It has a USB Type B host connection and a 20-pin JTAG/SWD target interface. The device and both attached cables need space and access in the final arrangement.

These overall dimensions are useful for planning but do not define the case profile or mounting features. A dimensioned Classic housing drawing or STEP model was not found in the initial search. SEGGER also publishes CAD files for the smaller J-Link PLUS Compact; those files do not describe the Classic and must not be used for its adapter.

Source: [SEGGER J-Link PLUS product page](https://www.segger.com/products/debug-probes/j-link/models/j-link-plus/).

### 24 V power supply

The make, model, size, mounting features, connectors and cooling requirements have not yet been established. The adapter will be designed after the actual power supply has been identified and measured. Keep its connectors and any ventilation accessible.

## Design and printing approach

All dimensions will be expressed in millimeters, with important dimensions and clearances exposed as OpenSCAD parameters. The default target printer is the Bambu Lab X2D. Material, nozzle, layer height, process profile and print orientation remain to be chosen and recorded for each part.

Select a stable print orientation before finalizing geometry. Prefer support-free features, avoid unsupported roofs over critical fit surfaces, and inspect overhangs, bridges, mounting features and holes in the slicer preview. Where fit is uncertain, print a small coupon or short test section first and adjust the relevant clearance based on the actual material and print orientation.

The vise interface and the stackable connection have not yet been designed or tested. The parts should be treated as fit prototypes; no load rating, strength, thermal suitability or long-term durability has been established. A successful render or mesh check does not replace physical testing.

## Reference material and measurements

The local `private/` directory contains source photographs, a raw STL and manufacturer reference material. It is intentionally excluded from commits. Its contents are local and are not included in the repository. The raw STL depicts the vise with a Festo device held between its jaws. Its scale and dimensional accuracy have not been verified.

If a scan is used, first create a dimensioned schematic from measured features. Use the scan only for visual comparison and alignment, not directly as construction geometry, a Boolean operand, a projection, an offset or a mating surface. Verify the schematic against both the scan and the physical device.

Before modeling the base plate, establish:

- Vise clamping depth, intended orientation and any remaining details needed to verify the schematic against the physical vise.
- iqInterface body dimensions, existing mounting features, connector positions and cable clearances.
- The desired stack direction, number of adapters, available space and requirements for insertion, retention and removal.
- J-Link Classic case dimensions and profile, plus USB and target cable clearance.
- The power supply model, dimensions, mounting arrangement and ventilation needs.

## Current status

The repository contains a preliminary schematic vise reference. No adapter model, printable adapter mesh, physical fit test or slicer validation has been completed yet.

## Model organization and assembly

Open [`assembly.scad`](assembly.scad) for the combined layout. It imports named modules with `use`, so the standalone geometry in a reference file is not automatically added to the assembly. Edit the `show_*` switches and the position and rotation vectors in the assembly to arrange references. The default view contains only the vise; other placements are not yet established. Coordinates are in millimeters, with X along the jaws, Y along the spindle and Z vertical.

- [`models/vise_reference.scad`](models/vise_reference.scad): schematic vise reference; its geometry and assumptions are described below.
- [`models/jlink_reference.scad`](models/jlink_reference.scad): a 100 × 53 × 27 mm bounding box for the J-Link PLUS Classic. The case profile, connectors and cable clearances are not modeled; the box is for planning, not a fit surface.
- [`models/iqinterface_reference.scad`](models/iqinterface_reference.scad): a parameterized bounding-box module. Measure the device and enter all three positive dimensions in `iqinterface_size` before enabling it. The origin of both device boxes is their lower corner, and the dimensions map to local X, Y and Z before rotation.
- [`models/plates/base_plate.scad`](models/plates/base_plate.scad) and [`models/plates/jlink_plate.scad`](models/plates/jlink_plate.scad): empty modules reserved for separately designed printable plates. Enabling them currently adds no geometry. Additional plates can follow the same pattern and be imported into the assembly.

The reference boxes are simplified visual aids, not printable models or substitutes for measuring mounting features. Plate geometry, stack connections, orientations and printing settings remain to be designed and verified. When individual plates exist, render and export each plate separately, with its own print orientation and fit checks.

### Vise scan inspection

The local raw STL contains the vise, spindle, handle and an object between the jaws. Its coordinate axes are tilted relative to the vise, and the raw bounding box includes all of these elements; it is not a measurement of the jaw or base. The three local photos help identify the jaws, the slotted base and spindle, but do not establish a physical scale or hidden dimensions. A local `private/vise_scan_analysis.md` records the inspection and limitations. The user subsequently supplied several physical measurements; scan scale, assumed slot symmetry and other unmeasured features still require verification before fit-critical design.

## Schematic vise reference

[`models/vise_reference.scad`](models/vise_reference.scad) is an independent, simplified reference for planning the adapter layout. It represents the base, four mounting slots, fixed and moving jaws, spindle support and a smooth spindle with a simplified handle. The clamped Festo device is omitted. The base is horizontal at Z = 0; X runs along the jaws, Y along the spindle, and Z is vertical. The `jaw_opening` parameter changes the position of the moving jaw.

![Schematic vise reference](docs/vise_reference.png)

### Vise measurements and assumptions

The following dimensions were supplied by the user, in millimeters:

| Feature | Dimension | Interpretation in the reference |
| --- | ---: | --- |
| Base plate length × width × thickness | 152.4 × 136.7 × 10 | Length runs along the spindle |
| Raised guide width × height | 81.2 × 13 | Height above the base plate is assumed |
| Jaw width × height | 79.4 × 18.6 | Height above the guide is assumed for both jaws |
| Fixed jaw depth | 19 | Its outer face is flush with the front of the base |
| Moving jaw depth | 22.4 | Along the spindle axis |
| Each of four slots, length × width | 59.5 × 12 | Rounded ends, modeled symmetrically |
| Slot distance to side edge | 8 | Applied to each side |
| Slot distance to front or rear edge | 10 | Applied to the respective nearest slot end |
| Distance between slots on the same side | 13.4 | Calculated from the other measurements and accepted by the user |

The guide and jaw height reference surfaces and slot symmetry still need confirmation. The jaw opening, spindle, spindle support and handle remain rough visual placeholders, not calibrated scan measurements. The scan was used only as a visual reference; its scale and alignment to this schematic have not been verified. Measure the physical vise and update these parameters before using the schematic for fit-critical geometry. This schematic represents the metal vise; it is not intended for printing and is not an adapter.

The simplified reference was rendered with the OpenSCAD command line, and its module was checked in a separate assembly import. These checks do not validate dimensional accuracy or physical fit.

For use in an assembly, import the module with `use <models/vise_reference.scad>` and call `vise_reference()`. OpenSCAD's `-D` option can override parameters for standalone renders; when using the module in another file, set the relevant parameters in the reference source or pass them explicitly after adapting the module interface. No direct reference to the private scan is required.
