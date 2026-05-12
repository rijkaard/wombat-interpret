inherits nrgyvrtxbase;

trigger use {
	begin_spell_cast(this, user);
	return(0x00);
}

trigger message("castspell") {
	obj user = extract_user_from_container(this, args);
	if (!isValid(user)) {
		return(0x00);
	}
	begin_targeting(user, this);
	targetLoc(user, this);
	return(0x00);
}

trigger targetloc {
	if (!confirm_and_clear_targeting(user, this)) {
		return(0x01);
	}
	if (!isInMap(place)) {
		return(0x00);
	}
	if (canSeeLoc(user, place) == 0x01) {
		if (!check_and_consume_reagents(user, this)) {
			return(0x00);
		}
		if (try_cast_spell(user, place, this)) {
			summon_energy_vortex(user, place);
		} else {
			display_spell_fizzle_effect(user);
		}
	} else {
		systemMessage(user, "Target cannot be seen. Try again.");
		targetLoc(user, this);
	}
	return(0x00);
}

trigger creation {
	return(0x00);
}

trigger callback(0x49) {
	obj user = getObjVar(this, "user");
	obj target = getObjVar(this, "target");
	loc Q5NT = getLocation(target);
	summon_energy_vortex(user, Q5NT);
	return(0x00);
}
