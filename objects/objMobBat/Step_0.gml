var settled = charInPlace();
var fromA = xSpot;
var fromB = ySpot;
var hadTurn = myTurn;
var stunned = stun > 0;

event_inherited();

if(!instance_exists(id)){ return; }
if(!settled){ return; }
if(!hadTurn){ return; }
if(stunned){ return; }
if(hp < 1){ return; }
if(ww.state != State.play){ return; }

var moved = (xSpot != fromA || ySpot != fromB);
var dis = distanceOrth(xSpot, ySpot, pc.xSpot, pc.ySpot);

if(moved && dis > 1){
	var visX = x;
	var visY = y;
	x = xSpot * 64;
	y = ySpot * 64;
	myTurn = true;
	event_inherited();
	if(instance_exists(id)){
		x = visX;
		y = visY;
	}
} else if(!moved && dis == 1){
	x = xSpot * 64;
	y = ySpot * 64;
	myTurn = true;
	event_inherited();
}
