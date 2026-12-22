function spawnGap(){
	var n = 16 + (pc.eSpd - pc.baseSpd) * 2;
	if(n < 4){ n = 4; }
	return n;
}


function spawnOnStep(){
	ww.acted ++;
	if(ww.acted < spawnGap()){ return; }
	ww.acted = 0;
	spawnMob();
}


function spawnMob(){
	
	var t = choose(objMob, objMob, objMobBat, objMobBrute, objMobSpider, objMobSlow, objMobFrozen, objMobBurn, objMobSlip, objMobBlind, objMobMute);
	
	
	var tries = 0;
	
	do {
		tries ++;
		var ok = true;
		var a = irandom_range(0, 10);
		var b = irandom_range(0, 10);
		
		if(ww.bmap[a, b] != noone){ ok = false; }
		if(ww.umap[a, b] != noone){ ok = false; }
		if(ww.mmap[a, b] != noone){ ok = false; }
		
		var d = distanceOrth(a, b, pc.xSpot, pc.ySpot);
		if(d < 4){ ok = false; }
		if(d < 6){
			if(a == pc.xSpot){ ok = false; }
			if(b == pc.ySpot){ ok = false; }
		}
		
		if(!ok){ continue; }
		
		ww.mmap[a, b] = instance_create_depth(a * 64, b * 64, ww.layerM, t);
		
	} until (ok || tries > 500);
	
	
	
}