if(ww.state != State.play){ return; }

if(hp < 1){
	xpGain(xp * 5);
	ww.mmap[xSpot, ySpot] = noone;
	instance_destroy();
	return;
}
	
if(!charInPlace()){
	charShiftTowardsPlace();
} else if(myTurn){
	myTurn = false;
	
	if(stun > 0){
		stun --;
		return;
	}
	
	var dis = distanceOrth(xSpot, ySpot, pc.xSpot, pc.ySpot);
	var seePlayer = dis <= 4;
	
	if(!seePlayer){
		if(roll(wanderChance)){
			
		}
		
	
	} else if(dis == 1){
		if(roll(meleeChance)){	mobMeleeStrike(); }
		
	} else {
		
		if(roll(walkChance)){
			var p = path(xSpot, ySpot, pc.xSpot, pc.ySpot);
			if(p != noone){
				if(charCanEnter(p.a, p.b)){
				
					ww.mmap[xSpot, ySpot] = noone;
					xSpot = p.a; ySpot = p.b;
					ww.mmap[xSpot, ySpot] = id;
				
					
				}
			}
			
		}
	}
}
	
