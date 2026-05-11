inherits spelskil;

function int Q4KC(obj user, obj usedon) {
	int Q5NC = 0x00;
	if (!is_valid_spell_target(usedon)) {
		barkToHued(user, user, 0x22, "You cannot make an inanimate object invisible.");
	} else {
		int Q4NC;
		loc Q4VS = getLocation(user);
		loc there = getLocation(usedon);
		faceHere(user, getDirectionInternal(Q4VS, there));
		if (hasScript(usedon, "reminvis")) {
			if (isInvisible(usedon)) {
				display_spell_fizzle_effect(user);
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
			Q4NC = 0x06 * magic_modifier;
		} else {
			if (getSkillLevel(user, 0x19) < 0x0A) {
				Q4NC = 0x06;
			} else {
				Q4NC = 0x06 * getSkillLevel(user, 0x19) / 0x05;
			}
		}
		attachScript(usedon, "reminvis");
		setInvisible(usedon, 0x01);
		int Q527 = Q41J(user, usedon, 0x00, this);
		callback(usedon, Q4NC, 0x1F);
		Q5NC = 0x01;
	}
	trigger_mana_drain(this);
	return(Q5NC);
}
