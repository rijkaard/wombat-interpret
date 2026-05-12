inherits nrgyboltbase;

trigger use {
	Q4M9(this, user);
	return(0x00);
}

trigger message("castspell") {
	obj user = extract_user_from_container(this, args);
	if (!isValid(user)) {
		return(0x00);
	}
	if (isMobile(this)) {
		return(0x01);
	}
	begin_targeting(user, this);
	super_target_object(user, this);
	return(0x00);
}

trigger targetobj {
	if (!confirm_and_clear_targeting(user, this)) {
		return(0x01);
	}
	if (usedon == NULL()) {
		return(0x00);
	}
	if (validate_target_visibility_and_range(user, usedon, 0x0C)) {
		if (!Q5YC(user, this)) {
			return(0x00);
		}
		if (Q4LT(user, getLocation(usedon), this)) {
			if (hasScript(usedon, "reflctor")) {
				doMobAnimation(usedon, 0x37B9, 0x0A, 0x05, 0x00, 0x00);
				Q4JO(usedon, user, 0x01);
				detachScript(usedon, "reflctor");
			} else {
				Q4JO(user, usedon, 0x00);
			}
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
	if (has_magic_reflection(user, target)) {
		Q4JO(target, user, 0x01);
		remove_reflection_effect(target);
	} else {
		Q4JO(user, target, 0x00);
	}
	return(0x00);
}
