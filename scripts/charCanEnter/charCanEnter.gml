function charCanEnter(a, b){
	if(!inBounds(a, b)){ return false; }
	
	if(ww.bmap[a, b] != noone){ return false; }
	if(ww.mmap[a, b] != noone){ return false; }
	
	var u = ww.umap[a, b];
	if(u != noone && instance_exists(u) && u.object_index == objStair){
		if(!stairsOpen()){ return false; }
	}
	
	return true;
}