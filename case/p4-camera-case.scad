// Snap-together case for the Waveshare ESP32-P4-Nano and the Seeed Studio
// OV5647-67 FOV camera module (SKU 114110129), with interchangeable mounts.
//
// Pick a part in the Customizer, or on the command line:
//   openscad -D 'part="shell"' -o shell.stl p4-camera-case.scad
// `make` in this directory builds everything.
//
// Coordinates (assembled case, looking at the lens):
//   origin  Nano PCB corner; x to the right, y up, z towards the viewer
//   y = 0   Ethernet / USB-A edge        y = 50  USB-C / buttons / microSD edge
//   In use the case is turned so that -x is up: the camera's cable edge is then
//   at the bottom, which is upright for Raspberry Pi style cameras.

/* [Part] */
part = "assembly"; // [assembly, assembly_leg, assembly_tilt, assembly_plate, exploded, shell, base, head_fixed, head_tilt, shoe_tilt, mount_plate, leg, coupler, foot, fit_test]

/* [Magnets] */
// Diameter of the snap-in disc magnets
magnet_d = 10;
// Thickness of the magnets
magnet_h = 3;
// Extra pocket diameter; raise it if the magnets will not go in
magnet_clearance = 0.2;

/* [Leg] */
// Length of one leg segment
leg_length = 140;
// Side of the square foot
foot_size = 90;

/* [Camera module] */
// Distance from the case front to the camera PCB; must clear its cable socket
cam_standoff = 4.6;
// Hole in the front for the lens
lens_hole_d = 20;
// Camera locating peg diameter (the module's holes are about 2.2)
cam_peg_d = 1.8;

// Camera PCB thickness; the clips take up about 0.1 less to 0.4 more
cam_t = 1.2;

/* [Fit] */
// Nano locating peg diameter
nano_peg_d = 2.3;
// Space between the Nano's top face and the case front, for the ribbon cable
cable_space = 24;
// Gap between sliding or mating printed parts, per side
gap = 0.2;

/* [Hidden] */
$fn = 48;
eps = 0.01;

// --- Waveshare ESP32-P4-Nano (from Waveshare's outline drawing) -------------
nano = 50;
nano_t = 1.6;
nano_hole = 2.45;           // hole centre to both edges
nano_under = 5;             // room below the PCB (solder pins, microSD slot)

// --- Seeed OV5647-67 (scaled from Seeed's to-scale product photo) -----------
cam_w = 24;                 // x, cable socket at the +x edge
cam_h = 25;                 // y
cam_holes_x = [1.95, 15.7];
cam_holes_y = [1.9, 23.1];
cam_lens = [8.5, 12.5];
cam_pos = [16.5, 22];       // centres the lens in x; lines the ribbon up with CAM

// --- Case -------------------------------------------------------------------
wall = 2.2;
face = 2.4;
base_t = 2.2;
side_x = 3;                 // space beside the PCB for the snap tabs
side_y = 0.6;
corner_r = 4;

pcb_bot = base_t + nano_under;
pcb_top = pcb_bot + nano_t;
face_in = pcb_top + cable_space;
total_z = face_in + face;

in_x0 = -side_x;  in_x1 = nano + side_x;
in_y0 = -side_y;  in_y1 = nano + side_y;
out_x0 = in_x0 - wall;  out_x1 = in_x1 + wall;
out_y0 = in_y0 - wall;  out_y1 = in_y1 + wall;

// Base-to-shell snap tabs
tab_y = [9.5, 40.5];
tab_w = 8;
tab_t = 1.3;
tab_hook = 1.0;
tab_z = 13;                 // underside of the hook

// Mounting rail: dovetail on both x walls, accessories slide on from the back
rail_y = nano / 2;
rail_neck = 9;
rail_top = 14;
rail_h = 4;
shoe_front = total_z - 2.8; // z where the shoe meets the stop
shoe_w = 22;
shoe_l = 18;
shoe_floor = rail_h + 0.3;
tongue_l = 30;
tongue_t = 1.6;
detent = 26.5;              // from the front end of the shoe

// Square sockets and the couplers that snap into them
post = 18;
sock = 12.35;
sock_d = 17.5;
plug = 12;
catch_d = 14;               // socket mouth to catch
catch_h = 0.8;

