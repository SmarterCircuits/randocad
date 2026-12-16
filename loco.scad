// begin openscad
// There are about 110k faces at 1x detail, so this may help with rendering. I rendered it at 1x in just under 5 minutes.
detail = 0.5; 

driver_axle_v_center = -15;
driver_outset = 6.5;

front_driver_pos = 16;
main_driver_pos = 3.5;  
rear_driver_pos = -9;
driver_positions = [front_driver_pos, main_driver_pos, rear_driver_pos];


pilot_axle_v_center = -17.5;
pilot_outset = 6.5;
front_pilot_pos = 46;
rear_pilot_pos = 38;

trailing_axle_v_center = -17.5;
trailing_outset = 6.5;
front_trailing_pos = -22;
rear_trailing_pos = -29.5;

// Cab
boiler_rear_y = -16;
cab_length = 15;
cab_pos = boiler_rear_y - cab_length / 2; 
baseplate_front_y = 52;
baseplate_rear_y = -34;

crank_angle = 30; 
crank_radius = 2.5;
main_rod_len = 24; 
return_crank_radius = 1.5;
cylinder_rear_y = 33.5;
guide_front_y = 23.5;  
expansion_link_pos = [20, -12.5];
valve_crosshead_pos = [30, -11]; 

module link(x, p1, p2, r, t) {
    hull() {
        translate([x, p1[0], p1[1]]) rotate([0, 90, 0]) cylinder(h = t, r = r, $fn = detail * 40, center = true);
        translate([x, p2[0], p2[1]]) rotate([0, 90, 0]) cylinder(h = t, r = r, $fn = detail * 40, center = true);
    }
}

function crank_pin(axle_y, a, rad) =
    [axle_y + rad * cos(a), driver_axle_v_center + rad * sin(a)];

module running_gear_side(a) {
    fp = crank_pin(front_driver_pos, a, crank_radius);   // front
    mp = crank_pin(main_driver_pos,  a, crank_radius);   // main
    rp = crank_pin(rear_driver_pos,  a, crank_radius);   // rear
    ep = crank_pin(main_driver_pos, a - 90, return_crank_radius);  // eccentric pin
    ch = [mp[0] + sqrt(pow(main_rod_len, 2) - pow(mp[1] - driver_axle_v_center, 2)),
          driver_axle_v_center];                         // wrist pin

    // Crankpins
    translate([8.5, mp[0], mp[1]]) rotate([0, 90, 0]) cylinder(h = 2.8, r = 0.5, $fn = detail * 40);
    for (p = [fp, rp])
        translate([8.5, p[0], p[1]]) rotate([0, 90, 0]) cylinder(h = 1.0, r = 0.5, $fn = detail * 40);

    // Coupling Rod
    link(9.0, rp, fp, 0.6, 0.7);

    // Main Rod
    link(10.0, mp, ch, 0.55, 0.7);

    // Crosshead and wrist pin
    translate([12, ch[0], ch[1]]) cube([1.8, 2, 2], center = true);
    translate([9.6, ch[0], ch[1]]) rotate([0, 90, 0]) cylinder(h = 1.6, r = 0.4, $fn = detail * 40);

    // Crosshead Guides
    for (gz = [driver_axle_v_center + 1.25, driver_axle_v_center - 1.25])
        translate([12, (guide_front_y + cylinder_rear_y) / 2, gz])
            cube([1.6, cylinder_rear_y - guide_front_y, 0.5], center = true);

    // Guide Yoke
    difference() {
        translate([8.5, guide_front_y - 0.5, -15.3]) cube([9, 1, 4.6], center = true);
        translate([10, guide_front_y - 0.5, -14.5]) cube([1.2, 2, 4.4], center = true);
    }

    // Piston Rod
    translate([12, (ch[0] + 1 + cylinder_rear_y) / 2, driver_axle_v_center])
        rotate([90, 0, 0])
            cylinder(h = cylinder_rear_y - ch[0] - 1, r = 0.35, $fn = detail * 40, center = true);

