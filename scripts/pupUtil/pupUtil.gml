function spawnPup(){
	
	var tries = 0;
	
	do {
		tries ++;
		var ok = true;
		var a = irandom_range(0, 10);
		var b = irandom_range(0, 10);
		
		if(ww.bmap[a, b] != noone){ ok = false; }
		if(ww.umap[a, b] != noone){ ok = false; }
		if(ww.pmap[a, b] != noone){ ok = false; }
		if(ww.mmap[a, b] != noone){ ok = false; }
		
		var d = distanceOrth(a, b, pc.xSpot, pc.ySpot);
		if(d < 4){ ok = false; }
		if(d < 6){
			if(a == pc.xSpot){ ok = false; }
			if(b == pc.ySpot){ ok = false; }
		}
		
		if(!ok){ continue; }
		
		var pup = instance_create_depth(a * 64, b * 64, ww.layerP, objPup);
		pupApply(pup, pupRollKind());
		ww.pmap[a, b] = pup;
		
	} until (ok || tries > 500);
	
}


function pupKind(_slot, _name, _spr, _str, _spd, _def, _hp, _int, _spells, _dig, _regen){
	return {
		slot: _slot,
		pupName: _name,
		spr: _spr,
		bonusStr: _str,
		bonusSpd: _spd,
		bonusDef: _def,
		bonusHp: _hp,
		bonusInt: _int,
		spells: _spells,
		bonusDig: _dig,
		bonusRegen: _regen
	};
}


function pupCatalog(){
	return [
		pupKind(0, "PICK", imgGearWep, 1, 0, 0, 0, 0, [], 3, 0),
		pupKind(0, "SWORD", imgGearWep, 2, 0, 0, 0, 0, [], 0, 0),
		pupKind(0, "CLEAVER", imgGearWep, 4, 0, 0, 0, 0, [spellMake("MIGHT", 4, "might", false)], 0, 0),
		pupKind(0, "STAFF", imgGearWep, 1, 0, 0, 0, 1, [spellMake("BOLT", 4, "bolt", true), spellMake("HEAL", 10, "heal", false)], 0, 1),
		pupKind(1, "SPARK", imgGearWand, 1, 0, 0, 0, 1, [spellMake("BOLT", 4, "bolt", true)], 0, 0),
		pupKind(1, "TWIG", imgGearWand, 1, 1, 0, 0, 1, [spellMake("HEAL", 10, "heal", false)], 0, 0),
		pupKind(1, "CRYSTAL", imgGearWand, 3, 0, 0, 0, 2, [spellMake("FIRE", 8, "fire", true), spellMake("BEAM", 6, "beam", true)], 0, 0),
		pupKind(2, "BUCKLER", imgGearShield, 0, 0, 1, 2, 0, [], 0, 0),
		pupKind(2, "KITE", imgGearShield, 0, 0, 2, 4, 0, [], 0, 0),
		pupKind(2, "TOWER", imgGearShield, 0, -1, 3, 6, 0, [spellMake("MIGHT", 4, "might", false)], 0, 0),
		pupKind(3, "CHAIN", imgGearNeck, 0, 1, 0, 0, 0, [], 0, 0),
		pupKind(3, "CHARM", imgGearNeck, 0, 2, 0, 0, 0, [], 0, 0),
		pupKind(3, "TOOTH", imgGearNeck, 2, 0, 0, 4, 0, [], 0, 0),
		pupKind(3, "BEAD", imgGearNeck, 0, 0, 0, 0, 1, [], 0, 1)
	];
}


function pupRollKind(){
	var list = pupCatalog();
	var last = -1;
	if(variable_instance_exists(ww, "lastGearSlot")){ last = ww.lastGearSlot; }
	var pool = [];
	for(var i = 0; i < array_length(list); i ++){
		if(list[i].slot == last){ continue; }
		array_push(pool, list[i]);
	}
	if(array_length(pool) < 1){ pool = list; }
	var kind = pool[irandom(array_length(pool) - 1)];
	ww.lastGearSlot = kind.slot;
	return kind;
}


function pupApply(pup, kind){
	pup.slot = kind.slot;
	pup.pupName = kind.pupName;
	pup.bonusStr = kind.bonusStr;
	pup.bonusSpd = kind.bonusSpd;
	pup.bonusDef = kind.bonusDef;
	pup.bonusHp = kind.bonusHp;
	pup.bonusInt = kind.bonusInt;
	pup.bonusDig = gearDigOf(kind);
	pup.bonusRegen = gearRegenOf(kind);
	pup.sprite_index = kind.spr;
	pup.image_xscale = 4;
	pup.image_yscale = 4;
	pup.spells = gearSpellArray(kind);
}


