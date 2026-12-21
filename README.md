# Devkit vise adapter

A parametric OpenSCAD project for a 3D-printable, modular mounting system that holds firmware development equipment in a bench vise. The system is intended to keep an IO-Link interface, a debugger and a FNIRSI DPS-150 adjustable DC power supply together while preserving access to their connectors.

## Project concept

The first component is a vise-mounted base plate for the IQ² Development iqInterface. Two sliding dovetail rails connect it to the U-bracket that carries the debugger. A separate power-supply bracket uses the same upper U-profile.

The planned equipment is:

| Equipment | Planned mounting | Status |
| --- | --- | --- |
| IQ² Development iqInterface IO-Link Master/Device | DIN rail on the vise-mounted base plate | Housing measured; connectors and mounting need measurement |
| SEGGER J-Link PLUS Classic | Transparent slide-in frame on two dovetail rails in the J-Link deck | The debugger front aligns with the deck front. Axial retention, fit and LED visibility are open. |
| FNIRSI DPS-150 | Transparent U-bracket with slotted side walls | Scan-derived reference placed on deck; removable side clamps and blind insert bores designed, physical fit pending. |

## Initial device research

### IQ² Development iqInterface

The iqInterface supports IO-Link Master and Device operation. Its manufacturer lists an aluminium housing with a net weight of approximately 305 g. The device has separate M12 Master and Device connections, a power and I/O connector, and USB, Ethernet and SUB-D interfaces. The manufacturer also describes wall and DIN rail mounting options. The mount must leave the required connectors, plugs and cable bends accessible.

The available manufacturer datasheet shows the device and its connections, but does not provide a dimensioned housing drawing or mounting-hole dimensions. No manufacturer housing CAD model was found during the initial search. The user supplied housing dimensions; the actual mounting features still need measurement. The iqInterface is a different product from the smaller iqLink.

