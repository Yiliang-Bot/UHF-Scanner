// UHF-Scanner enclosure v0.2 - parametric concept dimensions (mm)
// Phone lies flat on top deck, antenna head front, Bosch 12V battery in grip.
// Adjust parameters, then render in OpenSCAD.
//
// v0.2 changes (vs v0.1):
//  - Grip outer size is now DERIVED from the battery stem size, so the
//    grip can no longer be smaller than the part that goes into it.
//  - Removed the arbitrary "-8" in the battery socket cut-out (it made
//    the opening ~8 mm too small on both axes).
//  - Socket depth is its own parameter (stem insertion depth).
//  - Phone deck length is limited so it cannot run into the antenna head.
//  - assert() checks catch inconsistent parameters at render time.
//
// TODO (measure on the real pack before printing the grip):
//  - stem_w / stem_d / stem_len  = the part of the pack that goes INTO the grip
//  - cap_h                       = the base cap that stays outside the grip

// ---------- Phone / deck ----------
phone_w = 78;        // cased phone width (clamp range 65-85)
phone_l = 160;       // cased phone length front-to-back (iPhone 16 Pro 149.6 + case)
phone_t = 12;        // cased phone thickness (8-14)
deck_tilt = 12;      // degrees toward operator (dimensions.md; design.md still says ~30 - update one of them)
clamp_h = 18;
deck_x = 8;          // deck start, measured from the operator end of the body

// ---------- Antenna head ----------
antenna_w = 90;      // front antenna panel
antenna_h = 90;
antenna_t = 18;      // houses ~60x70 ceramic patch + clearance

// ---------- Body ----------
body_l = 190;        // front-to-back
body_w = 92;
body_h = 42;
wall = 2.4;          // PETG recommended

// ---------- Battery (Bosch 12V Max pack) ----------
battery_w = 47;      // whole pack, from reference models
battery_d = 50;
battery_l = 86;
// Part that actually goes into the grip. Defaults are the whole-pack
// numbers (conservative = bigger). Replace with measured stem values.
stem_w = battery_w;
stem_d = battery_d;
cap_h = 20;          // base cap that stays outside the grip (TODO measure)
stem_len = battery_l - cap_h;   // insertion depth
socket_clearance = 0.4;         // 0.3-0.5 fit clearance, verify on prototype

// ---------- Grip (derived from battery stem) ----------
grip_h = 125;        // palm grip length
grip_w = stem_w + 2*socket_clearance + 2*wall;   // front-to-back thickness (was 46: too small)
grip_d = stem_d + 2*socket_clearance + 2*wall;   // side-to-side
grip_angle = 16;     // degrees from vertical, top toward front
grip_x = 55;         // grip position along the body

// ---------- Derived / sanity checks ----------
deck_len = min(phone_l, body_l - antenna_t - deck_x - 2);  // keep deck clear of antenna head

assert(stem_len < grip_h, "Battery stem is longer than the grip: increase grip_h");
assert(grip_w >= stem_w + 2*socket_clearance + 2*wall - 0.001, "Grip thinner than battery stem + walls");
assert(grip_d >= stem_d + 2*socket_clearance + 2*wall - 0.001, "Grip narrower than battery stem + walls");
assert(phone_w >= 65 && phone_w <= 85, "phone_w outside clamp range 65-85");
assert(phone_t >= 8 && phone_t <= 14, "phone_t outside clamp range 8-14");
assert(deck_len >= 140, "Deck too short for a phone: reduce antenna_t / deck_x or lengthen body_l");

if (phone_l > deck_len)
  echo("WARNING: cased phone is longer than the deck; it will overhang toward the antenna head", phone_l, deck_len);

// ---------- Modules ----------
module rounded_box(x, y, z, r=4) {
  hull() {
    for (dx=[r, x-r], dy=[r, y-r], dz=[r, z-r])
      translate([dx, dy, dz]) sphere(r=r, $fn=24);
  }
}

module antenna_head() {
  rounded_box(antenna_t, antenna_w, antenna_h, 6);
}

module body() {
  rounded_box(body_l, body_w, body_h, 8);
}

module grip() {
  // hollow grip shell with battery socket opening at the bottom
  difference() {
    rounded_box(grip_w, grip_d, grip_h, 10);
    // socket: stem size + clearance, open at the bottom, stem_len deep
    translate([wall, wall, -1])
      cube([stem_w + 2*socket_clearance,
            stem_d + 2*socket_clearance,
            stem_len + 1]);
  }
}

module phone_deck() {
  // flat deck + fixed side walls + operator-end stop lip
  // NOTE: side walls are fixed at phone_w for now; the adjustable
  // clamp (65-85 mm) is still to be designed.
  cube([deck_len, phone_w + 16, 4]);
  translate([0, 0, 4]) cube([deck_len, 4, clamp_h]);
  translate([0, phone_w + 12, 4]) cube([deck_len, 4, clamp_h]);
  translate([0, 0, 4]) cube([6, phone_w + 16, clamp_h + 4]); // stop lip (operator end)
}

// ---------- Assembly (concept layout, CG above grip palm center) ----------
translate([body_l - antenna_t, (body_w - antenna_w)/2, 20]) antenna_head();
body();
translate([grip_x, (body_w - grip_d)/2, -grip_h + 18]) rotate([0, grip_angle, 0]) grip();
translate([deck_x, (body_w - phone_w - 16)/2, body_h]) rotate([0, -deck_tilt, 0]) phone_deck();
