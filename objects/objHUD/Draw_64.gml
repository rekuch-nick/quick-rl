//if(ww.state == State.play || ww.state == State.equip){
if(ww.state == State.play || ww.state == State.equip || ww.state == State.aim || ww.state == State.level){
	draw_rectangle_color(x, 0, room_width, room_height, c_navy, c_black, c_black, c_navy, false);
	
	var hpShow = ceil(pc.hp);
	drawBar(x + 10, y + 10, 236, 36, hpShow, pc.hpMax, c_red, c_maroon, string(hpShow));
	drawBar(x + 10, y + 50, 236, 36, pc.xp, pc.xpMax, c_lime, c_green, "L " + string(pc.xpLevel));
	drawBar(x + 10, y + 90, 236, 36, pc.mp, pc.mpMax, c_aqua, c_blue, string(floor(pc.mp)));
	debuffHudDraw(x + 10, y + 136, 236);
	
	for(var i=0; i<6; i++){
		var s = pc.spells[i];
		var yy = y + 400 + (i * 30);
		if(s == noone){
			var c = c_grey;
			draw_text_color(x + 10, yy, string(i + 1) + "] ------", c, c, c, c, 1);
		} else {
			var num = string(i + 1) + "] ";
			var nc = c_grey;
			if(ww.state == State.aim && ww.aimSlot == i){
				nc = c_yellow;
			} else if(variable_instance_exists(pc, "sureNext") && pc.sureNext && s.kind == "might"){
				nc = c_yellow;
			} else if(spellCanCast(s)){
				nc = c_white;
			}
			draw_text_color(x + 10, yy, num, c_white, c_white, c_white, c_white, 1);
			draw_text_color(x + 10 + string_width(num), yy, s.name, nc, nc, nc, nc, 1);
		}
	}
	
	draw_text(x + 10, y + 220, "STR " + string(pc.eStr));
	draw_text(x + 10, y + 250, "SPD " + string(pc.eSpd));
	draw_text(x + 10, y + 280, "INT " + string(pc.eInt));
	draw_text(x + 10, y + 310, "DEF " + string(pc.eDef));
	
	if(ww.state == State.aim && ww.shot == noone){
		draw_text_color(x + 10, y + 360, "ESC", c_yellow, c_yellow, c_yellow, c_yellow, 1);
	} else {
		var ground = ww.pmap[pc.xSpot, pc.ySpot];
		if(ground != noone && instance_exists(ground)){
			var c = c_white;
			if(variable_instance_exists(pc, "slip") && pc.slip){ c = c_grey; }
			draw_text_color(x + 10, y + 360, "ENTER", c, c, c, c, 1);
		}
	}
	
	var slotSpr = [imgGearWep, imgGearWand, imgGearShield, imgGearNeck];
	for(var i = 0; i < 4; i ++){
		var g = pc.gear[i];
		var spr = slotSpr[i];
		if(g != noone){ spr = g.spr; }
		if(g == noone){ draw_set_alpha(0.35); }
		draw_sprite_stretched(spr, 0, x + (64 * i), y + 576, 64, 64);
		draw_set_alpha(1);
	}
	
	draw_text(x + 10, 660, ww.floorName + " " + string(pc.stage));
}