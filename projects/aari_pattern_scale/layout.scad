// Placement of the seven pattern systems on the scale (mm, y up, x right).
// Needs params.scad and curves.scad included first.

top_y    = 84;                 // straight top edge (ruler)
grad_len = 224;                // graduated bottom edge length
_raw     = grad_curve(len = grad_len);
curve_x0 = 198 - max([for (p = _raw) p[0]]);   // the curl's furthest point lands at x = 198 (outline -2..198)
_ymin    = min([for (p = _raw) p[1]]);
grad_placed = [for (p = _raw) [p[0] + curve_x0, p[1] - _ymin]];
grad_marks_placed = [for (m = grad_marks(len = grad_len)) [m[0] + curve_x0, m[1] - _ymin, m[2], m[3]]];

wave_y0     = 12;              // left-end wave spans y 12..76
wave_placed = [for (p = wave()) [p[0], p[1] + wave_y0]];

ruler_x0  = 9;                 // 0 cm tick
border_y  = [74, 69];          // border slots 10 and 15 mm in from the top edge
border_x  = [12, 130];

compass_o  = [12, 60];         // pivot; pen holes every 5 mm to +x
grid_sq_o  = [100, 50];        // 5 x 3 square grid, 5 mm pitch
grid_tri_o = [100, 33];        // 5-4-5 triangular grid, 5 mm pitch
arcs_o     = [22, 30];         // shared centre of the r 6/10/14 half-circle slots
mango_o    = [58, 30];         // bbox centre of the mango window
leaf_o     = [85, 30];         // centre of the leaf window
divider_o  = [152, 47];        // rosette centre hole (top mark ends below the ruler numbers)
mark_r     = [26, 23.8];       // see-through index holes: 16 divisions at r0, the 8 twelve-only at r1
petal_r0   = 3;                // petal window starts 3 mm out from the centre
petal_len  = 20 + (edge_d + edge_clr) * (1 / sin(atan(0.8)) - 1);   // raw length; rounding each tip for the
                               // pencil/chalk radius trims r(1/sin(half-angle) - 1), leaving a 20 mm window