function pupToGear(pup){
	return {
		slot: pup.slot,
		pupName: pup.pupName,
		spr: pup.sprite_index,
		bonusStr: pup.bonusStr,
		bonusSpd: pup.bonusSpd,
		bonusDef: pup.bonusDef,
		bonusHp: pup.bonusHp,
		bonusInt: pup.bonusInt,
		bonusDig: gearDigOf(pup),
		bonusRegen: gearRegenOf(pup),
		spells: gearSpellArray(pup)
	};
}


function pupDrop(g, a, b){
	var pup = instance_create_depth(a * 64, b * 64, ww.layerP, objPup);
	pupApply(pup, g);
	ww.pmap[a, b] = pup;
	return pup;
}


function gearRefresh(){
	var addStr = 0;
	var addSpd = 0;
	var addDef = 0;
	var addHp = 0;
	var addInt = 0;
	
	for(var i = 0; i < 4; i ++){
		var g = pc.gear[i];
		if(g == noone){ continue; }
		addStr += g.bonusStr;
		addSpd += g.bonusSpd;
		addDef += g.bonusDef;
		addHp += g.bonusHp;
		addInt += g.bonusInt;
	}
	
	pc.eStr = pc.str + addStr;
	pc.eSpd = pc.spd + addSpd;
	pc.eDef = addDef;
	pc.eInt = pc.int + addInt;
	
	var oldMax = pc.hpMax;
	pc.hpMax = pc.baseHpMax + addHp;
	if(pc.hpMax > oldMax){
		pc.hp += pc.hpMax - oldMax;
	}
	if(pc.hp > pc.hpMax){ pc.hp = pc.hpMax; }
	spellRefresh();
}


function gearSigned(n){
	if(n > 0){ return "+" + string(n); }
	return string(n);
}


function gearBonusOf(g, i){
	if(g == noone){ return 0; }
	if(i == 0){ return g.bonusStr; }
	if(i == 1){ return g.bonusSpd; }
	if(i == 2){ return g.bonusDef; }
	if(i == 3){ return g.bonusHp; }
	return g.bonusInt;
}


function gearDrawOne(xx, yy, label, mine, theirs){
	if(mine == 0){ return xx; }
	var c = c_white;
	if(mine > theirs){ c = c_lime; }
	if(mine < theirs){ c = c_red; }
	var text = label + gearSigned(mine) + " ";
	draw_text_color(xx, yy, text, c, c, c, c, 1);
	return xx + string_width(text);
}


function gearStatDraw(g, vs, xx, yy){
	var x0 = xx;
	xx = gearDrawOne(xx, yy, "STR", g.bonusStr, gearBonusOf(vs, 0));
	xx = gearDrawOne(xx, yy, "SPD", g.bonusSpd, gearBonusOf(vs, 1));
	xx = gearDrawOne(xx, yy, "DEF", g.bonusDef, gearBonusOf(vs, 2));
	xx = gearDrawOne(xx, yy, "HP", g.bonusHp, gearBonusOf(vs, 3));
	xx = gearDrawOne(xx, yy, "INT", g.bonusInt, gearBonusOf(vs, 4));
	xx = gearDigDraw(xx, yy, g, vs);
	xx = gearRegenDraw(xx, yy, g, vs);
	var sp = gearSpellNames(g);
	if(sp != ""){
		draw_text_color(xx, yy, sp, c_white, c_white, c_white, c_white, 1);
	}
	if(xx == x0 && sp == ""){
		draw_text(xx, yy, "NO BONUS");
	}
	draw_set_color(c_white);
}


function gearDigOf(g){
	if(g == noone){ return 0; }
	if(is_struct(g)){
		if(variable_struct_exists(g, "bonusDig")){ return g.bonusDig; }
		return 0;
	}
	if(variable_instance_exists(g, "bonusDig")){ return g.bonusDig; }
	return 0;
}


function gearDigDraw(xx, yy, g, vs){
	var mine = gearDigOf(g);
	if(mine <= 0){ return xx; }
	var theirs = gearDigOf(vs);
	var c = c_white;
	if(mine > theirs){ c = c_lime; }
	if(mine < theirs){ c = c_red; }
	var text = "DIG x" + string(mine) + " ";
	draw_text_color(xx, yy, text, c, c, c, c, 1);
	return xx + string_width(text);
}


