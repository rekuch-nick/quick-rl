image_xscale = 4;
image_yscale = 4;

hp = 1;
hpMax = 1;
str = choose(2, 3);
spd = irandom_range(1, 6);
isHostile = true;
mobName = "creep";
xp = 1;

xSpot = floor(x / 64);
ySpot = floor(y / 64);

myTurn = false;
stun = 0;
poisonHit = false;
hitStatus = "";

walkChance = 80;
meleeChance = 100;
wanderChance = 0;
