function worldGen(){
	
	pc.stage ++;
	if(!variable_instance_exists(id, "seed")){ seed = 1; }
	random_set_seed(floorSeed(seed, pc.stage));
	var skipHeal = pc.poisoned;
	statusClear();
	if(!skipHeal){
		pc.hp = pc.hpMax;
	}
	pc.mp = pc.mpMax;
	pc.mpTick = 0;
	
	ww.sec = 0;
	acted = 0;
	
	with(objTile){ instance_destroy(); }
	with(objMob){ instance_destroy(); }
	equipPup = noone;
	motes = [];
	bubbles = [];
	bubbleTick = 0;
	bits = [];
	bitTick = 0;
	with(objPup){ instance_destroy(); }
	
	for(var a=0; a<11; a++){ for(var b=0; b<11; b++){
		fmap[a, b] = imgFloorDirt;
		umap[a, b] = noone;
		bmap[a, b] = noone;
		pmap[a, b] = noone;
		mmap[a, b] = noone;
	}}
	
	
	if((pc.stage mod 2) == 1){
		floorName = "STATIC";
		blockChance = 10;
		oddBlockChance = 20;
		
		for(var a=0; a<11; a++){ for(var b=0; b<11; b++){
			var c = blockChance;
			if(a % 2 == 0){ c += oddBlockChance; }
			if(b % 2 == 0){ c += oddBlockChance; }
			
			if(roll(c)){
				bmap[a, b] = imgBlockDirt;
			}
		}}
		bmap[pc.xSpot, pc.ySpot] = noone;
		
		do {
			var a = choose(0, 10);
			var b = choose(0, 10);
		} until(a != pc.xSpot || b != pc.ySpot);
		bmap[a, b] = noone;
		umap[a, b] = objStair;
	} else {
		var kind = (((pc.stage div 2) - 1) mod 6);
		if(kind == 0){ floorName = "MAZE"; genMazeSingle(); }
		if(kind == 1){ floorName = "WIDE"; genMazeDouble(); }
		if(kind == 2){ floorName = "ROOMS"; genRooms(); }
		if(kind == 3){ floorName = "SPIRAL"; genSpiral(); }
		if(kind == 4){ floorName = "PILLARS"; genPillars(); }
		if(kind == 5){ floorName = "RING"; genRing(); }
		
		genLinkCorner(pc.xSpot, pc.ySpot);
		
		var sa = 0;
		var sb = 0;
		do {
			sa = choose(0, 10);
			sb = choose(0, 10);
		} until(sa != pc.xSpot || sb != pc.ySpot);
		genLinkCorner(sa, sb);
		genEnsureLinked(pc.xSpot, pc.ySpot, sa, sb);
		umap[sa, sb] = objStair;
	}
	
	genSpiceBlocks();
	genButtons();
	
	for(var a=0; a<11; a++){ for(var b=0; b<11; b++){
		
		if(fmap[a, b] != noone){
			var t = fmap[a, b];
			var tile = instance_create_depth(a * 64, b * 64, ww.layerF, objTile);
			tile.sprite_index = t;
			tile.image_xscale = 4;
			tile.image_yscale = 4;
			fmap[a, b] = tile;
		}
		
		if(umap[a, b] != noone){
			var t = umap[a, b];
			var tile = instance_create_depth(a * 64, b * 64, ww.layerU, t);
			tile.image_xscale = 4;
			tile.image_yscale = 4;
			umap[a, b] = tile;
		}
		
		if(bmap[a, b] != noone){
			var t = bmap[a, b];
			var tile = instance_create_depth(a * 64, b * 64, ww.layerB, objBlock);
			tile.sprite_index = t;
			tile.image_xscale = 4;
			tile.image_yscale = 4;
			if(t == imgBlockRock){ tile.unbreakable = true; }
			if(t == imgBlockEgg){
				tile.hp = 1;
				tile.hpMax = 1;
				tile.hatches = true;
			}
			bmap[a, b] = tile;
		}
		
	}}
	
	stairRefresh();
	
	spawnMob(); spawnMob(); spawnMob(); spawnMob();
	
	spawnPup();
	
}