// ---------------------------------------------------------------- helpers ---
module rrect(x0, y0, x1, y1, r) {
  translate([x0 + r, y0 + r]) offset(r) square([x1 - x0 - 2 * r, y1 - y0 - 2 * r]);
}

module box(p0, p1) { translate(p0) cube(p1 - p0); }

// Pocket opening at z = 0, going up. Three small bumps at the mouth snap the
// magnet in.
module magnet_pocket() {
  r = (magnet_d + magnet_clearance) / 2;
  difference() {
    translate([0, 0, -eps]) cylinder(r = r, h = magnet_h + 0.3);
    for (a = [0, 120, 240]) rotate(a) translate([r + 0.75, 0, -1])
      cylinder(r1 = 1.05, r2 = 1.0, h = 1.5);
  }
  // Pin hole to push the magnet back out
  translate([0, 0, -eps]) cylinder(d = 2, h = 20);
}

// Square socket opening at z = 0, going up, with a catch window on each side
module socket() {
  s = sock / 2;
  translate([-s, -s, -eps]) cube([sock, sock, sock_d]);
  translate([0, 0, -eps]) hull() {
    translate([-s - 0.6, -s - 0.6, 0]) cube([sock + 1.2, sock + 1.2, eps]);
    translate([-s, -s, 0.6]) cube([sock, sock, eps]);
  }
  for (a = [0, 90]) rotate(a)
    translate([-post, -3, catch_d - 1.9]) cube([2 * post, 6, 3.8]);
}

module post_solid(h) {
  linear_extrude(h) offset(delta = 1.2, chamfer = true) square(post - 2.4, center = true);
}

// ------------------------------------------------------------------ shell ---
// Openings run to the shell's open back edge, so the board drops straight in
// and nothing needs support. [x0, x1, top z]
eth_cut = [5.2, 31.3, pcb_top + 15];
sd_cut = [5.5, 19.5, pcb_bot + 0.2];
usbc_cut = [18.3, 31.7, pcb_top + 6];
button_cut = [33.3, 45.2, pcb_top + 3.6];

module rail_2d(d = 0) {
  offset(delta = d)
    polygon([[-1, -rail_neck / 2], [0, -rail_neck / 2], [rail_h, -rail_top / 2],
             [rail_h, rail_top / 2], [0, rail_neck / 2], [-1, rail_neck / 2]]);
}

// On the x = 0 plane, pointing +x
module rail() {
  difference() {
    union() {
      translate([0, 0, base_t]) linear_extrude(shoe_front + 1 - base_t) rail_2d();
      hull() {              // stop
        translate([-1, -shoe_w / 2, shoe_front + 0.1])
          cube([1 + rail_h, shoe_w, total_z - shoe_front - 1.1]);
        translate([-1, -shoe_w / 2 + 1, shoe_front + 0.1])
          cube([1 + rail_h - 1, shoe_w - 2, total_z - shoe_front - 0.1]);
      }
    }
    // Notch for the accessory's detent
    translate([rail_h - 1.1, -10, shoe_front - detent - 1.3]) cube([5, 20, 2.6]);
    // Lead-in at the back
    translate([rail_h, 0, base_t]) rotate([0, 45, 0]) cube([1.6, 20, 1.6], center = true);
  }
}

module at_rails() {
  translate([out_x1, rail_y, 0]) children();
  translate([out_x0, rail_y, 0]) rotate(180) children();
}

module nano_holes() {
  for (x = [nano_hole, nano - nano_hole], y = [nano_hole, nano - nano_hole])
    translate([x, y, 0]) children();
}

// Presses the Nano down onto the base at its corners and takes its pegs
module hold_downs() {
  z0 = pcb_top + 0.15;
  difference() {
    for (sx = [0, 1], sy = [0, 1]) translate([sx * nano, sy * nano, 0])
      mirror([sx, 0, 0]) mirror([0, sy, 0]) translate([0, 0, z0]) {
        translate([nano_hole, nano_hole, 0]) cylinder(r = 2.3, h = face_in - z0 + eps);
        translate([-side_x - eps, -side_y - eps, 0])
          cube([side_x + nano_hole, side_y + nano_hole, face_in - z0 + eps]);
      }
    translate([0, 0, z0 - eps]) nano_holes() cylinder(d = nano_peg_d + 0.5, h = 3.2);
  }
}

