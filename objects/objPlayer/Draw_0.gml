


statusBehindDraw();

if(facing == 1){
	draw_self();
} else {
	draw_sprite_ext(sprite_index, image_index, x + 64, y, -image_xscale, image_yscale, image_angle, c_white, image_alpha);
}

if(canPressOK){
	var c = ww.sec % 2 == 0 ? c_white : c_yellow;
	if(canPressOK == 2 && variable_instance_exists(id, "slip") && slip){ c = c_grey; }
	draw_set_halign(fa_center);
	draw_text_color(x + 32, y - 20, "[Enter]", c, c, c, c, 1);
	draw_set_halign(fa_left);
}

if(ww.state == State.aim && ww.shot == noone){
	draw_set_halign(fa_center);
	draw_text_color(x + 32, y - 20, "AIM", c_yellow, c_yellow, c_yellow, c_yellow, 1);
	draw_set_halign(fa_left);
}

if(variable_instance_exists(id, "frozen") && frozen > 0){
	var ice = make_color_rgb(140, 220, 255);
	draw_set_halign(fa_center);
	draw_text_color(x + 32, y - 44, string(frozen), ice, ice, ice, ice, 1);
	draw_set_halign(fa_left);
	draw_set_color(c_white);
}

spellShotDraw();
spellMoteDraw();
poisonBubbleDraw();
statusFxDraw();