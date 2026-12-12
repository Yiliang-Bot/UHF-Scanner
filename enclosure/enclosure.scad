// UHF-Scanner enclosure v0.1 - parametric concept dimensions (mm)
// Phone lies flat on top deck, antenna head front, Bosch 12V battery in grip.
// Adjust parameters, then render in OpenSCAD / SolidCraft-style tools.

phone_w = 78;        // cased phone width (clamp range 65-85)
phone_l = 165;       // cased phone length front-to-back
phone_t = 12;        // cased phone thickness (8-14)
deck_tilt = 12;      // degrees toward operator
clamp_h = 18;

antenna_w = 90;      // front antenna panel
antenna_h = 90;
antenna_t = 18;      // houses ~60x70 ceramic patch + clearance

body_l = 190;        // front-to-back
body_w = 92;
body_h = 42;

grip_h = 125;        // palm grip length
grip_w = 46;         // front-to-back thickness
grip_d = 54;         // side-to-side
grip_angle = 16;     // degrees from vertical, top toward front
battery_w = 47;      // Bosch 12V Max pack approx, from reference models
battery_d = 50;
battery_l = 86;
socket_clearance = 0.4; // 0.3-0.5 fit clearance, verify on prototype

wall = 2.4;

module rounded_box(x,y,z,r=4){
  hull(){
    for(dx=[r,x-r], dy=[r,y-r], dz=[r,z-r])
      translate([dx,dy,dz]) sphere(r=r,$fn=24);
  }
}

module antenna_head(){
  rounded_box(antenna_t, antenna_w, antenna_h, 6);
}

module body(){
  rounded_box(body_l, body_w, body_h, 8);
}

module grip(){
  // hollow grip shell with battery socket opening at bottom
  difference(){
    rounded_box(grip_w, grip_d, grip_h, 10);
    translate([wall, wall, -1])
      cube([battery_w+socket_clearance*2-8, battery_d+socket_clearance*2-8, battery_l]);
  }
}

module phone_deck(){
  // flat deck + side clamps + operator-end stop lip
  cube([phone_l, phone_w+16, 4]);
  translate([0,0,4]) cube([phone_l, 4, clamp_h]);
  translate([0,phone_w+12,4]) cube([phone_l, 4, clamp_h]);
  translate([0,0,4]) cube([6, phone_w+16, clamp_h+4]); // stop lip (operator end)
}

// Assembly (concept layout, CG above grip palm center)
translate([body_l-antenna_t, (body_w-antenna_w)/2, 20]) antenna_head();
body();
translate([55, (body_w-grip_d)/2, -grip_h+18]) rotate([0,grip_angle,0]) grip();
translate([8, (body_w-phone_w-16)/2, body_h]) rotate([0,-deck_tilt,0]) phone_deck();