function genFillBlocks(){
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			bmap[a, b] = imgBlockDirt;
		}
	}
}


function genOpenRun(a0, b0, a1, b1){
	var a = a0;
	var b = b0;
	var da = sign(a1 - a0);
	var db = sign(b1 - b0);
	var guard = 0;
	
	while(guard < 12){
		guard ++;
		bmap[a, b] = noone;
		if(a == a1 && b == b1){ break; }
		a += da;
		b += db;
	}
}


function genOpenRect(a0, b0, w, h){
	for(var a = a0; a < a0 + w; a ++){
		for(var b = b0; b < b0 + h; b ++){
			bmap[a, b] = noone;
		}
	}
}


function genCarveHall(a0, b0, a1, b1){
	genOpenRun(a0, b0, a1, b0);
	genOpenRun(a1, b0, a1, b1);
}


function genMazePush(optsA, optsB, seen, a, b){
	if(a < 1 || b < 1 || a > 9 || b > 9){ return; }
	if(seen[a][b]){ return; }
	array_push(optsA, a);
	array_push(optsB, b);
}


function genMazeSingle(){
	genFillBlocks();
	
	var seen = array_create(11);
	for(var i = 0; i < 11; i ++){
		seen[i] = array_create(11, false);
	}
	
	var stackA = [1];
	var stackB = [1];
	seen[1][1] = true;
	bmap[1, 1] = noone;
	
	while(array_length(stackA) > 0){
		var n = array_length(stackA) - 1;
		var a = stackA[n];
		var b = stackB[n];
		
		var optsA = [];
		var optsB = [];
		genMazePush(optsA, optsB, seen, a + 2, b);
		genMazePush(optsA, optsB, seen, a - 2, b);
		genMazePush(optsA, optsB, seen, a, b + 2);
		genMazePush(optsA, optsB, seen, a, b - 2);
		
		if(array_length(optsA) == 0){
			array_pop(stackA);
			array_pop(stackB);
		} else {
			var pick = irandom(array_length(optsA) - 1);
			var na = optsA[pick];
			var nb = optsB[pick];
			bmap[a + ((na - a) div 2), b + ((nb - b) div 2)] = noone;
			bmap[na, nb] = noone;
			seen[na][nb] = true;
			array_push(stackA, na);
			array_push(stackB, nb);
		}
	}
}


function genOpenRoom(i, j){
	var a0 = i * 3;
	var b0 = j * 3;
	bmap[a0, b0] = noone;
	bmap[a0 + 1, b0] = noone;
	bmap[a0, b0 + 1] = noone;
	bmap[a0 + 1, b0 + 1] = noone;
}


function genOpenDoorH(i, j){
	var a = (i * 3) + 2;
	var b0 = j * 3;
	bmap[a, b0] = noone;
	bmap[a, b0 + 1] = noone;
}


function genOpenDoorV(i, j){
	var b = (j * 3) + 2;
	var a0 = i * 3;
	bmap[a0, b] = noone;
	bmap[a0 + 1, b] = noone;
}


