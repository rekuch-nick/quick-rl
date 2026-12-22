function playerFight(m){
	
	//var playerHitsFirst = pc.eSpd > m.spd;
	
	//if(playerHitsFirst){
		
		if(variable_instance_exists(pc, "slow") && pc.slow && instance_exists(m)){
			with(m){
				if(hp >= 1){ mobMeleeStrike(); }
			}
		}
		playerMeleeStrike(m);
		
	//var mobs = getAdjacentMobList(pc.xSpot, pc.ySpot);
	//for(var i=0; i<array_length(mobs); i++){
	//mobMeleeStrike(mobs[i]);
			
	//}
		
	//} else {
		
	//	var mobs = getAdjacentMobList(pc.xSpot, pc.ySpot);
		
	//	for(var i=0; i<array_length(mobs); i++){
			//mobMeleeStrike(mobs[i]);
	//	}
		
	//	playerMeleeStrike(m);
		
		
	//}
	
	
	

}


function playerMeleeStrike(m){
	//if(pc.hp < 1){ return; }
	
	
	
	if(!instance_exists(m)){ return; }
	
	var sure = variable_instance_exists(pc, "sureNext") && pc.sureNext;
	if(sure){ pc.sureNext = false; }
	if(!sure && roll(mobDodgeChance(m))){ return; }
	if(!sure && attackMissed()){ return; }
	
	var dam = pc.eStr;
	if(sure){
		var extra = pc.eInt;
		if(extra < 2){ extra = 2; }
		dam += extra;
		spellFlash(m.xSpot, m.ySpot, c_yellow, c_white, 12, 10);
	}
	if(roll(spdOver())){ dam = dam * 2; }
	
	m.hp -= dam;
}

function mobMeleeStrike(){
	if(hp < 1){ return; }
	
	charBumpTowards(pc.xSpot, pc.ySpot);
	
	if(roll(spdOver())){ return; }
	
	var dam = str - pc.eDef;
	if(dam < 1){ dam = 1; }
	
	pc.hp -= dam;
	if(variable_instance_exists(id, "poisonHit") && poisonHit){ pc.poisoned = true; }
	var kind = creepStatus();
	if(kind != ""){ statusApply(kind); }
}


function spdOver(){
	return max(0, pc.eSpd - pc.baseSpd);
}

function mobDodgeChance(m){
	return 0;
}


function creepStatus(){
	if(object_index == objMobSlow){ return "slow"; }
	if(object_index == objMobFrozen){ return "frozen"; }
	if(object_index == objMobBurn){ return "burn"; }
	if(object_index == objMobSlip){ return "slip"; }
	if(object_index == objMobBlind){ return "blind"; }
	if(object_index == objMobMute){ return "mute"; }
	if(variable_instance_exists(id, "hitStatus")){ return hitStatus; }
	return "";
}


function statusApply(kind){
	if(kind == "slow"){ pc.slow = true; }
	if(kind == "frozen"){
		if(!variable_instance_exists(pc, "freezeCd")){ pc.freezeCd = 0; }
		if(pc.freezeCd < 1){
			pc.frozen = 3;
			pc.freezeCd = pc.frozen * 3;
		}
	}
	if(kind == "burn"){ pc.burning = true; }
	if(kind == "slip"){ pc.slip = true; }
	if(kind == "blind"){ pc.blind = true; }
	if(kind == "mute"){ pc.mute = true; }
}


function statusClear(){
	pc.poisoned = false;
	pc.slow = false;
	pc.frozen = 0;
	pc.freezeCd = 0;
	pc.burning = false;
	pc.slip = false;
	pc.blind = false;
	pc.mute = false;
}


