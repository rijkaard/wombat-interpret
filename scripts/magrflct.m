inherits magrflctbase;

trigger use {
	begin_spell_cast(this, user);
	return(0x00);
}

trigger message("castspell") {
	obj user = extract_user_from_container(this, args);
	if (!isValid(user)) {
		return(0x00);
	}
	obj usedon = user;
	if (usedon == NULL()) {
		return(0x00);
	}
	if (validate_target_visibility_and_range(user, usedon, 0x0C)) {
		if (!check_and_consume_reagents(user, this)) {
			return(0x00);
		}
		if (try_cast_spell(user, getLocation(usedon), this)) {
			apply_magic_reflect(user, usedon);
		} else {
			display_spell_fizzle_effect(user);
		}
	}
	return(0x00);
}

trigger creation {
	return(0x00);
}

trigger callback(0x49) {
	obj user = getObjVar(this, "user");
	obj target = getObjVar(this, "target");
	apply_magic_reflect(user, target);
	return(0x00);
}