function genMazeDouble(){
	genFillBlocks();
	
	var seen = array_create(4);
	for(var i = 0; i < 4; i ++){
		seen[i] = array_create(4, false);
	}
	
	var stackI = [0];
	var stackJ = [0];
	seen[0][0] = true;
	genOpenRoom(0, 0);
	
	while(array_length(stackI) > 0){
		var n = array_length(stackI) - 1;
		var i = stackI[n];
		var j = stackJ[n];
		
		var optsI = [];
		var optsJ = [];
		if(i < 3 && !seen[i + 1][j]){ array_push(optsI, i + 1); array_push(optsJ, j); }
		if(i > 0 && !seen[i - 1][j]){ array_push(optsI, i - 1); array_push(optsJ, j); }
		if(j < 3 && !seen[i][j + 1]){ array_push(optsI, i); array_push(optsJ, j + 1); }
		if(j > 0 && !seen[i][j - 1]){ array_push(optsI, i); array_push(optsJ, j - 1); }
		
		if(array_length(optsI) == 0){
			array_pop(stackI);
			array_pop(stackJ);
		} else {
			var pick = irandom(array_length(optsI) - 1);
			var ni = optsI[pick];
			var nj = optsJ[pick];
			if(ni != i){
				genOpenDoorH(min(i, ni), j);
			} else {
				genOpenDoorV(i, min(j, nj));
			}
			genOpenRoom(ni, nj);
			seen[ni][nj] = true;
			array_push(stackI, ni);
			array_push(stackJ, nj);
		}
	}
}


function genRooms(){
	genFillBlocks();
	
	var centersA = [];
	var centersB = [];
	
	if(roll(50)){
		genOpenRect(1, 1, 3, 3);
		genOpenRect(7, 1, 3, 2);
		genOpenRect(4, 7, 3, 3);
		centersA = [2, 8, 5];
		centersB = [2, 1, 8];
	} else {
		genOpenRect(1, 7, 3, 3);
		genOpenRect(7, 8, 3, 2);
		genOpenRect(4, 1, 3, 3);
		centersA = [2, 8, 5];
		centersB = [8, 8, 2];
	}
	
	genCarveHall(centersA[0], centersB[0], centersA[1], centersB[1]);
	genCarveHall(centersA[1], centersB[1], centersA[2], centersB[2]);
}


function genSpiral(){
	genFillBlocks();
	genOpenRun(0, 0, 10, 0);
	genOpenRun(10, 1, 10, 10);
	genOpenRun(9, 10, 0, 10);
	genOpenRun(0, 9, 0, 2);
	genOpenRun(1, 2, 8, 2);
	genOpenRun(8, 3, 8, 8);
	genOpenRun(7, 8, 2, 8);
	genOpenRun(2, 7, 2, 4);
	genOpenRun(3, 4, 6, 4);
	genOpenRun(6, 5, 6, 6);
	genOpenRun(5, 6, 4, 6);
}


function genPillars(){
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			var pillar = ((a mod 2) == 0) && ((b mod 2) == 0) && a > 0 && a < 10 && b > 0 && b < 10;
			if(pillar){
				bmap[a, b] = imgBlockDirt;
			} else {
				bmap[a, b] = noone;
			}
		}
	}
}


function genRing(){
	genFillBlocks();
	
	for(var a = 0; a < 11; a ++){
		bmap[a, 0] = noone;
		bmap[a, 10] = noone;
		bmap[0, a] = noone;
		bmap[10, a] = noone;
	}
	
	genOpenRect(4, 4, 3, 3);
	
	var dir = irandom(3);
	if(dir == 0){ genOpenRun(7, 5, 10, 5); }
	if(dir == 1){ genOpenRun(0, 5, 3, 5); }
	if(dir == 2){ genOpenRun(5, 7, 5, 10); }
	if(dir == 3){ genOpenRun(5, 0, 5, 3); }
}


function genHasOpenNeighbor(a, b){
	if(inBounds(a + 1, b) && bmap[a + 1, b] == noone){ return true; }
	if(inBounds(a - 1, b) && bmap[a - 1, b] == noone){ return true; }
	if(inBounds(a, b + 1) && bmap[a, b + 1] == noone){ return true; }
	if(inBounds(a, b - 1) && bmap[a, b - 1] == noone){ return true; }
	return false;
}


