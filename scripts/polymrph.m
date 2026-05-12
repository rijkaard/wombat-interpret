inherits polymrphbase;

member int Q59T;

trigger use {
	if (!hasObjVar(user, "oldBodyType")) {
		initiate_creature_selection(user);
	} else {
		display_spell_fizzle_effect(user);
	}
	return(0x00);
}

function void Q43S(obj user, int newType) {
	Q59T = newType;
	Q4M9(this, user);
	return();
}

trigger message("castspell") {
	obj user = extract_user_from_container(this, args);
	if (!isValid(user)) {
		return(0x00);
	}
	if (hasObjVar(user, "oldBodyType")) {
		display_spell_fizzle_effect(user);
		return(0x00);
	}
	if (!Q5YC(user, this)) {
		return(0x00);
	}
	if ((!(hasObjVar(user, "oldBodyType"))) && (Q4LT(user, getLocation(user), this))) {
		apply_polymorph(user, Q59T);
	} else {
		display_spell_fizzle_effect(user);
	}
	return(0x00);
}

trigger creation {
	return(0x00);
}