// Camera posts and clips: z = 0 is the inside of the front, pointing to -z
module camera_mount() {
  for (x = cam_holes_x, y = cam_holes_y) translate([x, y, 0]) {
    translate([0, 0, -cam_standoff]) cylinder(d = 3.6, h = cam_standoff + eps);
    translate([0, 0, -cam_standoff - 1.0]) cylinder(d = cam_peg_d, h = 1.1);
    translate([0, 0, -cam_standoff - 1.6])
      cylinder(d1 = cam_peg_d - 0.7, d2 = cam_peg_d, h = 0.6 + eps);
  }
  // The sloped catch keeps pressure on PCBs of different thickness
  t = 1.0;
  s = cam_standoff;
  for (x = [cam_lens[0], 20.7], side = [0, 1])
    translate([x, side * cam_h, 0]) mirror([0, side, 0])
      rotate([90, 0, 90]) translate([0, 0, -2.5]) linear_extrude(5)
        polygon([[-0.15, 0.01], [-0.15, -s - cam_t + 0.15], [0.6, -s - cam_t - 0.45],
                 [0.6, -s - cam_t - 0.85], [-0.35, -s - cam_t - 2.4],
                 [-0.15 - t, -s - cam_t - 2.4], [-0.15 - t, -0.8], [-0.95 - t, 0.01]]);
}

module shell() {
  difference() {
    union() {
      difference() {
        hull() {
          translate([0, 0, base_t]) linear_extrude(total_z - base_t - 1)
            rrect(out_x0, out_y0, out_x1, out_y1, corner_r);
          translate([0, 0, base_t]) linear_extrude(total_z - base_t)
            rrect(out_x0 + 1, out_y0 + 1, out_x1 - 1, out_y1 - 1, corner_r - 1);
        }
        translate([0, 0, -eps]) linear_extrude(face_in + eps)
          rrect(in_x0, in_y0, in_x1, in_y1, 1.8);
        // Port openings
        box([eth_cut[0], out_y0 - 1, 0], [eth_cut[1], in_y0 + eps, eth_cut[2]]);
        for (c = [sd_cut, usbc_cut, button_cut])
          box([c[0], in_y1 - eps, 0], [c[1], out_y1 + 1, c[2]]);
        // Windows for the base's snap tabs
        for (y = tab_y)
          box([out_x0 - 1, y - tab_w / 2 - 0.3, tab_z - 0.1],
              [out_x1 + 1, y + tab_w / 2 + 0.3, tab_z + 3.6]);
      }
      hold_downs();
      at_rails() rail();
      translate([cam_pos[0], cam_pos[1], face_in]) camera_mount();
    }
    // Lens hole, flared so the rim stays out of the picture
    translate([cam_pos[0] + cam_lens[0], cam_pos[1] + cam_lens[1], face_in]) {
      translate([0, 0, -eps]) cylinder(d = lens_hole_d, h = face + 1, $fn = 96);
      translate([0, 0, 1.2]) cylinder(d1 = lens_hole_d, d2 = lens_hole_d + 2.6, h = 1.3, $fn = 96);
    }
    // Vents
    for (x = [10 : 5 : 40]) hull() for (y = [5, 17])
      translate([x, y, face_in - 1]) cylinder(d = 2.2, h = face + 2);
  }
}

// ------------------------------------------------------------------- base ---
magnet_xy = [for (x = [10.5, 39.5], y = [10.5, 39.5]) [x, y]];