    // Return Crank and Eccentric Rod
    link(10.8, mp, ep, 0.45, 0.6);
    link(10.8, ep, expansion_link_pos, 0.35, 0.5);

    // Expansion link and its hanger from the baseplate
    translate([11.2, expansion_link_pos[0], expansion_link_pos[1]]) cube([1.2, 1, 3], center = true);
    translate([11.2, expansion_link_pos[0], -10.25]) cube([1.2, 0.8, 1.5], center = true);

    // Valve SPindle Rod
    link(11.6, expansion_link_pos, valve_crosshead_pos, 0.35, 0.5);

    // Valve Crosshead and Spindle
    translate([11.55, valve_crosshead_pos[0], valve_crosshead_pos[1]]) cube([1, 1, 1], center = true);
    translate([11.5, (valve_crosshead_pos[0] + 34) / 2, valve_crosshead_pos[1]])
        rotate([90, 0, 0])
            cylinder(h = 34 - valve_crosshead_pos[0], r = 0.3, $fn = detail * 40, center = true);
}

// Whistle
module whistle() {
    $fn = detail * 60;
    cylinder(h = 1.5, r = 0.3); // stem
    translate([0, 0, 1.5]) cylinder(h = 0.6, r = 0.55); // valve body
    translate([0, 0, 2.1]) cylinder(h = 2.5, r = 0.7); // resonator
    translate([0, 0, 4.6]) cylinder(h = 0.4, r1 = 0.7, r2 = 0.35); // cap
    translate([0, 0, 1.8]) rotate([0, 90, 0]) cylinder(h = 1.6, r = 0.15); // valve stem
}

// Buffers
module buffer() {
    $fn = detail * 60;
    cylinder(h = 0.4, r = 1.4);                                   // flange
    cylinder(h = 1.8, r = 0.8);                                   // stock
    translate([0, 0, 1.8]) cylinder(h = 0.4, r = 1.6);            // head
    translate([0, 0, 2.2]) scale([1, 1, 0.2]) sphere(r = 1.6);    // dome
}

// Headlamp
module lamp() {
    $fn = detail * 80;
    cylinder(h = 0.3, r = 2.6);                                  // mounting flange
    translate([0, 0, 0.3]) cylinder(h = 1.0, r1 = 2.0, r2 = 2.3);  // housing
    translate([0, 0, 1.3]) difference() {                        // front rim
        cylinder(h = 0.3, r = 2.6);
        translate([0, 0, -0.1]) cylinder(h = 0.5, r = 1.9);
    }
    translate([0, 0, 1.4]) scale([1, 1, 0.3]) sphere(r = 1.9);   // domed lens
    translate([0, 0, 1.3]) difference() {                        // visor over the top half
        cylinder(h = 0.8, r = 2.8);
        translate([0, 0, -0.1]) cylinder(h = 1.0, r = 2.5);
        translate([-3, 0, -0.1]) cube([6, 3, 1.0]);
    }
}


// Bogie Wheel Function
module bogie_wheel(td, fd, ww, fw, ff, ad, tt) {
    $fn = detail * 100;
    tread_r  = td / 2;
    flange_r = fd / 2;
    axle_r   = ad / 2;
    rotate_extrude(angle = 360) {
        polygon(points = [
            [axle_r, 0],
            [flange_r, 0],
            [flange_r, fw],
            [tread_r, fw + ff],
            [tread_r - tt, ww],
            [axle_r, ww]
        ]);
    }
}

// Riveting!
module sphere_ring(ss, rs, sc) {
    $fn = detail * 8;
    step_angle = 360 / sc;
    ring_radius = rs / 2;

    for (i = [0 : sc - 1]) {
        rotate([0, 0, i * step_angle])
            translate([ring_radius, 0, 0])
                sphere(d = ss);
    }
}


module bell(h, top_d, flare, wall, add_loop) {
    $fn = detail * 100;
    
    r_top = top_d / 2;
    steps = 60; // Resolution of the vertical curve
    
