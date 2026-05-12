function int can_character_start_casting(obj Q68S) {
	list callback_args;
	int can_cast = messageret(this, target_player, "spellcanstartcast", callback_args);
	return(can_cast);
}

function int is_object_equipped(obj Q68S, obj Q67Y) {
	return(hasObjEquipped(target_player, item_object));
}

function int can_use_wand(obj Q68S, obj Q67Y) {
	if (hasObjEquipped(user, item)) {
		if (can_character_start_casting(user)) {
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
	if (can_use_wand(user, this)) {
		initiate_spell_casting(user);
	}
	return(0x01);
}
