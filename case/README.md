# Snap-together case

[![Case](https://github.com/romkey/waveshare-p4-camera/actions/workflows/case.yml/badge.svg)](https://github.com/romkey/waveshare-p4-camera/actions/workflows/case.yml)
[![OpenSCAD](https://img.shields.io/badge/OpenSCAD-source-F9D72C?logo=openscad&logoColor=black)](p4-camera-case.scad)
[![STL](https://img.shields.io/badge/STL-10%20parts-blue)](stl)
[![3MF](https://img.shields.io/badge/3MF-10%20parts-blue)](3mf)
[![Supports: none](https://img.shields.io/badge/supports-none-brightgreen)](#printing)

A case for the Waveshare ESP32-P4-Nano and Seeed Studio's
[OV5647-67 FOV camera module](https://www.seeedstudio.com/OV5647-67-FOV-IR-Camera-module-for-Raspberry-Pi-3B-4B-p-5483.html)
(SKU 114110129), with mounts for watching a 3D printer. The case, camera, magnets and leg all snap together. Only the
tilting head and the extrusion mount need screws.

| Case | On the leg | Tilting head |
| ---- | ---------- | ------------ |
| ![Case](images/assembly.png) | ![Case on the leg](images/assembly_leg.png) | ![Tilting head on the leg](images/assembly_tilt.png) |

> [!IMPORTANT]
> **This design has not been test-printed yet.** Waveshare publishes the Nano's outline and hole positions. The camera's
> hole and lens positions were measured from Seeed's to-scale product photo, and the heights of both boards are
> estimates. Print [`fit_test`](stl/fit_test.stl) first: it is just the camera holder, and takes very little
> plastic. If it needs adjusting, see [Adjusting the fit](#adjusting-the-fit).

## Choose a mount

Every set needs `shell` and `base`. The files are in [`stl/`](stl) and [`3mf/`](3mf).

| Mount | Also print | Hardware |
| ----- | ---------- | -------- |
| Magnets on the back | nothing | four 10×3 mm disc magnets |
| Fixed leg, about 22 cm to the lens | `head_fixed`, `leg`, `foot`, 2 × `coupler` | none |
| Tilting leg, about 24 cm to the lens | `shoe_tilt`, `head_tilt`, `leg`, `foot`, 2 × `coupler` | one M5×20 screw and nut |
| Taller leg, 14 cm more each | one more `leg` and `coupler` | none |
| 2020/2040 extrusion | `mount_plate` | two M5 screws and T-nuts |
| Magnets below or above the case | `mount_plate` | three 10×3 mm disc magnets |
| GoPro-style mount | `shoe_tilt` | one M5×20 screw and nut |

The foot also takes four magnets or four M4 countersunk screws. Use one or the other if the surface shakes, because the
leg is tall and light.

## Printing

- **Material:** PETG, or ABS/ASA inside a heated enclosure. PLA softens in a warm enclosure, and its snaps are brittle.
- **Supports:** none. The files are already in their print orientation.
- **Settings:** 0.2 mm layers and 3 or more walls. Use 4 walls for the leg and couplers.

## Assembly

![Exploded view](images/exploded.png)

1. Push the magnets into the pockets from outside until they click. To get one back out, push through the pin hole.
   Give them all the same polarity if you want to swap cases.
2. Plug the ribbon cable into the camera **before** fitting it. Focus is easier to set with the case still open.
3. Press the camera into the shell with its lens through the hole. The four pegs go through its holes, so it only fits
   one way round, and the clips snap over its edges.
4. Drop the Nano onto the base's four pegs, with Ethernet and USB-A over the long raised block.
5. Plug the ribbon into the Nano's **CAM** socket, the one nearer the USB-C port. Fold the spare cable loosely between
   the boards, without creasing it.
6. Lower the shell until all four tabs click. Remove the microSD card first if it sticks out.

To open the case, push the four tabs in through their windows with a small screwdriver. To remove a mount, lift its
tongue at the back and slide it off backwards.

### Which way is up

The ports are on the left and right, so both ends are free for mounts. With a Raspberry Pi–style module, the picture
is upright when the camera's cable socket is at the bottom. Both ends have the same rail: if your picture is upside down,
turn the case over and use the other one. Flipping the image in ESPHome instead
[breaks the colours](../README.md#flipping-the-image).

## Use in a 3D printer

- Keep the case out of the path of the toolhead, bed and gantry over their **whole** travel before starting a print.
- Ordinary neodymium magnets weaken permanently above about 80 °C. Keep them, and the electronics, away from the bed
  and hotend. Check the Nano's *Chip Temperature* sensor in Home Assistant.
- Sheet metal right behind the case weakens the Wi-Fi. If the signal is poor with the back magnets, use the plate or leg.

## Adjusting the fit

Open [`p4-camera-case.scad`](p4-camera-case.scad) in OpenSCAD and use the Customizer:

| Problem | Parameter |
| ------- | --------- |
| Camera loose, or clips will not close | `cam_t` (measure the camera's PCB) |
| Camera's holes do not fit over the pegs | `cam_peg_d`, or `cam_holes_x`/`cam_holes_y` in the source |
| Front presses on the camera's cable socket | `cam_standoff` |
| Nano's holes do not fit over the pegs | `nano_peg_d` |
| Magnets too tight or loose, or another size | `magnet_clearance`, `magnet_d`, `magnet_h` |
| Ribbon cable does not fit | `cable_space` |
| Rails or lip too tight or loose | `gap` |

## Building

You need OpenSCAD 2024 or later, for its Manifold backend.

```bash
make -j4
```

This rebuilds `stl/`, `3mf/` and `images/`. To check them:

```bash
pip install -r requirements.txt && make check
```

The [Case workflow](../.github/workflows/case.yml) runs the same check. It confirms that the assembled parts do not
overlap each other or simplified models of the boards, that every snap catches, that each part is a single watertight
body, and that the committed files match the source.
