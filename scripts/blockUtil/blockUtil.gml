function digPower(){
	var hit = 1;
	var n = gearDigOf(pc.gear[0]);
	if(n > 1){ hit *= n; }
	return hit;
}

function blockIsDiggable(a, b){
	if(!inBounds(a, b)){ return false; }
	if(ww.bmap[a, b] == noone){ return false; }
	
	return !ww.bmap[a, b].unbreakable;
}

function blockAt(a, b){
	if(!inBounds(a, b)){ return noone; }
	return ww.bmap[a, b];
}

function blockDamage(blo, dmg){
	if(blo == noone){ return; }
	if(!instance_exists(blo)){ return; }
	if(blo.object_index != objBlock){ return; }
	if(blo.unbreakable){ return; }
	
	if(dmg < 1){ dmg = 1; }
	blo.hp -= dmg;
	if(blo.hp < 1){
		var a = blo.xSpot;
		var b = blo.ySpot;
		var hatch = blo.hatches;
		ww.bmap[a, b] = noone;
		instance_destroy(blo);
		if(hatch){ blockHatch(a, b); }
	}
}

function blockErase(a, b){
	var blo = blockAt(a, b);
	if(blo == noone){ return false; }
	if(!instance_exists(blo)){ return false; }
	if(blo.object_index != objBlock){ return false; }
	if(blo.unbreakable){ return false; }
	ww.bmap[a, b] = noone;
	instance_destroy(blo);
	return true;
}

function blockHatch(a, b){
	if(!inBounds(a, b)){ return; }
	if(ww.mmap[a, b] != noone){ return; }
	var t = choose(objMob, objMob, objMobBat, objMobBrute);
	var mob = instance_create_depth(a * 64, b * 64, ww.layerM, t);
	mob.stun = 1;
	ww.mmap[a, b] = mob;
	pc.icd = 30;
}