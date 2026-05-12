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

function void cast_polymorph(obj user, int newType) {
	Q59T = newType;
	begin_spell_cast(this, user);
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
	if (!check_and_consume_reagents(user, this)) {
		return(0x00);
	}
	if ((!(hasObjVar(user, "oldBodyType"))) && (try_cast_spell(user, getLocation(user), this))) {
		apply_polymorph(user, Q59T);
	} else {
		display_spell_fizzle_effect(user);
	}
	return(0x00);
}

trigger creation {
	return(0x00);
}