function gearRegenOf(g){
	if(g == noone){ return 0; }
	if(is_struct(g)){
		if(variable_struct_exists(g, "bonusRegen")){ return g.bonusRegen; }
		return 0;
	}
	if(variable_instance_exists(g, "bonusRegen")){ return g.bonusRegen; }
	return 0;
}


function gearRegenTotal(){
	var n = 0;
	for(var i = 0; i < 4; i ++){
		n += gearRegenOf(pc.gear[i]);
	}
	return n;
}


function gearRegenDraw(xx, yy, g, vs){
	var mine = gearRegenOf(g);
	if(mine <= 0){ return xx; }
	var theirs = gearRegenOf(vs);
	var c = c_white;
	if(mine > theirs){ c = c_lime; }
	if(mine < theirs){ c = c_red; }
	var text = "MP" + gearSigned(mine) + " ";
	draw_text_color(xx, yy, text, c, c, c, c, 1);
	return xx + string_width(text);
}


function gearSpellArray(g){
	if(is_struct(g)){
		if(variable_struct_exists(g, "spells")){ return g.spells; }
		return [];
	}
	if(variable_instance_exists(g, "spells")){ return g.spells; }
	return [];
}


function gearSpellNames(g){
	var list = gearSpellArray(g);
	var s = "";
	var n = array_length(list);
	for(var i = 0; i < n; i ++){
		if(i > 0){ s += " "; }
		s += list[i].name;
	}
	return s;
}


function slotName(_slot){
	if(_slot == 0){ return "WEAPON"; }
	if(_slot == 1){ return "WAND"; }
	if(_slot == 2){ return "SHIELD"; }
	return "NECK";
}


function equipInput(){
	if(!instance_exists(ww.equipPup)){
		ww.equipPup = noone;
		if(pressedOK || pressedNO){ ww.state = State.play; }
		return;
	}
	
	if(pressedNO){
		ww.equipPup = noone;
		ww.state = State.play;
		return;
	}
	
	if(pressedOK){ equipTake(); }
}


function equipTake(){
	var pup = ww.equipPup;
	if(!instance_exists(pup)){
		ww.equipPup = noone;
		ww.state = State.play;
		return;
	}
	
	var a = floor(pup.x / 64);
	var b = floor(pup.y / 64);
	var taken = pupToGear(pup);
	var worn = pc.gear[taken.slot];
	
	ww.pmap[a, b] = noone;
	instance_destroy(pup);
	ww.equipPup = noone;
	
	pc.gear[taken.slot] = taken;
	if(worn != noone){ pupDrop(worn, a, b); }
	
	gearRefresh();
	ww.state = State.play;
}


function equipDraw(){
	draw_set_alpha(0.65);
	draw_set_color(c_black);
	draw_rectangle(0, 0, 703, 703, false);
	draw_set_alpha(1);
	draw_set_color(c_white);
	
	var px = 48;
	var py = 120;
	draw_rectangle_color(px, py, px + 608, py + 460, c_navy, c_black, c_black, c_navy, false);
	draw_rectangle_color(px, py, px + 608, py + 460, c_aqua, c_aqua, c_aqua, c_aqua, true);
	
	var pup = ww.equipPup;
	if(!instance_exists(pup)){
		draw_text(px + 24, py + 24, "NOTHING HERE");
		draw_text(px + 24, py + 80, "ESC CLOSE");
		return;
	}
	
	draw_text(px + 24, py + 24, slotName(pup.slot));
	draw_sprite_stretched(pup.sprite_index, 0, px + 24, py + 64, 64, 64);
	draw_text(px + 104, py + 80, pup.pupName);
	var worn = pc.gear[pup.slot];
	gearStatDraw(pup, worn, px + 24, py + 148);
	
	draw_text(px + 24, py + 200, "WORN");
	if(worn == noone){
		draw_text(px + 24, py + 250, "EMPTY");
	} else {
		draw_sprite_stretched(worn.spr, 0, px + 24, py + 244, 64, 64);
		draw_text(px + 104, py + 260, worn.pupName);
		gearStatDraw(worn, pup, px + 24, py + 324);
	}
	
	draw_text(px + 24, py + 400, "ENTER TAKE");
	draw_text(px + 320, py + 400, "ESC LEAVE");
}
