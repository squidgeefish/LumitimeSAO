
svg_scale = 25.4/350; // makes the actual starburst about 1"
svg_d = 470+25;

inner_d = svg_d*svg_scale;

echo(inner_d);

upper_z = 0.4;
inner_z=0.6;//+0.2;

fuzz = 0.001;

module inner_geometry() {
    scale([svg_scale, svg_scale])
    union() {
        rotate([0,0,-22.5])
        import("petals.svg", center=true);
        
        translate([0,200])
        hull() {
            for (i = [-1, 1]) {
                translate([i*4, 0])
                circle(d=35);
            }
        }
    }
}
    

module inner_disc() {
    difference()
    {
        circle($fn=100, d = inner_d);
        
        inner_geometry();
    }
}

module outer_geometry()
{
    scale([svg_scale, svg_scale])
    union() {
        rotate([0,0,-22.5])
        mirror([1,0,0])
        import("petals.svg", center=true);
        
        for (i = [0 : 11]) {
            rotate([0,0,30*i])
            translate([0,200])
            circle(d=35);
        }
    }
}
    

module outer_disc() {   
    difference()
    {
        circle($fn=100, d = svg_d*svg_scale);
        
        outer_geometry();
    }
}

// View -> Animate. 60fps, 1080 frames looks cool
module spinny_nonsense()
{
    rotate([0,0,-$t*360])
    inner_disc();
    
    circle($fn=20, d=1.5);
    
    outer_disc();
}

//! spinny_nonsense();

screw_r = 19.9/sqrt(2);
screw_hole = screw_r - 0.2;
screw_d = 2.2;
screw_boss = 5.5;

notch_pos = 20*[-1, 1];
notch_d = 22;

module footprint(notch=false, holes=true) {
    rounding = 5;

    difference() {
        
        offset($fn=40, r=rounding) //radius orbits a circle around the path
        offset(delta=-rounding) //delta gives a fixed offset
        difference() {
            hull() {
                circle($fn=100, d=inner_d+1.5);
                for (i = [-1, 1])
                    translate(i*[1,1]*screw_r)
                    circle($fn=30, d=screw_boss);
            }
            
            if (notch) {
                for (i = [-1, 1])
                {
                    translate(i*notch_pos)
                    rotate([0,0,45])
                    scale([2,1])
                    circle($fn=60, d=notch_d);
                }
            }
        }
        
        if (holes) {
            //cut screw holes after the roundification
            for (i = [-1, 1])
                translate(i*[1,1]*(screw_r-.2))
                circle($fn=20, d=screw_d);
        }
    }
}

//motor :/
/*
motor_shaft = 0.78;
module motor(wheel_d=0, wheel_h=0) {
    $fn=30;
    module foot()
    {
        color("gray")
        translate([-2.54/2, 5.34-(5.08/2)-2])
        cube([2.54, 2, 0.79]);
        
        color("silver")
        for (i = [-1, 1])
            translate([i*0.9, 6.15-(5.08/2)-2]) //6.15
            translate([-0.65/2,0,0.05])
            cube([0.65, 2, 0.78]);
    }
    
    translate([0,-5.7,0])
    rotate([-90, 0, 0])
    union() {
    
        translate([0,0,3.49-0.79])
        foot();
        translate([0,0,0.01])
        foot();
        
        //body
        color("gray")
        difference() {
            cylinder(d=5.08, h=5.71);
            translate([-5, 4.62-5.08/2, -0.1])
            cube(10);
        }
            
        // top bearing
        color("orange")
        translate([0,0,5.7])
        cylinder(d=2.4, h=0.31);
        
        //shaft
        color("silver")
        translate([0,0,5.7+0.31])
        rotate([0,0,90])
        difference() {
            cylinder(d=motor_shaft, h=1.33+0.1);
            translate([-1, 0.52 - 0.78/2, 0.2])
            cube(2);
        }
        
        //bottom bearing
        color("orange")
        translate([0,0,-0.2])
        cylinder(d=1.87, h=0.21);
        
        if ((wheel_d != 0) && (wheel_h != 0))
            color("green")
            translate([0,0,5.7+0.31+0.3])
            cylinder(d=wheel_d, h=wheel_h);
    }
}
wheel_d = 3;

rotate([0,0,-45])
translate([0,-17.5,-wheel_d/2-0.4])
motor(wheel_d, 1);
*/




