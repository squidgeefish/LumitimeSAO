color("silver")
difference($fn=30) {
    union() {
        cylinder(h=2, d=5.56);
        translate([0,0,-1.53])
        cylinder(h=1.53+0.001, d=3.6);
    }
    
    cylinder(h=10, d=2, center=true);
}
