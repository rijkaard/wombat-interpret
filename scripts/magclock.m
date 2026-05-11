inherits magclockbase;

trigger use {
	Q4M9(this, user);
	return(0x00);
}

trigger message("castspell") {
	obj user = extract_user_from_container(this, args);
	if (!isValid(user)) {
		return(0x00);
	}
	Q5RD(user, this);
	targetObj(user, this);
	return(0x00);
}

trigger targetobj {
	if (!Q4C8(user, this)) {
		return(0x01);
	}
	if (usedon == NULL()) {
		return(0x00);
	}
	if (validate_target_visibility_and_range(user, usedon, 0x0C)) {
		if (Q4A0(user, usedon)) {
			if (!Q5YC(user, this)) {
				return(0x00);
			}
			if (Q4LT(user, getLocation(usedon), this)) {
				Q4KM(user, usedon);
			} else {
				display_spell_fizzle_effect(user);
			}
		} else {
			systemMessage(user, "Target must be an unlocked chest.");
		}
	}
	return(0x00);
}

trigger creation {
	return(0x00);
}
