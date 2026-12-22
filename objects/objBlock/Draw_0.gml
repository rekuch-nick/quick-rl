draw_self();

if(hp < hpMax){
	var n = (hpMax - hp) - 1;
	draw_sprite_stretched(imgCrack, n, x, y, sprite_width, sprite_height);
}