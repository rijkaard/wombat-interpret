function int can_start_cast(obj user) {
	list args;
	int result = messageret(this, user, "spellcanstartcast", args);
	return(result);
}

function int is_equipped(obj user, obj item) {
	return(hasObjEquipped(user, item));
}

function int can_use_wand(obj user, obj item) {
	if (hasObjEquipped(user, item)) {
		if (can_start_cast(user)) {
			return(0x01);
		}
	}
	return(0x00);
}

function void start_cast(obj user) {
	list args;
	attachScript(user, "spellwords");
	message(user, "spellstartcast", args);
	return();
}

trigger use {
	if (can_use_wand(user, this)) {
		start_cast(user);
	}
	return(0x01);
}
