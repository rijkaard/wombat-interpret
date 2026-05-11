inherits spelskil;

function void detect_invisible(obj user, loc place) {
	loc Q4VS = getLocation(user);
	faceHere(user, getDirectionInternal(Q4VS, place));
	int detect_skill_level = getSkillLevelReal(user, 0x19);
	int skill_check_roll = dice(0x01, 0x03E8);
	if (skill_check_roll < detect_skill_level) {
		list nearby_mobs;
		getMobsInRange(nearby_mobs, place, 0x02);
		for (int x = 0x00; x < numInList(nearby_mobs); x++) {
			if (hasScript(nearby_mobs[x], "reminvis")) {
				doMobAnimation(nearby_mobs[x], 0x376A, 0x09, 0x28, 0x00, 0x00);
			}
		}
		list nearby_objects_list;
		getObjectsInRange(nearby_objects_list, place, 0x02);
		for (int y = 0x00; y < numInList(nearby_objects_list); y++) {
			if (hasScript(nearby_objects_list[y], "reminvis")) {
				doLocAnimation(getLocation(nearby_objects_list[y]), 0x376A, 0x09, 0x14, 0x00, 0x00);
			}
		}
	}
	int improvement_check_roll = dice(0x01, 0x03E8);
	if ((0x03E8 - detect_skill_level) < improvement_check_roll) {
		int skill_gain_amount = dice(0x0A, 0x3C);
		if ((skill_gain_amount + detect_skill_level) < 0x03E8) {
			addSkillLevel(user, 0x0E, skill_gain_amount);
		} else {
			setSkillLevel(user, 0x0E, 0x03E8);
		}
	}
	return();
}

trigger use {
	targetLoc(user, this);
	return(0x00);
}

trigger targetloc {
	if (!isInMap(place)) {
		return(0x00);
	}
	detect_invisible(user, place);
	return(0x00);
}