module base() {
  lip_z = pcb_bot - 1.2;
  difference() {
    union() {
      hull() {
        translate([0, 0, 0.6]) linear_extrude(base_t - 0.6)
          rrect(out_x0, out_y0, out_x1, out_y1, corner_r);
        linear_extrude(base_t)
          rrect(out_x0 + 0.6, out_y0 + 0.6, out_x1 - 0.6, out_y1 - 0.6, corner_r - 0.6);
      }
      // Locating lip along the port sides
      for (y = [in_y0 + gap, in_y1 - gap - 1.2])
        box([4.5, y, base_t - eps], [nano - 4.5, y + 1.2, lip_z]);
      // Fill the shell's openings below each port
      box([eth_cut[0] + gap, out_y0, base_t - eps],
          [eth_cut[1] - gap, in_y0 + gap + eps, pcb_top - 0.4]);
      box([sd_cut[1] + gap, in_y1 - gap - eps, base_t - eps],
          [usbc_cut[1] - gap, out_y1, pcb_top - 2.8]);
      box([button_cut[0] + gap, in_y1 - gap - eps, base_t - eps],
          [button_cut[1] - gap, out_y1, pcb_top - 0.3]);
      // Nano posts and pegs
      nano_holes() {
        cylinder(r = 2.9, h = pcb_bot);
        cylinder(d = nano_peg_d, h = pcb_top + 1.8);
        translate([0, 0, pcb_top + 1.8 - eps])
          cylinder(d1 = nano_peg_d, d2 = nano_peg_d - 1, h = 0.7);
      }
      // Magnet bosses
      for (p = magnet_xy) translate(p)
        cylinder(d = magnet_d + magnet_clearance + 3.2, h = magnet_h + 1.2);
      snap_tabs();
    }
    for (p = magnet_xy) translate(p) magnet_pocket();
    // Finger notch for the microSD card
    box([sd_cut[0] + gap, in_y1 - gap - 1.3, base_t], [sd_cut[1], out_y1 + 1, pcb_bot]);
    translate([12.5, out_y1 + 1, -1]) cylinder(r = 6.5, h = base_t + 2);
    // Vents
    for (x = [21 : 4 : 29]) hull() for (y = [10, 40])
      translate([x, y, -1]) cylinder(d = 2.2, h = base_t + 2);
  }
}

module snap_tabs() {
  for (y = tab_y, s = [0, 1]) translate([s * nano, y, 0]) mirror([s, 0, 0])
    translate([in_x0 + gap, tab_w / 2, 0]) rotate([90, 0, 0]) linear_extrude(tab_w)
      polygon([[0, base_t - eps], [0, tab_z], [-tab_hook - gap, tab_z + 0.5],
               [-tab_hook - gap, tab_z + 1], [0.3, tab_z + 3.2], [tab_t, tab_z + 3.2],
               [tab_t, base_t + 1], [tab_t + 1, base_t - eps]]);
}

// ------------------------------------------------------------ accessories ---
// Shoe that slides onto a rail. x = 0 is the case wall, z = 0 the front end
// (the print bed), and a springy tongue at the other end clicks into the rail.
module shoe(depth) {
  difference() {
    translate([0.3, -shoe_w / 2, 0]) cube([depth - 0.3, shoe_w, shoe_l]);
    translate([0, 0, -1]) linear_extrude(shoe_l + 2) {
      rail_2d(gap);
      // Flat floor, at exactly the tongue's inner face
      translate([rail_h - 0.5, -rail_top / 2 - gap])
        square([shoe_floor - rail_h + 0.5, rail_top + 2 * gap]);
    }
  }
  rotate([90, 0, 0]) translate([0, 0, -5]) linear_extrude(10)
    polygon([[shoe_floor, shoe_l - 1], [shoe_floor, detent - 1.3], [shoe_floor - 0.8, detent - 0.5],
             [shoe_floor - 0.8, detent + 0.4], [shoe_floor, detent + 1.6], [shoe_floor, tongue_l],
             [shoe_floor + tongue_t + 1.2, tongue_l], [shoe_floor + tongue_t, tongue_l - 1.2],
             [shoe_floor + tongue_t, shoe_l + 0.8], [shoe_floor + tongue_t + 0.5, shoe_l - eps],
             [shoe_floor + tongue_t + 0.5, shoe_l - 1]]);
}

head_l = shoe_floor + 2.2 + sock_d;

module head_fixed() {
  difference() {
    union() {
      shoe(shoe_floor + 2.2);
      translate([shoe_floor + 1, 0, shoe_l / 2]) rotate([0, 90, 0]) post_solid(head_l - shoe_floor - 1);
    }
    translate([head_l, 0, shoe_l / 2]) rotate([0, -90, 0]) socket();
  }
}

// GoPro-style hinge: 3 mm fingers, 15 mm across, M5 bolt
finger = 3.0;
pitch = 6.3;
arm = 9.5;