function genLinkCorner(a, b){
	bmap[a, b] = noone;
	if(genHasOpenNeighbor(a, b)){ return; }
	
	var bestA = a;
	var bestB = b;
	var bestD = 999;
	var found = false;
	
	for(var i = 0; i < 11; i ++){
		for(var j = 0; j < 11; j ++){
			if(bmap[i, j] != noone){ continue; }
			if(i == a && j == b){ continue; }
			var d = abs(i - a) + abs(j - b);
			if(d < bestD){
				bestD = d;
				bestA = i;
				bestB = j;
				found = true;
			}
		}
	}
	
	if(!found){ return; }
	genOpenRun(a, b, bestA, b);
	genOpenRun(bestA, b, bestA, bestB);
}


function genReachPush(qa, qb, seen, a, b){
	if(!inBounds(a, b)){ return; }
	if(bmap[a, b] != noone){ return; }
	if(seen[a][b]){ return; }
	seen[a][b] = true;
	array_push(qa, a);
	array_push(qb, b);
}


function genReachable(a0, b0, a1, b1){
	var seen = array_create(11);
	for(var i = 0; i < 11; i ++){
		seen[i] = array_create(11, false);
	}
	
	var qa = [a0];
	var qb = [b0];
	seen[a0][b0] = true;
	var head = 0;
	
	while(head < array_length(qa)){
		var a = qa[head];
		var b = qb[head];
		head ++;
		if(a == a1 && b == b1){ return true; }
		genReachPush(qa, qb, seen, a + 1, b);
		genReachPush(qa, qb, seen, a - 1, b);
		genReachPush(qa, qb, seen, a, b + 1);
		genReachPush(qa, qb, seen, a, b - 1);
	}
	
	return false;
}


function genEnsureLinked(a0, b0, a1, b1){
	if(genReachable(a0, b0, a1, b1)){ return; }
	genOpenRun(a0, b0, a1, b0);
	genOpenRun(a1, b0, a1, b1);
}


function genWalkPush(qa, qb, seen, a, b){
	if(!inBounds(a, b)){ return; }
	if(bmap[a, b] != noone){ return; }
	if(umap[a, b] == objStair){ return; }
	if(seen[a][b]){ return; }
	seen[a][b] = true;
	array_push(qa, a);
	array_push(qb, b);
}


function genButtonField(){
	var seen = array_create(11);
	for(var i = 0; i < 11; i ++){
		seen[i] = array_create(11, false);
	}
	var qa = [pc.xSpot];
	var qb = [pc.ySpot];
	seen[pc.xSpot][pc.ySpot] = true;
	var head = 0;
	while(head < array_length(qa)){
		var a = qa[head];
		var b = qb[head];
		head ++;
		genWalkPush(qa, qb, seen, a + 1, b);
		genWalkPush(qa, qb, seen, a - 1, b);
		genWalkPush(qa, qb, seen, a, b + 1);
		genWalkPush(qa, qb, seen, a, b - 1);
	}
	return [qa, qb];
}


function genButtonDig(qa, qb){
	for(var i = 0; i < array_length(qa); i ++){
		var a = qa[i];
		var b = qb[i];
		if(genButtonDigAt(a + 1, b)){ return true; }
		if(genButtonDigAt(a - 1, b)){ return true; }
		if(genButtonDigAt(a, b + 1)){ return true; }
		if(genButtonDigAt(a, b - 1)){ return true; }
	}
	return false;
}


function genButtonDigAt(a, b){
	if(!inBounds(a, b)){ return false; }
	if(umap[a, b] == objStair){ return false; }
	if(bmap[a, b] != imgBlockDirt){ return false; }
	bmap[a, b] = noone;
	return true;
}