    // 1. Generate the outer profile points from top center down to the flared lip
    outer_pts = [
        for (i = [0 : steps])
            let (
                t = i / steps, // Normalized progress from 0 (top) to 1 (bottom)
                // Smooth dome at the top using a circular arc for the first 25%, then straight/flared body
                z = h * (1 - t),
                dome_factor = (t < 0.25) ? sqrt(1 - pow(1 - (t / 0.25), 2)) : 1,
                // Exponential flare near the bottom lip
                flare_curve = flare * pow(t, 3.5),
                r = (r_top * dome_factor) + flare_curve
            )
            [r, z]
    ];

    // 2. Generate the inner profile points in reverse (bottom lip back up to top center)
    inner_pts = [
        for (i = [steps : -1 : 0])
            let (
                t = i / steps,
                z = (h - wall) * (1 - t),
                r_inner_top = max(0, r_top - wall),
                dome_factor = (t < 0.25) ? sqrt(1 - pow(1 - (t / 0.25), 2)) : 1,
                flare_curve = flare * pow(t, 3.5),
                r = (r_inner_top * dome_factor) + flare_curve
            )
            [r, z]
    ];

    // 3. Revolve the combined 2D cross-section 360 degrees
    rotate_extrude(angle = 360) {
        polygon(points = concat(outer_pts, inner_pts));
    }

    // 4. Optional hanging loop on top
    if (add_loop) {
        translate([0, 0, h + wall])
            rotate([90, 0, 0])
                rotate_extrude()
                    translate([wall * 1.5, 0, 0])
                        circle(r = wall * 0.75);
    }
}

// Boiler Cylinder
translate([0,16,0])
rotate([90,0,0])
cylinder(h = 64, r =10, $fn=detail*180, center=true);

// Boilerplate
translate([0,48,0])
rotate([90,0,0])
cylinder(h = 2, r =8, $fn=detail*180, center=true);

// Boilerplate Cap
translate([0,48.5,0])
rotate([90,0,0])
cylinder(h = 2, r =5, $fn=detail*180, center=true);

// Boiler Plate Cap Rivets
translate([0,49.5,0])
rotate([90,0,0])
sphere_ring(0.5,8,12);

// Headlamp
translate([0,49.5,0])
rotate([-90,0,0])
lamp();

// Steam Dome
translate([0,12,9])
sphere(3, $fn=detail*180);

// Sand Dome
translate([0,26,8])
sphere(4, $fn=detail*180);

// Boiler Rail Right
translate([8,16,6])
rotate([90,0,0])
cylinder(h = 64, r =0.7, $fn=detail*180, center=true);

// Boiler Rail Left
translate([-8,16,6])
rotate([90,0,0])
cylinder(h = 64, r =0.7, $fn=detail*180, center=true);

// Boiler Bands
boiler_band_positions = [-12, -3, 6, 18, 32, 46.5];
boiler_band_width = 0.8;
boiler_band_r = 10.3;
boiler_rivet_d = 0.5;

for (y = boiler_band_positions) {
    // Band
    translate([0,y,0])
    rotate([90,0,0])
    cylinder(h = boiler_band_width, r = boiler_band_r, $fn=detail*180, center=true);

    // Rivet Rings
    for (dy = [-1, 1])
        translate([0,y + dy * (boiler_band_width / 2 + 0.4),0])
        rotate([90,0,0])
        sphere_ring(boiler_rivet_d, 20.1, 48);
}

// Boiler Seam Rivets
for (s = [-1, 1])
    for (y = [-15 : 1.5 : 47])
        if (min([for (b = boiler_band_positions) abs(y - b)]) > 1.2)
            translate([s * 10.05 * cos(25), y, -10.05 * sin(25)])
            sphere(d = boiler_rivet_d, $fn = detail * 12);

// Dunno
//translate([0,-5,-8])
//cube([22,50,3], center=true);

