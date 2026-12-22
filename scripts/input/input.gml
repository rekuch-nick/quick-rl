function input(){
	
	icd = clamp(icd - 1, 0, 30);
	mouseMoved = xMouseLast != mouse_x || yMouseLast != mouse_y;
	xMouseLast = mouse_x;
	yMouseLast = mouse_y;
	
	xIn = 0;
	if(
		keyboard_check_pressed(vk_left) ||
				keyboard_check_pressed(ord("A")) ||
				( keyboard_check(vk_left) && icd < 1) ||
				( keyboard_check(ord("A")) && icd < 1) ){
		xIn --;
		icd = 3;
	}
	if(
		keyboard_check_pressed(vk_right) ||
				keyboard_check_pressed(ord("D")) ||
				( keyboard_check(vk_right) && icd < 1) ||
				( keyboard_check(ord("D")) && icd < 1) ){
		xIn ++;
		icd = 3;
	}
	
	
	yIn = 0;
	if(
		keyboard_check_pressed(vk_up) ||
				keyboard_check_pressed(ord("W")) ||
				( keyboard_check(vk_up) && icd < 1) ||
				( keyboard_check(ord("W")) && icd < 1) ){
		yIn --;
		icd = 3;
	}
	if(
		keyboard_check_pressed(vk_down) ||
				keyboard_check_pressed(ord("S")) ||
				( keyboard_check(vk_down) && icd < 1) ||
				( keyboard_check(ord("S")) && icd < 1) ){
		yIn ++;
		icd = 3;
	}
	
	cursorMoved = xInLast != xIn || yInLast != yIn;
	xInLast = xIn;
	yInLast = yIn;
	
	if(cursorMoved && !mouseMoved){ mouseInPrio = false; }
	if(!cursorMoved && mouseMoved){ mouseInPrio = true; }
	
	
	
	pressedOK = keyboard_check_pressed(vk_enter);
	pressedWait = keyboard_check_pressed(vk_space);
	clicked = mouse_check_button_pressed(mb_left);
	pressedNO = keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace) || mouse_check_button_pressed(mb_right);
	
	slotIn = -1;
	for(var i = 0; i < 6; i ++){
		if(keyboard_check_pressed(ord("1") + i)){ slotIn = i; }
		if(keyboard_check_pressed(vk_numpad1 + i)){ slotIn = i; }
	}

}