function statusReady(){
	if(!variable_instance_exists(id, "slow")){ slow = false; }
	if(!variable_instance_exists(id, "frozen")){ frozen = 0; }
	if(!variable_instance_exists(id, "freezeCd")){ freezeCd = 0; }
	if(!variable_instance_exists(id, "burning")){ burning = false; }
	if(!variable_instance_exists(id, "slip")){ slip = false; }
	if(!variable_instance_exists(id, "blind")){ blind = false; }
	if(!variable_instance_exists(id, "mute")){ mute = false; }
}


function attackMissed(){
	if(!variable_instance_exists(pc, "blind") || !pc.blind){ return false; }
	return roll(50);
}


function burnTick(){
	if(!variable_instance_exists(pc, "burning") || !pc.burning){ return; }
	pc.hp -= 0.25;
	if(pc.hp < 0){ pc.hp = 0; }
}


function mpRegenTick(){
	var gain = gearRegenTotal();
	if(gain < 1){ return; }
	if(!variable_instance_exists(pc, "mpTick")){ pc.mpTick = 0; }
	pc.mpTick ++;
	var need = pc.eSpd;
	if(need < 1){ need = 1; }
	if(pc.mpTick < need){ return; }
	pc.mpTick -= need;
	pc.mp += gain;
	if(pc.mp > pc.mpMax){ pc.mp = pc.mpMax; }
}


function spendTurn(){
	if(variable_instance_exists(pc, "spent") && pc.spent){
		pc.steps = 0;
		return;
	}
	pc.spent = true;
	burnTick();
	mpRegenTick();
	if(variable_instance_exists(pc, "freezeCd") && pc.freezeCd > 0){ pc.freezeCd --; }
	pc.steps = 0;
}


function xpGain(n){
	pc.xp += n;
	if(ww.state == State.level){ return; }
	levelOffer();
}


function levelOffer(){
	if(pc.xp < pc.xpMax){ return; }
	if(pc.xpMax < 1){ return; }
	pc.xp -= pc.xpMax;
	pc.xpLevel ++;
	pc.xpMax += 50;
	pc.baseHpMax += 4;
	pc.mpMax += 4;
	statusClear();
	gearRefresh();
	pc.hp = pc.hpMax;
	pc.mp = pc.mpMax;
	spellHealMotes();
	ww.levelReady = false;
	ww.state = State.level;
}


function levelInput(){
	if(!variable_instance_exists(ww, "levelReady") || !ww.levelReady){
		ww.levelReady = true;
		return;
	}
	if(slotIn < 0 || slotIn > 2){ return; }
	if(slotIn == 0){ pc.str ++; }
	if(slotIn == 1){ pc.int ++; }
	if(slotIn == 2){ pc.spd ++; }
	gearRefresh();
	ww.state = State.play;
	levelOffer();
}


