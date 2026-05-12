inherits resurectbase;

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
	target_object_direct(user, this);
	return(0x00);
}

trigger targetobj {
	if (!confirm_and_clear_targeting(user, this)) {
		return(0x01);
	}
	if (!can_resurrect_target(user, usedon)) {
		return(0x00);
	}
	if (!check_and_consume_reagents(user, this)) {
		return(0x00);
	}
	if (try_cast_spell(user, getLocation(usedon), this)) {
		apply_resurrection(user, usedon);
	} else {
		display_spell_fizzle_effect(user);
	}
	return(0x00);
}

trigger creation {
	return(0x00);
}
