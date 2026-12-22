if(state == State.advance){
	
	worldGen();
	
	state = State.play;
	
}


if(state == State.play || state == State.title){
	ms ++;
	if(ms >= 30){
		ms = 0;
		sec ++;
		
	}
}