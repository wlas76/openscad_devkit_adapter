# Devkit vise adapter

A parametric OpenSCAD project for a 3D-printable, modular mounting system that holds firmware development equipment in a bench vise. The system is intended to keep an IO-Link interface, a debugger and a 24 V power supply together while preserving access to their connectors.

## Project concept

The first component is a vise-mounted base plate for the IQ² Development iqInterface, the largest device in the planned setup. Separate adapters will hold the remaining modules. The adapters are intended to plug into one another in a stack; the geometry, locking method, order and number of stacked modules have yet to be determined.

The planned equipment is:

| Equipment | Planned mounting | Status |
| --- | --- | --- |
| IQ² Development iqInterface IO-Link Master/Device | DIN rail on the vise-mounted base plate | Housing measured; connectors and mounting need measurement |
| SEGGER J-Link PLUS Classic | Separate stackable adapter | Overall manufacturer dimensions available; detailed fit needs measurement |
| 24 V power supply | Separate stackable adapter | Model, dimensions and mounting details not yet specified |

## Initial device research

### IQ² Development iqInterface

The iqInterface supports IO-Link Master and Device operation. Its manufacturer lists an aluminium housing with a net weight of approximately 305 g. The device has separate M12 Master and Device connections, a power and I/O connector, and USB, Ethernet and SUB-D interfaces. The manufacturer also describes wall and DIN rail mounting options. The mount must leave the required connectors, plugs and cable bends accessible.

The available manufacturer datasheet shows the device and its connections, but does not provide a dimensioned housing drawing or mounting-hole dimensions. No manufacturer housing CAD model was found during the initial search. The user supplied housing dimensions; the actual mounting features still need measurement. The iqInterface is a different product from the smaller iqLink.

