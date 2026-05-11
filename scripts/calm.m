inherits sk_table;

trigger creation {

member int goodSound;

member int badSound;
	return(0x01);
}

function void perform_calm_ability(obj user) {
	list nearby_players;
	list nearby_creatures_and_players;
	getNPCsInRange(nearby_creatures_and_players, getLocation(user), 0x0C);
	getPlayersInRange(nearby_players, getLocation(user), 0x0C);
	int i;
	obj current_target_entity;
	for (i = 0x00; i < numInList(nearby_players); i++) {
		current_target_entity = nearby_players[i];
		appendToList(nearby_creatures_and_players, current_target_entity);
	}
	if (!testSkill(user, 0x1D)) {
		sfx(getLocation(user), badSound, 0x3C);
		barkTo(user, user, "You play poorly, and there is no effect.");
		return();
	}
	if (!testSkill(user, 0x09)) {
		sfx(getLocation(user), badSound, 0x3C);
		for (i = 0x00; i < numInList(nearby_creatures_and_players); i++) {
			current_target_entity = nearby_creatures_and_players[i];
			if (current_target_entity == user) {
				barkTo(user, user, "You attempt to calm everyone, but fail.");
			} else {
				if (isPlayer(current_target_entity)) {
					if (getCombatMode(current_target_entity)) {
						barkTo(current_target_entity, current_target_entity, "You hear music, and for a moment are distracted.");
					}
				}
			}
		}
		return();
	}
	sfx(getLocation(user), goodSound, 0x3C);
	for (i = 0x00; i < numInList(nearby_creatures_and_players); i++) {
		current_target_entity = nearby_creatures_and_players[i];
		if (current_target_entity == user) {
			systemMessage(user, "You play your hypnotic music, stopping the battle.");
		} else {
			if (isPlayer(current_target_entity)) {
				if (getCombatMode(current_target_entity)) {
					barkTo(current_target_entity, current_target_entity, "You hear lovely music, and forget to continue battling!");
				}
			}
		}
		stopAttack(nearby_creatures_and_players[i]);
	}
	return();
}

trigger message("canUseSkill") {
	return(0x00);
}

trigger callback(0x4D) {
	detachScript(this, "calm");
	return(0x00);
}

trigger message("useSkill") {
	callback(this, 0x0A, 0x4D);
	if (hasObjVar(this, "lastInstrument")) {
		obj Q60D = getObjVar(this, "lastInstrument");
		if (hasObj(this, Q60D)) {
			goodSound = getObjVar(Q60D, "goodSound");
			badSound = getObjVar(Q60D, "badSound");
			perform_calm_ability(this);
			return(0x00);
		}
	}
	systemMessage(this, "What instrument shall you play?");
	targetObj(this, this);
	return(0x00);
}

trigger targetobj {
	if (usedon == NULL()) {
		return(0x00);
	}
	loc Q4VS = getLocation(user);
	loc there = getLocation(usedon);
	if (getDistanceInTiles(Q4VS, there) > 0x01) {
		systemMessage(user, "That is too far away!");
		return(0x00);
	}
	if (!hasObjVar(usedon, "isInstrument")) {
		systemMessage(user, "That is not a musical instrument.");
		return(0x00);
	}
	badSound = getObjVar(usedon, "badSound");
	goodSound = getObjVar(usedon, "goodSound");
	setObjVar(user, "lastInstrument", usedon);
	perform_calm_ability(user);
	return(0x00);
}