// Main Cab
difference() {
    translate([0,cab_pos,2])
    cube([20,cab_length,20], center=true);

    // Interior
    translate([0,cab_pos,2.5])
    cube([18,cab_length - 2,18], center=true);

    // Side Windows
    for (y = [cab_pos + 1.75, cab_pos - 4.25])
        translate([0,y,5.5])
        cube([22,4.5,5], center=true);

    // Front Windows
    for (x = [-8, 8])
        translate([x,cab_pos + cab_length / 2 - 0.5,9.5])
        cube([2.4,3,3], center=true);

    // Rear Windows
    for (x = [-7, 7])
        translate([x,cab_pos - cab_length / 2 + 0.5,5.5])
        cube([3,3,5], center=true);

    // Rear Doorway
    translate([0,cab_pos - cab_length / 2 + 0.5,0.25])
    cube([6,3,13.5], center=true);
}

// Baseplate
translate([0,(baseplate_front_y + baseplate_rear_y) / 2,-8])
cube([22,baseplate_front_y - baseplate_rear_y,3], center=true);

// Rear Buffers
for (x = [-7, 7])
    translate([x,baseplate_rear_y,-8])
    rotate([90,0,0])
    buffer();

// Pilot
pilot_len = 16; // how far the nose sticks out ahead of the baseplate
pilot_half_w = 11.5; // half-width at the beam
pilot_top_z = -7; // top of the plough face, at the beam
pilot_bottom_z = -19.25; // bottom edge (rail top is at -20)
pilot_scoop = 1.4; // 1 = flat face; higher = more scooped
pilot_slices = 16;

function pilot_outline(t) =
    let (
        nose_y = baseplate_front_y + 1 + (pilot_len - 1) * pow(t, pilot_scoop),
        side_y = baseplate_front_y + 1.5 * t
    )
    [[-pilot_half_w, baseplate_front_y], [pilot_half_w, baseplate_front_y],
     [pilot_half_w, side_y], [0.4, nose_y], [-0.4, nose_y],
     [-pilot_half_w, side_y]];

function pilot_z(t) = pilot_top_z + (pilot_bottom_z - pilot_top_z) * t;

// Plough
for (i = [0 : pilot_slices - 1]) {
    t0 = i / pilot_slices;
    t1 = (i + 1) / pilot_slices;
    hull() {
        translate([0, 0, pilot_z(t0) - 0.01])
        linear_extrude(0.01) polygon(pilot_outline(t0));
        translate([0, 0, pilot_z(t1)])
        linear_extrude(0.01) polygon(pilot_outline(t1));
    }
}

// Pilot Beam
translate([0,baseplate_front_y + 0.5,-8.25])
cube([23.5,1,3.5], center=true);

// Pilot Deck
translate([0,0,-6.5])
linear_extrude(0.5)
polygon([[-11.75, baseplate_front_y], [11.75, baseplate_front_y],
         [11.75, baseplate_front_y + 1.2], [0, baseplate_front_y + 2.4],
         [-11.75, baseplate_front_y + 1.2]]);

// Bottom Lip
translate([0,0,pilot_bottom_z - 0.4])
linear_extrude(0.4)
offset(delta = 0.3)
polygon(pilot_outline(1));

// Drive Box
translate([0,main_driver_pos,-13])
cube([12,30,9], center=true);

// Undercarriage Box
translate([0,15,-11])
cube([8,25,5], center=true);

// Pilot Bogie Box
translate([0,(front_pilot_pos + rear_pilot_pos) / 2,-13])
cube([12,14,10], center=true);

// Smoke Stack
translate([0,43,10])
cylinder(h = 5, r =3, $fn=detail*180, center=true);

// Driver Axles (front, main, rear)
for (y = driver_positions) {
    // Left
    translate([(driver_outset - 1)*-1,y,driver_axle_v_center])
    rotate([0,90,0])
    cylinder(h = 2, r =2, $fn=detail*180, center=true);

    // Right
    translate([driver_outset - 1,y,driver_axle_v_center])
    rotate([0,90,0])
    cylinder(h = 2, r =2, $fn=detail*180, center=true);
}

// Right Steam Chest Main Cylinder
translate([12,41,-15])
rotate([90,0,0])
cylinder(h = 15, r =3, $fn=detail*180, center=true);