function genButtons(){
	var n = irandom(1) + (pc.stage div 10);
	var guard = 0;
	while(guard < 60){
		var field = genButtonField();
		var qa = field[0];
		var qb = field[1];
		var spots = 0;
		for(var i = 0; i < array_length(qa); i ++){
			if(qa[i] == pc.xSpot && qb[i] == pc.ySpot){ continue; }
			if(umap[qa[i], qb[i]] != noone){ continue; }
			spots ++;
		}
		if(spots >= n){ break; }
		if(!genButtonDig(qa, qb)){ break; }
		guard ++;
	}
	
	var field2 = genButtonField();
	var pa = field2[0];
	var pb = field2[1];
	var placed = 0;
	var tries = 0;
	while(placed < n && tries < 200){
		tries ++;
		if(array_length(pa) < 1){ break; }
		var i = irandom(array_length(pa) - 1);
		var a = pa[i];
		var b = pb[i];
		if(a == pc.xSpot && b == pc.ySpot){ continue; }
		if(umap[a, b] != noone){ continue; }
		umap[a, b] = objButton;
		placed ++;
	}
}


function genSpiceBlocks(){
	var rocks = 0;
	var eggs = 0;
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			if(bmap[a, b] != imgBlockDirt){ continue; }
			var r = irandom(99);
			if(r < 7){
				bmap[a, b] = imgBlockRock;
				rocks ++;
			} else if(r < 12){
				bmap[a, b] = imgBlockEgg;
				eggs ++;
			}
		}
	}
	while(rocks < 2){
		if(!genSwapDirt(imgBlockRock)){ break; }
		rocks ++;
	}
	while(eggs < 2){
		if(!genSwapDirt(imgBlockEgg)){ break; }
		eggs ++;
	}
	genClearBlockingRocks();
}


function genSwapDirt(spr){
	var n = 0;
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			if(bmap[a, b] == imgBlockDirt){ n ++; }
		}
	}
	if(n < 1){ return false; }
	var pick = irandom(n - 1);
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			if(bmap[a, b] != imgBlockDirt){ continue; }
			if(pick == 0){
				bmap[a, b] = spr;
				return true;
			}
			pick --;
		}
	}
	return false;
}


function genClearBlockingRocks(){
	var guard = 0;
	while(!genCanReachStair()){
		guard ++;
		if(guard > 40){ break; }
		if(!genRevertRock()){ break; }
	}
}


function genRevertRock(){
	var n = 0;
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			if(bmap[a, b] == imgBlockRock){ n ++; }
		}
	}
	if(n < 1){ return false; }
	var pick = irandom(n - 1);
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			if(bmap[a, b] != imgBlockRock){ continue; }
			if(pick == 0){
				bmap[a, b] = imgBlockDirt;
				return true;
			}
			pick --;
		}
	}
	return false;
}


function genCanReachStair(){
	var sa = -1;
	var sb = -1;
	for(var a = 0; a < 11; a ++){
		for(var b = 0; b < 11; b ++){
			if(umap[a, b] == objStair){
				sa = a;
				sb = b;
			}
		}
	}
	if(sa < 0){ return true; }
	
	var seen = array_create(11);
	for(var i = 0; i < 11; i ++){
		seen[i] = array_create(11, false);
	}
	
	var qa = [pc.xSpot];
	var qb = [pc.ySpot];
	seen[pc.xSpot][pc.ySpot] = true;
	var head = 0;
	
	while(head < array_length(qa)){
		var a = qa[head];
		var b = qb[head];
		head ++;
		if(a == sa && b == sb){ return true; }
		genRockPush(qa, qb, seen, a + 1, b);
		genRockPush(qa, qb, seen, a - 1, b);
		genRockPush(qa, qb, seen, a, b + 1);
		genRockPush(qa, qb, seen, a, b - 1);
	}
	
	return false;
}


function floorSeed(base, floorNum){
	var n = base * 1000003 + floorNum * 9176;
	n = (n ^ (n << 13));
	n = (n ^ (n >> 17));
	n = (n ^ (n << 5));
	n = (n & $7fffffff);
	return n;
}

function genRockPush(qa, qb, seen, a, b){
	if(!inBounds(a, b)){ return; }
	if(seen[a][b]){ return; }
	if(bmap[a, b] == imgBlockRock){ return; }
	seen[a][b] = true;
	array_push(qa, a);
	array_push(qb, b);
}