Sources: [manufacturer product page](https://iq2-development.de/en/products/hardware/iqinterface), [iqInterface datasheet, version 1.2](https://iq2-development.de/media/pages/produkte/hardware/iqinterface/25f910cc0f-1677590750/datenblatt-iqinterface-deutsch-version-v1.2-stand-03-2020-1.pdf), and [connection overview](https://iqinterface.readthedocs.io/en/stable/iqconnection.html).

### SEGGER J-Link PLUS Classic

The selected debugger is the J-Link PLUS **Classic**. SEGGER specifies overall dimensions of **100 × 53 × 27 mm**, excluding cables, and a weight of 70 g. It has a USB Type B host connection and a 20-pin JTAG/SWD target interface. The device and both attached cables need space and access in the final arrangement.

These overall dimensions are useful for planning but do not define the case profile or mounting features. A dimensioned Classic housing drawing or STEP model was not found in the initial search. SEGGER also publishes CAD files for the smaller J-Link PLUS Compact; those files do not describe the Classic and must not be used for its adapter.

Source: [SEGGER J-Link PLUS product page](https://www.segger.com/products/debug-probes/j-link/models/j-link-plus/).

### 24 V power supply

The make, model, size, mounting features, connectors and cooling requirements have not yet been established. The adapter will be designed after the actual power supply has been identified and measured. Keep its connectors and any ventilation accessible.

## Design and printing approach

All dimensions are expressed in millimeters, with important dimensions and clearances exposed as OpenSCAD parameters. The default target printer is the Bambu Lab X2D. The current base and fit coupons use the orientation documented below; material, nozzle, layer height and process profile remain to be selected and recorded.

Select a stable print orientation before finalizing geometry. Prefer support-free features, avoid unsupported roofs over critical fit surfaces, and inspect overhangs, bridges, mounting features and holes in the slicer preview. Where fit is uncertain, print a small coupon or short test section first and adjust the relevant clearance based on the actual material and print orientation.

The preliminary vise interface has not been physically tested, and the stackable connection has not yet been designed. The parts should be treated as fit prototypes; no load rating, strength, thermal suitability or long-term durability has been established. A successful render or mesh check does not replace physical testing.

## Reference material and measurements

The local `private/` directory contains source photographs, a raw STL and manufacturer reference material. It is intentionally excluded from commits. Its contents are local and are not included in the repository. The raw STL depicts the vise with a Festo device held between its jaws. Its scale and dimensional accuracy have not been verified.

If a scan is used, first create a dimensioned schematic from measured features. Use the scan only for visual comparison and alignment, not directly as construction geometry, a Boolean operand, a projection, an offset or a mating surface. Verify the schematic against both the scan and the physical device.

Before finalizing the assembly and its fit, establish:

- Vise clamping depth, intended orientation and any remaining details needed to verify the schematic against the physical vise.
- iqInterface mounting features, exact connector positions and cable clearances.
- The desired stack direction, number of adapters, available space and requirements for insertion, retention and removal.
- J-Link Classic case dimensions and profile, plus USB and target cable clearance.
- The power supply model, dimensions, mounting arrangement and ventilation needs.

## Current status

The iqInterface mounting plate is largely designed as a U-shaped fit prototype. It includes the four vise-slot feet, the recessed front area, DIN-rail mounting holes and cable-tie strips. The schematic vise, rail and iqInterface references are assembled for layout. The current design remains provisional until it has been printed, fitted and inspected; no physical fit test or slicer validation has been reported.

**Still to design:** the connection from this plate to the next stackable plate. Its position, geometry, locking method, assembly direction and clearances have not been chosen. The J-Link plate remains an empty placeholder; its mounting features and the power-supply adapter are also future work. Preserve access to connectors, cables, the vise and the cable-tie strips when designing the connection.

The full base and foot coupon have been rendered with OpenSCAD. The exported foot-coupon STL was checked as one connected closed mesh with no non-manifold edges. These digital checks do not verify physical fit, load capacity, bonding or support removal. The remaining fit, mounting, material and slicer checks are described below.

## Model organization and assembly

Open [`assembly.scad`](assembly.scad) for the combined layout. It imports named modules with `use`, so the standalone geometry in a reference file is not automatically added to the assembly. Edit the `show_*` switches and the position and rotation vectors in the assembly to arrange references. The default view contains the vise, preliminary base, rail and schematic iqInterface. Coordinates are in millimeters, with X along the jaws, Y along the spindle and Z vertical.

- [`models/vise_reference.scad`](models/vise_reference.scad): schematic vise reference; its geometry and assumptions are described below.
- [`models/jlink_reference.scad`](models/jlink_reference.scad): a 100 × 53 × 27 mm bounding box for the J-Link PLUS Classic. The case profile, connectors and cable clearances are not modeled; the box is for planning, not a fit surface.
- [`models/din_rail_reference.scad`](models/din_rail_reference.scad): a schematic 52 mm long metal TH 35/7.5 rail, centered crosswise on the base plate in the assembly; see the rail notes below.
- [`models/iqinterface_reference.scad`](models/iqinterface_reference.scad): a schematic housing and connector markers using the user-measured 125 × 70 × 40 mm housing dimensions. The origin is at the center of the underside; length runs along local Y and width along local X. Connector details and rail mounting remain provisional.
- [`models/plates/base_plate.scad`](models/plates/base_plate.scad): preliminary U-shaped base with four slot inserts and a fit coupon; see the printing notes below.
- [`models/plates/jlink_plate.scad`](models/plates/jlink_plate.scad): empty module reserved for a separately designed printable plate. Additional plates can follow the same pattern and be imported into the assembly.

The device references are simplified visual aids, not printable models or substitutes for measuring mounting features. Device mounting and stack connections remain to be designed and verified.

### iqInterface reference

The measured 125 × 70 × 40 mm housing is shown with its long axis perpendicular to the rail and rotated 180 degrees about the vertical axis from the reference file's default orientation. Its front short edge is aligned with the front edge of the U-profile top; its rear end projects 28.2 mm beyond the back of the U-profile. The rail center is positioned 35 mm along Y from the M12 Master socket center, toward the middle of the housing, according to the user's measurement. The housing center is consequently 3.5 mm behind the rail center. The user measured 7.9 mm from the rail's flat mounting surface to the housing back. The reference places the back at that height; with the nominal 7.5 mm rail height, this leaves a 0.4 mm gap above its outermost lips. The actual DIN-rail adapter and its engagement are not modeled, and connector locations remain provisional. Do not use this schematic to establish clearances or attachment. Check connector access, cable bends and the vise handle after measurement.

The [manufacturer's datasheet](https://iq2-development.de/media/pages/produkte/hardware/iqinterface/c47d1b308d-1677590750/datenblatt-iqinterface-deutsch-version-v1.2-stand-03-2020-1.pdf) identifies M12 Master and Device connections, power/I/O, Ethernet, SUB-D and USB. The user's photographs show the M12 ports, power/I/O connector, SUB-D plug and USB-B socket; their exact positions and shapes remain schematic. Ethernet is disabled by default because it is not visible in these photographs and configurations vary; enable `show_ethernet` in the reference module only if the physical unit has it. No cable or mating plug clearance is represented. The datasheet does not provide a dimensioned housing drawing. Measure the actual ports and mounting hardware before using them for fit or attachment design.

The user measured 24 mm from the nearest short housing edge to the center of each M12 Device and Master connector, along the housing length. These measurements are modeled as `device_m12_end_distance` and `master_m12_end_distance`; the connector heights remain provisional.

### Base plate fit prototype

The top bridges the vise and two side walls descend to its base. Each wall has two separate rounded inserts for the four slots. Defaults assume the symmetrical 12 × 59.5 mm slots in the schematic: each insert is 10.8 × 58.3 mm, giving 0.6 mm nominal adhesive clearance per side and end, with 8 mm insertion into the assumed 10 mm base. The side walls rest on the base around the slots. Verify slot positions, ends and actual dimensions before bonding; slot symmetry is not yet confirmed. The adhesive and bond strength are untested; follow the chosen adhesive's instructions and test on the actual metal and printed material. No load rating is established.

The top is 8 mm thick and its underside is at Z=50 mm, 2 mm above the schematic's provisional spindle support. Jaw heights, support height, spindle movement, access to the vise and the required device clearance are unverified. Confirm the full vise travel and physical clearance before relying on this layout; this plate currently covers the space above the jaws.

The entire top and both side walls stop 45 mm from the fixed-jaw end; the two front slot inserts extend into that region. Both rear side wall sections and all four inserts remain. The depth is provisional, not a measurement; adjust `cutout_depth` in `base_plate()` if needed.

[`models/plates/feet_fit_coupon.scad`](models/plates/feet_fit_coupon.scad) recreates the two feet on one side and their connecting side-wall section using the base model's dimensions. The printable [STL](output/fit/feet_fit_coupon.stl) uses the current default parameters. The curved transition above the front foot is omitted; the mating surfaces and spacing follow the base model. The default coupon is approximately 10.8 × 20 × 131.2 mm in its print orientation, with negative assembly Y upward as on the full base. Print the coupon in the actual material and process settings; the X2D is the target, but material, nozzle, layer height and profile are not selected yet. Its narrow rear-end contact area may require a brim. Inspect the first layers, rounded ends, any supports and fit surfaces in Bambu Studio before printing. Remove any support residue and test the coupon dry in both front and rear slots on each side before bonding. Check both insert dimensions, depth and alignment; adjust the matching parameters in both the base and coupon if needed. This single-side coupon cannot verify all four slots simultaneously or validate strength.

The U-profile uses 2 mm rounded rear outer plan corners, 5 mm convex rounding on the two longitudinal upper edges, and 5 mm concave inside transitions between the side walls and top. The front vertical outside corners are square. Each front insert has a 10 mm radius transition from its exposed top into the wall. The portion inside each slot is unchanged to preserve its nominal fit. Confirm the remaining guide clearance against the physical vise. Inspect first layers, rounded transitions and overhangs in Bambu Studio.

Each outer side wall has an 8 mm high outward-projecting cable-tie strip with six openings. The free outer corners at both ends have a 2 mm radius; the user-facing tie openings and their outer material remain unchanged. The strip tops are at the schematic jaw-top height, Z=41.6 mm with the assumed 10 mm base, 13 mm guide and 18.6 mm jaws. The jaw height's reference surface has not been verified physically. The strips extend 5.5 mm beyond the outer side walls. Each opening is the outside half of a 7 × 12 mm oval: 3.5 mm across at its widest and 12 mm along the strip, with its straight inner edge directly against the side wall, a curved outer edge, and 2 mm of material outside it. The user's 4 × 1.5 mm ties must pass through with their 1.5 mm thickness across the 3.5 mm opening and their 4 mm width along its length; verify the tie tip and the actual printed hole. In the intended print orientation the rounded upper ends form overhangs; use supports as needed and inspect the layer preview. The slot dimensions, wall margins and count are parameterized; test `export_mode="tie_coupon"` before the full part. Remove support residue before threading the ties.

Both front inserts rise to 3 mm below the top of the schematic's raised guide. With the assumed 10 mm base and 13 mm guide height, their top is Z=20 mm: 10 mm above the base surface. The guide height and its reference surface must be verified on the physical vise. The rear inserts remain flush with the base surface.

At the spindle end the top and side walls extend to the rear edge of the schematic vise base (Y = 76.2 mm with the default 152.4 mm base length). The spindle and handle extend beyond this edge. Check their actual dimensions and movement before relying on the fit.

### DIN rail reference

The assembly places a separate, simplified metal rail reference across the plate, centered along X and positioned along Y relative to the M12 Master socket. The rail is 52 mm long along X. The TH 35/7.5 reference profile uses 35 mm overall width, 7.5 mm height, 27 mm web width and 1 mm sheet thickness, based on the [Phoenix Contact NS 35/7.5 dimensional drawing](https://www.phoenixcontact.com/en-us/products/din-rail-ns-35-75-perf-1000mm-0807012?type=pdf). Bend radii are simplified. Two 15 × 6.2 mm slots at 25 mm pitch illustrate the cited manufacturer's perforation, but their phase relative to the ends of the user's cut piece is unknown and may differ. Measure the actual rail, holes and intended cut position before using the reference for locating fasteners.

The base has two 5.6 mm nominal through bores for the user's ruthex RX-M4x8.1 heat-set inserts, 25 mm center-to-center along the rail. In the default layout their centers are at X = ±12.5, Y = 38.4 mm. The rail slot phase is schematic, so measure the actual cut rail before installing the inserts. The full 8 mm thick top is pierced as requested: the 8.1 mm insert is 0.1 mm longer than the plate and may protrude below the roof when installed flush with the top. Check the actual insert length, the underside, screw length, spindle clearance and fit before assembly. These are through holes, not 9.1 mm blind pockets.

Print `export_mode="insert_coupon"` with the intended plate material and settings before the full part. The coupon has the same 8 mm thickness and pair of through bores, oriented as in the full-part print. Install actual inserts from the rail-mating face, check alignment with the real rail, protrusion, screw engagement, pull-out and cracking, then adjust `default_rail_insert_bore` if necessary. Material, nozzle and layer height have not yet been selected. The metal rail model is a reference, not an FDM part; screws are not yet modeled. The assembly's `rail_position` and the standalone default hole position must remain synchronized when the layout changes.

The standalone base file defaults to `export_mode="print"`: the rear end of the U-profile faces the build plate, and negative assembly Y points upward, matching the indicated print direction. The cable-tie slots have rounded overhangs and may require supports. The horizontal M4 insert bores, rounded transitions, front inserts and first layers on the rear edge also require inspection in the target slicer. Keep supports away from mating surfaces where practical and remove residue before checking fit. `export_mode="print_top"` retains the previous top-face-down orientation, where the front inserts overhang. `export_mode="assembly"` uses the vise coordinates. `coupon`, `insert_coupon` and `tie_coupon` are separate test pieces in the default print orientation. Use the OpenSCAD CLI to render each desired mode before STL export.

Target printer: Bambu Lab X2D. Material, nozzle, layer height and process profile are not selected; record the actual choices before printing. Print the coupon first using the intended settings. Test it in all four clean slots without adhesive, check insertion depth and movement, then adjust `default_glue_clearance` based on the actual fit and adhesive requirements. A single coupon cannot verify the alignment of all four inserts; check the full prototype dry before bonding. In Bambu Studio preview inspect the first layer, wall continuity, insert perimeters, the transitions at each insert and any overhangs or bridges. Physical fit and bond strength remain unverified.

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
