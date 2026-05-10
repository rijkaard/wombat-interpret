inherits spelskil;

function int Q4MA(obj user, obj usedon, int Q5VX, int Q4ID, int Q5NM) {
	int Q5NC = 0x00;
	int gold_amount_str;
	int delay_ticks;
	if (Q50G(usedon)) {
		loc user_loc = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(user_loc, there));
		if (hasObjVar(this, "magicItemModifier")) {
			int magic_modifier = getObjVar(this, "magicItemModifier");
			delay_ticks = 0x06 * magic_modifier;
			gold_amount_str = magic_modifier;
		} else {
			delay_ticks = 0x06 * getSkillLevel(user, 0x19) / 0x05 + 0x01;
			gold_amount_str = getSkillLevel(user, 0x19) / 0x0A + 0x01;
		}
		if (!Q4ID) {
			gold_amount_str = 0x00 - gold_amount_str;
		}
		if (!Q41Q(usedon, Q5VX, gold_amount_str, delay_ticks)) {
			Q5NC = 0x01;
			Q4RD(user);
		} else {
			doMobAnimation(usedon, Q4T7(Q5VX, Q4ID), 0x0A, 0x0F, 0x00, 0x00);
			sfx(there, Q4TA(Q5VX, Q4ID), 0x00);
		}
		if (!Q4ID) {
			Q422(user, usedon, 0x00, Q5NM);
			Q5UK(user, usedon, 0x02, Q5NM);
			Q41C(user, usedon, Q5NM);
			receiveUnhealthyActionFrom(usedon, user);
		}
	}
	Q5UQ(this);
	return(Q5NC);
}
