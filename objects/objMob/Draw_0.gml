

/*
draw_set_alpha(.4);
var c = spd < pc.eSpd ? c_aqua : c_yellow;

var ii = ww.ms < 15 ? 2 : 6;
for(var i=0; i<4; i++){
	draw_rectangle_color(x + i + ii, y + i + ii, x + 63 - i - ii, y + 63 - i - ii, c, c, c, c, true);
}

draw_set_alpha(1);
*/

draw_self();

if(hp > 0 && hp < hpMax){
	var x1 = x + 8;
	var y1 = y + 52;
	var w = 48;
	draw_rectangle_color(x1, y1, x1 + w, y1 + 8, c_black, c_black, c_black, c_black, false);
	var fw = floor((w - 4) * (hp / hpMax));
	if(fw < 4){ fw = 4; }
	draw_rectangle_color(x1 + 2, y1 + 2, x1 + 2 + fw, y1 + 6, c_red, c_red, c_maroon, c_maroon, false);
	draw_set_color(c_white);
}