Sources: [manufacturer product page](https://iq2-development.de/en/products/hardware/iqinterface), [iqInterface datasheet, version 1.2](https://iq2-development.de/media/pages/produkte/hardware/iqinterface/25f910cc0f-1677590750/datenblatt-iqinterface-deutsch-version-v1.2-stand-03-2020-1.pdf), and [connection overview](https://iqinterface.readthedocs.io/en/stable/iqconnection.html).

### SEGGER J-Link PLUS Classic

The selected debugger is the J-Link PLUS **Classic**. SEGGER specifies overall dimensions of **100 × 53 × 27 mm**, excluding cables, and a weight of 70 g. It has a USB Type B host connection and a 20-pin JTAG/SWD target interface. The device and both attached cables need space and access in the final arrangement.

The Classic specifications give the overall dimensions without a tolerance or a top profile. The housing STEP published under the assembly dimensions section describes the smaller Compact version. [SEGGER product specifications and assembly dimensions](https://www.segger.cn/products/debug-probes/j-link/models/j-link-plus/)

Sources: [SEGGER J-Link PLUS Classic shop listing](https://shop.segger.com/debug-trace-probes/debug-probes/j-link/j-link-plus-classic) and [SEGGER J-Link PLUS V11 specifications](https://kb.segger.com/J-Link_PLUS_V11). Verify the USB connector type on the actual hardware revision.

The supplied `J link debugger.step` is the dimensional source for the OpenSCAD reference. The case measures **102.5 × 53 × 27.5 mm** in the STEP. The transverse crown has a 102.0714 mm radius, with 2 mm shoulder blends, 1 mm end blends and 1 mm plan corners. The seam starts 9.5 mm above the base and is 1 mm high with a 0.5 mm inset. The model also uses the STEP connector recess dimensions. The shoulder-to-end corner transitions and connector internals are simplified, and the cable envelopes are layout estimates. The STEP is 2.5 mm longer and 0.5 mm taller than SEGGER's published envelope. Check the physical case before using the reference to size a close-fitting feature.

### FNIRSI DPS-150 DC power supply

The power-supply bracket shares the J-Link bracket footprint. Its height is set by the clearance above the debugger frame. The FNIRSI DPS-150 has now been identified; see the scan-derived reference below. Its attachment and cooling clearances require physical verification. Verify connector access and ventilation against the actual unit before use.

## Design and printing approach

All dimensions are expressed in millimeters, with important dimensions and clearances exposed as OpenSCAD parameters. The default target printer is the Bambu Lab X2D. The current base and fit coupons use the orientation documented below; material, nozzle, layer height and process profile remain to be selected and recorded.

Select a stable print orientation before finalizing geometry. Prefer support-free features, avoid unsupported roofs over critical fit surfaces, and inspect overhangs, bridges, mounting features and holes in the slicer preview. Where fit is uncertain, print a small coupon or short test section first and adjust the relevant clearance based on the actual material and print orientation.

The vise interface and upper bracket are fit prototypes. Physical fit, load capacity, thermal suitability and durability remain unverified.

## Reference material and measurements

The local `private/` directory contains source photographs, a raw STL and manufacturer reference material. It is intentionally excluded from commits. Its contents are local and are not included in the repository. The raw STL depicts the vise with a Festo device held between its jaws. Its scale and dimensional accuracy have not been verified.

If a scan is used, first create a dimensioned schematic from measured features. Use the scan only for visual comparison and alignment, not directly as construction geometry, a Boolean operand, a projection, an offset or a mating surface. Verify the schematic against both the scan and the physical device.

Before finalizing the assembly and its fit, establish:

- Vise clamping depth, intended orientation and any remaining details needed to verify the schematic against the physical vise.
- iqInterface mounting features, exact connector positions and cable clearances.
- Available space at the jaw end for sliding in the upper bracket, plus connector and cable access.
- J-Link Classic case dimensions and profile, plus USB and target cable clearance.
- DPS-150 physical housing and switch dimensions, clamp clearance, insert fit, cable routing and ventilation needs.

## Current status

The iqInterface mounting plate is largely designed as a U-shaped fit prototype. It includes the four vise-slot feet, the recessed front area, DIN-rail mounting holes and cable-tie strips. The schematic vise, rail and iqInterface references are assembled for layout. The first printed foot coupon was too loose in the vise for bonding. The tighter revision awaits a fit test and slicer validation of the full plate.

The outer rail pair on the J-Link deck guides the power-supply bracket. The inner rail pair guides the debugger frame. The dovetail joints await physical fit tests.

The upper power-supply bracket now carries the scan-derived DPS-150 reference, two full-length removable side clamps, four blind M3 insert bores, four side cable-tie strips and a front cable-tie eye. The right clamp has a dedicated power-button opening; the left clamp is closed. OpenSCAD rendered the updated right clamp as a simple solid and generated the assembly previews. Physical fit, insert retention, button accessibility, display motion and cooling remain to be tested.

OpenSCAD collision checks found no interference between the inner rails and the debugger frame at the seated position or at 5, 20 and 45 mm of withdrawal. The debugger insertion path cleared the frame and inner rails in the model. Fit on printed parts, cable access and axial retention still need physical checks.

The full base and foot coupon have been rendered with OpenSCAD. The exported foot-coupon STL was checked as one connected closed mesh with no non-manifold edges. These digital checks do not verify physical fit, load capacity, bonding or support removal. The remaining fit, mounting, material and slicer checks are described below.

## Model organization and assembly

Open [`assembly.scad`](assembly.scad) for the combined layout. The default view shows the vise, base, DIN rail, iqInterface, J-Link bracket, slide-in frame, debugger, power-supply bracket, DPS-150, side clamps and fasteners. Set `show_power_supply_plate = false` to hide the top bracket and its clamping hardware, or `show_dps150 = false` to hide the device reference. Toggle `show_dps150_clamps` and `show_dps150_clamp_hardware` independently. Both upper brackets, frame, debugger and DPS-150 move together with `stack_slide` toward the fixed jaw and `stack_lift` upward. Coordinates are in millimeters, with X along the jaws, Y along the spindle and Z vertical.

![Power-supply bracket and slide-in frame shown in red on the blue J-Link bracket](docs/power_supply_assembly.png)

- [`models/vise_reference.scad`](models/vise_reference.scad): schematic vise reference; its geometry and assumptions are described below.
- [`models/jlink_reference.scad`](models/jlink_reference.scad): a 102.5 × 53 × 27.5 mm J-Link PLUS Classic reference with the STEP-derived crown and connector recesses and optional plug and cable exit envelopes. Its origin is at the center of the underside and its length runs along Y.
- [`models/din_rail_reference.scad`](models/din_rail_reference.scad): a schematic 52 mm long metal TH 35/7.5 rail, centered crosswise on the base plate in the assembly; see the rail notes below.
- [`models/iqinterface_reference.scad`](models/iqinterface_reference.scad): a schematic housing and connector markers using the user-measured 125 × 70 × 40 mm housing dimensions. The origin is at the center of the underside; length runs along local Y and width along local X. Connector details and rail mounting remain provisional.
- [`models/plates/base_plate.scad`](models/plates/base_plate.scad): preliminary base with the shared U-profile, four vise-slot inserts and the DIN-rail mounting holes.
- [`models/plates/jlink_plate.scad`](models/plates/jlink_plate.scad): upper U-bracket with a continuous deck, two closed M12 slots, a rear-opening USB-B slot and two side strips for cable ties.
- [`models/plates/jlink_frame.scad`](models/plates/jlink_frame.scad) models the open-bottom debugger frame and a short fit coupon.
- [`models/plates/power_supply_plate.scad`](models/plates/power_supply_plate.scad): transparent single-material U-bracket with two side slots, four side cable-tie strips, one front deck cable-tie eye, four blind M3 insert bores and two lower dovetail grooves.
- [`models/dps150_reference.scad`](models/dps150_reference.scad): scan-derived DPS-150 housing with parametric folding display and schematic ports and power button.
- [`models/plates/dps150_clamp.scad`](models/plates/dps150_clamp.scad): two full-length removable clamps, recessed M3 screws, rounded contact geometry and a right-only power-button slot. Separate print modes and a section fit coupon are included.

Use the device references for layout and measure the actual equipment before committing to the mounting positions.

### J-Link upper bracket

**Current two-material print with inner rails** · [Bambu Studio project](output/print/jlink_2material.3mf) · [Print guide, material assignments and fit coupons](docs/jlink_print.md)

The project loads the bracket as one object with an opaque PETG body and two clear PETG regions. Bambu Studio 02.09.02.65 sliced it without warnings using the X2D profile, two standard 0.4 mm nozzles, 0.20 mm layers and supports disabled. The estimate with the prime tower is **7 h 45 min** and **109.9 g opaque PETG + 47.5 g clear PETG**.

The [complete STL](output/print/jlink_plate.stl) and the separate [body STL](output/print/jlink_body.stl) represent the earlier revision without inner rails. Use the current 3MF project for the slide-in frame connection.

![Seated brackets with matching rear corner radii](docs/dovetail_assembly.png)

Both brackets use a 120.3 × 96.8 mm U-profile, with 11.6 mm side walls, an 8 mm roof, square outer roof edges, R5 inner roof transitions and R2 outer rear corners. The upper bracket is 60 mm tall and seats on the lower roof. Its roof underside is 52 mm above the lower roof, leaving 4.1 mm above the schematic iqInterface.

The front face of the J-Link, the upper profile and the lower roof align at Y = −20.6 mm. The J-Link extends 5.7 mm beyond the upper roof at the spindle end. Its 20-pin ribbon exits toward the fixed jaw and USB exits toward the spindle. Set `show_jlink_cable_clearance = true` to see the provisional exit envelopes.

The M12 Master socket (+X) and Device plug (−X) each have a **22.5 mm (Y) × 18 mm (Z)** closed slot through the 11.6 mm wall. Two 4.5 mm straight sides parallel to Y join the R9 semicircular ends. The overall dimensions add 50% along Y and 20% along Z to the schematic 15 mm diameter. Both centers sit 24 mm from the front edge and 27.9 mm above the lower roof. Verify the assumed port height of 20 mm above the housing underside on the actual device. Seat the bracket before connecting the cables and unplug them before sliding it off.

The Master side (+X) has a **77.25 mm (Y) × 28 mm (Z) LED window** with R14 ends, flush with both faces of the 11.6 mm wall. The clear material extends 5 mm beyond the front, top and bottom of the M12 slot (`m12_window_width`). The window starts 7.75 mm from the front edge and ends at 85 mm, leaving a 5 mm gap (`rs232_window_gap`) to the near edge of the schematic RS-232 plug at 90 mm. Verify that edge and LED visibility on the actual device. The USB/Device side (−X) has a plain slot. [Master side](docs/jlink_assembly.png) · [USB side](docs/dovetail_assembly.png)

The USB-B cable enters through a separate **open-ended slot** in the Device wall (−X). It opens toward the spindle (+Y) and extends 17.5 mm from the rear edge, including its R9 end. The slot matches the M12 slot height and is 5 mm shorter (`usb_depth_reduction`). The 18 mm height leaves about 5 mm above and below the measured 8 mm cable end when centered in the straight section. The slot center is 27.9 mm above the lower roof. A 5 mm clear U-shaped rim follows the slot through the full wall thickness and ends flush at the rounded rear edge. The Device M12 slot retains its opaque surround. The USB-B socket marker is schematic, centered 3.2 mm beyond the bracket. Check the actual plug housing and strain relief before printing the full part.

![USB-B access with a clear U-shaped rim and the separate M12 Device slot](docs/usb_access.png)

For the bracket and port coupons, `material_part="both"` previews both materials. Use `"body"` and `"windows"` separately for a two-material print. On the full bracket, `"windows"` contains the Master window and the USB rim. Import both parts together in Bambu Studio as one object, preserving their common origin. Assign opaque PETG to the body and compatible transparent PETG to the clear regions for the first trial. Keep the clear regions at their modeled heights and print them with the body.

The continuous 8 mm deck carries two 3 mm high rails along its outer edges. The deck surface sits 60 mm above the joint and the rail tops reach 63 mm. Both rails belong to the opaque body. Inspect the first layers at the tapered tips in the +Y print orientation. The [slide-in J-Link frame](#j-link-slide-in-frame) sits between the rails as a separate part.

The two cable-tie strips below the windows use the same `cable_tie_strip` geometry as the base. Each strip runs the full 96.8 mm wall length, projects 5.5 mm outward and has six half-oval openings measuring up to 3.5 × 12 mm. The overall width across the strips is 131.3 mm. The strips sit 4.6 to 12.6 mm above the lower roof, leaving 1.3 mm above the groove tops and 1.3 mm below the clear regions. [Upper bracket with side strips](docs/jlink_side_strips.png)

The upper bracket defaults to `export_mode="print"`, with the square front face on the build plate. The U-section is supported from the first layer and the rear corner rounds narrow toward the last layers. For the Bambu Lab X2D, a starting coupon setup is PETG with a 0.4 mm nozzle, the `Generic PETG @BBL X2D 0.4 nozzle` filament preset and the `0.20mm Standard @BBL X2D` process preset. In Bambu Studio, use `Preview` with `Enable support` off first. Inspect the first layer, the continuous wall perimeters, the rear rounds and the upper arcs of the M12 slots.

Use `export_mode="tie_coupon"` in the upper bracket file to test a single strip opening with +Y upward. Inspect the first layers at the R2 ends and the rounded overhangs in `Preview`. Clear any support residue before threading a 4 × 1.5 mm tie. Check tip clearance and confirm the routed cables leave the windows and sliding joint accessible.

Use `export_mode="m12_coupon"` to test both cable ends in the same print orientation. The short coupon keeps the 5 mm margin around the slot and omits the extension toward the RS-232 plug. In `Preview`, check the filament assignment, continuity at the material boundary and overhangs at the top of the slot. Check the printed band for separation, sag and visibility through the full thickness. The translucent preview color only identifies the material. The printed window may appear cloudy. Test insertion and coupling rotation with both cables. Adjust `m12_cable_diameter` to the largest measured coupling and tune `m12_extra_y` and `m12_extra_z` if needed. Check tightening access and cable bends on the seated assembly.

Use `export_mode="usb_coupon"` for a short section of the rear wall with the slot opening upward. In `Preview`, check the two clear arms, the R2 corner and the material boundary with supports off. Test insertion and removal with the actual USB-B cable, including finger clearance. Recheck both coupons after changes to the shared slot dimensions. Adjust `usb_window_width` independently for the transparent border. Check the bond and visibility through the rim.

### J-Link slide-in frame

Slide the unplugged debugger **USB-B end first** through the front opening at the fixed jaw, along +Y toward the spindle. The debugger slides directly on the blue deck, and a 1 mm chamfer guides it into the U-bracket. Align the 20-pin connector face with the front edge of the blue deck. The rear opening lets the case extend past the frame and leaves the USB-B connector accessible. Disconnect both cables before pulling the debugger out toward the jaw.

![Debugger front aligned with the blue deck in the red open-bottom frame](docs/jlink_frame.png)

The [frame](models/plates/jlink_frame.scad) follows the straight sides, R2 shoulders and R102.0714 crown of the [debugger reference](models/jlink_reference.scad). Its constant section clears the recessed case seam and rounded ends throughout insertion. The bottom is open, bringing the frame feet and case underside to the same elevation. The initial `case_clearance` is **0.4 mm per side and above the crown**.

| Dimension | Nominal value |
| --- | --- |
| Side walls and crown | 8.12 mm, 70% of the 11.6 mm U-bracket wall thickness |
| Guide width × height at center | 53.8 × 27.9 mm |
| Outer width × length × height | 73.8 × 50 × 36.02 mm across the reinforced feet |
| Frame front relative to the deck front | 46.8 mm back |
| Debugger extension beyond the deck rear | 5.7 mm with the front flush |
| Clearance below the power-supply deck | 4.1 mm, matching the clearance above the iqInterface |

The frame's rear face is flush with the rear edge of the blue deck. The frame and case rest on the deck at Z = 118 mm. The guide is open at both ends, so the flush position is set by aligning the front faces. The rails constrain sideways and upward motion of the frame. The frame and debugger can slide along Y. [Rear view with USB-B access](docs/jlink_frame_usb.png)

Slide the empty frame from the fixed jaw toward the spindle onto the two inner dovetail rails, then insert the debugger. The inner rails span the rear 50 mm of the deck at X = ±31.9 mm. They use the shared 3 mm high profile with 0.30 mm clearance per flank and above each head. The frame feet widen outward to 10 mm, leaving 2.1 mm beside each flank along the straight guide. The 45° rise at the rail tips supports printing the blue bracket front-end down.

![Debugger frame partially withdrawn from its inner dovetail rails](docs/jlink_frame_rails.png)

In `assembly.scad`, the default `jlink_withdrawal = 0` aligns the debugger with the deck front. Set `show_power_supply_plate = false` for the exposed view. To inspect the inner rails, hide the debugger with `show_jlink = false` and withdraw the frame with `jlink_frame_slide = 29`. In the separate frame file, `export_mode="preview"` shows the debugger at the selected `withdrawal`.

Use one transparent filament throughout for LED visibility. Start with clear PETG, a 0.4 mm nozzle, `Generic PETG @BBL X2D 0.4 nozzle` and `0.20mm Standard @BBL X2D`. Pair the 16 mm frame `export_mode="coupon"` with `export_mode="frame_rail_coupon"` in the blue bracket file. Print the pair in the intended materials and check both grooves for binding, lift and play. Tune `slide_clearance_x` and `slide_clearance_z` for the grooves. Check the case fit and LED visibility separately. Changing `case_clearance` also changes the position of the rail pair, so regenerate both parts with the new setting.

Use `export_mode="print"` for the full frame with the rear face on the bed and the entry facing up. This orientation keeps the curved roof vertical during printing. Start with `Enable support` off. Inspect the first-layer opening, continuous inner perimeters and the final 45° chamfer relative to the bed in Bambu Studio `Preview`. Verify full travel, plug clearance, LED visibility with the top bracket installed and the gap under its deck. The frame and power-supply bracket temporarily use solid red in OpenSCAD for visual separation.

### Power supply bracket

![Red power-supply U-profile with matching side slots and lower dovetail grooves](docs/power_supply_plate.png)

Each side wall has a **72 × 10 mm through-slot** with R5 ends, centered along Y. The slot centerline follows the highest point of the J-Link case lid, 27.5 mm above the blue deck (assembly Z = 145.5 mm). Each end leaves 12.4 mm of wall. The upper edge clears the start of the inner deck fillet by 2.62 mm. Adjust `side_slot_length`, `side_slot_height` and `side_slot_z` in the bracket file. The slide-in frame covers part of the view through the rear half of each slot.

The bracket shares the J-Link deck center and sits flush with its front and rear edges. With the stack seated, its feet start at Z = 118 mm and the deck top reaches Z = 166.12 mm (the eye reaches Z = 170.62 mm). The deck underside is at Z = 158.12 mm, leaving **4.1 mm** above the frame crown at Z = 154.02 mm. This matches the nominal gap between the top of the iqInterface and the underside of the blue deck.

The profile measures **120.3 × 96.8 × 48.12 mm** (X × Y × Z), or 131.3 mm wide across the side strips and 52.62 mm high including the eye. Its 40.12 mm internal height is the 36.02 mm frame height plus the 4.1 mm clearance. It shares the J-Link bracket's 11.6 mm walls, 8 mm deck, R5 inside transitions and R2 rear corners.

Each side wall carries two 96.8 mm cable-tie strips with vertically aligned openings. All four strips share the J-Link bracket profile. Each is 8 mm high, projects 5.5 mm outward and has six half-oval 3.5 × 12 mm openings. Measured from the blue deck, the lower pair spans 4.6–12.6 mm and the upper pair spans 36.31–44.31 mm. The upper strips sit midway between the slot tops and the clamp seating plane, with 3.81 mm clearance on each side. The overall width stays at 131.3 mm.

A single 18 × 8.5 mm segment of the narrow strip is placed on the front edge, centered at X = 9.25 mm between the modeled right banana terminal and knob recess. The eye is tipped 90 degrees from the previous upright orientation: it rises 4.5 mm above the deck, and the 12 mm wide × 2.5 mm high half-oval tunnel runs horizontally along Y with its straight edge resting on the deck. The solid deck forms the tunnel floor; there is no through-hole in the deck. Its 4 mm root embeds in the roof. The 18 × 8.5 mm footprint remains within the original deck edge, preserving the front-face print orientation. The eye is 4.4 mm forward of the nominal housing front. Check actual terminal, cable and knob clearances before printing. The two lower grooves engage the outer J-Link deck rails.

Set `power_supply_slide = 38` in `assembly.scad` to withdraw only the transparent bracket by 38 mm toward the fixed jaw. Zero seats it flush.

![Power supply bracket partly withdrawn along the two J-Link deck rails](docs/power_supply_slide.png)

Assign **one transparent filament** to the entire bracket in Bambu Studio, including the deck, walls, tie strips, tie eye and groove flanks. Use the same filament for the fit coupons. The OpenSCAD preview temporarily uses solid red. Check light transmission on a printed sample at full wall thickness. Transparent PETG is a trial option pending material selection.

Use `export_mode="assembly"` for the upright part or `"print"` for the square front face on the bed with +Y upward. Start with the X2D PETG coupon settings above and `Enable support` off. Inspect the first layer, groove flanks, rounded tie openings on both rows and rear corners in `Preview`. Check the closing arcs at the rear ends of both side slots for unsupported layers or sagging. Use `export_mode="tie_coupon"` in `jlink_plate.scad` for the shared side strips and in `power_supply_plate.scad` for the front eye. Check that the intended ties thread freely with the clamps seated. Use the dovetail coupons below to check sliding fit. The physical supply fit and retention remain unverified.

### FNIRSI DPS-150 reference and placement

![DPS-150 centered on the upper U-bracket](docs/dps150_assembly.png)

[Parametric reference](models/dps150_reference.scad) reconstructed from the user scans `Fused_dsp_150_closed_display2.stl` and `Fused_dps_150_open_display.stl`. The open scan captures the upper bevel and panel; the closed scan corroborates the body width but is incomplete at the front. The raw scans remain in the user's scan directory and are not dependencies of the SCAD model.

| Parameter | Scan-derived fit |
| --- | ---: |
| Housing width / depth (without terminals) | 107.0 / 71.0 mm |
| Housing height / nominal plan corner radius | 25.0 / 8.0 mm |
| Display width / length / thickness | 83.5 / 50.5 / 5.0 mm |
| Hinge center from front / housing base | 17.0 / 23.5 mm |
| Open scan angle | approximately 63.4 degrees |

The independently oriented scan projections give an approximately 107 mm wide shell, a 71 mm depth between the front and back faces, and a rounded upper transition. The side profile is fitted using a sequence of section offsets, not a generic 45-degree chamfer. The same taper on the other edges, plan radii, recess and hinge fitting are approximations; the lower bevel is deliberately omitted. The reflective banana terminals, control details, screen graphics and rubber feet are not accurately captured (feet omitted). Verify fit-critical surfaces, hinge location and clearance on the physical supply before finalizing clamps.

The assembly centers the reference **housing** in X and Y on the upper U-profile, with the base at the deck top. The nominal housing gaps are 6.65 mm per side and 12.9 mm at the front and rear. The banana terminals are excluded from centering. The reference moves with `power_supply_slide`, `stack_slide` and `stack_lift`. Set `display_angle` to 0 for closed, 63.4 for the scan pose or 90 for fully open. Set `show_dps150_display_sweep = true` to preview a padded movement envelope for checking the side clamps. The two removable clamps described below have been designed; physical fit remains unverified.

### DPS-150 removable side clamps

![DPS-150 side clamps and M3 fasteners](docs/dps150_clamps.png)

[Clamp source](models/plates/dps150_clamp.scad) — one continuous removable clamp per side over the entire 96.8 mm bracket length. Its outer plan contour uses the shared U-bracket outline with square front corners and R2 rear corners. The clamp follows the scan-derived upper housing shoulder with 0.35 mm lateral and vertical nominal clearance. The exposed upper outer shoulder is rounded R5, matching the shared U-bracket inner transition radius; the fitted inner shoulder is unchanged. Two 6.5 mm diameter access recesses allow the unchanged M3 screws to be installed from the top onto the original 4 mm bearing floors. The surrounding feet are 7.5 mm high, so the 3 mm socket heads sit 0.5 mm below their top surfaces. The lower rail ends have a continuous concave R8.35 mm relief following the nominal R8 housing corners with 0.35 mm clearance, tangent to the straight side rail. The rounded stops constrain longitudinal movement. Tighten the screws against the bracket, not against the electronics housing. The clamp lip stays at X = 45 mm or further from center, clear of the nominal 0–90° padded display movement envelope. A 38 × 18 mm horizontal capsule in the right clamp gives finger access to the side power button, centered 4.5 mm behind the deck center and 12 mm above the deck. The left clamp remains closed. The button marker location is estimated from the photo; verify actual housing fit, power access, hinge motion and cooling before use.

| Parameter | Value |
| --- | ---: |
| Clamp overall length along Y | 96.8 mm |
| Clamp upright height / raised foot height / screw-bearing floor | 28.8 / 7.5 / 4 mm |
| Screw axes | X = ±54.35 mm, Y = ±42 mm from deck center |
| Screw spacing per clamp | 84 mm |
| Screw clearance holes / head access recesses | 3.4 / 6.5 mm |
| Threaded inserts | 4 × ruthex RX-M3x5.7 |
| Blind insert bores from the upper wall face | 4.0 mm diameter × 7.0 mm depth |
| Proposed fasteners | 4 × M3 × 10 mm socket head screws |

The screw axes sit on the wall centerlines, leaving 3.8 mm of nominal radial plastic beside each bore. The nominal horizontal clearance between the clamps and the padded display sweep is at least 2.7 mm. Insert depth exceeds the 5.7 mm insert length by 1.3 mm; the 10 mm screw reaches 6 mm below the clamp foot. Based on the [ruthex RX series datasheet](https://www.igo3d.com/mediafiles/Sonstiges/Ruthex/ruthex_Datenblatt_RX-Serie.pdf), verify the exact insert type before installation. The screws and inserts in the assembly are schematic preview geometry, not printed components.

In the clamp file use `export_mode="print"` or `"right"` for the right clamp with the power-button opening, `"left"` for the mirrored closed clamp, `"pair"` for both distinct printable clamps, `"section_coupon"` for a shoulder-fit sample. The clamps print on their flat outer faces. In the power supply bracket use `export_mode="insert_coupon"` to test the blind hole with the selected filament and X2D orientation. Inspect the screw holes and the hook profile in Bambu Studio `Preview`, check screw engagement without bottoming and test retention before full assembly. Four screws, four inserts and two clamps are required. The cable-tie strips and front eye remain unchanged.

### Sliding dovetail joints

The base and the J-Link deck use the same rail profile. Test each joint with the actual filament pair and print orientations. The J-Link rails print with the tapered tips on the bed, while the base rails print with the opposite ends on the bed.

Two 96.8 mm rails run along Y above the lower side walls, with centers at X = ±53.35 mm. The rail section is 3 mm high with a 3.2 mm neck and a 5.2 mm head. The first 2 mm at the jaw end taper toward the tip. Both grooves run through the upper walls. The two brackets share a continuous R2 rear outer contour across the joint. Each rail is centered in the wall width available at the rounded rear face. With 0.30 mm horizontal clearance per flank and 0.30 mm above each head, the widest part of the groove leaves 1.9 mm of material on either side at that face. [Shared rail and groove dimensions](models/plates/stack_dovetail.scad)

Start with the upper bracket in front of the fixed jaw. Align the rear groove openings with the tapered rail tips and slide toward the spindle until the ends are flush. Allow about one bracket length for the approach and check the actual plugs and cable bends along the full travel. The joint constrains lift and lateral movement while allowing it to slide along Y.

![Assembled dovetail fit coupon with continuous rear corner radii](docs/dovetail_coupon.png)

The rail and groove profiles grow along the print axis in the default end-on orientations. Print both 28 mm coupons first in the intended material. The Bambu Lab X2D starting point is PETG with a 0.4 mm nozzle, `Generic PETG @BBL X2D 0.4 nozzle` and `0.20mm Standard @BBL X2D`. In Bambu Studio `Preview`, inspect the first layers at the rail ends and groove mouths and the continuity of the groove walls. Keep support contacts off the sliding faces. Test both tracks together and check for binding and play. Tune `slide_clearance_x` and `slide_clearance_z` on the upper coupon, then set the matching defaults in `stack_dovetail.scad` before printing the full parts. The short coupon checks the profile and spacing. Full-length straightness and fit need a separate check. [Coupon source](models/plates/stack_dovetail_coupon.scad) · [Lower coupon STL](output/fit/dovetail_coupon_lower.stl) · [Upper coupon STL](output/fit/dovetail_coupon_upper.stl)

### iqInterface reference

The modeled iqInterface has **13.55 mm side clearance** per side at the housing, **8.55 mm** at the modeled M12 connector tips and **4.1 mm** above the housing. The housing projects **28.2 mm** past the rear of the blue bracket. The six dimensioned views show the iqInterface installation and connector access on the deck revision before the inner rails. Port locations and clearance around mating plugs still need a physical check. [Dimensioned assembly drawing](docs/iqinterface_bracket_dimensions.png)

The measured 125 × 70 × 40 mm housing is shown with its long axis perpendicular to the rail and rotated 180 degrees about the vertical axis from the reference file's default orientation. Its front short edge is aligned with the front edge of the U-profile top; its rear end projects 28.2 mm beyond the back of the U-profile. The rail center is positioned 35 mm along Y from the M12 Master socket center, toward the middle of the housing, according to the user's measurement. The housing center is consequently 3.5 mm behind the rail center. The user measured 7.9 mm from the rail's flat mounting surface to the housing back. The reference places the back at that height; with the nominal 7.5 mm rail height, this leaves a 0.4 mm gap above its outermost lips. The actual DIN-rail adapter and its engagement are not modeled, and connector locations remain provisional. Do not use this schematic to establish clearances or attachment. Check connector access, cable bends and the vise handle after measurement.

The [manufacturer's datasheet](https://iq2-development.de/media/pages/produkte/hardware/iqinterface/c47d1b308d-1677590750/datenblatt-iqinterface-deutsch-version-v1.2-stand-03-2020-1.pdf) identifies M12 Master and Device connections, power/I/O, Ethernet, SUB-D and USB. The user's photographs show the M12 ports, power/I/O connector, SUB-D plug and USB-B socket; their exact positions and shapes remain schematic. Ethernet is disabled by default because it is not visible in these photographs and configurations vary; enable `show_ethernet` in the reference module only if the physical unit has it. No cable or mating plug clearance is represented. The datasheet does not provide a dimensioned housing drawing. Measure the actual ports and mounting hardware before using them for fit or attachment design.

The user measured 24 mm from the nearest short housing edge to the center of each M12 Device and Master connector, along the housing length. These measurements are modeled as `device_m12_end_distance` and `master_m12_end_distance`; the connector heights remain provisional.

### Base plate fit prototype

The two side walls carry four rounded feet for the nominal 12 × 59.5 mm vise slots. The first printed coupon used 10.8 × 58.3 mm feet with 0.6 mm nominal clearance per side and end. The feet sat too loosely for bonding, so the next trial uses 11.6 × 59.1 mm feet with 0.2 mm nominal clearance per side and end. The feet enter the vise base by 8 mm and their center spacing is 72.9 mm along each side. The side walls and their front transitions match the 11.6 mm foot width. The roof follows the wall outline and the cable-tie strips follow the wall faces. The base and coupons take their default clearance from `vise_foot_glue_clearance()` in `base_plate.scad`. A separate longitudinal datum locates the front edge and mounting holes. Slot symmetry, the revised fit and bond strength still need physical checks.

The top is 8 mm thick and its underside is at Z=50 mm, 2 mm above the schematic's provisional spindle support. Jaw heights, support height, spindle movement, access to the vise and the required device clearance are unverified. Confirm the full vise travel and physical clearance before relying on this layout; this plate currently covers the space above the jaws.

The entire top and both side walls stop 45 mm from the fixed-jaw end; the two front slot inserts extend into that region. Both rear side wall sections and all four inserts remain. The depth is provisional, not a measurement; adjust `cutout_depth` in `base_plate()` if needed.

The revised foot coupon uses the same foot geometry and spacing as the base model, with a straight 11.6 mm connecting wall. The print envelope is 11.6 × 20 × 132 mm. Negative assembly Y points upward, as on the full base. Its narrow rear contact area may need a brim. Inspect the first layers, rounded ends and support contacts in Bambu Studio, then remove any residue from the fit surfaces before testing. [OpenSCAD source](models/plates/feet_fit_coupon.scad) · [Print STL](output/fit/feet_fit_coupon.stl)

The U-profile uses 2 mm rounded rear outer plan corners and 5 mm concave inside transitions between the side walls and top. The outer roof edges and front vertical corners are square. Each front foot has a 10 mm radius transition from its exposed top into the wall. Confirm the remaining guide clearance against the physical vise. Inspect first layers, rounded transitions and overhangs in Bambu Studio.

Each outer side wall has an 8 mm high outward-projecting cable-tie strip with six openings. The free outer corners at both ends have a 2 mm radius; the user-facing tie openings and their outer material remain unchanged. The strip tops are at the schematic jaw-top height, Z=41.6 mm with the assumed 10 mm base, 13 mm guide and 18.6 mm jaws. The jaw height's reference surface has not been verified physically. The strips extend 5.5 mm beyond the outer side walls. Each opening is the outside half of a 7 × 12 mm oval: 3.5 mm across at its widest and 12 mm along the strip, with its straight inner edge directly against the side wall, a curved outer edge, and 2 mm of material outside it. The user's 4 × 1.5 mm ties must pass through with their 1.5 mm thickness across the 3.5 mm opening and their 4 mm width along its length; verify the tie tip and the actual printed hole. In the intended print orientation the rounded upper ends form overhangs; use supports as needed and inspect the layer preview. The slot dimensions, wall margins and count are parameterized; test `export_mode="tie_coupon"` before the full part. Remove support residue before threading the ties.

Both front inserts rise to 3 mm below the top of the schematic's raised guide. With the assumed 10 mm base and 13 mm guide height, their top is Z=20 mm: 10 mm above the base surface. The guide height and its reference surface must be verified on the physical vise. The rear inserts remain flush with the base surface.

At the spindle end the top and side walls extend to the rear edge of the schematic vise base (Y = 76.2 mm with the default 152.4 mm base length). The spindle and handle extend beyond this edge. Check their actual dimensions and movement before relying on the fit.

### DIN rail reference

The assembly places a separate, simplified metal rail reference across the plate, centered along X and positioned along Y relative to the M12 Master socket. The rail is 52 mm long along X. The TH 35/7.5 reference profile uses 35 mm overall width, 7.5 mm height, 27 mm web width and 1 mm sheet thickness, based on the [Phoenix Contact NS 35/7.5 dimensional drawing](https://www.phoenixcontact.com/en-us/products/din-rail-ns-35-75-perf-1000mm-0807012?type=pdf). Bend radii are simplified. Two 15 × 6.2 mm slots at 25 mm pitch illustrate the cited manufacturer's perforation, but their phase relative to the ends of the user's cut piece is unknown and may differ. Measure the actual rail, holes and intended cut position before using the reference for locating fasteners.

The base has two 5.6 mm nominal through bores for the user's ruthex RX-M4x8.1 heat-set inserts, 25 mm center-to-center along the rail. In the default layout their centers are at X = ±12.5, Y = 38.4 mm. The rail slot phase is schematic, so measure the actual cut rail before installing the inserts. The full 8 mm thick top is pierced as requested: the 8.1 mm insert is 0.1 mm longer than the plate and may protrude below the roof when installed flush with the top. Check the actual insert length, the underside, screw length, spindle clearance and fit before assembly. These are through holes, not 9.1 mm blind pockets.

Print `export_mode="insert_coupon"` with the intended plate material and settings before the full part. The coupon has the same 8 mm thickness and pair of through bores, oriented as in the full-part print. Install actual inserts from the rail-mating face, check alignment with the real rail, protrusion, screw engagement, pull-out and cracking, then adjust `default_rail_insert_bore` if necessary. Material, nozzle and layer height have not yet been selected. The metal rail model is a reference, not an FDM part; screws are not yet modeled. The assembly's `rail_position` and the standalone default hole position must remain synchronized when the layout changes.

The standalone base file defaults to `export_mode="print"`: the rear end of the U-profile faces the build plate, and negative assembly Y points upward, matching the indicated print direction. The cable-tie slots have rounded overhangs and may require supports. Inspect the horizontal M4 insert bores, rounded transitions, front inserts and first layers on the rear edge in the target slicer. Keep supports away from mating surfaces where practical and remove residue before checking fit. `export_mode="print_top"` is an alternative orientation with the rail heads facing the build plate. It requires inspection of the long roof span and overhanging front inserts. `export_mode="assembly"` uses the vise coordinates. `coupon`, `insert_coupon` and `tie_coupon` are separate test pieces in the default print orientation. Use the OpenSCAD CLI to render each desired mode before STL export.

The target printer is the Bambu Lab X2D. Record the material, nozzle, layer height and process profile used for the next trial. Reuse the settings from the first coupon if possible so the two fits can be compared directly. Test the revised coupon dry in the front and rear slots on each side, checking seating depth and movement. Adjust `vise_foot_glue_clearance()` based on the result and the adhesive's requirements. Check the full prototype dry before bonding to verify that all four feet seat together. In Bambu Studio `Preview`, inspect the first layer, wall continuity, foot perimeters, transitions, overhangs and bridges.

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
