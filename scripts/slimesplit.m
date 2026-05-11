inherits acidblood;

function void split_slime_on_attack(obj attacker) {
	obj n = createGlobalNPCAtSpecificLoc(0x0232, getLocation(this));
	setHue(n, getHue(this));
	int split_health = getCurHP(this);
	split_health = split_health / 0x02;
	setCurHP(n, split_health);
	setCurHP(this, split_health);
	attack(n, attacker);
	sfx(getLocation(this), random(0x01C8, 0x01CC), 0x00);
	bark(n, "*The slime splits when struck!*");
	return();
}

trigger 0x012C washit {
	if ((damamt > (getCurHP(this) / 0x04)) && (getCurHP(this) > 0x05)) {
		split_slime_on_attack(attacker);
	}
	return(0x01);
}
