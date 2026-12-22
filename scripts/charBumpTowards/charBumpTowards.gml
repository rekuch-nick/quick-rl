function charBumpTowards(a, b){
	var aa = 0; var bb = 0;
	if(xSpot < a){ aa += 24; }
	if(xSpot > a){ aa -= 24; }
	if(ySpot < b){ bb += 24; }
	if(ySpot > b){ bb -= 24; }
	x = xSpot * 64 + aa;
	y = ySpot * 64 + bb;
}