function int can_character_start_casting(obj Q68S) {
	list callback_args;
	int has_crystal_var = messageret(this, target_player, "spellcanstartcast", callback_args);
	return(has_crystal_var);
}

function int is_object_equipped(obj Q68S, obj Q67Y) {
	return(hasObjEquipped(target_player, item_object));
}

function int Q49S(obj Q68S, obj Q67Y) {
	if (hasObjEquipped(Q68S, Q67Y)) {
		if (can_character_start_casting(Q68S)) {
			return(0x01);
		}
	}
	return(0x00);
}

function void initiate_spell_casting(obj user) {
	list callback_args;
	attachScript(user, "spellwords");
	message(user, "spellstartcast", callback_args);
	return();
}

trigger use {
	if (Q49S(user, this)) {
		initiate_spell_casting(user);
	}
	return(0x01);
}
