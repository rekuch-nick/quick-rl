function charShiftTowardsPlace(){
	if(x < xSpot * 64){ x = clamp(x + 6, x, xSpot * 64); }
	if(x > xSpot * 64){ x = clamp(x - 6, xSpot * 64, x); }
	
	if(y < ySpot * 64){ y = clamp(y + 6, y, ySpot * 64); }
	if(y > ySpot * 64){ y = clamp(y - 6, ySpot * 64, y); }
}