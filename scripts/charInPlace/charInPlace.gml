function charInPlace(){
	if(x != floor(x)){ x = floor(x); }
	if(y != floor(y)){ x = floor(y); }
	
	return x == xSpot * 64 && y == ySpot * 64;
}