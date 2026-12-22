function utilAt(a, b){
	if(!inBounds(a, b)){ return noone; }
	return ww.umap[a, b];
}


function stairsOpen(){
	var n = 0;
	with(objButton){
		if(!down){ n ++; }
	}
	return n < 1;
}


function stairRefresh(){
	var spr = imgStairsDown;
	if(!stairsOpen()){ spr = imgGate; }
	with(objStair){
		sprite_index = spr;
	}
}


function buttonPress(a, b){
	var u = utilAt(a, b);
	if(u == noone || !instance_exists(u)){ return; }
	if(u.object_index != objButton){ return; }
	if(u.down){ return; }
	u.down = true;
	u.image_index = 1;
	stairRefresh();
}