/*
// wall thickness at thinnest point
cube_d=1.33;
# rotate([0,0,45])
translate([-cube_d/2, 31.93/2, -10])
cube(cube_d);
*/

module midframe(thickness = 5) {
    printer_creep = 0.3;
    knockout = [14,60,10];
    
    render() //linear_extrude on a holey polygon looks screwy in the preview
    difference() {
        linear_extrude(thickness)
        difference() {
            footprint(notch=true);
            circle($fn=100, d=31.93); //empirical measurement, sue me
        }
        
        translate([0,0,thickness-inner_z])
        cylinder($fn=100, h=inner_z+fuzz, d=inner_d+0.1);
        
      /* # rotate([0,0,45])
        translate([0,0,knockout[2]/2 + thickness-inner_z])
        cube(knockout, center=true);*/
        
        // smtso 
        for (i = [-1, 1])
            translate(i*[1,1]*screw_hole)
            union() {
                cylinder($fn=30, h=2.4, d=6); //standoff
                cylinder($fn=30, h=10, d=screw_d+printer_creep); //screw bodies
            }
    }
}

// C2916384, M2x2
module smtso($fn=30)
{
    color("silver")
    difference() {
        union() {
            cylinder(h=2, d=5.56);
            translate([0,0,-1.53])
            cylinder(h=1.53+fuzz, d=3.6);
        }
        
        cylinder(h=10, d=2, center=true);
    }
}


module real_pcb() {
    translate([0,0,-thickness])
    color("teal")
    import("Lumitime-SAO/Lumitime-SAO.stl");
}

module lower_pcb(thickness=1.6, standoffs=true)
{
    difference()
    {
        translate([0,0,-thickness])
        color("purple")
        linear_extrude(thickness)
        offset(r=1)
        footprint(notch=true, holes=false);
        
        for (i = [-1, 1])
            translate(i*[1,1]*screw_hole)
            cylinder($fn=30, h=5, d=3.8, center=true);
    }
    
    if (standoffs)
        for (i = [-1, 1])
            translate(i*[1,1]*screw_hole)
            smtso();
}

module discs() {
    for (i = [0:3]) {
        rotate([0,0,120*i])
        translate([22, 0, 0])
        inner_disc();
    }
    
    # translate([5, 0, 0])
    square([75,80], center=true);
}

module assembled_view() {
   linear_extrude(upper_z)
    difference() {

        footprint(notch=true);
        
        outer_geometry();
    }


    translate([0,0,-inner_z])
    linear_extrude(inner_z)
    //rotate([0,0,45])
        rotate([0,0,-$t*360])
    //mirror([1,0,0])
    inner_disc();

    midframe_z = 5;
    translate([0,0,-midframe_z])
    color("gray")
    midframe(midframe_z);


    translate([0,0,-midframe_z])
    lower_pcb(thickness=1.2);
}

module exploded_view() {
    
    translate([0,0,15])
    linear_extrude(upper_z)
    difference() {
        footprint(notch=true);
        
        outer_geometry();
    }

    translate([0,0,5])
    linear_extrude(inner_z)
    //rotate([0,0,45])
        rotate([0,0,-$t*360])
    //mirror([1,0,0])
    inner_disc();

    
    midframe_z = 5;
    translate([0,0,-midframe_z])
    color("gray")
  !  midframe(midframe_z);


    translate([0,0,-18])
    lower_pcb(thickness=1.2);
}


//!footprint(notch=true, holes=false);

translate([60, 0])
assembled_view();

exploded_view();

//projection()
//lower_pcb(standoffs=false);

//! inner_disc();

