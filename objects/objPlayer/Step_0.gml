input();
if(!variable_instance_exists(id, "sureNext")){ sureNext = false; }
statusReady();
spent = false;
spellMoteStep();
poisonBubbleStep();
statusFxStep();





if(ww.state == State.title){
	if(!variable_instance_exists(ww, "seed")){ ww.seed = 1; }
	if(pressedWait){
		randomize();
		ww.seed = irandom(9999);
	} else {
		var nudge = xIn;
		if(yIn != 0){ nudge -= yIn * 50; }
		if(nudge != 0){
			ww.seed = (ww.seed + nudge) mod 10000;
			if(ww.seed < 0){ ww.seed += 10000; }
		}
	}
	if(pressedOK){ ww.state = State.advance; }
	return;
}

if(ww.state == State.equip){
	equipInput();
	return;
}

if(ww.state == State.level){
	levelInput();
	return;
}

if(ww.state == State.aim){
	aimInput();
	return;
}




if(ww.state != State.play){ return; }


if(steps < 1){
	steps = stepsMax;
	with(objMob){ myTurn = true; }
	spawnOnStep();
}



canPressOK = 0;
if(!charInPlace()){
	charShiftTowardsPlace();
	
} else {
	
	if(variable_instance_exists(id, "castHold") && castHold){
		var held = keyboard_check(vk_left) || keyboard_check(vk_right) || keyboard_check(vk_up) || keyboard_check(vk_down);
		held = held || keyboard_check(ord("A")) || keyboard_check(ord("D")) || keyboard_check(ord("W")) || keyboard_check(ord("S"));
		if(held){
			xIn = 0;
			yIn = 0;
		} else {
			castHold = false;
		}
	}
	
	if(frozen > 0){
		var eat = pressedOK || pressedWait || slotIn >= 0;
		if((xIn != 0) xor (yIn != 0)){ eat = true; }
		if(eat){
			frozen --;
			spendTurn();
		}
		return;
	}
	
	var u = utilAt(xSpot, ySpot);
	if(u != noone){
		if(u.object_index == objStair && stairsOpen()){ canPressOK = 1; }
	}
	var p = ww.pmap[xSpot, ySpot];
	if(p != noone && instance_exists(p)){
		canPressOK = 2;
	}
	
	
	if(pressedOK){
		if(canPressOK == 1){ ww.state = State.advance; }
		if(canPressOK == 2 && !slip){
			ww.equipPup = p;
			ww.state = State.equip;
		}
		
		return;
	}
	
	if(slotIn >= 0){
		spellTry(slotIn);
		return;
	}
	
	if(xIn != 0){ facing = xIn; }
	//if(xIn != 0){ image_xscale = 4 * sign(xIn); }
	
	if(xIn != 0 xor yIn != 0){
		xt = xSpot + xIn;
		yt = ySpot + yIn;
		
		
		if(!inBounds(xt, yt)){
			
		} else if(charCanEnter(xt, yt)){
			xSpot = xt; ySpot = yt;
			buttonPress(xSpot, ySpot);
			spendTurn();
			
		} else if(ww.mmap[xt, yt] != noone && ww.mmap[xt, yt].isHostile){
			charBumpTowards(xt, yt);
			playerFight(ww.mmap[xt, yt]);
			spendTurn();
			
		} else if(blockIsDiggable(xt, yt)){
			charBumpTowards(xt, yt);
			blockDamage(blockAt(xt, yt), digPower());
			spendTurn();
			
		} else {
			var gate = utilAt(xt, yt);
			if(gate != noone && instance_exists(gate) && gate.object_index == objStair){
				charBumpTowards(xt, yt);
			}
		}
	}
	
	if(pressedWait){ spendTurn(); }
	
	
}