// Octagonal fingers on the x = 0 plane, pointing +x, hinge axis along y
module fingers(offsets) {
  difference() {
    for (o = offsets) translate([0, o + finger / 2, 0]) rotate([90, 0, 0])
      linear_extrude(finger) hull() {
        translate([arm, 0]) rotate(22.5) circle(d = 15 / cos(22.5), $fn = 8);
        translate([-1, -7.5]) square([1, 15]);
      }
    translate([arm, 30, 0]) rotate([90, 0, 0]) cylinder(d = 5.3, h = 60);
  }
}

module head_tilt() {
  h = sock_d + 3;
  difference() {
    post_solid(h);
    socket();
  }
  translate([0, 0, h]) rotate([0, -90, 0]) fingers([-pitch / 2, pitch / 2]);
}

module shoe_tilt() {
  d = shoe_floor + 4;
  shoe(d);
  translate([d, 0, 7.5]) {
    fingers([-pitch, 0, pitch]);
    // Captive M5 nut
    translate([arm, pitch + finger / 2 - eps, 0]) rotate([-90, 0, 0]) difference() {
      rotate(22.5) cylinder(d = 15 / cos(22.5), h = 3.8, $fn = 8);
      translate([0, 0, -1]) cylinder(d = 5.3, h = 6);
      translate([0, 0, 0.4]) rotate(30) cylinder(d = 8.2 / cos(30), h = 5, $fn = 6);
    }
  }
}

// Flat plate: M5 holes 40 mm apart (2020/2040 extrusion) and three magnets
module mount_plate() {
  t = shoe_floor + magnet_h + 1.6;
  difference() {
    union() {
      shoe(t);
      translate([shoe_floor, 0, 0]) hull() for (s = [-1, 1])
        translate([0, s * 37 - 1, 0]) cube([t - shoe_floor, 2, shoe_l]);
    }
    for (y = [-30, 0, 30]) translate([t, y, shoe_l / 2]) rotate([0, -90, 0]) magnet_pocket();
    for (y = [-20, 20]) translate([0, y, shoe_l / 2]) rotate([0, 90, 0]) cylinder(d = 5.4, h = 30);
  }
}

module leg() {
  difference() {
    translate([0, 0, post / 2]) rotate([0, 90, 0]) post_solid(leg_length);
    translate([0, 0, post / 2]) rotate([0, 90, 0]) socket();
    translate([leg_length, 0, post / 2]) rotate([0, -90, 0]) socket();
  }
}

// Joins any two sockets
module coupler() {
  l = sock_d - 0.4;
  prong = 2;
  catch_w = 5.4;
  translate([0, 0, (plug - catch_w) / 2]) linear_extrude(catch_w)
    for (m = [0, 1], n = [0, 1]) mirror([m, 0]) mirror([0, n]) translate([catch_d, plug / 2])
      polygon([[-1.6, -0.5], [-1.6, 0], [-1.1, catch_h], [-0.3, catch_h], [1.8, 0], [1.8, -0.5]]);
  linear_extrude(plug) difference() {
    for (m = [0, 1]) mirror([m, 0])
      polygon([[0, -plug / 2], [l - 1, -plug / 2], [l, -plug / 2 + 1],
               [l, plug / 2 - 1], [l - 1, plug / 2], [0, plug / 2]]);
    for (m = [0, 1], n = [0, 1]) mirror([m, 0]) mirror([0, n])
      translate([2.5, plug / 2 - prong - 1]) square([l, 1]);
  }
}

module foot() {
  h = 5;
  f = foot_size / 2;
  difference() {
    union() {
      hull() {
        linear_extrude(h - 1.5) rrect(-f, -f, f, f, 10);
        linear_extrude(h) rrect(-f + 1.5, -f + 1.5, f - 1.5, f - 1.5, 8.5);
      }
      post_solid(h + sock_d);
      for (a = [45 : 90 : 315]) rotate(a) rotate([90, 0, 0]) translate([0, 0, -1.5])
        linear_extrude(3) polygon([[5, h - 1], [32, h - 1], [32, h], [10.5, h + 15], [5, h + 15]]);
    }
    translate([0, 0, h + sock_d]) mirror([0, 0, 1]) socket();
    for (x = [-1, 1], y = [-1, 1]) translate([x * (f - 10), y * (f - 10), 0]) magnet_pocket();
    // M4 countersunk screws
    for (a = [0 : 90 : 270]) rotate(a) translate([f - 10, 0, -1]) {
      cylinder(d = 4.5, h = 20);
      translate([0, 0, h + 1 - 2.4]) cylinder(d1 = 4.5, d2 = 9.4, h = 2.45);
    }
  }
}

