# J-Link bracket · two-material print

Open [jlink_2material.3mf](../output/print/jlink_2material.3mf) as a **project** in Bambu Studio. The plate contains one bracket with two registered parts. The separate power-supply bracket and the vise base are outside this print. The project is editable and contains no sliced toolpaths.

![J-Link bracket with the Master window, cable-tie strip and deck rails](jlink_side_strips.png)

## Material assignment

| Part in Objects | Trial filament | Features |
| --- | --- | --- |
| 1 · Body | Opaque PETG | Deck, upper rails, lower grooves, walls, tie strips and the surround of the Device M12 slot |
| 2 · Windows | Compatible clear PETG | Elongated LED window around the Master M12 slot and U-shaped rim around the USB-B opening on the opposite wall |

The two clear regions belong to one part. The light blue preview identifies clear filament. Use the actual spool profiles and check the filament-to-nozzle mapping before printing. Both materials must bond across the full 11.6 mm wall thickness. Test LED visibility through the printed material, which may look cloudy even at full density.

## Start with the coupons

| Test | Bambu Studio project | STL alternative | Physical check |
| --- | --- | --- | --- |
| M12 | [Master window](../output/fit/jlink_m12_2material.3mf) | [Body](../output/fit/jlink_m12_body.stl) + [window](../output/fit/jlink_m12_windows.stl) | Pass both couplings through the 22.5 × 18 mm slot and rotate the nuts. Check bonding, sag and light transmission. The coupon omits the long LED extension. |
| USB-B | [Open rim](../output/fit/jlink_usb_2material.3mf) | [Body](../output/fit/jlink_usb_body.stl) + [rim](../output/fit/jlink_usb_windows.stl) | Insert and remove the cable. Check the two clear arms, the rounded end, finger access and strain relief. |
| Cable tie | Opaque PETG only | [Single opening](../output/fit/jlink_tie_coupon.stl) | Thread the tip and body of a 4 × 1.5 mm tie. |

Use the same spools and orientation for the coupons and full bracket. If a coupling binds, measure its widest point and review `m12_cable_diameter`, `m12_extra_y` and `m12_extra_z` in [jlink_plate.scad](../models/plates/jlink_plate.scad). The USB slot shares the M12 height and uses `usb_depth_reduction` for depth. Retest both openings after changing shared dimensions. Check both sliding joints with the [dovetail coupons](../models/plates/stack_dovetail_coupon.scad) before committing to a full print.

## Slice and inspect

1. Select the Bambu Lab X2D with two standard 0.4 mm nozzles and the **Textured PEI Plate**. The project starts with `0.20mm Standard @BBL X2D` and two copies of `Generic PETG @BBL X2D 0.4 nozzle`. Confirm that these settings suit the installed hardware and both spools.
2. Keep the square front face on the bed with assembly +Y pointing up. The full print measures **131.3 × 63 × 96.8 mm** in printer X × Y × Z. Leave **Enable support** off for the first slice. Keep the **Prime tower** enabled and disable flushing into the part and its infill.
3. Check **Sparse infill density** at 15% for the body and 100% for the windows. Use **Slice plate**, then inspect **Preview** by filament. The first layer should contain only the opaque body. The Master window starts 7.75 mm above the bed and ends at 85 mm. The USB rim starts at 74.3 mm and reaches the last layer at 96.8 mm. Both coupon windows start at 4 mm.
4. Inspect the first-layer contact at the rail tips and groove mouths, the upper arcs of both M12 slots, the tie openings, the USB arms and the rear rounds. Check for gaps along the two material boundaries. If the coupons sag, tune cooling and overhang speed first. Keep any local support away from the sliding surfaces and remove residue before testing.
5. Test the sliding fit before connecting cables. Check the alignment of the actual LEDs and ports and unplug cables before sliding the bracket off. The continuous deck has no debugger mounting holes. Debugger retention is still pending.

## Manual STL import

Select [jlink_body.stl](../output/print/jlink_body.stl) and [jlink_windows.stl](../output/print/jlink_windows.stl) together and load them as **one object with multiple parts**. Preserve their shared origin and assign the two filaments as shown above. Move and arrange only the parent object. Dropping the window part independently onto the bed would lower it by 7.75 mm. Use the same procedure with each coupon pair.

The [complete STL](../output/print/jlink_plate.stl) fills both window regions with the body material. Use it alone for a single-material prototype. Adding it to the two-part project would duplicate the geometry.

## Digital checks

OpenSCAD 2021.01 rendered the bracket and coupons before binary STL export. All eight STLs have closed, consistently oriented meshes with no degenerate triangles. The full window STL contains two separate shells. The combined STL and the sum of the two material sections agree within 0.001 mm² across 484 layer midplanes. The three projects preserve the STL triangles and relative positions to within 0.0001 mm.

Bambu Studio 02.09.02.65 sliced all three projects locally with both filaments and no reported warnings. The full bracket estimate is **7 h 40 min**, **108.9 g opaque PETG** and **47.5 g clear PETG**, including the prime tower. Recheck estimates after changing profiles or spool assignments. Material adhesion, LED visibility, mechanical fit and strength still require physical tests.
