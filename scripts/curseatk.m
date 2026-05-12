inherits spelskil;

member int is_bow;

member int skill_penalty;

trigger equip {
	list Q57J = 0x0F4F, 0x0F50, 0x13B1, 0x13B2, 0x13FC, 0x13FD;
	int weapon = getObjType(this);
	skill_penalty = 0xC8;
	for (int Q624 = 0x00; Q624 < numInList(Q57J); Q624++) {
		int Q4GB = Q57J[Q624];
		if (Q4GB == weapon) {
			is_bow = 0x01;
		}
	}
	if (is_bow == 0x01) {
		loseSkillLevel(equippedon, 0x1F, skill_penalty);
	} else {
		loseSkillLevel(equippedon, 0x1B, skill_penalty);
	}
	return(0x01);
}

trigger unequip {
	skill_penalty = 0xC8;
	if (is_bow == 0x01) {
		addSkillLevel(unequippedfrom, 0x1F, skill_penalty);
	} else {
		addSkillLevel(unequippedfrom, 0x1B, skill_penalty);
	}
	return(0x01);
}
