inherits spelskil;

function int Q4LV(obj user, obj usedon) {
	int Q5NC = 0x00;
	if (Q50G(usedon)) {
		int delay_ticks;
		int defenseBonus;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		if (!hasScript(usedon, "remprtct")) {
			doMobAnimation(usedon, 0x375A, 0x09, 0x14, 0x00, 0x00);
			sfx(there, 0x01ED, 0x00);
			if (hasObjVar(this, "magicItemModifier")) {
				int magic_modifier = getObjVar(this, "magicItemModifier");
				delay_ticks = 0x06 * magic_modifier;
				defenseBonus = 0x07;
			} else {
				defenseBonus = (getSkillLevel(user, 0x19) / 0x0A);
				delay_ticks = 0x06 * getSkillLevel(user, 0x19) / 0x05;
			}
			setNaturalAC(usedon, getNaturalAC(usedon) + defenseBonus);
			setObjVar(usedon, "defenseBonus", defenseBonus);
			attachScript(usedon, "remprtct");
			int Q527 = Q41J(user, usedon, 0x00, this);
			callback(usedon, delay_ticks, 0x13);
			Q5NC = 0x01;
		}
	}
	Q5UQ(this);
	return(Q5NC);
}