// Quick print to check the camera fit before committing to the whole shell
module fit_test() {
  intersection() {
    shell();
    box([cam_pos[0] - 4, cam_pos[1] - 4, face_in - 12],
        [cam_pos[0] + cam_w + 3, in_y1 - 0.3, total_z + 1]);
  }
}

// ---------------------------------------------------------- mock hardware ---
// Simplified boards for fit checks and pictures. Heights are estimates.
module nano_board() {
  color("#1b1f27") translate([0, 0, pcb_bot]) difference() {
    linear_extrude(nano_t) rrect(0, 0, nano, nano, 2);
    translate([0, 0, -1]) nano_holes() cylinder(d = 2.8, h = 4);
  }
  translate([0, 0, pcb_top + eps]) {
    color("silver") {
      box([5.9, -1.5, 0], [22.4, 20.3, 13.6]);
      box([24, -2.5, 0], [30.8, 17.4, 14.2]);
      box([20.5, 41, 0], [29.5, 51.2, 3.3]);
      box([31.3, 6, 0], [44.7, 16, 2.4]);
    }
    color("#222") {
      for (x = [0.2, 44.9]) box([x, 11.8, 0], [x + 4.9, 44.9, 2.5]);
      box([23.2, 24.3, 0], [33.7, 34.8, 1]);
      for (x = [34.8, 40.6]) box([x, 47, 0], [x + 4.3, 50.5, 2]);
    }
    color("gold") for (x = [1.4, 3.9, 46.1, 48.6], i = [0 : 12])
      translate([x - 0.3, 13.1 + 2.54 * i - 0.3, 2.5]) cube([0.6, 0.6, 6]);
    color("ivory") for (x = [6.3, 13.9]) box([x, 27.1, 0], [x + 5.7, 49.3, 5.6]);
    color("ivory") box([1, 6, 0], [4.9, 10.4, 4]);
  }
  color("silver") box([6.5, 37.5, pcb_bot - 2], [18.5, 49.6, pcb_bot - eps]);
  color("silver") for (x = [1.4, 3.9, 46.1, 48.6], i = [0 : 12])
    translate([x, 13.1 + 2.54 * i, pcb_bot - 2]) cylinder(d = 1.2, h = 2 - eps, $fn = 12);
}

module camera_board(t = cam_t) {
  translate([cam_pos[0], cam_pos[1], face_in - cam_standoff - eps]) {
    color("#1d4f91") translate([0, 0, -t]) difference() {
      cube([cam_w, cam_h, t]);
      for (x = cam_holes_x, y = cam_holes_y) translate([x, y, -1]) cylinder(d = 2.2, h = 5);
    }
    color("ivory") box([18.8, 1.9, 0], [23.9, 23.1, 3]);
    color("#222") translate([cam_lens[0], cam_lens[1], 0]) {
      translate([-6.7, -6.7, 0]) cube([13.4, 13.4, 4]);
      for (s = [-9, 9]) translate([0, s, 0]) cylinder(d = 4.5, h = 3.5);
      cylinder(d = 16, h = 8);
      cylinder(d = 14, h = 17);
    }
    color("silver") for (s = [-9, 9])
      translate([cam_lens[0], cam_lens[1] + s, -t - 1.5]) cylinder(d = 3.5, h = 1.5 - eps);
  }
}

// ------------------------------------------------------------- assemblies ---
body_c = "#e8772e";
base_c = "#3b4252";
mount_c = "#5e81ac";

// Accessory on the +x (bottom) rail
module on_rail() {
  translate([out_x1, rail_y, shoe_front]) mirror([0, 0, 1]) mirror([0, 1, 0]) children();
}

// Turn the case the way it is used: -x up, lens towards -y
module upright() {
  multmatrix([[0, 1, 0, 0], [0, 0, -1, 0], [-1, 0, 0, 0], [0, 0, 0, 1]]) children();
}

module case_assembled() {
  color(body_c) shell();
  color(base_c) base();
  nano_board();
  camera_board();
}

module exploded() {
  color(base_c) base();
  translate([0, 0, 22]) nano_board();
  translate([0, 0, 42]) camera_board();
  translate([0, 0, 88]) color(body_c) shell();
}

