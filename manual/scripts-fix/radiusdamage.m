inherits sndfx;

function apply_damage();

trigger creation {
	callback(this, 0x14, 0x95);
	return(0x01);
}

trigger callback(0x95) {
	list mobs;
	getMobsInRange(mobs, getLocation(this), 0x0A);
	int x = numInList(mobs);
	while (x != 0x00) {
		x--;
		obj mob = mobs[x];
		if (isPlayer(mob)) {
			apply_damage(mob);
		}
		;
		;
	}
	;
	callback(this, 0x14, 0x95);
	return(0x00);
}