// Right Steam Chest Main Cylinder Rounding
translate([12,48.5,-15])
sphere(3, $fn=detail*100);

// Left Steam Chest Main Cylinder
translate([-12,41,-15])
rotate([90,0,0])
cylinder(h = 15, r =3, $fn=detail*180, center=true);

// Left Steam Chest Main Cylinder Rounding
translate([-12,48.5,-15])
sphere(3, $fn=detail*100);

// Right Steam Chest Upper Cylinder
translate([11.5,42,-11])
rotate([90,0,0])
cylinder(h = 16, r =1, $fn=detail*180, center=true);

// Left Steam Chest Upper Cylinder
translate([-11.5,42,-11])
rotate([90,0,0])
cylinder(h = 16, r =1, $fn=detail*180, center=true);

// Right Running Gear
//running_gear_side(crank_angle);

// Left Running Gear
//mirror([1,0,0])
//running_gear_side(crank_angle + 90);

// Masked Cab Roof Cylinder
difference() {
translate([0,cab_pos,-12])
rotate([90,0,0])
cylinder(h = 17, r =26, $fn=detail*180, center=true);

translate([0,0,-38.5])
cube([100,100,100], center=true);
}

// Left Steam Chest Vertical Cylinder
translate([-10,42,-10])
rotate([0,20,0])
//cylinder(h = 9, r =2, $fn=detail*100, center=true);
cube([3.2,12,9], center=true);

// Right Steam Chest Vertical Cylinder
translate([10,42,-10])
rotate([0,-20,0])
//cylinder(h = 9, r =2, $fn=detail*100, center=true);
cube([3.2,12,9], center=true);


// Flanged Drivers (front, main, rear)
for (y = driver_positions) {
    // Right
    translate([driver_outset,y,driver_axle_v_center])
    rotate([90,0,90])
    bogie_wheel(10, 12, 2, 0.5, 0.5, 1, 0.3);

    // Left
    translate([driver_outset * -1,y,driver_axle_v_center])
    rotate([90,0,-90])
    bogie_wheel(10, 12, 2, 0.5, 0.5, 1, 0.3);
}


// Pilot Bogie Axles and Wheels (front, rear)
for (y = [front_pilot_pos, rear_pilot_pos]) {
    // Left Axle
    translate([(pilot_outset - 1)*-1,y,pilot_axle_v_center])
    rotate([0,90,0])
    cylinder(h = 2, r =0.5, $fn=detail*180, center=true);

    // Right Axle
    translate([pilot_outset - 1,y,pilot_axle_v_center])
    rotate([0,90,0])
    cylinder(h = 2, r =0.5, $fn=detail*180, center=true);

    // Right Wheel
    translate([pilot_outset,y,pilot_axle_v_center])
    rotate([90,0,90])
    bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);

    // Left Wheel
    translate([pilot_outset * -1,y,pilot_axle_v_center])
    rotate([90,0,-90])
    bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);
}


// Trailing Bogie Box
translate([0,(front_trailing_pos + rear_trailing_pos) / 2,-13])
cube([12,12,10], center=true);

// Trailing Bogie Axles and Wheels (front, rear)
for (y = [front_trailing_pos, rear_trailing_pos]) {
    // Left Axle
    translate([(trailing_outset - 1)*-1,y,trailing_axle_v_center])
    rotate([0,90,0])
    cylinder(h = 2, r =0.5, $fn=detail*180, center=true);

    // Right Axle
    translate([trailing_outset - 1,y,trailing_axle_v_center])
    rotate([0,90,0])
    cylinder(h = 2, r =0.5, $fn=detail*180, center=true);

    // Right Wheel
    translate([trailing_outset,y,trailing_axle_v_center])
    rotate([90,0,90])
    bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);

    // Left Wheel
    translate([trailing_outset * -1,y,trailing_axle_v_center])
    rotate([90,0,-90])
    bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);
}

// Whistle
translate([0,-10,9.8])
whistle();

// Bell
translate([0,36,9])
bell(4,2,1,0.25,true);
