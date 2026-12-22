enum State { title, play, advance, equip, aim, level }

function inBounds(a, b){
	return a >= 0 && b >= 0 && a < 11 && b < 11;
}

function roll(n){
	return irandom_range(0, 99) < n;
}

function drawBar(xx, yy, w, h, val, maxVal, colTop, colBot, txt){
	draw_rectangle_color(xx, yy, xx + w, yy + h, c_black, c_black, c_black, c_black, false);
	var wAdjusted = (w - 8) * (val / maxVal);
	draw_rectangle_color(xx + 4, yy + 4, xx + 4 + wAdjusted, yy + h - 4, colTop, colTop, colBot, colBot, false);
	draw_text(xx + 8, yy + 8, txt);
}

function distanceOrth(x1, y1, x2, y2){
	return abs(x1 - x2) + abs(y1 - y2);
}