module assembly_leg() {
  // One common axis (+x, downwards) for every post
  axis_z = shoe_front - shoe_l / 2;
  x1 = out_x1 + head_l;
  case_assembled();
  color(mount_c) {
    on_rail() head_fixed();
    translate([x1, rail_y, axis_z - post / 2]) leg();
    translate([x1 + leg_length + 5 + sock_d, rail_y, axis_z]) rotate([0, -90, 0]) foot();
  }
  color(base_c) for (x = [x1, x1 + leg_length])
    translate([x, rail_y, axis_z - plug / 2]) coupler();
}

// Tilted head on a leg, aimed down at a print bed
module assembly_tilt(a = 30) {
  x0 = out_x1 + shoe_floor + 4 + arm;
  z0 = shoe_front - 7.5;
  x1 = arm + sock_d + 3;
  translate([x0, rail_y, z0]) rotate([0, a, 0]) translate([-x0, -rail_y, -z0]) {
    case_assembled();
    color(mount_c) on_rail() shoe_tilt();
  }
  translate([x0, rail_y, z0]) {
    color(base_c) translate([x1, 0, 0]) rotate([0, -90, 0]) head_tilt();
    color(mount_c) translate([x1, 0, -post / 2]) leg();
    color(mount_c) translate([x1 + leg_length + 5 + sock_d, 0, 0]) rotate([0, -90, 0]) foot();
  }
}

// ------------------------------------------------------------ part picker ---
// Printable parts come out in their print orientation, on z = 0.
module face_down() { translate([0, nano, total_z]) rotate([180, 0, 0]) children(); }

if (part == "shell") face_down() shell();
else if (part == "base") base();
else if (part == "head_fixed") head_fixed();
else if (part == "head_tilt") head_tilt();
else if (part == "shoe_tilt") shoe_tilt();
else if (part == "mount_plate") mount_plate();
else if (part == "leg") leg();
else if (part == "coupler") coupler();
else if (part == "foot") foot();
else if (part == "fit_test") face_down() fit_test();
else if (part == "assembly") upright() case_assembled();
else if (part == "assembly_leg") upright() assembly_leg();
else if (part == "assembly_tilt") upright() assembly_tilt();
else if (part == "assembly_plate") upright() {
  case_assembled();
  color(mount_c) on_rail() mount_plate();
}
else if (part == "exploded") exploded();
// Checks run by check.py. clash_*: assembled parts must not overlap (empty).
// hold_*: parts pulled apart by about 1 mm must hit their snaps (not empty).
else if (part == "clash_shell_base") intersection() { shell(); base(); }
else if (part == "clash_shell_nano") intersection() { shell(); nano_board(); }
else if (part == "clash_base_nano") intersection() { base(); nano_board(); }
else if (part == "clash_shell_camera") intersection() { shell(); camera_board(cam_t - 0.1); }
else if (part == "clash_nano_camera") intersection() { nano_board(); camera_board(); }
else if (part == "clash_head_fixed") intersection() { case_parts(); on_rail() head_fixed(); }
else if (part == "clash_shoe_tilt") intersection() { case_parts(); on_rail() shoe_tilt(); }
else if (part == "clash_mount_plate") intersection() { case_parts(); on_rail() mount_plate(); }
else if (part == "clash_coupler") intersection() { leg(); coupler_in_leg(); }
else if (part == "clash_hinge") for (a = [-90 : 30 : 90]) intersection() { shoe_tilt(); tilted_head(a); }
else if (part == "hold_shell_base") intersection() { translate([0, 0, 0.8]) shell(); base(); }
else if (part == "hold_camera") intersection() { shell(); translate([0, 0, -0.5]) camera_board(); }
else if (part == "hold_shoe") intersection() { shell(); translate([0, 0, -1.5]) on_rail() head_fixed(); }
else if (part == "hold_coupler") intersection() { leg(); translate([-1.2, 0, 0]) coupler_in_leg(); }
else assert(false, str("unknown part: ", part));

module case_parts() { shell(); base(); }
module coupler_in_leg() { translate([0, 0, (post - plug) / 2]) coupler(); }
module tilted_head(a) {
  translate([shoe_floor + 4 + arm, 0, 7.5]) rotate([0, a, 0])
    translate([arm + sock_d + 3, 0, 0]) rotate([0, -90, 0]) head_tilt();
}
