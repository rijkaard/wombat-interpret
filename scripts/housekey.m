inherits housestuff;

trigger creation {
	setObjVar(this, "predesc", "a house key");
	setObjVar(this, "lookAtText", "a house key");
	return(0x01);
}

function void attach_lockdown_script(obj it) {
	attachScript(it, "lockdown");
	return();
}

function void detach_lockdown_script(obj it) {
	detachScript(it, "lockdown");
	return();
}

function int check_has_lockdown_script(obj it) {
	return(hasScript(it, "lockdown"));
}

function int key_unlocks_house(obj key, obj house) {
	list key_unlock_list;
	getObjListVar(key_unlock_list, key, "whatIUnlock");
	list Q5Z5;
	if (hasObjVar(house, "myhousedoors")) {
		getObjListVar(Q5Z5, house, "myhousedoors");
	}
	int door_count = numInList(Q5Z5);
	for (int door_index = 0x00; door_index < door_count; door_index++) {
		if (isInList(key_unlock_list, Q5Z5[door_index])) {
			return(0x01);
		}
	}
	return(0x00);
}

function int toggle_lockdown(obj key, obj Q68S, obj it) {
	loc where = getLocation(user);
	obj house = get_nearby_house_for_user(user, where);
	if (!isValid(house)) {
		systemMessage(user, "You are not around your house.");
		return(0x00);
	}
	if (!key_unlocks_house(key, house)) {
		systemMessage(user, "This key is not for this house.");
		return(0x00);
	}
	if (check_has_lockdown_script(it)) {
		detach_lockdown_script(it);
		systemMessage(user, "You release that locked down object.");
	} else {
		attach_lockdown_script(it);
		systemMessage(user, "You lock that down.");
	}
	return(0x01);
}

function int check_has_locked_script(obj it) {
	return(hasScript(it, "locked"));
}

function int key_unlocks_object(obj key, obj it) {
	list key_unlock_list;
	getObjListVar(key_unlock_list, key, "whatIUnlock");
	return(isInList(key_unlock_list, it));
}
