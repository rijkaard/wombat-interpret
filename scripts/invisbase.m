inherits spelskil;

function int Q4KC(obj user, obj usedon) {
	int Q5NC = 0x00;
	if (!Q50G(usedon)) {
		barkToHued(user, user, 0x22, "You cannot make an inanimate object invisible.");
	} else {
		int delay_ticks;
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		if (hasScript(usedon, "reminvis")) {
			if (isInvisible(usedon)) {
				Q4RD(user);
				callback(this, 0x00, 0x48);
				return(Q5NC);
			} else {
				detachScript(usedon, "reminvis");
			}
		}
		doMobAnimation(usedon, 0x376A, 0x0A, 0x0F, 0x00, 0x00);
		sfx(there, 0x0203, 0x00);
		if (hasObjVar(this, "magicItemModifier")) {
			int magic_modifier = getObjVar(this, "magicItemModifier");
			delay_ticks = 0x06 * magic_modifier;
		} else {
			if (getSkillLevel(user, 0x19) < 0x0A) {
				delay_ticks = 0x06;
			} else {
				delay_ticks = 0x06 * getSkillLevel(user, 0x19) / 0x05;
			}
		}
		attachScript(usedon, "reminvis");
		setInvisible(usedon, 0x01);
		int Q527 = Q41J(user, usedon, 0x00, this);
		callback(usedon, delay_ticks, 0x1F);
		Q5NC = 0x01;
	}
	Q5UQ(this);
	return(Q5NC);
}
