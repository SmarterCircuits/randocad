// begin openscad

driver_axle_v_center = -15;
driver_outset = 6.5;

front_driver_pos = 0;
rear_driver_pos = -15;


pilot_axle_v_center = -17.5;
pilot_outset = 6.5;

front_pilot_pos = 48;
rear_pilot_pos = 32;


// Bogie Wheel Function
module bogie_wheel(td, fd, ww, fw, ff, ad, tt) {
    $fn = 100;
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
    step_angle = 360 / sc;
    ring_radius = rs / 2;

    for (i = [0 : sc - 1]) {
        rotate([0, 0, i * step_angle])
            translate([ring_radius, 0, 0])
                sphere(d = ss);
    }
}


module bell(h, top_d, flare, wall, add_loop) {
    $fn = 100;
    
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
cylinder(h = 64, r =10, $fn=180, center=true);

// Boilerplate
translate([0,48,0])
rotate([90,0,0])
cylinder(h = 2, r =8, $fn=180, center=true);

// Boilerplate Cap
translate([0,48.5,0])
rotate([90,0,0])
cylinder(h = 2, r =5, $fn=180, center=true);

// Boiler Plate Cap Rivets
translate([0,49.5,0])
rotate([90,0,0])
sphere_ring(0.5,8,12);

// Steam Dome
translate([0,12,9])
sphere(3, $fn=180);

// Sand Dome
translate([0,26,8])
sphere(4, $fn=180);

// Boiler Rail Right
translate([8,16,6])
rotate([90,0,0])
cylinder(h = 64, r =0.7, $fn=180, center=true);

// Boiler Rail Left
translate([-8,16,6])
rotate([90,0,0])
cylinder(h = 64, r =0.7, $fn=180, center=true);

// Dunno
//translate([0,-5,-8])
//cube([22,50,3], center=true);

// Main Cab
translate([0,-21,2])
cube([20,15,20], center=true);

// Baseplate
translate([0,11,-8])
cube([22,82,3], center=true);

// Drive Box
translate([0,-8,-13])
cube([12,30,9], center=true);

// Undercarriage Box
translate([0,15,-11])
cube([8,25,5], center=true);

// Pilot Bogie Box
translate([0,40,-13])
cube([12,20,10], center=true);

// Smoke Stack
translate([0,43,10])
cylinder(h = 5, r =3, $fn=180, center=true);

// Left Rear Driver Axle
translate([(driver_outset - 1)*-1,rear_driver_pos,driver_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =2, $fn=180, center=true);

// Left Front Driver Axle
translate([(driver_outset - 1)*-1,front_driver_pos,driver_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =2, $fn=180, center=true);

// Right Front Driver Axle
translate([driver_outset - 1,front_driver_pos,driver_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =2, $fn=180, center=true);

// Right Rear Driver Axle
translate([driver_outset - 1,rear_driver_pos,driver_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =2, $fn=180, center=true);

// Right Steam Chest Main Cylinder
translate([12,41,-15])
rotate([90,0,0])
cylinder(h = 15, r =3, $fn=180, center=true);

// Right Steam Chest Main Cylinder Rounding
translate([12,48.5,-15])
sphere(3, $fn=100);

// Left Steam Chest Main Cylinder
translate([-12,41,-15])
rotate([90,0,0])
cylinder(h = 15, r =3, $fn=180, center=true);

// Left Steam Chest Main Cylinder Rounding
translate([-12,48.5,-15])
sphere(3, $fn=100);

// Right Steam Chest Upper Cylinder
translate([11.5,42,-11])
rotate([90,0,0])
cylinder(h = 16, r =1, $fn=180, center=true);

// Left Steam Chest Upper Cylinder
translate([-11.5,42,-11])
rotate([90,0,0])
cylinder(h = 16, r =1, $fn=180, center=true);

// Right Connecting Rod
translate([12,-8,-12])
cube([1,18,1], center=true);

// Left Connecting Rod
translate([-12,-8,-16])
cube([1,18,1], center=true);

// Masked Cab Roof Cylinder
difference() {
translate([0,-21,-12])
rotate([90,0,0])
cylinder(h = 17, r =26, $fn=180, center=true);

translate([0,0,-38.5])
cube([100,100,100], center=true);
}

// Left Steam Chest Vertical Cylinder
translate([-10,42,-10])
rotate([0,20,0])
//cylinder(h = 9, r =2, $fn=100, center=true);
cube([3.2,12,9], center=true);

// Right Steam Chest Vertical Cylinder
translate([10,42,-10])
rotate([0,-20,0])
//cylinder(h = 9, r =2, $fn=100, center=true);
cube([3.2,12,9], center=true);


// Right Front Flanged Driver
translate([driver_outset,front_driver_pos,driver_axle_v_center])
rotate([90,0,90])
bogie_wheel(10, 12, 2, 0.5, 0.5, 1, 0.3);

// Right Rear Flanged Driver
translate([driver_outset,rear_driver_pos,driver_axle_v_center])
rotate([90,0,90])
bogie_wheel(10, 12, 2, 0.5, 0.5, 1, 0.3);

// Left Front Flanged Driver
translate([driver_outset * -1,front_driver_pos,driver_axle_v_center])
rotate([90,0,-90])
bogie_wheel(10, 12, 2, 0.5, 0.5, 1, 0.3);

// Left Rear Flanged Driver
translate([driver_outset * -1,rear_driver_pos,driver_axle_v_center])
rotate([90,0,-90])
bogie_wheel(10, 12, 2, 0.5, 0.5, 1, 0.3);


// Pilot Bogie Box

// Right Front Pilot Wheel Axle
// Right Rear Pilot Wheel Axle
// Left Front Pilot Wheel Axle
// Left Rear Pilot Wheel Axle

// Left Rear Pilot Wheel Axle
translate([(pilot_outset - 1)*-1,rear_pilot_pos,pilot_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =0.5, $fn=180, center=true);

// Left Front Pilot Wheel Axle
translate([(pilot_outset - 1)*-1,front_pilot_pos,pilot_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =0.5, $fn=180, center=true);

// Right Front Pilot Wheel Axle
translate([pilot_outset - 1,front_pilot_pos,pilot_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =0.5, $fn=180, center=true);

// Right Rear Pilot Wheel Axle
translate([pilot_outset - 1,rear_pilot_pos,pilot_axle_v_center])
rotate([0,90,0])
cylinder(h = 2, r =0.5, $fn=180, center=true);


// Right Front Pilot Wheel 
translate([pilot_outset,front_pilot_pos,pilot_axle_v_center])
rotate([90,0,90])
bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);

// Right Rear Pilot Wheel 
translate([pilot_outset,rear_pilot_pos,pilot_axle_v_center])
rotate([90,0,90])
bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);

// Left Front Pilot Wheel 
translate([pilot_outset * -1,front_pilot_pos,pilot_axle_v_center])
rotate([90,0,-90])
bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);

// Left Rear Pilot Wheel 
translate([pilot_outset * -1,rear_pilot_pos,pilot_axle_v_center])
rotate([90,0,-90])
bogie_wheel(5, 7, 2, 0.5, 0.5, 1, 0.3);

// Bell
translate([0,36,9])
bell(4,2,1,0.25,true);
