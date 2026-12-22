image_xscale = 4; image_yscale = 4;
depth = -51;

icd = 0;
mouseMoved = true;
xMouseLast = mouse_x;
yMouseLast = mouse_y;
xInLast = 0;
yInLast = 0;
input();


facing = 1;

xSpot = floor(x / 64);
ySpot = floor(y / 64);



hp = 20; hpMax = 20; baseHpMax = 20;
mp = 20; mpMax = 20;
mpTick = 0;

xp = 0; xpMax = 100; xpLevel = 1;
stage = 0;

canPressOK = 0;
str = 4; eStr = 4;
spd = 4; eSpd = 4; baseSpd = 4;
int = 4; eInt = 4;
eDef = 0;

steps = 4; stepsMax = 4;
poisoned = false;
slow = false;
frozen = 0;
freezeCd = 0;
burning = false;
slip = false;
blind = false;
mute = false;
sureNext = false;
castHold = false;

gear = [noone, noone, noone, noone];
spells = [noone, noone, noone, noone, noone, noone];




