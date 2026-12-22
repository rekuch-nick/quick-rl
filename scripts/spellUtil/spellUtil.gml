function spellMake(_name, _cost, _kind, _aim){
	return {
		name: _name,
		cost: _cost,
		kind: _kind,
		aim: _aim
	};
}


function spellRefresh(){
	for(var i = 0; i < 6; i ++){
		pc.spells[i] = noone;
	}
	
	var n = 0;
	var order = [1, 0, 2, 3];
	for(var o = 0; o < 4; o ++){
		var g = pc.gear[order[o]];
		if(g == noone){ continue; }
		var list = gearSpellArray(g);
		var kn = array_length(list);
		for(var k = 0; k < kn; k ++){
			if(n >= 6){ return; }
			var sp = list[k];
			if(spellBarHas(sp.kind)){ continue; }
			pc.spells[n] = sp;
			n ++;
		}
	}
}


function spellBarHas(kind){
	for(var i = 0; i < 6; i ++){
		if(pc.spells[i] != noone && pc.spells[i].kind == kind){ return true; }
	}
	return false;
}


function spellCanCast(s){
	if(s == noone){ return false; }
	if(variable_instance_exists(pc, "mute") && pc.mute){ return false; }
	if(pc.mp < s.cost){ return false; }
	if(s.kind == "heal" && pc.hp >= pc.hpMax){ return false; }
	return true;
}


function spellPay(s){
	pc.mp -= s.cost;
	if(pc.mp < 0){ pc.mp = 0; }
}


function spellTry(i){
	if(i < 0 || i > 5){ return; }
	var s = pc.spells[i];
	if(!spellCanCast(s)){ return; }
	
	if(s.aim){
		ww.aimSlot = i;
		ww.shot = noone;
		pc.canPressOK = 0;
		ww.state = State.aim;
		return;
	}
	
	spellPay(s);
	if(s.kind == "heal"){
		var n = pc.eInt * 2;
		if(n < 2){ n = 2; }
		pc.hp += n;
		if(pc.hp > pc.hpMax){ pc.hp = pc.hpMax; }
		spellHealMotes();
	}
	if(s.kind == "might"){
		pc.sureNext = true;
		spellBuffMotes();
	}
	spendTurn();
}


function aimInput(){
	if(ww.shot != noone){
		spellShotStep();
		return;
	}
	
	if(pressedNO){
		ww.aimSlot = -1;
		ww.state = State.play;
		return;
	}
	
	if(!((xIn != 0) xor (yIn != 0))){ return; }
	
	var s = noone;
	if(ww.aimSlot >= 0 && ww.aimSlot <= 5){ s = pc.spells[ww.aimSlot]; }
	if(!spellCanCast(s)){
		ww.aimSlot = -1;
		ww.state = State.play;
		return;
	}
	
	spellPay(s);
	spellAimFire(s, xIn, yIn);
}


function spellAimFire(s, da, db){
	pc.castHold = true;
	if(s.kind == "bolt"){
		spellShotStart(da, db);
		return;
	}
	
	if(s.kind == "fire"){ spellFireCast(da, db); }
	if(s.kind == "beam"){ spellBeamCast(da, db); }
	
	ww.aimSlot = -1;
	spendTurn();
	ww.state = State.play;
}


function spellFireCast(da, db){
	var dam = pc.eInt;
	if(dam < 1){ dam = 1; }
	var hot = make_color_rgb(255, 96, 16);
	
	for(var dist = 1; dist <= 3; dist ++){
		for(var side = -1; side <= 1; side ++){
			var a = pc.xSpot + da * dist - db * side;
			var b = pc.ySpot + db * dist + da * side;
			if(!inBounds(a, b)){ continue; }
			spellFlash(a, b, hot, c_yellow, 16, 14);
			var m = ww.mmap[a, b];
			if(m != noone && instance_exists(m)){
				m.hp -= dam;
			}
		}
	}
}


function spellBeamCast(da, db){
	var dam = pc.eInt;
	if(dam < 1){ dam = 1; }
	var col = make_color_rgb(120, 220, 255);
	
	for(var i = 1; i <= 5; i ++){
		var a = pc.xSpot + da * i;
		var b = pc.ySpot + db * i;
		if(!inBounds(a, b)){ break; }
		
		var blo = blockAt(a, b);
		if(blo != noone && instance_exists(blo) && blo.unbreakable){
			spellFlash(a, b, c_ltgray, c_white, 8, 8);
			break;
		}
		if(blo != noone && instance_exists(blo)){
			blockErase(a, b);
		}
		
		spellFlash(a, b, col, c_white, 8, 12);
		var m = ww.mmap[a, b];
		if(m != noone && instance_exists(m)){
			m.hp -= dam;
			break;
		}
	}
}