function levelDraw(){
	draw_set_alpha(0.65);
	draw_set_color(c_black);
	draw_rectangle(0, 0, 703, 703, false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	
	var px = 48;
	var py = 160;
	draw_rectangle_color(px, py, px + 608, py + 240, c_navy, c_black, c_black, c_navy, false);
	draw_rectangle_color(px, py, px + 608, py + 240, c_aqua, c_aqua, c_aqua, c_aqua, true);
	
	draw_text(px + 24, py + 24, "LEVEL UP");
	draw_text(px + 24, py + 80, "1] STR+1");
	draw_text(px + 24, py + 120, "2] INT+1");
	draw_text(px + 24, py + 160, "3] SPD+1");
}


function getAdjacentMobList(aa, bb){
	var mobs = [];
	
	for(var i=1; i<5; i++){
		var a = aa;
		var b = bb;
		
		if(i == 1){ b --; }
		if(i == 2){ a ++; }
		if(i == 3){ b ++; }
		if(i == 4){ a --; }
		
		if(inBounds(a, b)){
			var m = ww.mmap[a, b];
			
			if(m != noone && m.isHostile){
				mobs[array_length(mobs)] = m;
			}
		}
		
		
	}
	return mobs;
	
}


function poisonBubbleStep(){
	if(pc.poisoned){
		ww.bubbleTick ++;
		if(ww.bubbleTick >= 12){
			ww.bubbleTick = 0;
			var life = irandom_range(24, 36);
			array_push(ww.bubbles, {
				px: pc.x + irandom_range(16, 48),
				py: pc.y + irandom_range(12, 40),
				vx: irandom_range(-1, 1) * 0.6,
				vy: -1.2,
				life: life,
				maxLife: life,
				sz: choose(4, 6)
			});
		}
	}
	
	var next = [];
	var n = array_length(ww.bubbles);
	for(var i = 0; i < n; i ++){
		var b = ww.bubbles[i];
		b.px += b.vx;
		b.py += b.vy;
		b.life --;
		if(b.life > 0){ array_push(next, b); }
	}
	ww.bubbles = next;
}


function poisonBubbleDraw(){
	var sick = make_color_rgb(154, 176, 62);
	var glint = make_color_rgb(214, 224, 130);
	var n = array_length(ww.bubbles);
	for(var i = 0; i < n; i ++){
		var b = ww.bubbles[i];
		var t = b.life / b.maxLife;
		var s = b.sz;
		draw_set_alpha(t);
		draw_set_color(sick);
		draw_rectangle(b.px - s, b.py - s, b.px + s, b.py - s + 2, false);
		draw_rectangle(b.px - s, b.py + s - 2, b.px + s, b.py + s, false);
		draw_rectangle(b.px - s, b.py - s, b.px - s + 2, b.py + s, false);
		draw_rectangle(b.px + s - 2, b.py - s, b.px + s, b.py + s, false);
		draw_set_color(glint);
		draw_rectangle(b.px - s + 2, b.py - s + 2, b.px - s + 4, b.py - s + 4, false);
	}
	draw_set_alpha(1);
	draw_set_color(c_white);
}


function statusFaceX(sx){
	if(facing == 1){ return x + sx * 4; }
	return x + (15 - sx) * 4;
}


function statusFaceY(sy){
	return y + sy * 4;
}


function statusFxStep(){
	if(!variable_instance_exists(ww, "bits")){
		ww.bits = [];
		ww.bitTick = 0;
	}
	ww.bitTick ++;
	var t = ww.bitTick;
	
	if(pc.burning && (t mod 6) == 0){
		repeat(2){
			var life = irandom_range(14, 22);
			statusBit(pc.x + irandom_range(14, 50), pc.y + irandom_range(10, 46), irandom_range(-1, 1) * 0.5, -1.8, life, choose(4, 6), "burn");
		}
	}
	if(pc.slip && (t mod 7) == 0){
		var life = irandom_range(24, 36);
		statusBit(pc.x + irandom_range(16, 48), pc.y + irandom_range(16, 44), irandom_range(-1, 1) * 0.35, 1.4, life, choose(8, 12, 16), "slip");
	}
	
	var next = [];
	var n = array_length(ww.bits);
	for(var i = 0; i < n; i ++){
		var b = ww.bits[i];
		b.px += b.vx;
		b.py += b.vy;
		b.life --;
		if(b.life > 0){ array_push(next, b); }
	}
	ww.bits = next;
}


function statusBit(_px, _py, _vx, _vy, _life, _sz, _kind){
	array_push(ww.bits, {
		px: _px,
		py: _py,
		vx: _vx,
		vy: _vy,
		life: _life,
		maxLife: _life,
		sz: _sz,
		kind: _kind
	});
}


function statusBehindDraw(){
	if(!variable_instance_exists(id, "slow") || !slow){ return; }
	var t = 0;
	if(variable_instance_exists(ww, "bitTick")){ t = ww.bitTick; }
	var u = 0.5 + sin(t * 0.12) * 0.5;
	var g = 40 + u * 180;
	var col = make_color_rgb(g, g, g);
	var ox = x;
	var sc = image_xscale;
	if(facing != 1){
		ox = x + 64;
		sc = -image_xscale;
	}
	var d = 4;
	gpu_set_fog(true, col, 0, 0);
	draw_sprite_ext(sprite_index, image_index, ox - d, y, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox + d, y, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox, y - d, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox, y + d, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox - d, y - d, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox + d, y - d, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox - d, y + d, sc, image_yscale, 0, c_white, 1);
	draw_sprite_ext(sprite_index, image_index, ox + d, y + d, sc, image_yscale, 0, c_white, 1);
	gpu_set_fog(false, c_white, 0, 0);
}


function statusFxDraw(){
	var t = 0;
	if(variable_instance_exists(ww, "bitTick")){ t = ww.bitTick; }
	
	if(variable_instance_exists(id, "frozen") && frozen > 0){
		draw_set_alpha(0.4);
		draw_set_color(make_color_rgb(80, 160, 255));
		draw_rectangle(x, y, x + 63, y + 63, false);
		draw_set_alpha(0.9);
		draw_rectangle(x, y, x + 63, y + 63, true);
	}
	
	if(variable_instance_exists(id, "blind") && blind){
		var cy = statusFaceY(5) + 2;
		var s = 8 + sin(t * 0.22) * 2;
		var purp = make_color_rgb(96, 24, 140);
		var lensL = statusFaceX(6) + 2;
		var lensR = statusFaceX(9) + 2;
		for(var n = 0; n < 2; n ++){
			var cx = lensL;
			if(n == 1){ cx = lensR; }
			draw_set_alpha(0.9);
			draw_set_color(purp);
			draw_rectangle(cx - s, cy - s * 0.55, cx + s, cy + s * 0.55, false);
			draw_rectangle(cx - s * 0.65, cy - s * 0.9, cx + s * 0.65, cy + s * 0.9, false);
			draw_set_color(c_black);
			var s2 = s * 0.5;
			draw_rectangle(cx - s2, cy - s2 * 0.45, cx + s2, cy + s2 * 0.45, false);
			draw_rectangle(cx - s2 * 0.55, cy - s2 * 0.8, cx + s2 * 0.55, cy + s2 * 0.8, false);
		}
	}
	
	if(variable_instance_exists(id, "mute") && mute){
		var mx = statusFaceX(7) + 2;
		var my = statusFaceY(6) + 2;
		var step = 3;
		if(((t div 8) mod 2) == 0){ step = 4; }
		draw_set_alpha(1);
		draw_set_color(make_color_rgb(180, 60, 200));
		for(var i = -1; i <= 1; i ++){
			var ax = mx + i * step;
			var ay = my + i * step;
			var bx = mx + i * step;
			var by = my - i * step;
			draw_rectangle(ax - 2, ay - 2, ax + 3, ay + 3, false);
			draw_rectangle(bx - 2, by - 2, bx + 3, by + 3, false);
		}
		draw_set_color(c_black);
		for(var j = -1; j <= 1; j ++){
			var cx2 = mx + j * step;
			var cy2 = my + j * step;
			var dx2 = mx + j * step;
			var dy2 = my - j * step;
			draw_rectangle(cx2 - 1, cy2 - 1, cx2 + 1, cy2 + 1, false);
			draw_rectangle(dx2 - 1, dy2 - 1, dx2 + 1, dy2 + 1, false);
		}
	}
	
	if(variable_instance_exists(ww, "bits")){
		var ooze = make_color_rgb(110, 70, 180);
		var oozeDark = make_color_rgb(48, 28, 96);
		var shine = make_color_rgb(190, 170, 230);
		var n = array_length(ww.bits);
		for(var k = 0; k < n; k ++){
			var b = ww.bits[k];
			if(!variable_struct_exists(b, "kind")){ continue; }
			var fade = b.life / b.maxLife;
			if(b.kind == "burn"){
				draw_set_alpha(fade);
				draw_set_color(make_color_rgb(255, 70, 16));
				draw_rectangle(b.px - 3, b.py, b.px + 3, b.py + b.sz + 4, false);
				draw_set_color(c_yellow);
				draw_rectangle(b.px - 2, b.py - 3, b.px + 2, b.py + 2, false);
				draw_set_color(c_white);
				draw_rectangle(b.px - 1, b.py - 6, b.px + 1, b.py - 2, false);
			}
			if(b.kind == "slip"){
				draw_set_alpha(fade);
				draw_set_color(oozeDark);
				draw_rectangle(b.px - 5, b.py, b.px + 5, b.py + b.sz, false);
				draw_set_color(ooze);
				draw_rectangle(b.px - 3, b.py + 2, b.px + 3, b.py + b.sz - 2, false);
				draw_set_color(shine);
				draw_rectangle(b.px - 2, b.py + 2, b.px, b.py + 5, false);
			}
		}
	}
	
	draw_set_alpha(1);
	draw_set_color(c_white);
}


function debuffNames(){
	var list = [];
	if(!instance_exists(pc)){ return list; }
	if(variable_instance_exists(pc, "poisoned") && pc.poisoned){
		array_push(list, { label: "POISON", col: make_color_rgb(186, 214, 78) });
	}
	if(variable_instance_exists(pc, "slow") && pc.slow){
		array_push(list, { label: "SLOW", col: make_color_rgb(176, 176, 186) });
	}
	if(variable_instance_exists(pc, "frozen") && pc.frozen > 0){
		array_push(list, { label: "FROZEN", col: make_color_rgb(140, 220, 255) });
	}
	if(variable_instance_exists(pc, "burning") && pc.burning){
		array_push(list, { label: "BURN", col: make_color_rgb(255, 130, 48) });
	}
	if(variable_instance_exists(pc, "slip") && pc.slip){
		array_push(list, { label: "SLIP", col: make_color_rgb(190, 160, 235) });
	}
	if(variable_instance_exists(pc, "blind") && pc.blind){
		array_push(list, { label: "BLIND", col: make_color_rgb(170, 110, 220) });
	}
	if(variable_instance_exists(pc, "mute") && pc.mute){
		array_push(list, { label: "MUTE", col: make_color_rgb(230, 120, 220) });
	}
	return list;
}


function debuffLineWidth(list){
	var w = 0;
	var n = array_length(list);
	for(var i = 0; i < n; i ++){
		w += string_width(list[i].label);
		if(i < n - 1){ w += string_width(" "); }
	}
	return w;
}


function debuffLineDraw(list, xx, yy){
	var dx = xx;
	var n = array_length(list);
	for(var i = 0; i < n; i ++){
		var d = list[i];
		draw_text_color(dx, yy, d.label, d.col, d.col, d.col, d.col, 1);
		dx += string_width(d.label);
		if(i < n - 1){ dx += string_width(" "); }
	}
}


function debuffHudDraw(xx, yy, w){
	var list = debuffNames();
	var n = array_length(list);
	if(n < 1){ return; }
	var total = debuffLineWidth(list);
	if(total <= w){
		debuffLineDraw(list, xx, yy);
		draw_set_alpha(1);
		draw_set_color(c_white);
		return;
	}
	var gap = 48;
	var loop = total + gap;
	var shift = (current_time div 32) mod loop;
	var surf = surface_create(w, 28);
	if(!surface_exists(surf)){
		debuffLineDraw(list, xx, yy);
		return;
	}
	surface_set_target(surf);
	draw_clear_alpha(c_black, 0);
	var old = matrix_get(matrix_world);
	matrix_set(matrix_world, matrix_build_identity());
	debuffLineDraw(list, -shift, 0);
	debuffLineDraw(list, -shift + loop, 0);
	matrix_set(matrix_world, old);
	surface_reset_target();
	draw_surface(surf, xx, yy);
	surface_free(surf);
	draw_set_alpha(1);
	draw_set_color(c_white);
}

