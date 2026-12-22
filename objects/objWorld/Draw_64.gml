if(ww.state == State.title){
	draw_sprite_stretched(imgScreenTitle, 0, 0, 0, room_width, room_height);
	var pulse = 0.5 + 0.5 * sin(current_time * 0.004);
	var flick = 0.5 + 0.5 * sin(current_time * 0.013);
	var cx = room_width / 2;
	var cy = 52;
	var sc = 2 + pulse * 0.08;
	var glow = make_color_rgb(255, 110, 24);
	var hot = make_color_rgb(255, 210, 70);
	gpu_set_blendmode(bm_add);
	draw_set_alpha(0.16 + 0.1 * pulse);
	draw_ellipse_color(cx - 200, cy - 6, cx + 200, cy + 36, c_red, c_maroon, false);
	draw_set_alpha(0.14 + 0.1 * flick);
	draw_ellipse_color(cx - 130, cy - 20, cx + 130, cy + 20, c_orange, c_red, false);
	for(var i = 0; i < 7; i ++){
		var wob = sin(current_time * 0.007 + i * 1.4);
		var fx = cx + (i - 3) * 48 + wob * 8;
		var fh = 24 + (0.5 + 0.5 * sin(current_time * 0.01 + i * 0.9)) * 32;
		draw_set_alpha(0.08 + 0.08 * pulse);
		draw_ellipse_color(fx - 16, cy + 10 - fh, fx + 16, cy + 16, c_yellow, c_orange, false);
	}
	draw_set_alpha(1);
	draw_set_halign(fa_center);
	draw_text_transformed_color(cx, 32, "Firebrand", sc + 0.34, sc + 0.34, 0, glow, glow, c_red, c_red, 0.35 + 0.25 * pulse);
	draw_text_transformed_color(cx, 32, "Firebrand", sc + 0.12, sc + 0.12, 0, hot, hot, glow, glow, 0.45 + 0.25 * flick);
	gpu_set_blendmode(bm_normal);
	draw_set_alpha(1);
	draw_text_transformed_color(cx + 4, 36, "Firebrand", sc, sc, 0, c_black, c_black, c_black, c_black, 1);
	draw_text_transformed_color(cx, 32, "Firebrand", sc, sc, 0, c_white, c_white, c_white, c_white, 1);
	var c = ww.sec % 2 == 0 ? c_white : c_yellow;
	var n = 0;
	if(variable_instance_exists(ww, "seed")){ n = ww.seed; }
	var t = string(n);
	while(string_length(t) < 4){ t = "0" + t; }
	draw_set_halign(fa_center);
	draw_text_color(room_width / 2, room_height - 112, "press enter to start", c, c, c, c, 1);
	draw_text_color(room_width / 2, room_height - 72, "seed " + t, c_white, c_white, c_white, c_white, 1);
	draw_text_color(room_width / 2, room_height - 36, "arrows change   space random", c_white, c_white, c_white, c_white, 1);
	draw_set_halign(fa_left);
	draw_set_color(c_white);
}

if(ww.state == State.equip){
	equipDraw();
}

if(ww.state == State.level){
	levelDraw();
}