function spellShotStart(da, db){
	var a = pc.xSpot;
	var b = pc.ySpot;
	var hit = noone;
	var edge = false;
	var guard = 0;
	
	while(guard < 12){
		guard ++;
		var na = a + da;
		var nb = b + db;
		if(!inBounds(na, nb)){
			edge = true;
			break;
		}
		if(ww.bmap[na, nb] != noone){
			edge = true;
			break;
		}
		a = na;
		b = nb;
		var m = ww.mmap[a, b];
		if(m != noone && instance_exists(m)){
			hit = m;
			break;
		}
	}
	
	var tx = a * 64 + 32;
	var ty = b * 64 + 32;
	if(edge){
		tx += da * 28;
		ty += db * 28;
	}
	
	ww.shot = {
		px: pc.xSpot * 64 + 32,
		py: pc.ySpot * 64 + 32,
		tx: tx,
		ty: ty,
		da: da,
		db: db,
		hit: hit,
		done: false
	};
}


function spellShotStep(){
	var s = ww.shot;
	if(s == noone){ return; }
	
	if(s.done){
		ww.shot = noone;
		ww.aimSlot = -1;
		spendTurn();
		ww.state = State.play;
		return;
	}
	
	var left = point_distance(s.px, s.py, s.tx, s.ty);
	if(left <= 32){
		s.px = s.tx;
		s.py = s.ty;
		s.done = true;
		spellShotHit();
		return;
	}
	
	s.px += s.da * 32;
	s.py += s.db * 32;
}


function spellShotHit(){
	var hit = ww.shot.hit;
	var s = noone;
	if(ww.aimSlot >= 0 && ww.aimSlot <= 5){ s = pc.spells[ww.aimSlot]; }
	
	if(s != noone && s.kind == "bolt"){
		if(hit != noone && instance_exists(hit)){
			var dam = pc.eInt;
			if(dam < 1){ dam = 1; }
			hit.hp -= dam;
		}
	}
}


function spellShotDraw(){
	var s = ww.shot;
	if(s == noone){ return; }
	
	var cols = [c_aqua, c_aqua, c_yellow, c_white];
	var sizes = [4, 6, 8, 10];
	for(var i = 0; i < 4; i ++){
		var ox = s.px - s.da * (3 - i) * 10;
		var oy = s.py - s.db * (3 - i) * 10;
		var h = sizes[i];
		draw_set_color(cols[i]);
		draw_rectangle(ox - h, oy - h, ox + h, oy + h, false);
	}
	draw_set_color(c_white);
}


function spellHealMotes(){
	var ox = pc.x + 32;
	var oy = pc.y + 24;
	repeat(6){
		var life = irandom_range(16, 26);
		array_push(ww.motes, {
			px: ox + irandom_range(-3, 3) * 4,
			py: oy + irandom_range(-2, 2) * 4,
			vx: irandom_range(-1, 1) * 2,
			vy: -irandom_range(1, 2) * 2,
			life: life,
			maxLife: life,
			sz: choose(4, 6, 8),
			col: c_lime,
			core: c_white
		});
	}
}


function spellBuffMotes(){
	var ox = pc.x + 32;
	var oy = pc.y + 24;
	repeat(5){
		var life = irandom_range(16, 26);
		array_push(ww.motes, {
			px: ox + irandom_range(-3, 3) * 4,
			py: oy + irandom_range(-2, 2) * 4,
			vx: irandom_range(-1, 1) * 2,
			vy: -irandom_range(1, 2) * 2,
			life: life,
			maxLife: life,
			sz: choose(4, 6),
			col: c_yellow,
			core: c_white
		});
	}
}


function spellFlash(a, b, col, core, sz, life){
	array_push(ww.motes, {
		px: a * 64 + 32,
		py: b * 64 + 32,
		vx: 0,
		vy: 0,
		life: life,
		maxLife: life,
		sz: sz,
		col: col,
		core: core
	});
}


function spellMoteStep(){
	var next = [];
	var n = array_length(ww.motes);
	for(var i = 0; i < n; i ++){
		var m = ww.motes[i];
		m.px += m.vx;
		m.py += m.vy;
		m.life --;
		if(m.life > 0){ array_push(next, m); }
	}
	ww.motes = next;
}


function spellMoteDraw(){
	var n = array_length(ww.motes);
	for(var i = 0; i < n; i ++){
		var m = ww.motes[i];
		var t = m.life / m.maxLife;
		var col = c_lime;
		var core = c_white;
		if(variable_struct_exists(m, "col")){ col = m.col; }
		if(variable_struct_exists(m, "core")){ core = m.core; }
		draw_set_alpha(t * 0.4);
		draw_set_color(col);
		draw_rectangle(m.px - m.sz * 2, m.py - m.sz * 2, m.px + m.sz * 2, m.py + m.sz * 2, false);
		draw_set_alpha(t);
		draw_set_color(core);
		draw_rectangle(m.px - m.sz, m.py - m.sz, m.px + m.sz, m.py + m.sz, false);
	}
	draw_set_alpha(1);
	draw_set_color(c_white);
}
